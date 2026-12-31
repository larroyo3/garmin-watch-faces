import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

//! Cadran 1 : trois anneaux de progression à gauche, heure et données à droite.
//! La donnée de chaque anneau se choisit sur la montre (voir Reglages.mc).
class AnneauxView extends WatchUi.WatchFace {
    // Couleurs
    private const ROSE_HEURE = 0xFFD9E8;
    private const BLANC = 0xF4EEF2;
    // Anneaux, de l'extérieur vers l'intérieur
    private const COULEURS = [0xFF7EC6, 0xC79BE6, 0xE8C6D6] as Array<Number>;
    private const FONDS = [0x5A2238, 0x6A4A6C, 0x51404A] as Array<Number>;
    private const RAYONS = [183, 152, 121] as Array<Number>;
    private const FINS = [60, 66, 79] as Array<Number>;   // angle de fin
    private const LIGNES = [364, 333, 301] as Array<Number>; // hauteur de la valeur, en face du départ

    // Géométrie (écran 390 x 390)
    private const C = 195;
    private const EPAISSEUR = 22;
    private const DROITE = 339;       // bord droit du bloc de texte

    private var _heure as FontType;
    private var _heureVeille as FontType;
    private var _petit as FontType;
    private var _icones as FontType;
    private var _jours as String;
    private var _mois as String;
    private var _formatDate as String;
    private var _decimale as String;
    private var _veille as Boolean = false;

    function initialize() {
        WatchFace.initialize();
        _heure = WatchUi.loadResource(Rez.Fonts.Heure) as FontType;
        _heureVeille = WatchUi.loadResource(Rez.Fonts.HeureVeille) as FontType;
        _petit = WatchUi.loadResource(Rez.Fonts.Petit) as FontType;
        _icones = WatchUi.loadResource(Rez.Fonts.Icones) as FontType;
        _jours = WatchUi.loadResource(Rez.Strings.Jours) as String;
        _mois = WatchUi.loadResource(Rez.Strings.Mois) as String;
        _formatDate = WatchUi.loadResource(Rez.Strings.FormatDate) as String;
        _decimale = WatchUi.loadResource(Rez.Strings.Decimale) as String;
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
        var h = horloge.hour;
        if (!System.getDeviceSettings().is24Hour) {
            h = (h % 12 == 0) ? 12 : h % 12;
        }
        var texteHeure = h.format("%02d") + ":" + horloge.min.format("%02d");

        if (_veille) {
            // Écran toujours allumé : heure fine, sombre, déplacée chaque minute (anti-marquage AMOLED)
            var m = horloge.min;
            dc.setColor(0x9A8490, Graphics.COLOR_TRANSPARENT);
            dc.drawText(C + ((m % 5) - 2) * 14, C + ((m % 7) - 3) * 16, _heureVeille, texteHeure,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }

        var info = ActivityMonitor.getInfo();
        for (var i = 0; i < 3; i++) {
            var donnee = Reglages.lire(Reglages.ANNEAU_EXT + i);
            if (donnee != Reglages.AUCUNE) {
                dessinerAnneau(dc, i, donnee, info);
            }
        }

        // Bloc de droite
        var batterie = System.getSystemStats().battery;
        ligneDroite(dc, 114, null, batterie.format("%d") + "%");
        iconeBatterie(dc, 114, batterie);

        var d = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var j = ((d.day_of_week as Number) - 1) * 3;
        var mo = ((d.month as Number) - 1) * 3;
        var date = Lang.format(_formatDate, [_jours.substring(j, j + 3), d.day, _mois.substring(mo, mo + 3)]);
        dc.setColor(BLANC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(DROITE, 144, _petit, date, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(ROSE_HEURE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(DROITE + 1, 194, _heure, texteHeure, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);

        var calories = info.calories;
        ligneDroite(dc, 246, "F", (calories != null) ? calories.toString() : "-");
        var fc = frequenceCardiaque();
        ligneDroite(dc, 279, "H", (fc != null) ? fc.toString() : "-");
    }

    //! Anneau `i` (0 = extérieur) et sa valeur en bas
    private function dessinerAnneau(dc as Dc, i as Number, donnee as Number, info as ActivityMonitor.Info) as Void {
        var f = 0.0;
        var valeur = null as Numeric?;
        var texte = "-";
        var icone = "S";
        if (donnee == Reglages.PAS) {
            valeur = info.steps;
            f = fraction(valeur, info.stepGoal);
        } else if (donnee == Reglages.SEMAINE) {
            var s = info.activeMinutesWeek;
            valeur = (s != null) ? s.total : 0;
            f = fraction(valeur, info.activeMinutesWeekGoal);
            icone = "C";
        } else if (donnee == Reglages.JOUR) {
            var j = info.activeMinutesDay;
            valeur = (j != null) ? j.total : 0;
            f = fraction(valeur, Reglages.lire(Reglages.OBJ_JOUR));
            icone = "C";
        } else if (donnee == Reglages.BODY_BATTERY) {
            valeur = dernier(SensorHistory.getBodyBatteryHistory({:period => 1}));
            f = fraction(valeur, 100);
            icone = "P";
        } else if (donnee == Reglages.STRESS) {
            valeur = dernier(SensorHistory.getStressHistory({:period => 1}));
            f = fraction(valeur, 100);
            icone = "X";
        } else if (donnee == Reglages.CALORIES) {
            valeur = info.calories;
            f = fraction(valeur, Reglages.lire(Reglages.OBJ_CALORIES));
            icone = "F";
        } else if (donnee == Reglages.DISTANCE) {
            valeur = info.distance; // centimètres
            f = fraction(valeur, Reglages.lire(Reglages.OBJ_DISTANCE) * 100000);
            icone = "D";
        } else {
            valeur = System.getSystemStats().battery;
            f = fraction(valeur, 100);
            icone = "B";
        }

        if (valeur != null) {
            if (donnee == Reglages.DISTANCE) {
                var miles = System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE;
                var dixiemes = (valeur / (miles ? 16093.44 : 10000.0)).toNumber();
                texte = (dixiemes / 10).toString() + _decimale + (dixiemes % 10).toString();
            } else {
                texte = valeur.format("%d");
                if (donnee == Reglages.BODY_BATTERY || donnee == Reglages.BATTERIE) {
                    texte += "%";
                }
            }
        }
        anneau(dc, RAYONS[i], FINS[i], f, COULEURS[i], FONDS[i]);
        ligneBas(dc, LIGNES[i], icone, texte, (i == 0) ? COULEURS[0] : BLANC);
    }

    private function dernier(it as SensorHistoryIterator?) as Numeric? {
        if (it == null) {
            return null;
        }
        var e = it.next();
        return (e != null) ? e.data : null;
    }

    private function fraction(valeur as Numeric?, objectif as Number?) as Float {
        if (valeur == null || objectif == null || objectif <= 0) {
            return 0.0;
        }
        var f = (valeur.toFloat() / objectif).toFloat();
        return f > 1.0 ? 1.0 : f;
    }

    //! Anneau ouvert, rempli dans le sens horaire depuis le bas.
    private function anneau(dc as Dc, r as Number, fin as Number, f as Float, couleur as Number, fond as Number) as Void {
        // Tous les anneaux démarrent à la même abscisse, 62 px à gauche du centre
        // (angles entiers : drawArc tronque les décimales)
        var debut = Math.round(180.0 + Math.toDegrees(Math.acos(62.0 / r))).toFloat();
        arc(dc, r, debut, fin.toFloat(), EPAISSEUR, fond);
        if (f > 0) {
            var a = (debut - fin) * f;
            if (a < 7) {
                a = 7.0;
            }
            a = Math.round(a).toFloat();
            if (f < 1.0) {
                arc(dc, r, debut, debut - a, EPAISSEUR + 6, Graphics.COLOR_BLACK);
            }
            arc(dc, r, debut, debut - a, EPAISSEUR, couleur);
        }
    }

    private function arc(dc as Dc, r as Number, de as Decimal, a as Decimal, epaisseur as Number, couleur as Number) as Void {
        dc.setColor(couleur, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(epaisseur);
        dc.drawArc(C, C, r, Graphics.ARC_CLOCKWISE, de, a);
        dc.setPenWidth(1);
        bout(dc, r, de, epaisseur);
        bout(dc, r, a, epaisseur);
    }

    private function bout(dc as Dc, r as Number, degres as Decimal, epaisseur as Number) as Void {
        var t = Math.toRadians(degres);
        dc.fillCircle(C + r * Math.cos(t), C - r * Math.sin(t), epaisseur / 2);
    }

    private function ligneBas(dc as Dc, y as Number, icone as String, texte as String, couleur as Number) as Void {
        dc.setColor(couleur, Graphics.COLOR_TRANSPARENT);
        dc.drawText(167, y, _icones, icone, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(190, y, _petit, texte, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function ligneDroite(dc as Dc, y as Number, icone as String?, texte as String) as Void {
        dc.setColor(BLANC, Graphics.COLOR_TRANSPARENT);
        if (icone != null) {
            dc.drawText(DROITE - 13, y, _icones, icone, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
        dc.drawText(DROITE - 34, y, _petit, texte, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function iconeBatterie(dc as Dc, y as Number, niveau as Float) as Void {
        var x = DROITE - 26;
        dc.setColor(BLANC, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(x, y - 7, 23, 14, 3);
        dc.setPenWidth(1);
        dc.fillRectangle(x + 24, y - 3, 3, 6);
        dc.fillRectangle(x + 3, y - 4, (17 * niveau / 100).toNumber(), 8);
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
}
