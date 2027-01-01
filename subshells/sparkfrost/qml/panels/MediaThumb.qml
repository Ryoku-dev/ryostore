import QtQuick
import "../common"
import "../services"

// What a program is playing, framed as the game frames a picture: the art
// in a thin frame with corner ticks, as wide as a video's thumbnail (16:9)
// or square for an album, with the program's own icon in the corner. While
// there is no picture, the program's icon alone. A new picture fades in;
// LIVE marks a broadcast with no end.
Item {
    id: root

    property string source: ""
    // Shown until `source` comes, or if it cannot.
    property string spare: ""
    property var node: null
    property real size: 40
    property bool hovered: false
    property bool live: false
    property bool badge: true
    // Without a picture: this icon, or else the program's own.
    property string fallbackIcon: ""

    readonly property bool ready: img.status === Image.Ready && root.source !== ""
    // Latched on each loaded picture, so a reload never flickers the width.
    property bool landscape: false
    readonly property real spread: root.hovered ? 3 : 0

    implicitHeight: root.size
    implicitWidth: root.ready && root.landscape ? Math.round(root.size * 16 / 9) : root.size

    Behavior on implicitWidth {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }

    onSourceChanged: {
        img.opacity = 0;
        // Loaded before: no news of it will come.
        Qt.callLater(root.reveal);
    }
    function reveal() {
        if (!root.ready || img.opacity > 0 || fadeIn.running)
            return;
        root.landscape = img.ratio > 1.25;
        if (Theme.k > 0)
            fadeIn.restart();
        else
            img.opacity = 1;
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.raised, 0.95)
        border.width: 1
        border.color: root.hovered ? Theme.hoverEdge : Theme.hairline
        visible: root.ready
    }

    Item {
        anchors.fill: parent
        anchors.margins: 1
        clip: true

        Art {
            id: img
            anchors.fill: parent
            source: root.source
            fallback: root.spare
            loadHeight: root.size * 2
            play: root.visible && ShellState.panelOpen && opacity > 0.5
            opacity: 0
            onRatioChanged: if (status === Image.Ready)
                root.landscape = ratio > 1.25
            onStatusChanged: {
                if (status !== Image.Ready)
                    return;
                root.landscape = ratio > 1.25;
                if (Theme.k > 0)
                    fadeIn.restart();
                else
                    opacity = 1;
            }
        }
        NumberAnimation {
            property: "opacity"
            id: fadeIn
            target: img
            from: 0
            to: 1
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
        }
    }

    AppGlyph {
        visible: !root.ready && root.fallbackIcon === ""
        anchors.centerIn: parent
        node: root.node
        size: Math.round(root.size * 0.72)
    }
    Icon {
        visible: !root.ready && root.fallbackIcon !== ""
        anchors.centerIn: parent
        name: root.fallbackIcon
        size: Math.round(root.size * 0.8)
        color: Theme.gold
    }

    // The program's icon in the corner of the picture.
    Item {
        visible: root.ready && root.badge
        x: root.width - width + 4
        y: root.height - height + 4
        width: Math.round(Math.max(14, root.size * 0.42))
        height: width

        Rectangle {
            anchors.fill: parent
            color: Theme.alpha(Theme.deepest, 0.92)
            border.width: 1
            border.color: Theme.hairlineStrong
        }
        AppGlyph {
            anchors.centerIn: parent
            node: root.node
            size: parent.width - 4
        }
    }

    // LIVE, as a red diamond and a word in the corner.
    Row {
        visible: root.live && root.ready
        x: 3
        y: root.height - height - 3
        spacing: 3

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 5
            height: 5
            rotation: 45
            antialiasing: true
            color: Theme.badge
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: "LIVE"
            mono: true
            font.pixelSize: 8
            weight: Font.DemiBold
            color: Theme.text1
            style: Text.Outline
            styleColor: Theme.alpha(Theme.deepest, 0.8)
        }
    }

    // Corner ticks that open out under the pointer.
    Repeater {
        model: root.ready ? [[0, 0, 1, 1], [1, 0, -1, 1], [0, 1, 1, -1], [1, 1, -1, -1]] : []

        delegate: Item {
            id: tick
            required property var modelData
            readonly property real len: Math.max(4, root.size * 0.16)
            x: tick.modelData[0] * (root.width - 1) + (tick.modelData[2] > 0 ? -1 : 1) * (root.spread + 2)
            y: tick.modelData[1] * (root.height - 1) + (tick.modelData[3] > 0 ? -1 : 1) * (root.spread + 2)
            width: 1
            height: 1

            Behavior on x {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on y {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }

            Rectangle {
                x: tick.modelData[2] > 0 ? 0 : -tick.len + 1
                width: tick.len
                height: 1
                color: root.hovered ? Theme.select : Theme.khaki
            }
            Rectangle {
                y: tick.modelData[3] > 0 ? 0 : -tick.len + 1
                width: 1
                height: tick.len
                color: root.hovered ? Theme.select : Theme.khaki
            }
        }
    }
}
