import QtQuick
import inir.modules.iris.style

// When a window of its own may start to move: once the frame that builds it has been drawn. That first frame lays out every
// text and uploads every picture, the dearest of all; a page that set off on a zero timer spent it inside its motion and
// jumped. While `warmth` is over zero the page is drawn too faint to be seen, so its nodes exist when the motion starts.
// IrisMorphSurface does the same for the bodies that grow out of another.
Item {
    id: root

    required property bool open
    // How far in the page already is: reopened on its way out, it turns round at once.
    property real progress: 0
    readonly property alias entered: state.entered
    // Under one step of colour, over the line where Qt stops drawing. A page that fades through a Behavior rests on it.
    readonly property real unseen: 0.004
    readonly property real warmth: root.open && !state.entered ? root.unseen : 0
    // Settled long enough for what is out of sight to be built.
    readonly property alias arrived: state.arrived

    visible: false
    QtObject { id: state; property bool entered: false; property bool arrived: false }
    function begin(): void {
        if (!root.open) return
        if (root.progress > 0.01) state.entered = true
        else state.entered = false
    }
    Component.onCompleted: root.begin()
    onOpenChanged: root.begin()
    Connections {
        target: root.Window.window
        enabled: root.open && !state.entered
        function onFrameSwapped(): void { state.entered = true }
    }
    // A window whose output is off draws nothing; it still opens.
    Timer { interval: 120; running: root.open && !state.entered; onTriggered: state.entered = true }
    Timer { interval: IrisStyle.duration(260); running: root.open && state.entered && !state.arrived; onTriggered: state.arrived = true }
}
