import QtQuick
import QtQuick.Layouts
import "../../../Core"
import "../../../Core/Components"
import "../../../Core/Services"
import "../../Bar/Components"

ColumnLayout {
    id: root

    required property bool active
    readonly property real musicHeight: music.visible ? music.anchors.topMargin + music.height : 0

    spacing: Constants.size2Xs

    ThemedText {
        Layout.alignment: Qt.AlignHCenter
        text: SystemInfoService.clockTime
        customSize: Constants.lockClockSize
        font.weight: Font.Light
    }

    Item {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: dateLabel.implicitWidth
        implicitHeight: dateLabel.implicitHeight

        ThemedText {
            id: dateLabel

            text: SystemInfoService.longDate
            customSize: Constants.sizeMd
            font.letterSpacing: Constants.sectionLetterSpacing
        }

        RowLayout {
            id: music

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.bottom
            anchors.topMargin: Constants.sizeMd
            spacing: Constants.sizeXs
            opacity: !root.active && MprisService.isPlaying && track.text.length ? 1 : 0
            visible: opacity > 0

            MiniCavaBars {
                maxBarHeight: Constants.sizeSm
                isPlaying: visible && MprisService.isPlaying
            }

            ThemedText {
                id: track

                interval: 1000
                running: colonText.visible
                repeat: true
                onTriggered: colonVisible = !colonVisible
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: Constants.animNormal
                }

            }

        }

    }

}
