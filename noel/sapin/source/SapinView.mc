import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Sapin de l'avent : une boule de plus s'allume chaque jour, du 1er au 24 décembre.
class SapinView extends CadranNoel {
    // Position des 24 boules, de haut en bas
    private const BOULES = [195, 112, 178, 134, 206, 140, 187, 160, 215, 162, 166, 166,
        195, 184, 173, 194, 219, 192, 155, 206, 233, 208, 200, 214, 180, 226,
        221, 230, 158, 238, 241, 238, 199, 246, 172, 258, 222, 260, 145, 264,
        247, 266, 197, 274, 157, 286, 232, 286] as Array<Number>;

    private var _heure as FontType;

    function initialize() {
        CadranNoel.initialize();
        _heure = WatchUi.loadResource(Rez.Fonts.Heure) as FontType;
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        var h = heure(d);
        texte(dc, 64, 195, _heure, h.substring(0, 2) as String, CLAIR);
        texte(dc, 326, 195, _heure, h.substring(3, 5) as String, CLAIR);

        // Tronc, puis trois étages du bas vers le haut
        dc.setColor(0x8A5A3C, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(183, 296, 24, 24);
        triangle(dc, C, 186, 300, 80, VERT_SOMBRE);
        triangle(dc, C, 134, 240, 64, VERT);
        triangle(dc, C, 84, 178, 46, 0x43B777);

        var jour = d.day;
        var decembre = (d.month as Number) == 12;
        var allumees = decembre ? (jour > 24 ? 24 : jour) : 0;
        var couleurs = [ROUGE, OR, ROSE, NEIGE];
        for (var i = 0; i < 24; i++) {
            var x = BOULES[2 * i];
            var y = BOULES[2 * i + 1];
            if (i >= allumees) {
                dc.setColor(0x17573A, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, 4);
                continue;
            }
            // Chaque boule scintille à son rythme
            var s = Math.sin(2 * Math.PI * (cycle(1600) + hasard(i)));
            var c = couleurs[i % 4];
            dc.setColor(assombrir(c, (0.72 + 0.28 * s).toFloat()), Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, s > 0.6 ? 7 : 6);
            dc.setColor(NEIGE, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x - 2, y - 2, 1);
        }
        var e = Math.sin(2 * Math.PI * cycle(2200));
        etoile(dc, C, 76, 19 + 2 * e, joursAvantNoel(d) == 0 ? 0xFFE08A : OR);

        texte(dc, C, 346, _petit, message(d), OR);
    }
}
