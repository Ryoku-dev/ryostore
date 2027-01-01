import QtQuick
import "../common"
import "../services"

// Album art in a frame with corner ticks, as the game frames a portrait:
// square for an album, 16:9 for a video's thumbnail (landscape tells the
// card to widen it). Under the pointer the ticks open out; while the music
// plays a line of light scans down the art; a new song cross-fades in under
// a flare. With no art, a quiet star that breathes with the music.
Item {
    id: root

    property bool hovered: false
    // Corner ticks, in px from the frame.
    readonly property real spread: root.hovered ? 4 : 0

    // Two layers, so a new cover fades in over the old one.
    property bool front: true
    property string shownArt: ""
    // Latched when a picture has loaded, so a reload never flickers the size.
    property bool landscape: false

    function measure(img) {
        root.landscape = img.ratio > 1.25;
    }

    function flash() {
        sparks.burst();
    }

    Component.onCompleted: {
        a.fallback = Media.artFallback;
        a.source = Media.art;
        root.shownArt = Media.art;
    }

    Connections {
        target: Media
        function onTrackSerialChanged() {
            root.flash();
        }
        function onArtChanged() {
            if (Media.art === root.shownArt)
                return;
            root.shownArt = Media.art;
            const cur = root.front ? a : b;
            const next = root.front ? b : a;
            next.opacity = 0;
            next.fallback = Media.artFallback;
            next.source = Media.art;
            root.front = !root.front;
            // Already loaded (back to the song before): no status will come.
            if (next.ready) {
                root.measure(next);
                (root.front ? fadeA : fadeB).restart();
            }
            if (Media.art === "") {
                cur.opacity = 0;
                root.landscape = false;
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.raised, 0.95)
        border.width: 1
        border.color: root.hovered ? Theme.hoverEdge : Theme.hairline

        Behavior on border.color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
    }

    Item {
        id: art
        anchors.fill: parent
        anchors.margins: 1
        clip: true

        Star {
            id: placeholder
            anchors.centerIn: parent
            visible: (root.front ? a : b).status !== Image.Ready
            size: Math.round(Math.min(root.width, root.height) * 0.32)
            color: Theme.alpha(Theme.text1, 0.55)
            glow: Media.playing ? 0.6 : 0

            scale: beatP.on ? 1.09 - 0.09 * Math.cos(beatP.t * 3.5) : 1
            Pulse {
                id: beatP
                anchors.fill: parent
                want: Media.playing && ShellState.panelOpen
            }
        }

        Art {
            id: a
            anchors.fill: parent
            onRatioChanged: if (root.front)
                root.measure(a)
            loadHeight: Math.max(240, 2 * root.height)
            play: root.visible && ShellState.panelOpen && opacity > 0.5
            onStatusChanged: {
                if (status === Image.Error && !(!root.front)) {
                    // No cover for this one: the last one's is not its own.
                    b.opacity = 0;
                    root.landscape = false;
                }
                if (status !== Image.Ready || !root.front)
                    return;
                root.measure(a);
                if (opacity < 1)
                    fadeA.restart();
            }
        }
        Art {
            id: b
            anchors.fill: parent
            onRatioChanged: if (!root.front)
                root.measure(b)
            opacity: 0
            loadHeight: Math.max(240, 2 * root.height)
            play: root.visible && ShellState.panelOpen && opacity > 0.5
            onStatusChanged: {
                if (status === Image.Error && !(root.front)) {
                    // No cover for this one: the last one's is not its own.
                    a.opacity = 0;
                    root.landscape = false;
                }
                if (status !== Image.Ready || root.front)
                    return;
                root.measure(b);
                if (opacity < 1)
                    fadeB.restart();
            }
        }

        NumberAnimation {
            property: "opacity"
            id: fadeA
            target: a
            from: 0
            to: 1
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
            onFinished: b.opacity = 0
        }
        NumberAnimation {
            property: "opacity"
            id: fadeB
            target: b
            from: 0
            to: 1
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
            onFinished: a.opacity = 0
        }

        // The scan: a soft line of light down the art, now and then.
        Rectangle {
            id: scan
            width: parent.width
            height: Math.max(10, parent.height * 0.22)
            y: -height
            visible: scanAnim.running
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.85
                    color: Qt.rgba(1, 0.98, 0.88, 0.10)
                }
                GradientStop {
                    position: 1
                    color: Qt.rgba(1, 0.98, 0.88, 0.32)
                }
            }
        }
        NumberAnimation {
            property: "y"
            id: scanAnim
            target: scan
            from: -scan.height
            to: art.height
            duration: Math.max(1, Math.round(1700 * Theme.k))
            easing.type: Easing.InOutSine
        }
        // Restarted each pass, so it always spans the art as it is now.
        Timer {
            interval: Math.max(500, Math.round(4300 * Theme.k))
            repeat: true
            triggeredOnStart: true
            running: Media.playing && root.visible && ShellState.panelOpen && Theme.k > 0 && art.height > 0
            onTriggered: scanAnim.restart()
        }
    }

    // Corner ticks.
    Repeater {
        model: [[0, 0, 1, 1], [1, 0, -1, 1], [0, 1, 1, -1], [1, 1, -1, -1]]

        delegate: Item {
            id: tick
            required property var modelData
            readonly property real len: Math.max(6, root.width * 0.14)
            // The corner point, 2 px outside the frame plus the spread.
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

    Sparks {
        id: sparks
        x: root.width / 2
        y: root.height / 2
        spread: root.width * 0.55
        spark: 6
        flareSize: root.width * 0.55
    }
}
