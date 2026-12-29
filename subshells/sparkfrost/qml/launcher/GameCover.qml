import QtQuick
import "../common"
import "../services"

// A game's cover. Picked, it comes forward with a gleam across it and its
// name on a shade at the foot.
Item {
    id: root

    property var item: null
    property bool picked: false
    readonly property bool covered: art.status === Image.Ready

    onPickedChanged: if (root.picked)
        sheen.play()

    Item {
        anchors.fill: parent
        anchors.margins: 5
        clip: true

        Rectangle {
            anchors.fill: parent
            color: Theme.alpha(Theme.raised, 0.9)
        }
        Image {
            id: art
            anchors.fill: parent
            source: root.item?.icon ?? ""
            sourceSize.height: Math.round(root.height * 1.6)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            scale: root.picked ? 1.06 : 1
            opacity: root.covered ? 1 : 0

            Behavior on scale {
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
        }
        Icon {
            visible: !root.covered
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -14
            name: "gamepad"
            size: 30
            color: Theme.khaki
        }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 58
            opacity: root.picked || !root.covered ? 1 : 0
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.55
                    color: Theme.alpha(Theme.deepest, 0.82)
                }
                GradientStop {
                    position: 1
                    color: Theme.alpha(Theme.deepest, 0.94)
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.t200
                }
            }
            Txt {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 7
                x: 7
                width: parent.width - 14
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                maximumLineCount: 2
                text: root.item?.title ?? ""
                font.pixelSize: 11
                color: Theme.select
            }
        }
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.width: 1
            border.color: root.picked ? Theme.gold : Theme.hairline
        }
        Sheen {
            id: sheen
            color: Qt.rgba(1, 0.98, 0.9, 0.24)
        }
    }
    Star {
        visible: Apps.pinned(root.item?.id ?? "")
        anchors.right: parent.right
        size: 14
        color: Theme.ryoku ? Theme.accent : Theme.gold
        glow: 0.5
    }
}
