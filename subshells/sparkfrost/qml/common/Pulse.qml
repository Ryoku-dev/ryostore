import QtQuick
import QtQuick.Window

// The ambient clock for one ornament: `t` moves only while the ornament can
// be seen - it and its window are shown, `want` allows it, and motion is
// live (not with animations off, in game mode or at rest) - and otherwise
// keeps its last value. A closed panel stays loaded with its items still
// "visible", so its window is asked too.
Item {
    id: root

    property bool want: true
    // Goes on in game mode.
    property bool gentle: false
    readonly property bool on: root.want && root.visible && (Theme.live || (root.gentle && AmbientClock.gentle)) && root.Window.visibility !== Window.Hidden && !ShellState.coveredOutputs.includes(root.Screen.name)
    property real still: 7
    readonly property real t: root.on ? AmbientClock.t : root.still

    onOnChanged: {
        AmbientClock.hold(root, root.on);
        if (!root.on)
            root.still = AmbientClock.t;
    }
    Component.onCompleted: AmbientClock.hold(root, root.on)
    Component.onDestruction: AmbientClock.hold(root, false)
}
