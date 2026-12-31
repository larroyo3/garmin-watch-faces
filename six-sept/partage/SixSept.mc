import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Base des cadrans « 6-7 » : le rythme du geste, l'année qui passe de 2026 à 2027, les bras et les chiffres.
class SixSept extends CadranAnime {
    protected const PERIODE = 1100; // un aller-retour des mains, en millisecondes
    protected const PEAU = 0xFFD3B0;
    protected const NOIR = 0x24101E;
    protected const ETEINT = 0x6A5F71;

    protected var _heure as FontType;
    protected var _annee as FontType;

    function initialize() {
        CadranAnime.initialize();
        _heure = WatchUi.loadResource(Rez.Fonts.Heure) as FontType;
        _annee = WatchUi.loadResource(Rez.Fonts.Annee) as FontType;
    }

    //! Le 6 règne jusqu'à la fin de 2026, ensuite c'est le 7
    protected function apres(d as Time.Gregorian.Info) as Boolean {
        return (d.year as Number) >= 2027;
    }

    protected function premierJanvier(d as Time.Gregorian.Info) as Boolean {
        return (d.month as Number) == 1 && d.day == 1;
    }

    //! +1 : main gauche en haut, -1 : main droite en haut. `retard` en fraction de période.
    protected function geste(retard as Float) as Float {
        var s = Math.sin(2 * Math.PI * (cycle(PERIODE) - retard));
        return ((s < 0 ? -1 : 1) * Math.pow(s.abs(), 0.7)).toFloat();
    }

    protected function entre(a as Numeric, b as Numeric, k as Float) as Float {
        return (a + (b - a) * k).toFloat();
    }

    //! L'année, écrite une seule fois : 2026 et 2027 alternent avec les mains, puis 2027 reste
    protected function ecrireAnnee(dc as Dc, d as Time.Gregorian.Info, y as Number, b as Float, base as Number, six as Number, sept as Number) as Void {
        var fini = apres(d);
        var annee = (fini ? d.year as Number : (b > 0 ? 2026 : 2027)).toString();
        var debut = annee.substring(0, 3) as String;
        var x = C - dc.getTextWidthInPixels(annee, _annee) / 2;
        var j = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(fini ? sept : base, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, _annee, debut, j);
        dc.setColor(!fini && b > 0 ? six : sept, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + dc.getTextWidthInPixels(debut, _annee), y, _annee, annee.substring(3, 4) as String, j);
    }

    //! Grand 6 (avec `trou` pour couleur de fond) ou grand 7, à la taille et à l'angle voulus
    protected function chiffre(dc as Dc, six as Boolean, x as Numeric, y as Numeric, taille as Numeric, rot as Float, couleur as Number, trou as Number) as Void {
        dc.setColor(couleur, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(Formes.placer(six ? Formes.SIX : Formes.SEPT, x, y, taille, taille, rot));
        if (six) {
            dc.setColor(trou, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(Formes.placer(Formes.TROU, x, y, taille, taille, rot));
        }
    }

    //! Bras du coude (ex, ey) à la paume (x, y). `sens` : +1 doigts vers la droite, -1 vers la gauche
    protected function bras(dc as Dc, ex as Numeric, ey as Numeric, x as Numeric, y as Numeric, sens as Number, k as Float, rot as Float, manche as Number) as Void {
        var co = Math.cos(rot);
        var si = Math.sin(rot);
        // Poignet, puis direction poignet -> coude
        var px = x + sens * k * (-44 * co - 9 * si);
        var py = y + k * (-44 * si + 9 * co);
        var l = Math.sqrt((ex - px) * (ex - px) + (ey - py) * (ey - py));
        var ux = (ex - px) / l;
        var uy = (ey - py) / l;
        // Poignet arrondi, pour que la main et l'avant-bras se raccordent à tous les angles
        dc.setColor(PEAU, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(px + 2 * sens * k, py, 16 * k);
        bande(dc, px, py, ux, uy, 0, 14 * k, 31 * k, PEAU);
        bande(dc, px, py, ux, uy, 14 * k, l, 42 * k, manche);
        bande(dc, px, py, ux, uy, 8 * k, 20 * k, 46 * k, Graphics.COLOR_WHITE);

        dc.setColor(PEAU, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(Formes.placer(Formes.MAIN, x, y, sens * k, k, rot));
        var pli = Formes.placer(Formes.PLI, x, y, sens * k, k, rot);
        dc.setColor(0xE9A987, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        for (var i = 1; i < pli.size(); i++) {
            dc.drawLine(pli[i - 1][0], pli[i - 1][1], pli[i][0], pli[i][1]);
        }
        dc.setPenWidth(1);
        dc.setColor(0xFFE2CA, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(Formes.placer(Formes.POUCE, x, y, sens * k, k, rot));
    }

    //! Rectangle le long de la direction (ux, uy), de la distance `a` à la distance `b`
    private function bande(dc as Dc, x as Numeric, y as Numeric, ux as Numeric, uy as Numeric, a as Numeric, b as Numeric, largeur as Numeric, couleur as Number) as Void {
        var nx = -uy * largeur / 2;
        var ny = ux * largeur / 2;
        dc.setColor(couleur, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[x + ux * a + nx, y + uy * a + ny], [x + ux * b + nx, y + uy * b + ny],
            [x + ux * b - nx, y + uy * b - ny], [x + ux * a - nx, y + uy * a - ny]]);
    }
}
