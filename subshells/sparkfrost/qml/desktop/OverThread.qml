import QtQuick
import "../common"

// The player's thread, for the song and for how loud: a hairline, the part
// gone drawn in light with a star at its end, or in the Ryoku edition a cut
// stone. `bare` draws nothing: the plate has the horizon and its sun. Pressed
// or pulled it goes with the pointer; `moved` comes at the end, or all along
// when `direct`.
Item {
    id: root

    property real value: 0
    property bool grips: true
    property bool direct: false
    // The lesser of two.
    property bool quiet: false
    property bool bare: false
    readonly property alias pressed: mouse.pressed
    property real pulled: 0
    property real shown: mouse.pressed ? root.pulled : root.value
    signal moved(real v)

    implicitHeight: 18
    Accessible.role: Accessible.Slider

    // Between two seconds of a song the thread goes on; a pull or another
    // song does not make it crawl.
    Behavior on shown {
        enabled: Theme.k > 0 && !mouse.pressed
        NumberAnimation {
            duration: Theme.t200
            easing.type: Easing.OutCubic
        }
    }
    readonly property real head: Math.max(0, Math.min(1, root.shown)) * root.width
    readonly property bool hot: root.grips && (mouse.containsMouse || mouse.pressed)

    Rectangle {
        visible: !root.bare
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 2
        color: Theme.alpha(Theme.text1, 0.20)
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        visible: !root.bare
        width: root.head
        height: 2
        radius: height / 2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: Theme.alpha(Theme.ryoku ? Theme.accent : root.quiet ? Theme.text2 : Theme.gold, 0.55)
            }
            GradientStop {
                position: 1
                color: Theme.ryoku ? Theme.accentLit : Theme.select
            }
        }
    }
    Rectangle {
        visible: Theme.ryoku && !root.bare
        x: root.head - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: 9
        height: 9
        rotation: 45
        antialiasing: true
        scale: root.hot ? 1.3 : 1
        color: Theme.accentLit
        border.width: 1.5
        border.color: Theme.text1
        Behavior on scale {
            NumberAnimation {
                duration: Theme.t200
            }
        }
    }
    Star {
        visible: !Theme.ryoku
        x: root.head - width / 2
        anchors.verticalCenter: parent.verticalCenter
        size: root.hot ? 20 : 15
        stretchY: 1.3
        color: Theme.select
        glow: root.hot ? 1 : 0.6
        Behavior on size {
            NumberAnimation {
                duration: Theme.t200
            }
        }
    }
    MouseArea {
        id: mouse
        enabled: root.grips
        anchors.fill: parent
        anchors.topMargin: -4
        anchors.bottomMargin: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        function take(x) {
            root.pulled = Math.max(0, Math.min(1, x / Math.max(1, root.width)));
            if (root.direct)
                root.moved(root.pulled);
        }
        onPressed: m => mouse.take(m.x)
        onPositionChanged: m => {
            if (mouse.pressed)
                mouse.take(m.x);
        }
        onReleased: if (!root.direct)
            root.moved(root.pulled)
    }
}
