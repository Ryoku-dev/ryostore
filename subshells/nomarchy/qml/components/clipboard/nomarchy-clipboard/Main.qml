import QtQuick
import nomarchy

Item {
    id: root
    property bool pending: false
    readonly property bool shown: pending
    function show(mon) { pending = true; if (view.item) view.item.open("{}") }
    function hide() { if (view.item) view.item.close(); pending = false }
    function toggle(mon) { if (shown) hide(); else show(mon) }
    function stateDump() { return {open: shown} }
    Component.onCompleted: Runtime.acquire("clipboard")
    Component.onDestruction: Runtime.release("clipboard")
    Loader {
        id: view
        active: Runtime.settingsReady && root.pending
        source: Runtime.qmlRoot + "/plugins/clipboard/Clipboard.qml"
        onLoaded: if (root.pending) item.open("{}")
    }
    Connections {
        target: view.item
        function onOpenedChanged() { if (view.item && !view.item.opened) root.pending = false }
    }
}
