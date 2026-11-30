pragma ComponentBehavior: Bound

import QtQuick
import Ryoku.PluginKit.Singletons

// Desktop host: the same scene and the four playful actions, in a small tile.
Item {
    id: root

    property var pluginApi
    property var screen
    property bool active: false
    property string density: "compact"
    property real s: 1
    property real widthBudget: 320
    property bool open: false
    property real reveal: 0
    property bool tabActive: false
    signal requestClose()

    readonly property var service: pluginApi ? pluginApi.mainInstance : null

    onActiveChanged: if (root.service) root.service.setHostActive("desktop", root.active)
    Component.onCompleted: if (root.service) root.service.setHostActive("desktop", root.active)

    implicitWidth: 320 * root.s
    implicitHeight: 224 * root.s

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.cardTop
        border.color: hover.containsMouse ? Theme.accent : Theme.hair
        border.width: 1
        radius: Theme.radius
    }

    Row {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 12 * root.s
        spacing: 6 * root.s
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "NAVBAR PETS"
            color: Theme.bright
            font.family: Theme.display
            font.pixelSize: 13 * root.s
            font.bold: true
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.service ? root.service.palette.name.toUpperCase() : ""
            color: Theme.dim
            font.family: Theme.mono
            font.pixelSize: 9 * root.s
        }
    }

    Rectangle {
        anchors.top: header.bottom
        anchors.topMargin: 8 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 12 * root.s
        anchors.rightMargin: 12 * root.s
        height: 160 * root.s
        radius: Theme.radius
        clip: true
        Scene {
            anchors.fill: parent
            s: root.s
            service: root.service
            onSceneClicked: if (root.service) root.service.petAll()
        }
    }

    Row {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 12 * root.s
        spacing: 6 * root.s
        component TileButton: Rectangle {
            id: btn
            property string label: ""
            implicitWidth: 62 * root.s
            implicitHeight: 22 * root.s
            radius: Theme.radius
            color: buttonHit.containsMouse ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.18) : "transparent"
            border.color: Theme.border
            border.width: 1
            Text {
                anchors.centerIn: parent
                text: btn.label
                color: buttonHit.containsMouse ? Theme.accent : Theme.dim
                font.family: Theme.mono
                font.pixelSize: 9 * root.s
            }
            MouseArea {
                id: buttonHit
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.service && root.service[btn.label === "TREAT" ? "giveTreat" : btn.label === "BALL" ? "toggleBall" : btn.label === "PAT" ? "petAll" : "cycleTheme"]()
            }
        }
        TileButton { label: "TREAT" }
        TileButton { label: "BALL" }
        TileButton { label: "PAT" }
        TileButton { label: "SKY" }
    }
}
