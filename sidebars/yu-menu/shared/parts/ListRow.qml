import QtQuick

// A device, network or notification line: mark, two lines, a trailing note.
// `chosen` is the one in use.
Item {
    id: root

    property var look
    property string title: ""
    property string detail: ""
    property string trailing: ""
    property string icon: ""
    property string appIcon: ""
    property bool chosen: false
    property bool usable: true
    signal clicked()

    readonly property color ink: root.chosen ? root.look.selectedText : root.look.text
    readonly property color soft: root.chosen && root.look.brutal
        ? root.look.alpha(root.look.selectedText, 0.8) : root.look.muted

    implicitHeight: 46

    Plate {
        id: plate
        anchors.fill: parent
        radius: root.look.ink ? 12 : root.look.radius
        chamfer: root.look.chamfer
        property color tint: root.chosen ? root.look.selectedFill
            : area.pressed && root.usable ? root.look.pressFill
            : area.containsMouse && root.usable ? root.look.hoverFill : root.look.alpha(root.look.hoverFill, 0)
        Behavior on tint {
            enabled: root.look.fadeMs > 0
            ColorAnimation { duration: root.look.fadeMs; easing.type: root.look.ease }
        }
        fill: plate.tint
        stroke: root.look.selectedLine
        line: root.chosen && !root.look.brutal ? 1 : 0
    }
    // Brutalismo marks the row under the pointer with the red edge of its
    // panel titles, cut in from the middle
    Rectangle {
        readonly property real reach: area.containsMouse && root.usable && !root.chosen && root.look.brutal ? 1 : 0
        property real shown: reach
        Behavior on shown { NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease } }
        visible: shown > 0
        width: 3
        height: Math.round((root.height - 16) * shown)
        anchors.verticalCenter: parent.verticalCenter
        color: root.look.accent
    }
    AppIcon {
        id: mark
        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
        look: root.look
        name: root.appIcon
        size: 24
        visible: root.icon === ""
    }
    Icon {
        anchors.centerIn: mark
        visible: root.icon !== ""
        name: root.icon
        size: 20
        tone: root.ink
    }
    Column {
        anchors {
            left: mark.right; leftMargin: 12
            right: note.left; rightMargin: 8
            verticalCenter: parent.verticalCenter
        }
        spacing: 1
        T {
            width: parent.width
            look: root.look
            text: root.title
            color: root.ink
            font.weight: root.look.strongWeight
        }
        T {
            width: parent.width
            visible: text !== ""
            look: root.look
            text: root.detail
            color: root.soft
            font.pixelSize: 10
        }
    }
    Text {
        id: note
        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        text: root.trailing
        textFormat: Text.PlainText
        color: root.ink
        font.family: root.look.mono
        font.pixelSize: 10
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.usable
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
