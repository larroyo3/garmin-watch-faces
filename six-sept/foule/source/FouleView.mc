import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Une foule de mains remue en rythme sous le 6 et le 7, comme au concert.
class FouleView extends SixSept {
    private var _rangs as Array<FontType>;

    function initialize() {
        SixSept.initialize();
        _rangs = [
            WatchUi.loadResource(Rez.Fonts.Rang1) as FontType,
            WatchUi.loadResource(Rez.Fonts.Rang2) as FontType,
            WatchUi.loadResource(Rez.Fonts.Rang3) as FontType
        ];
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        var fini = apres(d);
        var b = geste(0.0);
        var sept = fini ? OR : ROSE;
        texte(dc, C, 52, _heure, heure(d), CLAIR);
        ecrireAnnee(dc, d, 92, b, CLAIR, MAUVE, sept);
        chiffre(dc, true, 112, 168 - 16 * b, 134, -0.05 * b, fini ? ETEINT : MAUVE, Graphics.COLOR_BLACK);
        chiffre(dc, false, 280, 168 + 16 * b, 134, -0.05 * b, sept, Graphics.COLOR_BLACK);

        var couleurs = fini ? [0x3A3040, 0x7D6330, OR] : [0x43264F, 0x93408A, ROSE];
        var hauteurs = [268, 306, 350];
        var nombres = [7, 6, 5];
        var ecarts = [58, 70, 84];
        for (var l = 0; l < 3; l++) {
            for (var i = 0; i < nombres[l]; i++) {
                var droite = (i + l) % 2 == 1; // une main sur deux part dans l'autre sens
                var x = C + (i - (nombres[l] - 1) / 2.0) * ecarts[l];
                var y = hauteurs[l] - (droite ? 1 : -1) * b * (13 + 5 * l);
                // Dans sa case de 230 px, la paume est à 50 px du haut
                texte(dc, x, y + 65, _rangs[l], droite ? "D" : "G", couleurs[l]);
            }
        }
    }
}
