import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Boule à facettes qui scintille, faisceaux de couleur et chiffres façon néon.
class DiscoView extends CadranFete {
    private const BX = 195;
    private const BY = 128;
    private const RAYON = 78;
    private const LIGNES = 11;
    private const COLONNES = 12;
    private const FACETTES = [0xFF7EC6, 0xC79BE6, 0xE6C46E, 0xFFFFFF, 0x8A5FA8, 0xB84C8C, 0x5A4468, 0x7D3564, 0x46355A, 0x9A7FB8] as Array<Number>;
    private const FAISCEAUX = [0x34182A, 0x271F30, 0x302817] as Array<Number>;

    private var _heure as FontType;
    private var _points as Array<Graphics.Point2D>;

    function initialize() {
        CadranFete.initialize();
        _heure = WatchUi.loadResource(Rez.Fonts.Heure) as FontType;
        // Quadrillage de la sphère, calculé une seule fois
        _points = [] as Array<Graphics.Point2D>;
        for (var i = 0; i <= LIGNES; i++) {
            var p = Math.toRadians(-90 + i * 180.0 / LIGNES);
            for (var j = 0; j <= COLONNES; j++) {
                var l = Math.toRadians(-90 + j * 180.0 / COLONNES);
                _points.add([BX + RAYON * Math.cos(p) * Math.sin(l), BY + RAYON * Math.sin(p)]);
            }
        }
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        var s = d.sec;
        for (var i = 0; i < 9; i++) {
            var a = 95 + i * 21.25;
            dc.setColor(FAISCEAUX[(i + s) % 3], Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[BX, BY], polaire(BX, BY, 340, a - 4), polaire(BX, BY, 340, a + 4)]);
        }
        dc.setColor(GRIS, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(BX - 1, 0, 3, BY - RAYON);

        for (var i = 0; i < LIGNES; i++) {
            for (var j = 0; j < COLONNES; j++) {
                // Chaque facette change de couleur toutes les 4 secondes, pas toutes en même temps
                var g = i * 37 + j * 101;
                var k = i * (COLONNES + 1) + j;
                dc.setColor(FACETTES[(g * g / 7 + (s + g) / 4 * 3) % 10], Graphics.COLOR_TRANSPARENT);
                dc.fillPolygon([_points[k], _points[k + 1], _points[k + COLONNES + 2], _points[k + COLONNES + 1]]);
            }
        }
        // Joints sombres entre les facettes
        dc.setColor(0x140D18, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        for (var i = 1; i < LIGNES; i++) {
            var g = _points[i * (COLONNES + 1)];
            var h = _points[i * (COLONNES + 1) + COLONNES];
            dc.drawLine(g[0], g[1], h[0], h[1]);
        }
        for (var i = 0; i < LIGNES; i++) {
            for (var j = 1; j < COLONNES; j++) {
                var a = _points[i * (COLONNES + 1) + j];
                var b = _points[(i + 1) * (COLONNES + 1) + j];
                dc.drawLine(a[0], a[1], b[0], b[1]);
            }
        }
        dc.setPenWidth(1);

        eclat(dc, 86, 70, (s % 3 == 0) ? 6 : 12);
        eclat(dc, 312, 86, (s % 3 == 1) ? 7 : 14);
        eclat(dc, 298, 192, (s % 3 == 2) ? 4 : 9);
        eclat(dc, 76, 172, (s % 2 == 0) ? 5 : 10);

        texte(dc, C, 268, _heure, heure(d), ROSE);
        texte(dc, C, 332, _petit, anneeFetee(d).toString(), OR);
    }

    //! Petite étoile à quatre branches
    private function eclat(dc as Dc, x as Number, y as Number, r as Number) as Void {
        var k = r / 5.0;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[x, y - r], [x + k, y - k], [x + r, y], [x + k, y + k], [x, y + r], [x - k, y + k], [x - r, y], [x - k, y - k]]);
    }
}
