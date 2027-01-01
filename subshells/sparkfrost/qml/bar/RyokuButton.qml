pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The Terminal button of the engraved bar: 力 in a marked box. Hovering
// lights its tip like the sun; a click cuts the plate open: bars of ink cross
// the box and are gone.
Item {
    id: root

    property var screen: null
    readonly property bool open: ShellState.openPanel === "terminal" && ShellState.panelScreen === root.screen
    readonly property bool hot: root.open || mouse.containsMouse
    readonly property real beat: pulse.on && Settings.o.starMusic ? Sound.bass * Sound.act : 0
    property real slash: 0

    implicitWidth: 34
    implicitHeight: 34
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: I18n.t("terminal")
    Keys.onReturnPressed: root.activate()

    function activate() {
        if (Theme.k > 0)
            cutting.restart();
        ShellState.toggle("terminal", root.screen, root.mapToItem(null, root.width / 2, 0).x);
    }

    readonly property bool listening: pulse.on && Settings.o.starMusic && Media.playing
    onListeningChanged: Sound.hold(root, root.listening, true)
    Component.onCompleted: Sound.hold(root, root.listening, true)
    Component.onDestruction: Sound.hold(root, false, true)
    Pulse {
        id: pulse
        anchors.fill: parent
    }
    Glow {
        anchors.centerIn: parent
        width: 56
        height: 56
        color: Theme.accent
        strength: 0.5
        opacity: Math.min(1, (root.hot ? 0.75 : 0.22 + 0.10 * Math.sin(pulse.t * 1.6)) + root.beat * 0.6)
    }
    MarkedBox {
        anchors.fill: parent
        lit: root.hot
    }
    RyokuMark {
        anchors.centerIn: parent
        size: 21
        color: root.hot ? Theme.select : Theme.text1
        tip: Theme.accent
        scale: mouse.pressed ? 0.9 : 1 + root.beat * 0.10
    }
    Item {
        anchors.fill: parent
        anchors.margins: 1
        clip: true
        visible: root.slash > 0
        Repeater {
            model: 8
            Rectangle {
                required property int index
                readonly property real u: Math.max(0, Math.min(1, root.slash * 1.6 - index * 0.075))
                x: index % 2 === 0 ? root.width * (2 * u - 1) : root.width * (1 - 2 * u)
                y: index * 4
                width: root.width
                height: 3
                color: index === 4 ? Theme.accent : Theme.khaki
            }
        }
    }
    NumberAnimation {
        id: cutting
        target: root
        property: "slash"
        from: 0
        to: 1
        duration: Math.max(1, Math.round(520 * Theme.k))
        easing.type: Easing.InOutCubic
        onStopped: root.slash = 0
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: ShellState.expect("terminal", root.screen, mouse.containsMouse)
        onClicked: root.activate()
    }
}
