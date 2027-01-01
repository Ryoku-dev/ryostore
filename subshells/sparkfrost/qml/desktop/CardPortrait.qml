import QtQuick
import QtQuick.Effects
import "../common"
import "../services"

// A portrait cut to its frame's shape; with no picture, the name's first
// letter.
Item {
    id: root

    property url source
    property string name: ""
    property var design: null
    // How the picture lies in it (FramedArt); by itself, in the middle.
    property var placed: ({
            x: 0.5,
            y: 0.5,
            zoom: 1
        })
    signal clicked

    readonly property bool hot: mouse.containsMouse
    Accessible.role: Accessible.Link
    Accessible.name: root.name

    // Another picture comes up over the last one.
    FrameShape {
        id: cut
        anchors.fill: parent
        visible: false
        layer.enabled: true
        design: root.design
        face: true
    }
    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.textureSize: Qt.size(Math.ceil(width * 2), Math.ceil(height * 2))
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: cut
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: Theme.lift
                }
                GradientStop {
                    position: 1
                    color: Theme.deepest
                }
            }
        }
        Txt {
            anchors.centerIn: parent
            visible: !art.ready
            text: (root.name || "?").charAt(0).toUpperCase()
            font.pixelSize: Math.round(root.width * 0.42)
            weight: Font.DemiBold
            color: Theme.text1
        }
        FramedArt {
            id: art
            anchors.fill: parent
            source: root.source
            frame: root.placed
            play: Theme.live && !ShellState.covered
            opacity: art.ready ? 1 : 0
            scale: root.hot ? 1.06 : 1
            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.t300
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
