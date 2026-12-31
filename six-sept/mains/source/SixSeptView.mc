import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! « Six seven » : le 6 et le 7 montent et descendent en alternance sur deux mains.
//! En 2026 le 6 est encore en couleur ; en 2027 il s'éteint et le 7 passe en or.
class SixSeptView extends CadranAnime {
    private const PERIODE = 1100;   // durée d'un aller-retour, en millisecondes
    private const AMPLITUDE = 22;

    private var _heure as FontType;
    private var _chiffres as FontType;
    private var _mains as FontType;

    function initialize() {
        CadranAnime.initialize();
        _heure = WatchUi.loadResource(Rez.Fonts.Heure) as FontType;
        _chiffres = WatchUi.loadResource(Rez.Fonts.Chiffres) as FontType;
        _mains = WatchUi.loadResource(Rez.Fonts.Mains) as FontType;
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        var annee = d.year as Number;
        var apres = annee >= 2027;
        var dy = AMPLITUDE * Math.sin(2 * Math.PI * cycle(PERIODE));

        texte(dc, C, 70, _heure, heure(d), CLAIR);
        chiffre(dc, 116, 184 + dy, "6", "D", apres ? 0x5F5566 : MAUVE);
        chiffre(dc, 274, 184 - dy, "7", "G", apres ? OR : ROSE);

        if ((d.month as Number) == 12) {
            // 2026 > 2027
            texte(dc, C - 38, 350, _petit, annee.toString(), GRIS);
            dc.setColor(CLAIR, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[C - 5, 343], [C + 6, 350], [C - 5, 357]]);
            texte(dc, C + 38, 350, _petit, (annee + 1).toString(), OR);
        } else {
            texte(dc, C, 350, _petit, date(d), OR);
        }
    }

    private function chiffre(dc as Dc, x as Number, y as Numeric, t as String, main as String, couleur as Number) as Void {
        texte(dc, x, y, _chiffres, t, couleur);
        texte(dc, x, y + 92, _mains, main, CLAIR);
    }
}
