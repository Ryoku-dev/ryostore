pragma Singleton
import QtQuick

// Ryoku adapter for upstream services/ConfigEditorStore.qml: the editor for
// upstream's own dotfiles. The item writes none, so the page is not shown.
QtObject {
    readonly property bool ready: false
    readonly property bool busy: false
    readonly property bool dirty: false
    readonly property bool canSave: false
    readonly property bool reloadSupported: false
    readonly property string error: ""
    function loadFiles() {}
    function save() {}
    function discard() {}
}
