pragma Singleton
import QtQuick

// Ryoku adapter for upstream services/SystemAppearanceStore.qml. Upstream writes
// GTK, icon and cursor themes into the whole session with its own scripts. Ryoku
// owns those, so the rows stay off here.
QtObject {
    readonly property bool ready: false
    readonly property bool loading: false
    readonly property bool saving: false
    property string error: ""
    readonly property string listError: ""
    function readKey(key) { return undefined }
    function ecosystemManaged(key) { return false }
    function optionsFor(key) { return [] }
    function setValue(key, value) {}
    function refresh() {}
    function discard() {}
}
