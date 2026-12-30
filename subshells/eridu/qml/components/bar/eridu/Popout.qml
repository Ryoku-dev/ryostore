import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../kit"

// One window under the bar for the calendar, the player and tray menus. It lights up from its top edge.
Scope {
    id: root
    property var screen
    property string name: ""
    property string last: ""
    property real at: 0
    property var extra: null
    readonly property var cards: ({ calendar: "CalendarCard.qml", media: "MediaCard.qml", tray: "TrayCard.qml" })
    onNameChanged: if (name) { last = name; hold.active = true }
    function close() { Stagehand.popout = "" }
    LazyLoader {
        id: hold
        PanelWindow {
            id: win
            screen: root.screen
            color: "transparent"
            readonly property real left: (root.screen?.width ?? width) - width    // the stage keeps the left edge
            anchors { top: true; left: true; right: true; bottom: true }
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "eridu-popout"
            WlrLayershell.keyboardFocus: root.name ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            mask: Region { item: root.name ? all : null }
            Item { id: all; anchors.fill: parent }
            MouseArea { anchors.fill: parent; onClicked: root.close() }
            Tube {
                id: tube
                from: 0
                on: root.name !== ""
                width: card.width; height: card.height
                y: Look.px(Prefs.bar === "auto" ? 64 : 10)
                x: Math.max(Look.px(12), Math.min(win.width - width - Look.px(12), root.at - win.left - width / 2))
                onClosed: hold.active = false
                focus: true
                Keys.onEscapePressed: root.close()
                MouseArea { anchors.fill: parent }
                Loader {
                    id: card
                    source: root.cards[root.last] || ""
                    onLoaded: { if (item.extra !== undefined) item.extra = Qt.binding(() => root.extra); if (item.closeAsked) item.closeAsked.connect(root.close) }
                }
            }
        }
    }
}
