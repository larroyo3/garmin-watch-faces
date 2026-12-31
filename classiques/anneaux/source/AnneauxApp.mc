import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class AnneauxApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new AnneauxView()];
    }

    //! Menu de personnalisation, ouvert depuis la montre
    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        return [new ReglagesMenu(), new ReglagesDelegate()];
    }
}
