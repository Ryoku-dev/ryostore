pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.ansi.style
import "../style/KeySigns.js" as KeySigns

// A module in its frame, wherever it stands: on the board, beside the bar, or on the desktop.
TFrame {
    id: root
    property string module: ""
    property bool live: true
    property bool desk: false
    property bool beside: false
    property var widget: null
    property var within: null
    readonly property var spec: ModuleList.find(root.module)
    readonly property Pane pane: loader.item
    signal letGo()
    signal done()
    function key(event: var): bool {
        if (root.pane?.ailing && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)) { root.pane.cured(); return true }
        return root.pane?.key(event) ?? false
    }

    readonly property string named: root.pane && root.pane.title.length > 0 ? root.pane.title : ModuleList.title(root.module)
    readonly property string said: root.pane?.rawStatus ? root.pane.status : Tui.say(root.pane?.status ?? "")
    pressable: root.pane !== null
    onHinted: (words, sign) => {
        if (root.pane.pressable) { root.pane.hinted(words); return }
        const press = KeySigns.event(sign)
        if (press) root.key(press)
    }
    title: root.named
    status: root.said

    Loader {
        id: loader
        anchors.fill: parent
        asynchronous: true
        source: root.spec ? Qt.resolvedUrl(root.spec.file) : ""
        onLoaded: {
            item.moduleId = Qt.binding(() => root.module)
            item.active = Qt.binding(() => root.focused)
            item.live = Qt.binding(() => root.live)
            item.desk = Qt.binding(() => root.desk)
            item.beside = Qt.binding(() => root.beside)
            item.widget = root.widget
            item.within = root.within
        }
    }
    Connections {
        target: loader.item
        function onLetGo(): void { root.letGo() }
        function onDone(): void { root.done() }
    }
    TText {
        anchors.centerIn: parent
        visible: !root.spec && root.module.length > 0
        label: true
        say: root.module
        color: Tui.dim
    }
}
