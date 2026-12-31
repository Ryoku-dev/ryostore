import QtQuick
import QtQuick.Layouts
import Quickshell
import "../"
import "../../"

Item {
    id: root
    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    property real imageSize: 220
    property real textSize: 15
    property real spacing: 16
    property string text: I18n.t("notifications.center.reserved")
    property string imageSource: ""

    ColumnLayout {
        id: layout
        anchors.centerIn: parent
        spacing: root.spacing

        // Ryoku: a bell, unless a picture is given.
        ImageBox {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: root.imageSize
            Layout.preferredHeight: root.imageSize
            visible: root.imageSource !== ""
            source: root.imageSource
            isGif: true
            playing: root.visible && visible
            fillMode: Image.PreserveAspectFit
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            visible: root.imageSource === ""
            text: "󰂚"
            font.family: ThemeBackend.iconFont
            font.pixelSize: root.imageSize / 3
            color: ThemeBackend.surface2
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.text
            font.family: ThemeBackend.fontFamily
            font.weight: Font.Bold
            font.pixelSize: root.textSize
            color: ThemeBackend.subtext0
        }
    }
}
