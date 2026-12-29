pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Where the line on the screen changes: the old one leaves as the new one
// rises, over a thin thread between two stars.
Item {
    id: root

    property bool singing: false
    readonly property string line: root.singing ? Lyrics.line : ""
    property Item now: null

    function change() {
        if (root.now) {
            root.now.leave();
            root.now = null;
        }
        if (root.line === "")
            return;
        root.now = words.createObject(root, {
            text: root.line,
            span: Lyrics.span
        });
    }
    // The same words twice in a row are two lines.
    Connections {
        target: Lyrics
        function onIndexChanged() {
            Qt.callLater(root.change);
        }
    }
    onSingingChanged: Qt.callLater(root.change)
    Component.onCompleted: Qt.callLater(root.change)

    Component {
        id: words
        LyricsWords {
            id: one
            x: (root.width - width) / 2
            y: root.height - 46 - height
            size: Settings.o.lyricsSize
            most: root.width * 0.8
            halted: !Media.playing
            onOver: one.destroy()
        }
    }

    Item {
        id: thread
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - 32
        width: root.now ? Math.max(120, Math.min(root.width * 0.8, root.now.width + 60)) : 0
        opacity: root.now ? 1 : 0
        Behavior on width {
            enabled: Theme.k > 0
            NumberAnimation {
                duration: Theme.t500
                easing.type: Easing.OutCubic
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t300
            }
        }
        Repeater {
            model: 2
            delegate: Item {
                id: half
                required property int index
                x: half.index ? thread.width / 2 : 0
                width: thread.width / 2
                Rectangle {
                    width: parent.width
                    height: 1.5
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop {
                            position: half.index ? 0 : 1
                            color: Theme.alpha(Theme.accent, 0.9)
                        }
                        GradientStop {
                            position: half.index ? 1 : 0
                            color: Theme.alpha(Theme.accent, 0.1)
                        }
                    }
                }
                Star {
                    x: (half.index ? half.width : 0) - width / 2
                    y: -height / 2 + 0.75
                    size: 13
                    color: Theme.gold
                    glow: 0.6
                }
            }
        }
        Star {
            anchors.horizontalCenter: parent.horizontalCenter
            y: -height / 2 + 0.75
            size: 17
            color: Theme.select
            glow: 0.8
        }
    }
}
