import QtQuick
import "../common"
import "../services"

// A program's icon from the icon theme; without one, its initial in a
// diamond. While the program makes sound a thin ring breathes around it.
Item {
    id: root

    property var node: null
    property real size: 24
    property bool live: false
    readonly property string path: Mixer.appIcon(root.node)

    implicitWidth: root.size
    implicitHeight: root.size

    Rectangle {
        anchors.centerIn: parent
        width: root.size + 8
        height: width
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Theme.alpha(Theme.accent, 0.7)
        // One breath every 1.3 s: up quickly, out slowly, growing.
        readonly property real u: breath.on ? (breath.t / 1.32) % 1 : 0
        opacity: !breath.on ? 0 : (u < 0.32 ? 0.9 * AmbientClock.easeOut(u / 0.32) : 0.9 * (1 - Math.pow((u - 0.32) / 0.68, 3)))
        scale: 0.8 + 0.32 * AmbientClock.easeOut(u)

        Pulse {
            id: breath
            anchors.fill: parent
            want: root.live && ShellState.panelOpen
        }
    }

    Image {
        anchors.fill: parent
        visible: root.path !== "" && status === Image.Ready
        source: root.path
        sourceSize.width: root.size * 2
        sourceSize.height: root.size * 2
        asynchronous: true
        smooth: true
    }

    Item {
        anchors.fill: parent
        visible: root.path === ""

        Rectangle {
            anchors.centerIn: parent
            width: root.size * 0.74
            height: width
            rotation: 45
            antialiasing: true
            color: Theme.alpha(Theme.lift, 0.9)
            border.width: 1
            border.color: Theme.khaki
        }
        Txt {
            anchors.centerIn: parent
            text: Mixer.appName(root.node).slice(0, 1).toUpperCase()
            font.pixelSize: Math.round(root.size * 0.42)
            weight: Font.DemiBold
            color: Theme.select
        }
    }
}
