import QtQuick

// The icon size control in the footer: smaller, the current step, larger.
Row {
    id: root

    property var look
    property var prefs

    spacing: 10

    component Step: Item {
        id: step
        property string glyph
        property bool usable
        signal act()
        width: 22; height: 22
        anchors.verticalCenter: parent.verticalCenter
        opacity: usable ? 1 : 0.35
        Rectangle {
            anchors.fill: parent
            radius: root.look.ink ? 11 : root.look.galdr ? 0 : root.look.style.radiusSmall
            color: hover.containsMouse && step.usable ? root.look.raised : "transparent"
            border.width: 1
            border.color: root.look.lineStrong
        }
        Meta {
            anchors.centerIn: parent
            look: root.look
            text: step.glyph
            color: root.look.text
            font.pixelSize: 13
            font.letterSpacing: 0
        }
        MouseArea {
            id: hover
            anchors.fill: parent
            anchors.margins: -3
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: step.act()
        }
    }

    Meta {
        anchors.verticalCenter: parent.verticalCenter
        look: root.look
        text: root.look.t("ICONS")
        font.pixelSize: root.look.ink ? 10 : 11
    }
    Step { glyph: "−"; usable: root.prefs.iconStep > 0; onAct: root.prefs.resizeIcons(-1) }
    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        Repeater {
            model: root.prefs.iconSteps
            Rectangle {
                required property int index
                width: 6; height: 6
                radius: root.look.ink ? 3 : 0
                color: index <= root.prefs.iconStep ? (root.look.ink ? root.look.text : root.look.accent) : root.look.lineStrong
            }
        }
    }
    Step { glyph: "+"; usable: root.prefs.iconStep < root.prefs.iconSteps - 1; onAct: root.prefs.resizeIcons(1) }
}
