import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

//! Cadran animé. L'animation ne tourne que poignet levé : Garmin interdit les minuteries en veille.
class CadranAnime extends CadranFete {
    private const IMAGE = 66; // une image toutes les 66 ms
    private var _minuterie as Timer.Timer?;

    function initialize() {
        CadranFete.initialize();
    }

    function onShow() as Void {
        if (!_veille) {
            demarrer();
        }
    }

    function onHide() as Void {
        arreter();
    }

    function onExitSleep() as Void {
        CadranFete.onExitSleep();
        demarrer();
    }

    function onEnterSleep() as Void {
        arreter();
        CadranFete.onEnterSleep();
    }

    private function demarrer() as Void {
        if (_minuterie == null) {
            var t = new Timer.Timer();
            t.start(method(:image), IMAGE, true);
            _minuterie = t;
        }
    }

    private function arreter() as Void {
        var t = _minuterie;
        if (t != null) {
            t.stop();
            _minuterie = null;
        }
    }

    function image() as Void {
        WatchUi.requestUpdate();
    }

    //! Avancement, de 0 à 1, dans un cycle de `duree` millisecondes
    protected function cycle(duree as Number) as Float {
        return (System.getTimer() % duree).toFloat() / duree;
    }

    //! Valeur pseudo-aléatoire stable entre 0 et 1
    protected function hasard(i as Number) as Float {
        var v = Math.sin(i * 12.9898 + 4.1) * 437.585;
        return (v - Math.floor(v)).toFloat();
    }

    //! Couleur multipliée par `k` (0 = noir, 1 = inchangée)
    protected function assombrir(couleur as Number, k as Float) as Number {
        var r = (((couleur >> 16) & 0xFF) * k).toNumber();
        var v = (((couleur >> 8) & 0xFF) * k).toNumber();
        var b = ((couleur & 0xFF) * k).toNumber();
        return (r << 16) | (v << 8) | b;
    }

    protected function confettis(dc as Dc, nombre as Number) as Void {
        var couleurs = [ROSE, MAUVE, OR];
        for (var i = 0; i < nombre; i++) {
            var y = (hasard(i + 50) + cycle(4000 + 300 * (i % 7))) * 430;
            y = (y > 430 ? y - 430 : y) - 20;
            var x = hasard(i) * 390 + 8 * Math.sin(y / 18.0 + i);
            dc.setColor(couleurs[i % 3], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x, y, 6 + i % 4, 6);
        }
    }
}
