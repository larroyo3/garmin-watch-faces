import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Deux bras, paumes vers le haut, soupèsent le 6 et le 7.
class GesteView extends SixSept {
    function initialize() {
        SixSept.initialize();
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        var fini = apres(d);
        var b = geste(0.0);
        if (premierJanvier(d)) {
            confettis(dc, 14);
        }
        texte(dc, C, 56, _heure, heure(d), CLAIR);
        ecrireAnnee(dc, d, 104, b, CLAIR, MAUVE, fini ? OR : ROSE);
        cote(dc, true, b, fini ? ETEINT : MAUVE, fini ? 0x4D4355 : 0x8D5FB0);
        cote(dc, false, -b, fini ? OR : ROSE, fini ? 0xB8923C : 0xD8479C);
    }

    //! Un bras et son chiffre ; `b` vaut +1 quand cette main est en haut
    private function cote(dc as Dc, six as Boolean, b as Float, couleur as Number, manche as Number) as Void {
        var sens = six ? -1 : 1;
        var x = six ? 94 : 296;
        var y = 282 - 38 * b;
        // Le chiffre suit la main avec un léger retard : il décolle quand elle redescend
        var avant = 282 + 38 * sens * geste(0.09);
        var yc = avant < y ? avant : y;
        bras(dc, C + sens * 24, 410, x, y, sens, 1.18, -0.13 * b, manche);
        chiffre(dc, six, x + sens * 3, yc - 56, 142, -sens * 0.06 * b, couleur, Graphics.COLOR_BLACK);

        // Traits de vitesse
        var v = -sens * Math.cos(2 * Math.PI * cycle(PERIODE));
        if (v.abs() > 0.35) {
            dc.setColor(assombrir(couleur, (v.abs() - 0.25).toFloat()), Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(5);
            var bas = v > 0;
            for (var i = 0; i < 2; i++) {
                var tx = x + sens * 12 - 22 + i * 26;
                var ty = bas ? y + 48 : yc - 120;
                dc.drawLine(tx, ty, tx, ty + (bas ? 1 : -1) * (20 - 6 * i));
            }
            dc.setPenWidth(1);
        }
    }
}
