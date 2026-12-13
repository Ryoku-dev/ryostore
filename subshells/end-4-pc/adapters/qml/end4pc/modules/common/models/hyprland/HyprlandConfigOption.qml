pragma ComponentBehavior: Bound
import QtQml
import QtQuick
import "../../../../services"
import "../"

// Ryoku adapter: upstream fetches one option with `hyprctl getoption`. Here
// the value is the matching leaf of Ryoku's desktop store (HyprlandConfig,
// read when this object is created); setValue/reset write the store, or open
// Ryoku's Settings page for a key Ryoku has no setting for.
NestableObject {
    id: root

    required property string key
    readonly property bool fetching: HyprlandConfig.loading
    readonly property bool set: root.value !== undefined
    readonly property var value: {
        HyprlandConfig.doc;
        return HyprlandConfig.valueOf(root.key);
    }

    Component.onCompleted: HyprlandConfig.ensureLoaded()

    function fetch() {
        HyprlandConfig.refresh();
    }

    function setValue(newValue) {
        HyprlandConfig.set(root.key, newValue);
    }

    function reset() {
        HyprlandConfig.reset(root.key);
    }
}
