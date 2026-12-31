import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Enseigne au néon à deux positions, allumées l'une après l'autre.
class NeonView extends SixSept {
    private const FANTOME = 0x2A2030;

    private var _halo as Array<FontType>;
    private var _tube as FontType;
    private var _coeur as FontType;

    function initialize() {
        SixSept.initialize();
        _halo = [
            WatchUi.loadResource(Rez.Fonts.Halo1) as FontType,
            WatchUi.loadResource(Rez.Fonts.Halo2) as FontType,
            WatchUi.loadResource(Rez.Fonts.Halo3) as FontType
        ];
        _tube = WatchUi.loadResource(Rez.Fonts.Tube) as FontType;
        _coeur = WatchUi.loadResource(Rez.Fonts.Coeur) as FontType;
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        var fini = apres(d);
        var q = cycle(PERIODE);
        var gauche = q < 0.5; // le 6 est en haut
        var r = gauche ? q : q - 0.5;
        var force = r < 0.06 ? 0.35 : (r < 0.12 ? 0.1 : 1.0); // le tube hésite avant de s'allumer
        var sept = fini ? OR : ROSE;
        var forceSix = force;
        if (fini) {
            // En 2027, le 6 grésille
            forceSix = (cycle(2600) < 0.38 && hasard((cycle(9973) * 180).toNumber()) > 0.35) ? 0.75 : 0.12;
        }

        texte(dc, C, 54, _heure, heure(d), CLAIR);
        ecrireAnnee(dc, d, 102, gauche ? 1.0 : -1.0, CLAIR, MAUVE, sept);

        enseigne(dc, true, !gauche, FANTOME, 0.0);
        enseigne(dc, false, gauche, FANTOME, 0.0);
        enseigne(dc, true, gauche, MAUVE, forceSix);
        enseigne(dc, false, !gauche, sept, force);
    }

    //! Une main et son chiffre ; `force` 0 = tubes éteints
    private function enseigne(dc as Dc, six as Boolean, haut as Boolean, couleur as Number, force as Float) as Void {
        var sens = six ? -1 : 1;
        var x = six ? 96 : 294;
        var y = haut ? 238 : 296;
        var main = six ? "G" : "D";
        var chiffre = six ? "6" : "7";
        // Les glyphes de main sont décalés dans leur case (voir outils/generer_polices.py)
        var mx = x - sens * 22;
        var my = y + 30;
        var cx = x + sens * 4;
        var cy = y - 80;
        if (force > 0) {
            var lueurs = [0.13, 0.24, 0.42];
            for (var i = 0; i < 3; i++) {
                var l = assombrir(couleur, (lueurs[i] * force).toFloat());
                texte(dc, mx, my, _halo[i], main, l);
                texte(dc, cx, cy, _halo[i], chiffre, l);
            }
            var c = assombrir(couleur, force);
            texte(dc, mx, my, _tube, main, c);
            texte(dc, cx, cy, _tube, chiffre, c);
            c = assombrir(0xFFFFFF, force);
            texte(dc, mx, my, _coeur, main, c);
            texte(dc, cx, cy, _coeur, chiffre, c);
        } else {
            texte(dc, mx, my, _tube, main, couleur);
            texte(dc, cx, cy, _tube, chiffre, couleur);
        }
    }
}
