import QtQuick
import inir.services
import inir.modules.ansi.style

// Closing a window asks first, for whoever wants it to: which one, yes or no.
FocusScope {
    id: root
    required property var targetWindow
    signal confirm()
    signal cancel()
    readonly property string appId: String(root.targetWindow?.app_id ?? "")
    readonly property string app: AppSearch.lookupDesktopEntry(root.appId)?.name ?? root.appId

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape || event.key === Qt.Key_N) root.cancel()
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Y) root.confirm()
        else return
        event.accepted = true
    }
    Rectangle { anchors.fill: parent; color: Qt.alpha(Tui.bg, 0.5) }
    MouseArea { anchors.fill: parent; onClicked: root.cancel() }
    TReveal {
        id: card
        width: Math.min(Tui.cw * 56, Tui.snapW(root.width - Tui.cw * 4))
        height: 7 * Tui.ch
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)
        Component.onCompleted: open = true
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        TFrame {
            anchors.fill: parent
            ground: true
            focused: true
            title: Translation.tr("Close this window?")
            padX: 2
            TText { y: Tui.ch; width: parent.width; say: root.app; font.bold: true }
            TText { y: Tui.ch * 2; width: parent.width; say: String(root.targetWindow?.title ?? ""); color: Tui.soft }
            Row {
                anchors { right: parent.right; bottom: parent.bottom }
                TButton { hot: "esc"; label: Translation.tr("Cancel"); onClicked: root.cancel() }
                TButton { hot: "⏎"; label: Translation.tr("Close"); danger: true; onClicked: root.confirm() }
            }
        }
    }
}
