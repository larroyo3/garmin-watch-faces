import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Un renne dont le nez rouge brille et affiche le nombre de jours avant Noël.
class RenneView extends CadranNoel {
    private const POIL = 0xA9714B;
    private const POIL_SOMBRE = 0x7F5236;
    private const BOIS = 0xE0B98C;

    private var _heure as FontType;
    private var _nez as FontType;

    function initialize() {
        CadranNoel.initialize();
        _heure = WatchUi.loadResource(Rez.Fonts.Heure) as FontType;
        _nez = WatchUi.loadResource(Rez.Fonts.Nez) as FontType;
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        var jours = joursAvantNoel(d);
        // La tête se balance un peu
        var dx = 4 * Math.sin(2 * Math.PI * cycle(2600));
        var x = C + dx;

        for (var s = -1; s <= 1; s += 2) {
            // Bois
            branche(dc, x + s * 34, 190, x + s * 66, 142, 11);
            branche(dc, x + s * 66, 142, x + s * 118, 118, 10);
            branche(dc, x + s * 66, 142, x + s * 74, 102, 9);
            branche(dc, x + s * 96, 128, x + s * 104, 94, 8);
            // Oreilles
            dc.setColor(POIL_SOMBRE, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[x + s * 58, 204], [x + s * 128, 184], [x + s * 116, 220], [x + s * 70, 234]]);
            dc.setColor(0xE8A79A, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[x + s * 72, 210], [x + s * 112, 195], [x + s * 106, 214], [x + s * 76, 224]]);
        }

        // Tête et museau
        dc.setColor(POIL, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(x, 240, 78, 66);
        dc.setColor(0xD9A77C, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(x, 284, 62, 46);

        yeux(dc, x);

        // Nez lumineux
        var p = 0.5 + 0.5 * Math.sin(2 * Math.PI * cycle(1500));
        dc.setColor(0xE58B70, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, 276, 30 + 5 * p);
        dc.setColor(ROUGE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, 276, 28);
        if (jours > 0) {
            texte(dc, x, 276, _nez, jours.toString(), Graphics.COLOR_WHITE);
        } else {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x - 10, 266, 6);
        }
        // Sourire
        dc.setColor(POIL_SOMBRE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(4);
        dc.drawArc(x, 298, 18, Graphics.ARC_COUNTER_CLOCKWISE, 210, 330);
        dc.setPenWidth(1);

        texte(dc, C, 50, _heure, heure(d), CLAIR);
        texte(dc, C, 354, _petit, message(d), OR);
    }

    private function branche(dc as Dc, x1 as Numeric, y1 as Numeric, x2 as Numeric, y2 as Numeric, largeur as Number) as Void {
        dc.setColor(BOIS, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(largeur);
        dc.drawLine(x1, y1, x2, y2);
        dc.setPenWidth(1);
        dc.fillCircle(x1, y1, largeur / 2);
        dc.fillCircle(x2, y2, largeur / 2);
    }

    //! Yeux ronds, qui clignent brièvement toutes les trois secondes environ
    private function yeux(dc as Dc, x as Numeric) as Void {
        var ferme = cycle(3100) > 0.95;
        for (var s = -1; s <= 1; s += 2) {
            if (ferme) {
                dc.setColor(0x24101E, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(4);
                dc.drawLine(x + s * 32 - 10, 226, x + s * 32 + 10, 226);
                dc.setPenWidth(1);
            } else {
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x + s * 32, 224, 15);
                dc.setColor(0x24101E, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x + s * 32 + 2 * Math.sin(2 * Math.PI * cycle(2600)), 226, 8);
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x + s * 32 + 3, 222, 2);
            }
        }
    }
}
