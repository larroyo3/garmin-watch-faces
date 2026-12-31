import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

//! Base commune des cadrans de fête : date et heure, mode écran toujours allumé, petits outils de dessin.
class CadranFete extends WatchUi.WatchFace {
    protected const C = 195;
    protected const CENTRE = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    protected const ROSE = 0xFF7EC6;
    protected const MAUVE = 0xC79BE6;
    protected const OR = 0xE6C46E;
    protected const CLAIR = 0xFFE3EE;
    protected const GRIS = 0x8F8494;

    protected var _veille as Boolean = false;
    protected var _petit as FontType;
    private var _heureVeille as FontType;
    private var _jours as String;
    private var _mois as String;

    function initialize() {
        WatchFace.initialize();
        _petit = WatchUi.loadResource(Rez.Fonts.Petit) as FontType;
        _heureVeille = WatchUi.loadResource(Rez.Fonts.HeureVeille) as FontType;
        _jours = WatchUi.loadResource(Rez.Strings.NomsJours) as String;
        _mois = WatchUi.loadResource(Rez.Strings.NomsMois) as String;
    }

    function onEnterSleep() as Void {
        _veille = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _veille = false;
        WatchUi.requestUpdate();
    }

    function maintenant() as Moment {
        return Time.now();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);
        var d = Time.Gregorian.info(maintenant(), Time.FORMAT_SHORT);
        if (_veille) {
            // Heure fine et sombre, déplacée chaque minute (anti-marquage AMOLED)
            var x = C + ((d.min % 5) - 2) * 14;
            var y = C + ((d.min % 7) - 3) * 16;
            texte(dc, x, y, _heureVeille, heure(d), 0x9A8490);
            return;
        }
        dessiner(dc, d);
    }

    //! À définir dans chaque cadran
    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
    }

    protected function heure(d as Time.Gregorian.Info) as String {
        var h = d.hour;
        if (!System.getDeviceSettings().is24Hour) {
            h = (h % 12 == 0) ? 12 : h % 12;
        }
        return h.format("%02d") + ":" + d.min.format("%02d");
    }

    //! Ex. "JEU 31 DÉC"
    protected function date(d as Time.Gregorian.Info) as String {
        var j = ((d.day_of_week as Number) - 1) * 3;
        var m = ((d.month as Number) - 1) * 3;
        return _jours.substring(j, j + 3) + " " + d.day + " " + _mois.substring(m, m + 3);
    }

    //! Année fêtée : la suivante dès décembre, sinon l'année en cours
    protected function anneeFetee(d as Time.Gregorian.Info) as Number {
        var a = d.year as Number;
        return (d.month as Number) == 12 ? a + 1 : a;
    }

    protected function texte(dc as Dc, x as Numeric, y as Numeric, police as FontType, t as String, couleur as Number) as Void {
        dc.setColor(couleur, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, police, t, CENTRE);
    }

    //! Point à `r` du point (x, y), `degres` dans le sens horaire depuis midi
    protected function polaire(x as Numeric, y as Numeric, r as Numeric, degres as Numeric) as Graphics.Point2D {
        var t = Math.toRadians(degres);
        return [x + r * Math.sin(t), y - r * Math.cos(t)];
    }
}
