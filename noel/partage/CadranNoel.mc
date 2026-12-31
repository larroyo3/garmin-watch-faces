import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Base des cadrans de Noël : jours restants, message du 25 et formes communes.
class CadranNoel extends CadranAnime {
    protected const ROUGE = 0xE5484D;
    protected const VERT = 0x2F9E63;
    protected const VERT_SOMBRE = 0x1F7A4B;
    protected const NEIGE = 0xF4FBFF;

    private var _joyeux as String;
    private var _compte as String;

    function initialize() {
        CadranAnime.initialize();
        _joyeux = WatchUi.loadResource(Rez.Strings.NoelJoyeux) as String;
        _compte = WatchUi.loadResource(Rez.Strings.Compte) as String;
    }

    //! Jours avant le prochain 25 décembre (0 le jour même)
    protected function joursAvantNoel(d as Time.Gregorian.Info) as Number {
        var annee = d.year as Number;
        if ((d.month as Number) == 12 && d.day > 25) {
            annee++;
        }
        var jour = Time.Gregorian.moment({:year => d.year, :month => d.month as Number, :day => d.day, :hour => 0});
        var noel = Time.Gregorian.moment({:year => annee, :month => 12, :day => 25, :hour => 0});
        return (noel.value() - jour.value()) / 86400;
    }

    //! « J-12 », ou « JOYEUX NOËL » le 25
    protected function message(d as Time.Gregorian.Info) as String {
        var j = joursAvantNoel(d);
        return j == 0 ? _joyeux : _compte + j;
    }

    protected function triangle(dc as Dc, x as Numeric, haut as Numeric, bas as Numeric, demi as Numeric, couleur as Number) as Void {
        dc.setColor(couleur, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[x, haut], [x + demi, bas], [x - demi, bas]]);
    }

    protected function etoile(dc as Dc, x as Numeric, y as Numeric, r as Numeric, couleur as Number) as Void {
        var p = new [10] as Array<Graphics.Point2D>;
        for (var i = 0; i < 10; i++) {
            p[i] = polaire(x, y, i % 2 == 0 ? r : r * 0.45, i * 36);
        }
        dc.setColor(couleur, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(p);
    }
}
