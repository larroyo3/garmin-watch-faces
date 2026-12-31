import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! Choix de l'utilisateur, conservés sur la montre.
module Reglages {
    // Données possibles pour un anneau. Ces numéros sont enregistrés : ne pas les réordonner.
    enum {
        AUCUNE = 0,
        PAS = 1,
        SEMAINE = 2,
        JOUR = 3,
        BODY_BATTERY = 4,
        STRESS = 5,
        CALORIES = 6,
        DISTANCE = 7,
        BATTERIE = 8
    }

    // Réglages : les trois anneaux, puis les trois objectifs
    enum {
        ANNEAU_EXT = 0,
        ANNEAU_CENTRE = 1,
        ANNEAU_INT = 2,
        OBJ_JOUR = 3,     // minutes
        OBJ_CALORIES = 4, // kcal
        OBJ_DISTANCE = 5  // km
    }

    const CLES = ["ext", "centre", "int", "objJour", "objCalories", "objDistance"] as Array<String>;
    const DEFAUTS = [PAS, SEMAINE, BODY_BATTERY, 30, 2000, 5] as Array<Number>;

    const DONNEES = [PAS, SEMAINE, JOUR, BODY_BATTERY, STRESS, CALORIES, DISTANCE, BATTERIE, AUCUNE] as Array<Number>;
    const CHOIX_OBJECTIFS = [
        [10, 15, 20, 30, 45, 60, 90],
        [1500, 1750, 2000, 2250, 2500, 2750, 3000],
        [2, 3, 4, 5, 6, 8, 10, 15]
    ] as Array<Array<Number>>;

    var _valeurs as Array<Number>?;

    function lire(i as Number) as Number {
        var v = _valeurs;
        if (v == null) {
            v = [] as Array<Number>;
            for (var k = 0; k < CLES.size(); k++) {
                var lu = Application.Storage.getValue(CLES[k]);
                v.add((lu instanceof Number) ? lu : DEFAUTS[k]);
            }
            _valeurs = v;
        }
        return v[i];
    }

    function ecrire(i as Number, valeur as Number) as Void {
        lire(i); // garantit que le cache est rempli
        (_valeurs as Array<Number>)[i] = valeur;
        Application.Storage.setValue(CLES[i], valeur);
    }

    //! Valeurs proposées pour le réglage `i`
    function choix(i as Number) as Array<Number> {
        return i <= ANNEAU_INT ? DONNEES : CHOIX_OBJECTIFS[i - OBJ_JOUR];
    }

    //! Texte affiché dans les menus pour la valeur `v` du réglage `i`
    function libelle(i as Number, v as Number) as String {
        if (i == OBJ_JOUR) {
            return v + " min";
        }
        if (i == OBJ_CALORIES) {
            return v + " kcal";
        }
        if (i == OBJ_DISTANCE) {
            return v + " km";
        }
        var noms = [Rez.Strings.Aucune, Rez.Strings.Pas, Rez.Strings.Semaine, Rez.Strings.Jour, Rez.Strings.BodyBattery,
            Rez.Strings.Stress, Rez.Strings.Calories, Rez.Strings.Distance, Rez.Strings.Batterie] as Array<ResourceId>;
        return WatchUi.loadResource(noms[v]) as String;
    }

    function titre(i as Number) as String {
        var noms = [Rez.Strings.AnneauExt, Rez.Strings.AnneauCentre, Rez.Strings.AnneauInt,
            Rez.Strings.ObjJour, Rez.Strings.ObjCalories, Rez.Strings.ObjDistance] as Array<ResourceId>;
        return WatchUi.loadResource(noms[i]) as String;
    }
}

//! Menu principal : une ligne par réglage, avec le choix actuel en dessous.
class ReglagesMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => WatchUi.loadResource(Rez.Strings.Reglages) as String});
        for (var i = 0; i < Reglages.CLES.size(); i++) {
            addItem(new WatchUi.MenuItem(Reglages.titre(i), Reglages.libelle(i, Reglages.lire(i)), i, null));
        }
    }
}

class ReglagesDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        var i = item.getId() as Number;
        var actuel = Reglages.lire(i);
        var valeurs = Reglages.choix(i);
        var menu = new WatchUi.Menu2({:title => Reglages.titre(i)});
        for (var k = 0; k < valeurs.size(); k++) {
            menu.addItem(new WatchUi.MenuItem(Reglages.libelle(i, valeurs[k]), null, valeurs[k], null));
            if (valeurs[k] == actuel) {
                menu.setFocus(k);
            }
        }
        WatchUi.pushView(menu, new ChoixDelegate(i, item), WatchUi.SLIDE_LEFT);
    }
}

//! Liste des valeurs d'un réglage : choisir enregistre et revient au menu principal.
class ChoixDelegate extends WatchUi.Menu2InputDelegate {
    private var _reglage as Number;
    private var _parent as MenuItem;

    function initialize(reglage as Number, parent as MenuItem) {
        Menu2InputDelegate.initialize();
        _reglage = reglage;
        _parent = parent;
    }

    function onSelect(item as MenuItem) as Void {
        var v = item.getId() as Number;
        Reglages.ecrire(_reglage, v);
        _parent.setSubLabel(Reglages.libelle(_reglage, v));
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
