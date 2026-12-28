import QtQuick
import inir.services
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

// A line of the sidebar: a section or a pinned setting, words on the page. The rail beside the list says which is open.
Item {
    id: root
    property string text: ""
    // The section on screen.
    property bool current: false
    // What stands at the line's end while it is pointed: a pinned row's way out.
    property string trailing: ""
    // Its subject is switched off (the Dock taken off the screen): the name steps back and says so.
    property bool off: false
    signal clicked()
    signal trailingClicked()
    signal focused()

    implicitHeight: PrismTheme.dp(34)
    readonly property bool engaged: area.containsMouse || endArea.containsMouse || area.activeFocus || endArea.activeFocus
    readonly property bool ended: root.trailing.length > 0

    Rectangle {
        visible: area.activeFocus
        anchors.fill: parent
        anchors.leftMargin: PrismTheme.dp(6)
        radius: IrisStyle.radiusChip
        color: "transparent"
        border.width: PrismTheme.dp(2)
        border.color: PrismTheme.ink
    }
    PrismText {
        x: PrismTheme.dp(16)
        width: parent.width - x - PrismTheme.dp(root.ended && root.engaged ? 34 : 10) - (offWord.visible ? offWord.width + PrismTheme.dp(6) : 0)
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        // One size and one weight at rest, pointed and chosen: the name never jumps, only its ink answers.
        font.pixelSize: PrismTheme.head
        font.weight: Font.DemiBold
        color: root.current || root.engaged ? PrismTheme.ink : root.off ? PrismTheme.ink3 : PrismTheme.ink2
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
    }
    PrismText {
        id: offWord
        visible: root.off && !(root.ended && root.engaged)
        anchors.right: parent.right
        anchors.rightMargin: PrismTheme.dp(10)
        anchors.verticalCenter: parent.verticalCenter
        text: Translation.tr("Off")
        color: PrismTheme.ink3
        font.pixelSize: PrismTheme.small
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Accessible.role: Accessible.PageTab
        Accessible.name: root.text
        Accessible.description: root.off ? Translation.tr("Off") : ""
        Accessible.selected: root.current
        Accessible.onPressAction: root.clicked()
        activeFocusOnTab: true
        onActiveFocusChanged: if (activeFocus) root.focused()
        Keys.onReturnPressed: root.clicked()
        Keys.onSpacePressed: root.clicked()
        onClicked: root.clicked()
    }
    Item {
        visible: root.ended
        anchors.right: parent.right
        width: PrismTheme.dp(34)
        height: parent.height
        PrismGlyph {
            anchors.centerIn: parent
            text: root.trailing
            iconSize: PrismTheme.dp(16)
            opacity: root.engaged ? 1 : 0
            color: endArea.containsMouse || endArea.activeFocus ? PrismTheme.ink : PrismTheme.ink2
            Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
        }
        MouseArea {
            id: endArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            activeFocusOnTab: activeFocus || root.ended
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("Unpin")
            Accessible.onPressAction: root.trailingClicked()
            Keys.onReturnPressed: root.trailingClicked()
            Keys.onSpacePressed: root.trailingClicked()
            onClicked: root.trailingClicked()
        }
    }
}
