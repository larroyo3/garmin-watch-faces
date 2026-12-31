import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.UserProfile;
import Toybox.Weather;
import Toybox.WatchUi;

//! Cadran 2 : heure empilée au centre, quatre bulles (UV, Body Battery, stress, date)
//! et quatre jauges en diagonale (pas, batterie, fréquence cardiaque, température).
class JaugesView extends WatchUi.WatchFace {
    // Couleurs
    private const MAUVE = 0xDDC3D6;
    private const OR = 0xDCC07E;
    private const GRIS = 0x7F7583;
    private const CERCLE = 0x2E2E38;
    private const CLAIR = 0xEDE4EE;

    // Géométrie (écran 390 x 390)
    private const C = 195;
    private const R_JAUGE = 170;
    private const R_VALEUR = 134;
    private const D_BULLE = 150; // distance centre de l'écran - centre d'une bulle
    private const R_BULLE = 51;

    private var _heure as FontType;
    private var _heureVeille as FontType;
    private var _titre as FontType;
    private var _valeur as FontType;
    private var _inclineHaut as FontType;
    private var _inclineBas as FontType;
    private var _icones as FontType;
    private var _jours as String;
    private var _veille as Boolean = false;

    function initialize() {
        WatchFace.initialize();
        _heure = WatchUi.loadResource(Rez.Fonts.Heure) as FontType;
        _heureVeille = WatchUi.loadResource(Rez.Fonts.HeureVeille) as FontType;
        _titre = WatchUi.loadResource(Rez.Fonts.Titre) as FontType;
        _valeur = WatchUi.loadResource(Rez.Fonts.Valeur) as FontType;
        _inclineHaut = WatchUi.loadResource(Rez.Fonts.InclineHaut) as FontType;
        _inclineBas = WatchUi.loadResource(Rez.Fonts.InclineBas) as FontType;
        _icones = WatchUi.loadResource(Rez.Fonts.Icones) as FontType;
        _jours = WatchUi.loadResource(Rez.Strings.Jours) as String;
    }

    function onEnterSleep() as Void {
        _veille = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _veille = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        var horloge = System.getClockTime();
        var reglages = System.getDeviceSettings();
        var h = horloge.hour;
        if (!reglages.is24Hour) {
            h = (h % 12 == 0) ? 12 : h % 12;
        }
        var heures = h.format("%02d");
        var minutes = horloge.min.format("%02d");

        if (_veille) {
            // Écran toujours allumé : chiffres fins, sombres, déplacés chaque minute (anti-marquage AMOLED)
            var m = horloge.min;
            var x = C + ((m % 5) - 2) * 14;
            var y = C + ((m % 7) - 3) * 12;
            texte(dc, x, y - 48, _heureVeille, heures, 0x8A7A86);
            texte(dc, x, y + 48, _heureVeille, minutes, 0x8A794F);
            return;
        }

        texte(dc, C, C - 48, _heure, heures, MAUVE);
        texte(dc, C, C + 48, _heure, minutes, OR);

        // ---- Bulles
        var meteo = Weather.getCurrentConditions();
        dc.setColor(CERCLE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawCircle(C, C - D_BULLE, R_BULLE);
        dc.drawCircle(C, C + D_BULLE, R_BULLE);
        dc.drawCircle(C - D_BULLE, C, R_BULLE);
        dc.drawCircle(C + D_BULLE, C, R_BULLE);

        texte(dc, C, 32, _titre, "UV", OR);
        texte(dc, C, 66, _valeur, indiceUv(meteo), CLAIR);

        var d = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var j = ((d.day_of_week as Number) - 1) * 3;
        texte(dc, 50, 178, _titre, _jours.substring(j, j + 3) as String, OR);
        texte(dc, 50, 212, _valeur, (d.day as Number).toString(), CLAIR);

        var bb = dernier(SensorHistory.getBodyBatteryHistory({:period => 1}));
        texte(dc, 340, 174, _icones, "P", OR);
        texte(dc, 340, 212, _valeur, (bb != null) ? bb.format("%d") + "%" : "-", CLAIR);

        var stress = dernier(SensorHistory.getStressHistory({:period => 1}));
        texte(dc, C, 322, _icones, "X", OR);
        texte(dc, C, 360, _valeur, (stress != null) ? stress.format("%d") : "-", CLAIR);

        // ---- Jauges (angles Connect IQ : 0 = 3 h, sens trigonométrique)
        var info = ActivityMonitor.getInfo();
        var pas = info.steps;
        jauge(dc, 155, 115, fraction(pas, 0, info.stepGoal), "S");
        incline(dc, 135, true, (pas != null) ? pas.toString() : "-");

        var batterie = System.getSystemStats().battery;
        jauge(dc, 25, 65, batterie / 100.0, "B");
        incline(dc, 45, false, batterie.format("%d") + "%");

        // La jauge cardiaque part du seuil de la zone 1 et se termine à la FC max
        var fc = frequenceCardiaque();
        var zones = UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_GENERIC);
        jauge(dc, 295, 335, fraction(fc, zones[0], zones[zones.size() - 1]), "H");
        incline(dc, 315, true, (fc != null) ? fc.toString() : "-");

        var temp = (meteo != null) ? meteo.temperature : null;
        var f = 0.0;
        var valeur = "-";
        if (meteo != null && temp != null) {
            f = fraction(temp, meteo.lowTemperature, meteo.highTemperature);
            if (reglages.temperatureUnits == System.UNIT_STATUTE) {
                temp = Math.round(temp * 9.0 / 5.0 + 32).toNumber();
            }
            valeur = temp.format("%d") + "°";
        }
        jauge(dc, 245, 205, f, iconeMeteo(meteo));
        incline(dc, 225, false, valeur);
    }

    private function texte(dc as Dc, x as Number, y as Number, police as FontType, t as String, couleur as Number) as Void {
        dc.setColor(couleur, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, police, t, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Position de `v` entre `bas` et `haut`, bornée à [0, 1].
    private function fraction(v as Numeric?, bas as Numeric?, haut as Numeric?) as Float {
        if (v == null || bas == null || haut == null || haut <= bas) {
            return 0.0;
        }
        var f = ((v - bas).toFloat() / (haut - bas)).toFloat();
        return f < 0.0 ? 0.0 : (f > 1.0 ? 1.0 : f);
    }

    //! Jauge en arc : partie dorée jusqu'à l'icône, partie grise ensuite. L'icône marque la progression.
    private function jauge(dc as Dc, de as Number, a as Number, f as Float, icone as String) as Void {
        var sens = (a > de) ? 1 : -1;
        var p = Math.round(de + (a - de) * f).toFloat(); // entier : drawArc tronque les décimales
        var ecart = 8 * sens; // dégagement autour de l'icône
        segment(dc, de.toFloat(), p - ecart, sens, 11, OR);
        segment(dc, p + ecart, a.toFloat(), sens, 5, GRIS);
        var t = Math.toRadians(p);
        dc.setColor(OR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(C + R_JAUGE * Math.cos(t), C - R_JAUGE * Math.sin(t), _icones, icone,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function segment(dc as Dc, de as Float, a as Float, sens as Number, epaisseur as Number, couleur as Number) as Void {
        if ((a - de) * sens < 1.0) {
            return; // rien à tracer (un arc nul dessinerait un cercle complet)
        }
        dc.setColor(couleur, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(epaisseur);
        dc.drawArc(C, C, R_JAUGE, sens > 0 ? Graphics.ARC_COUNTER_CLOCKWISE : Graphics.ARC_CLOCKWISE, de, a);
        dc.setPenWidth(1);
        bout(dc, de, epaisseur);
        bout(dc, a, epaisseur);
    }

    private function bout(dc as Dc, degres as Float, epaisseur as Number) as Void {
        var t = Math.toRadians(degres);
        dc.fillCircle(C + R_JAUGE * Math.cos(t), C - R_JAUGE * Math.sin(t), epaisseur / 2);
    }

    //! Texte à 45° centré sur la diagonale `degres`. Les glyphes sont déjà inclinés dans la police.
    private function incline(dc as Dc, degres as Number, monte as Boolean, t as String) as Void {
        var a = Math.toRadians(degres);
        var police = monte ? _inclineHaut : _inclineBas;
        var car = t.toCharArray();
        var total = 0.0;
        for (var i = 0; i < car.size(); i++) {
            total += avance(car[i]);
        }
        var k = 0.7071;
        var x = C + R_VALEUR * Math.cos(a) - k * total / 2;
        var y = C - R_VALEUR * Math.sin(a) + (monte ? k : -k) * total / 2;
        dc.setColor(CLAIR, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < car.size(); i++) {
            var demi = k * avance(car[i]) / 2;
            x += demi;
            y += monte ? -demi : demi;
            dc.drawText(x, y, police, car[i].toString(), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            x += demi;
            y += monte ? -demi : demi;
        }
    }

    //! Largeurs affichées par outils/generer_polices.py
    private function avance(c as Char) as Float {
        if (c == '%') { return 19.6; }
        if (c == '°') { return 11.6; }
        if (c == '-') { return 7.7; }
        return 15.3;
    }

    private function dernier(it as SensorHistoryIterator?) as Numeric? {
        if (it == null) {
            return null;
        }
        var e = it.next();
        return (e != null) ? e.data : null;
    }

    private function indiceUv(meteo as CurrentConditions?) as String {
        if (meteo != null && meteo has :uvIndex && meteo.uvIndex != null) {
            return (meteo.uvIndex as Float).format("%d");
        }
        return "-";
    }

    private function frequenceCardiaque() as Number? {
        var a = Activity.getActivityInfo();
        if (a != null && a.currentHeartRate != null) {
            return a.currentHeartRate;
        }
        var e = ActivityMonitor.getHeartRateHistory(1, true).next();
        if (e != null && e.heartRate != null && e.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
            return e.heartRate;
        }
        return null;
    }

    private function iconeMeteo(meteo as CurrentConditions?) as String {
        var c = (meteo != null) ? meteo.condition : null;
        if (c == null) {
            return "0";
        }
        switch (c) {
            case Weather.CONDITION_CLEAR:
            case Weather.CONDITION_MOSTLY_CLEAR:
            case Weather.CONDITION_FAIR:
                return "0";
            case Weather.CONDITION_PARTLY_CLOUDY:
            case Weather.CONDITION_PARTLY_CLEAR:
            case Weather.CONDITION_THIN_CLOUDS:
                return "1";
            case Weather.CONDITION_MOSTLY_CLOUDY:
            case Weather.CONDITION_CLOUDY:
                return "2";
            case Weather.CONDITION_SNOW:
            case Weather.CONDITION_LIGHT_SNOW:
            case Weather.CONDITION_HEAVY_SNOW:
            case Weather.CONDITION_WINTRY_MIX:
            case Weather.CONDITION_CHANCE_OF_SNOW:
            case Weather.CONDITION_FLURRIES:
            case Weather.CONDITION_ICE_SNOW:
            case Weather.CONDITION_SLEET:
                return "4";
            case Weather.CONDITION_THUNDERSTORMS:
            case Weather.CONDITION_SCATTERED_THUNDERSTORMS:
            case Weather.CONDITION_CHANCE_OF_THUNDERSTORMS:
                return "5";
            case Weather.CONDITION_FOG:
            case Weather.CONDITION_HAZY:
            case Weather.CONDITION_HAZE:
            case Weather.CONDITION_MIST:
            case Weather.CONDITION_SMOKE:
            case Weather.CONDITION_DUST:
                return "6";
            case Weather.CONDITION_WINDY:
            case Weather.CONDITION_SQUALL:
            case Weather.CONDITION_TORNADO:
            case Weather.CONDITION_HURRICANE:
            case Weather.CONDITION_TROPICAL_STORM:
                return "7";
            default:
                return "3"; // toutes les variantes de pluie
        }
    }
}
