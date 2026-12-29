import QtQuick
import inir.modules.nihil.style

// One row of a list: its glyph, its name and, at the end, how it stands. The one in use wears the accent on its glyph
// and a check at the end.
Item {
    id: root

    property string glyph: ""
    property string name: ""
    property string note: ""
    property bool current: false
    readonly property alias hovered: press.containsMouse

    signal tapped()
    // Up or Down by one, or nought when the row takes the keys and the list should bring it into sight.
    signal walked(int by)

    implicitHeight: NihilStyle.s(42)
    activeFocusOnTab: true
    Keys.onSpacePressed: root.tapped()
    Keys.onReturnPressed: root.tapped()
    Keys.onUpPressed: root.walked(-1)
    Keys.onDownPressed: root.walked(1)
    onActiveFocusChanged: if (root.activeFocus) root.walked(0)
    Accessible.role: Accessible.Button
    Accessible.name: root.name
    Accessible.description: root.note
    Accessible.checkable: true
    Accessible.checked: root.current

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: press.containsMouse ? NihilStyle.fillHover : NihilStyle.fill
        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
    }
    MouseArea {
        id: press
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.tapped()
    }
    NIcon {
        id: mark
        x: NihilStyle.s(15)
        anchors.verticalCenter: parent.verticalCenter
        text: root.glyph
        size: NihilStyle.s(18)
        color: root.current ? NihilStyle.accent : NihilStyle.text
    }
    NText {
        anchors.left: mark.right
        anchors.leftMargin: NihilStyle.s(11)
        anchors.right: note.visible ? note.left : tick.visible ? tick.left : parent.right
        anchors.rightMargin: note.visible || tick.visible ? NihilStyle.s(10) : NihilStyle.s(16)
        anchors.verticalCenter: parent.verticalCenter
        text: root.name
        font.weight: root.current ? Font.DemiBold : Font.Medium
    }
    NText {
        id: note
        anchors.right: parent.right
        anchors.rightMargin: NihilStyle.s(16)
        anchors.verticalCenter: parent.verticalCenter
        visible: text.length > 0
        width: Math.min(Math.ceil(noteMetrics.advanceWidth), root.width * 0.45)
        text: root.note
        font.pixelSize: NihilStyle.textCaption
        color: root.current ? NihilStyle.accent : NihilStyle.textSecondary
    }
    TextMetrics {
        id: noteMetrics
        font: note.font
        text: root.note
    }
    NIcon {
        id: tick
        visible: root.current && !note.visible
        anchors.right: parent.right
        anchors.rightMargin: NihilStyle.s(14)
        anchors.verticalCenter: parent.verticalCenter
        text: "check"
        size: NihilStyle.s(16)
        color: NihilStyle.accent
    }
    NFocusRing { round: height / 2 }
}
