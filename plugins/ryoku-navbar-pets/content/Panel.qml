pragma ComponentBehavior: Bound

import QtQuick
import Ryoku.PluginKit.Singletons

// Bar panel: the pixel scene plus the whole pet/theme/play control surface.
// The host supplies pluginApi and sizes the panel to implicitHeight.
Item {
    id: root

    property var pluginApi
    property string density: "full"
    property real s: 1
    property real widthBudget: 320
    property bool active: false

    readonly property var service: pluginApi ? pluginApi.mainInstance : null

    component Pill: Rectangle {
        id: pill
        property string label: ""
        property bool selected: false
        property bool compact: false
        signal clicked()
        implicitWidth: (pill.compact ? 26 : pillLabel.implicitWidth + 18) * root.s
        implicitHeight: 26 * root.s
        radius: Theme.radius
        color: pill.selected ? Theme.accent : (hit.containsMouse ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.18) : "transparent")
        border.color: pill.selected ? Theme.accent : Theme.border
        border.width: 1
        Text {
            id: pillLabel
            anchors.centerIn: parent
            text: pill.label
            color: pill.selected ? Theme.cardTop : (hit.containsMouse ? Theme.accent : Theme.dim)
            font.family: Theme.mono
            font.pixelSize: (pill.compact ? 11 : 10) * root.s
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pill.clicked()
        }
    }

    implicitWidth: root.widthBudget
    implicitHeight: 24 * root.s + col.implicitHeight

    Column {
        id: col
        x: 12 * root.s
        y: 12 * root.s
        width: root.width - 24 * root.s
        spacing: 8 * root.s

        Row {
            width: parent.width
            spacing: 6 * root.s
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "NAVBAR PETS"
                color: Theme.bright
                font.family: Theme.display
                font.pixelSize: 15 * root.s
                font.bold: true
            }
            Item { width: 6 * root.s; height: 1 }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.service ? root.service.palette.name.toUpperCase() : ""
                color: Theme.dim
                font.family: Theme.mono
                font.pixelSize: 9 * root.s
            }
        }

        Rectangle {
            width: parent.width
            height: 160 * root.s
            radius: Theme.radius
            clip: true
            border.color: Theme.hair
            border.width: 1
            Scene {
                anchors.fill: parent
                s: root.s
                service: root.service
                onSceneClicked: if (root.service) root.service.petAll()
            }
        }

        Text {
            width: parent.width
            text: root.service && root.service.lastAction
                ? root.service.lastAction
                : "Click the scene to pet everyone. Right-click the bar glyph for a quick pat."
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 10 * root.s
            elide: Text.ElideRight
        }

        Row {
            width: parent.width
            spacing: 6 * root.s
            Pill { label: "TREAT"; onClicked: if (root.service) root.service.giveTreat() }
            Pill { label: root.service && root.service.ball.active ? "BALL ON" : "BALL OFF"
                   selected: !!root.service && root.service.ball.active
                   onClicked: if (root.service) root.service.toggleBall() }
            Pill { label: "PAT ALL"; onClicked: if (root.service) root.service.petAll() }
            Pill { label: "SKY"; onClicked: if (root.service) root.service.cycleTheme() }
            Pill { label: "PLAY"; onClicked: if (root.service) root.service.playBall() }
        }

        Text {
            text: "COMPANION"
            color: Theme.dim
            font.family: Theme.mono
            font.pixelSize: 8 * root.s
            font.letterSpacing: 1.2
        }

        Flow {
            width: parent.width
            spacing: 5 * root.s
            Pill { label: "MIXED"; compact: false; selected: !!root.service && root.service.pet === "mixed"
                   onClicked: if (root.service) root.service.setPet("mixed") }
            Pill { label: "Cat";    selected: !!root.service && root.service.pet === "cat";    onClicked: if (root.service) root.service.setPet("cat") }
            Pill { label: "Dog";    selected: !!root.service && root.service.pet === "dog";    onClicked: if (root.service) root.service.setPet("dog") }
            Pill { label: "Panda";  selected: !!root.service && root.service.pet === "panda";  onClicked: if (root.service) root.service.setPet("panda") }
            Pill { label: "Fox";    selected: !!root.service && root.service.pet === "fox";    onClicked: if (root.service) root.service.setPet("fox") }
            Pill { label: "Rat";    selected: !!root.service && root.service.pet === "rat";    onClicked: if (root.service) root.service.setPet("rat") }
            Pill { label: "Frog";   selected: !!root.service && root.service.pet === "frog";   onClicked: if (root.service) root.service.setPet("frog") }
            Pill { label: "Bird";   selected: !!root.service && root.service.pet === "bird";   onClicked: if (root.service) root.service.setPet("bird") }
            Pill { label: "Dragon"; selected: !!root.service && root.service.pet === "dragon"; onClicked: if (root.service) root.service.setPet("dragon") }
        }

        Row {
            width: parent.width
            spacing: 10 * root.s
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "PETS " + (root.service ? root.service.companions : 2)
                color: Theme.dim
                font.family: Theme.mono
                font.pixelSize: 9 * root.s
            }
            Pill { label: "−"; compact: true; onClicked: if (root.service) root.service.setCompanions(root.service.companions - 1) }
            Pill { label: "+"; compact: true; onClicked: if (root.service) root.service.setCompanions(root.service.companions + 1) }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "PIXEL " + (root.service ? root.service.pixelScale : 2)
                color: Theme.dim
                font.family: Theme.mono
                font.pixelSize: 9 * root.s
            }
            Pill { label: "−"; compact: true; onClicked: if (root.service) root.service.setPixelScale(root.service.pixelScale - 1) }
            Pill { label: "+"; compact: true; onClicked: if (root.service) root.service.setPixelScale(root.service.pixelScale + 1) }
            Pill { label: "CALM"; selected: !!root.service && root.service.reducedMotion
                   onClicked: if (root.service) root.service.setReducedMotion(!root.service.reducedMotion) }
        }
    }
}
