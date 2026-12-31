import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Art déco doré, année en chiffres romains.
class GatsbyView extends CadranFete {
    private var _heure as FontType;
    private var _romain as FontType;

    function initialize() {
        CadranFete.initialize();
        _heure = WatchUi.loadResource(Rez.Fonts.Heure) as FontType;
        _romain = WatchUi.loadResource(Rez.Fonts.Romain) as FontType;
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        dc.setColor(OR, Graphics.COLOR_TRANSPARENT);
        for (var i = -9; i <= 9; i++) {
            var pair = i % 2 == 0;
            var a = polaire(C, 176, 62, i * 9.4);
            var b = polaire(C, 176, pair ? 150 : 126, i * 9.4);
            dc.setPenWidth(pair ? 4 : 2);
            dc.drawLine(a[0], a[1], b[0], b[1]);
        }
        dc.setPenWidth(3);
        for (var r = 34; r <= 54; r += 10) {
            dc.drawArc(C, 176, r, Graphics.ARC_COUNTER_CLOCKWISE, 0, 180);
        }
        dc.drawCircle(C, C, 188);
        dc.setPenWidth(1);
        dc.drawCircle(C, C, 180);
        dc.setPenWidth(2);
        dc.drawLine(42, 188, 348, 188);
        dc.drawLine(54, 288, 336, 288);
        dc.setPenWidth(1);
        dc.fillPolygon([[C, 281], [C + 7, 288], [C, 295], [C - 7, 288]]);

        texte(dc, C, 238, _heure, heure(d), 0xF7E3AE);
        texte(dc, C, 317, _romain, romain(anneeFetee(d)), OR);
    }

    private function romain(n as Number) as String {
        var v = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
        var s = ["M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX", "V", "IV", "I"];
        var r = "";
        for (var i = 0; i < v.size(); i++) {
            while (n >= v[i]) {
                r += s[i];
                n -= v[i];
            }
        }
        return r;
    }
}
