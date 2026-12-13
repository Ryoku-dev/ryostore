import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../../services"
import "../../common"
import "../../common/widgets"

DashboardCard {
    id: root

    property string desktopPath: ""

    tint: Appearance.colors.colLayer1

    component PreviewTile: ClippingRectangle {
        id: tile

        property string path: ""
        property string label: ""
        property string icon: ""
        property color accent: Appearance.colors.colPrimary
        property color onAccent: Appearance.colors.colOnPrimary
        property bool active: true


        radius: 22
        color: Appearance.colors.colLayer2
        border.width: active ? 4 : 0
        border.color: accent
        opacity: active ? 1 : 0.6

        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }

        Behavior on border.color {
            ColorAnimation { duration: 200 }
        }

        Image {
            anchors.fill: parent
            source: tile.path !== "" ? "file://" + tile.path : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            sourceSize.width: 720
            sourceSize.height: 405
        }


        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: 10
            width: chip.implicitWidth + 24
            height: 34
            radius: 17
            color: tile.accent

            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            RowLayout {
                id: chip
                anchors.centerIn: parent
                spacing: 6

                MaterialSymbol {
                    text: tile.icon
                    iconSize: 18
                    fill: 1
                    color: tile.onAccent
                }
                StyledText {
                    text: tile.label
                    font.pixelSize: Appearance.font.pixelSize.small
                    font.weight: Font.Medium
                    color: tile.onAccent
                }
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        PreviewTile {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.fillHeight: true
            path: root.desktopPath
            label: Translation.tr("Desktop")
            icon: "desktop_windows"
            active: true
        }

    }

}
