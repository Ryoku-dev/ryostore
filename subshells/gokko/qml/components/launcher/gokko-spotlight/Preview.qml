import QtQuick
import Ryoku.Ui.Singletons

// Visual-only preview of MacShell's Spotlight search field for Hub.
Item {
    property var settings

    implicitWidth: 720
    implicitHeight: 250

    Rectangle {
        width: parent.width - 96
        height: 56
        anchors.centerIn: parent
        radius: height / 2
        color: Tokens.paper
        border.width: 1
        border.color: Tokens.inkDim

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 24
            text: qsTr("Spotlight Search")
            color: Tokens.ink
            font.family: "Open Runde"
            font.pixelSize: 20
        }
    }
}
