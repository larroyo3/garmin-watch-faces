import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Écran coupé en deux : la main qui monte fait gagner du terrain à sa couleur.
class DuelView extends SixSept {
    function initialize() {
        SixSept.initialize();
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        var fini = apres(d);
        var b = geste(0.0);
        var e = fini ? -0.72 + 0.12 * b : b; // en 2027, le 7 a presque tout pris
        var m = 195 + 78 * e;
        var fondSix = fini ? 0x6D6075 : MAUVE;

        dc.setColor(fondSix, fondSix);
        dc.clear();
        dc.setColor(fini ? OR : ROSE, Graphics.COLOR_TRANSPARENT);
        var zone = [[m + 26, 0]] as Array<Graphics.Point2D>;
        for (var i = 1; i < 6; i++) {
            zone.add([m + 26 - 52 * i / 6.0 + (i % 2 == 1 ? 12 : -12), 65 * i]);
        }
        zone.add([m - 26, 390]);
        zone.add([390, 390]);
        zone.add([390, 0]);
        dc.fillPolygon(zone);

        var k = ((1 + e) / 2).toFloat();
        cote(dc, true, k, 262 + (fini ? 14 : 0) - (fini ? 16 : 36) * b, b, entre(62, 112, k), fondSix);
        cote(dc, false, 1 - k, 262 + (fini ? 16 : 36) * b, -b, entre(328, 278, 1 - k), fondSix);

        ecrireAnnee(dc, d, 44, b, NOIR, NOIR, NOIR);
        dc.setColor(NOIR, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(122, 322, 146, 50, 25);
        texte(dc, C, 347, _heure, heure(d), Graphics.COLOR_WHITE);
    }

    //! Une main et son chiffre, d'autant plus gros que `part` (0 à 1) est grand
    private function cote(dc as Dc, six as Boolean, part as Float, y as Numeric, b as Float, x as Float, fond as Number) as Void {
        var sens = six ? 1 : -1;
        bras(dc, six ? -34 : 424, y + 66, x, y, sens, entre(0.86, 1.3, part), -0.1 * b, NOIR);
        chiffre(dc, six, x + 4 * sens, y - 14 - 0.86 * entre(50, 78, part), entre(112, 196, part), 0.07 * sens * b, NOIR, fond);
    }
}
