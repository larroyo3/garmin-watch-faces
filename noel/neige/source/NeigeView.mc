import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

import Toybox.System;

//! Boule à neige : lever le poignet la secoue, puis les flocons retombent doucement.
class NeigeView extends CadranNoel {
    private const FLOCONS = 46;
    private const NUIT = 0x14284A;

    private var _heure as FontType;
    private var _secousse as Number = 0;

    function initialize() {
        CadranNoel.initialize();
        _heure = WatchUi.loadResource(Rez.Fonts.Heure) as FontType;
        _secousse = System.getTimer();
    }

    function onExitSleep() as Void {
        _secousse = System.getTimer();
        CadranNoel.onExitSleep();
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        dc.setColor(NUIT, NUIT);
        dc.clear();
        dc.setColor(0x1D3763, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(C, 250, 150);

        // Collines et sapins
        dc.setColor(0xC9DDF0, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(110, 372, 190, 92);
        sapin(dc, 78, 296, 1.0);
        sapin(dc, 122, 304, 0.7);
        dc.setColor(NEIGE, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(270, 384, 210, 92);
        sapin(dc, 324, 306, 0.85);
        maison(dc);

        neige(dc);
        texte(dc, C, 122, _heure, heure(d), Graphics.COLOR_WHITE);
        texte(dc, C, 176, _petit, message(d), 0xFFD98A);
        texte(dc, C, 352, _petit, date(d), 0x3B5C86);
    }

    private function sapin(dc as Dc, x as Number, bas as Number, k as Float) as Void {
        dc.setColor(0x8A5A3C, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x - 4 * k, bas - 2, 8 * k, 14 * k);
        triangle(dc, x, bas - 58 * k, bas, 30 * k, VERT_SOMBRE);
        triangle(dc, x, bas - 84 * k, bas - 26 * k, 23 * k, VERT);
        triangle(dc, x, bas - 84 * k, bas - 62 * k, 9 * k, NEIGE);
    }

    private function maison(dc as Dc) as Void {
        // Fumée
        dc.setColor(0x4A6590, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 3; i++) {
            var f = cycle(3000) + i / 3.0;
            f = f > 1 ? f - 1 : f;
            dc.fillCircle(256 + 6 * Math.sin(f * 7), 224 - 34 * f, 3 + 5 * f);
        }
        dc.setColor(0x9C4A3C, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(249, 226, 14, 30);
        dc.setColor(0xB8593F, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(196, 262, 72, 48);
        dc.setColor(0x7A3527, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(237, 280, 18, 30);
        // Fenêtre éclairée : la flamme vacille
        dc.setColor(assombrir(0xFFD166, (0.86 + 0.14 * Math.sin(2 * Math.PI * cycle(900))).toFloat()), Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(207, 275, 20, 18);
        dc.setColor(0x7A3527, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(217, 275, 217, 293);
        dc.drawLine(207, 284, 227, 284);
        dc.setColor(NEIGE, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[232, 226], [280, 266], [184, 266]]);
    }

    private function neige(dc as Dc) as Void {
        // Agitation : 1 juste après le lever du poignet, 0 au bout de trois secondes
        var t = System.getTimer() - _secousse;
        var a = t < 3000 ? 1 - t / 3000.0 : 0.0;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < FLOCONS; i++) {
            var y = hasard(i) + cycle(5200 + 500 * (i % 6));
            y = (y > 1 ? y - 1 : y) * 400 - 5;
            var x = hasard(i + 80) * 390 + 9 * Math.sin(y / 24.0 + i);
            if (a > 0) {
                // Tourbillon autour du centre
                var angle = 5 * a * a * (0.6 + hasard(i + 40));
                var co = Math.cos(angle);
                var si = Math.sin(angle);
                var dx = x - C;
                var dy = y - C;
                x = C + dx * co - dy * si;
                y = C + dx * si + dy * co;
            }
            dc.fillCircle(x, y, 2 + i % 3);
        }
    }
}
