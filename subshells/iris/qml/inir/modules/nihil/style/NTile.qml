import QtQuick
import inir.services
import inir.modules.common
import inir.modules.nihil.style

// What is on or off, with its name and how it stands: solid in the light while on. `listed` ends it with the key that
// opens its list.
MouseArea {
    id: root

    property string glyph: ""
    property string name: ""
    property string note: ""
    property bool on: false
    property bool usable: true
    property bool listed: true
    readonly property color foreground: root.on ? NihilStyle.accentText : NihilStyle.text

    signal tapped()
    signal opened()

    implicitWidth: NihilStyle.s(154)
    implicitHeight: NihilStyle.s(52)
    enabled: root.usable
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    opacity: root.usable ? 1 : 0.45
    activeFocusOnTab: activeFocus || root.usable
    Keys.onSpacePressed: root.tapped()
    Keys.onReturnPressed: root.tapped()
    // Right is the arrow at the end.
    Keys.onRightPressed: if (root.listed && root.usable) root.opened()
    Keys.onLeftPressed: root.nextItemInFocusChain(false)?.forceActiveFocus()
    Keys.onUpPressed: root.nextItemInFocusChain(false)?.forceActiveFocus()
    Keys.onDownPressed: root.nextItemInFocusChain(true)?.forceActiveFocus()
    Accessible.role: Accessible.Button
    Accessible.name: root.name
    Accessible.description: root.note
    Accessible.checkable: true
    Accessible.checked: root.on
    onClicked: root.tapped()

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.on ? NihilStyle.accent : root.containsMouse ? NihilStyle.fillHover : NihilStyle.fill
        scale: root.pressed ? 0.98 : 1
        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
        Behavior on scale { NumberAnimation { duration: NihilStyle.durationShort } }
    }
    NIcon {
        id: mark
        x: NihilStyle.s(16)
        anchors.verticalCenter: parent.verticalCenter
        text: root.glyph
        size: NihilStyle.s(19)
        color: root.foreground
    }
    Column {
        anchors.left: mark.right
        anchors.leftMargin: NihilStyle.s(10)
        anchors.right: arrow.visible ? arrow.left : parent.right
        anchors.rightMargin: NihilStyle.s(arrow.visible ? 2 : 14)
        anchors.verticalCenter: parent.verticalCenter
        NText {
            width: parent.width
            text: root.name
            font.pixelSize: NihilStyle.textSmall
            font.weight: Font.DemiBold
            color: root.foreground
        }
        NText {
            width: parent.width
            visible: text.length > 0
            text: root.note
            font.pixelSize: NihilStyle.textCaption
            color: Qt.alpha(root.foreground, 0.68)
        }
    }
    NButton {
        id: arrow
        anchors.right: parent.right
        anchors.rightMargin: NihilStyle.s(8)
        anchors.verticalCenter: parent.verticalCenter
        width: NihilStyle.s(28)
        height: width
        visible: root.usable && root.listed
        tone: "transparent"
        hoverFill: root.on ? Qt.alpha(NihilStyle.accentText, 0.12) : NihilStyle.fillHover
        hoverBorder: "transparent"
        ink: root.foreground
        icon: "chevron_right"
        iconSize: NihilStyle.s(15)
        activeFocusOnTab: false
        Accessible.name: Translation.tr("More")
        onClicked: root.opened()
    }
    NFocusRing { round: height / 2 }
}
