import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

//! Compte à rebours jusqu'au 1er janvier, puis « BONNE ANNÉE » toute la journée.
class ReboursView extends CadranFete {
    private var _heure as FontType;
    private var _grand as FontType;
    private var _moyen as FontType;
    private var _annee as FontType;

    function initialize() {
        CadranFete.initialize();
        _heure = WatchUi.loadResource(Rez.Fonts.Heure) as FontType;
        _grand = WatchUi.loadResource(Rez.Fonts.Grand) as FontType;
        _moyen = WatchUi.loadResource(Rez.Fonts.Moyen) as FontType;
        _annee = WatchUi.loadResource(Rez.Fonts.Annee) as FontType;
    }

    private function mot(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function dessiner(dc as Dc, d as Time.Gregorian.Info) as Void {
        texte(dc, C, 94, _heure, heure(d), CLAIR);

        if ((d.month as Number) == 1 && d.day == 1) {
            confettis(dc, 60, d.sec);
            texte(dc, C, 156, _moyen, mot(Rez.Strings.Bonne), ROSE);
            texte(dc, C, 216, _moyen, mot(Rez.Strings.Annee), OR);
            texte(dc, C, 282, _annee, (d.year as Number).toString(), MAUVE);
            return;
        }

        var reste = secondesRestantes(d);
        var minutes = (reste + 59) / 60;
        var nombre = minutes;
        var unite = "";
        var allumes = d.min;
        if (reste <= 60) {
            nombre = reste;
            unite = mot(Rez.Strings.Secondes);
            allumes = 60 - reste;
        } else if (minutes < 60) {
            unite = mot(Rez.Strings.Minutes);
        } else if (minutes < 1440) {
            nombre = minutes / 60;
            unite = mot(nombre > 1 ? Rez.Strings.Heures : Rez.Strings.Heure1);
            if (minutes % 60 > 0) {
                unite += " " + mot(Rez.Strings.Et) + " " + (minutes % 60) + " MIN";
            }
        } else {
            nombre = minutes / 1440;
            unite = mot(nombre > 1 ? Rez.Strings.Jours : Rez.Strings.Jour1);
        }
        confettis(dc, allumes, 0);
        texte(dc, C, 132, _petit, mot(Rez.Strings.PlusQue), GRIS);
        texte(dc, C, 195, _grand, nombre.toString(), OR);
        texte(dc, C, 257, _petit, unite, OR);
        texte(dc, C, 300, _annee, ((d.year as Number) + 1).toString(), ROSE);
    }

    private function secondesRestantes(d as Time.Gregorian.Info) as Number {
        // Les deux dates sont lues dans le même fuseau : leur écart est un nombre exact de jours
        var jour = Time.Gregorian.moment({:year => d.year, :month => d.month as Number, :day => d.day, :hour => 0});
        var fin = Time.Gregorian.moment({:year => (d.year as Number) + 1, :month => 1, :day => 1, :hour => 0});
        return fin.value() - jour.value() - (d.hour * 3600 + d.min * 60 + d.sec);
    }

    //! Anneau de 60 bâtonnets dont `allumes` en couleur ; `decalage` fait tourner les couleurs
    private function confettis(dc as Dc, allumes as Number, decalage as Number) as Void {
        var couleurs = [ROSE, MAUVE, OR];
        dc.setPenWidth(9);
        for (var i = 0; i < 60; i++) {
            var a = polaire(C, C, 164, i * 6);
            var b = polaire(C, C, 186, i * 6);
            dc.setColor(i < allumes ? couleurs[(i + decalage) % 3] : 0x332C38, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(a[0], a[1], b[0], b[1]);
            dc.fillCircle(a[0], a[1], 3);
            dc.fillCircle(b[0], b[1], 3);
        }
        dc.setPenWidth(1);
    }
}
