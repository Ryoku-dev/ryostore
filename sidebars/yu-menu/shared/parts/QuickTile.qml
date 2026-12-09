import QtQuick
import "../lib/draw.js" as Draw

// One switch or action of the quick menu: icon, name and state. It arrives after
// the one before it, and being switched on is felt in the style's way: a stamp,
// a flash of light, a drop of ink spreading.
Item {
    id: root

    property var look
    property string icon: ""
    property string label: ""
    property string state: ""
    property bool on: false
    // 0 not there yet, 1 in place
    property real arrived: 1
    signal clicked()

    readonly property color ink: !root.on ? root.look.text
        : root.look.brutal ? root.look.accentInk : root.look.surface

    implicitHeight: 80

    property real stamp: 0
    onOnChanged: if (root.on && root.visible && root.look.lively) strike.restart()
    NumberAnimation {
        id: strike
        target: root
        property: "stamp"
        from: 1
        to: 0
        duration: root.look.brutal ? 150 : root.look.galdr ? 380 : 560
        easing.type: root.look.brutal ? Easing.InQuad : Easing.OutCubic
    }

    Item {
        id: face
        width: root.width
        height: root.height
        opacity: root.look.brutal ? (root.arrived > 0.15 ? 1 : 0) : root.arrived
        scale: (area.pressed ? 0.96 : 1) + (root.look.brutal ? 0.09 * root.stamp : 0)
            - (root.look.ink ? 0.05 * (1 - root.arrived) : 0)
        transform: Translate {
            x: root.look.galdr ? Math.round(-14 * (1 - root.arrived)) : 0
            y: root.look.brutal ? Math.round(-8 * (1 - root.arrived)) : 0
        }

        Plate {
            anchors.fill: parent
            radius: root.look.ink ? 18 : root.look.radius
            chamfer: root.look.galdr ? 10 : 0
            property color tint: root.on ? (root.look.ink ? root.look.text : root.look.accent)
                : area.containsMouse ? root.look.selectedFill : root.look.alpha(root.look.raised, 0.75)
            Behavior on tint {
                enabled: root.look.fadeMs > 0
                ColorAnimation { duration: root.look.fadeMs; easing.type: root.look.ease }
            }
            fill: tint
            stroke: root.look.selectedLine
            line: area.containsMouse && !root.on && !root.look.brutal ? 1 : 0
        }
        // Galdr's light: crossing as the tile arrives, and when it is lit
        Plate {
            anchors.fill: parent
            visible: root.look.galdr && opacity > 0
            chamfer: 10
            fill: root.look.text
            opacity: Math.max(0.45 * root.stamp, 0.16 * Math.sin(Math.PI * root.arrived))
        }
        // Shizuka's drop, spreading out as it dries
        Mark {
            visible: root.look.ink && root.stamp > 0
            x: face.width / 2 - 40
            y: 0
            width: 80; height: 80
            opacity: 0.3 * root.stamp
            scale: 1.5 - root.stamp
            d: visible ? Draw.blob(40, 40, 38, 6, 0.28) : ""
            fill: root.look.surface
        }

        Column {
            anchors.centerIn: parent
            width: parent.width - 10
            spacing: 5
            Icon {
                id: symbol
                anchors.horizontalCenter: parent.horizontalCenter
                name: root.icon
                size: 22
                tone: root.ink
                property real lift: area.containsMouse && !area.pressed ? 1 : 0
                Behavior on lift {
                    enabled: root.look.lively
                    NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
                }
                transform: Translate { y: -2 * symbol.lift }
            }
            T {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                look: root.look
                text: root.label
                color: root.ink
                font.pixelSize: 11
            }
            Meta {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                look: root.look
                label: root.state
                color: root.look.alpha(root.ink, 0.72)
                font.pixelSize: 8
            }
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
