pragma Singleton
import QtQml
import Quickshell

// Whether Karuma's configuration hub is open: the bar draws it, the settings
// controller opens it.
Singleton {
    property bool hubOpen: false
}
