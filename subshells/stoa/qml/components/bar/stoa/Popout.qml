import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../kit"

// One window under the bar for the calendar, the player and tray menus: a slip of paper that prints from its top edge down.
Scope {
    id: root
    property var screen
    property string name: ""
    property string last: ""
    property real at: 0
    property var extra: null
    readonly property var cards: ({ calendar: "CalendarSlip.qml", media: "MediaSlip.qml", tray: "TraySlip.qml" })
    onNameChanged: if (name) { last = name; hold.active = true }
    function close() { Stagehand.popout = "" }
    LazyLoader {
        id: hold
        PanelWindow {
            id: win
            screen: root.screen
            color: "transparent"
            anchors { top: true; left: true; right: true; bottom: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "stoa-popout"
            WlrLayershell.keyboardFocus: root.name ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            mask: Region { y: Look.px(36); width: win.width; height: root.name ? win.height - y : 0 }
            property bool born: false
            Component.onCompleted: born = true
            property real k: born && root.name ? 1 : 0
            Behavior on k { NumberAnimation { duration: root.name ? Look.swift : Look.ms(140); easing.type: Easing.BezierSpline; easing.bezierCurve: root.name ? Look.enter : Look.leave } }
            onKChanged: if (k <= 0 && !root.name) Qt.callLater(() => { if (!root.name) hold.active = false })
            MouseArea { anchors.fill: parent; onClicked: root.close() }
            Item {
                id: tube
                x: Math.round(Math.max(Look.px(14), Math.min(win.width - width - Look.px(14), root.at - width / 2))); y: Look.px(46)
                width: card.width; height: card.height
                focus: true
                Keys.onEscapePressed: root.close()
                Item {
                    x: -Look.px(8); y: -Look.px(8); width: parent.width + Look.px(16); height: (parent.height + Look.px(16)) * win.k; clip: true
                    Slip {
                        x: Look.px(8); y: Look.px(8); width: tube.width; height: tube.height
                        MouseArea { anchors.fill: parent }
                        Loader {
                            id: card
                            source: root.cards[root.last] || ""
                            onLoaded: { if (item.extra !== undefined) item.extra = Qt.binding(() => root.extra); if (item.closeAsked) item.closeAsked.connect(root.close) }
                        }
                    }
                }
                Rectangle { visible: win.k > 0 && win.k < 1; width: parent.width; height: Look.px(2); y: parent.height * win.k; color: Look.paper }
            }
        }
    }
}
