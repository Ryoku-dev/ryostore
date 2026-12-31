import QtQuick
import Quickshell
import Quickshell.Wayland

// A full-screen window of a Controller: ink runs over the screen, the content follows, and both leave the same way.
PanelWindow {
    id: win
    required property var ctl
    property string name: "leaf"
    property real veil: 0.94
    property bool swept: true
    readonly property bool open: ctl.open
    default property alias content: all.data
    property alias room: all
    screen: ctl.target
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stoa-" + name
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: win.open ? cover : null }
    property bool born: false
    property real k: born && open ? 1 : 0
    Behavior on k { NumberAnimation { duration: win.open ? Look.ms(380) : Look.ms(170); easing.type: Easing.BezierSpline; easing.bezierCurve: win.open ? Look.enter : Look.leave } }
    onKChanged: if (k <= 0 && !open) Qt.callLater(ctl.gone)
    onOpenChanged: if (!open && k <= 0) Qt.callLater(ctl.gone)
    Component.onCompleted: born = true
    function step(i) { return Math.max(0, Math.min(1, win.k * 1.9 - i * 0.12)) }      // parts that come one after another
    Item { id: cover; anchors.fill: parent }
    // ten strips of ink, pulled across like a squeegee
    Repeater {
        model: win.swept ? 10 : 1
        Rectangle {
            required property int index
            readonly property real own: Math.max(0, Math.min(1, win.k * 1.55 - ((index * 7) % 10) * 0.055))
            y: Math.floor(index * win.height / (win.swept ? 10 : 1)); height: Math.ceil(win.height / (win.swept ? 10 : 1)) + 1
            width: win.width * (win.swept ? own : 1); opacity: win.swept ? 1 : win.k
            x: win.open || !win.swept ? 0 : win.width - width
            color: Look.alpha(Look.ground, win.veil)
        }
    }
    Dust { anchors.fill: parent; opacity: 0.25 * win.k; visible: win.veil > 0.9 }
    MouseArea { anchors.fill: parent; onClicked: win.ctl.hide() }
    Item { id: all; anchors.fill: parent; opacity: Math.min(1, Math.max(0, win.k * 1.6 - 0.35)) }
}
