pragma ComponentBehavior: Bound
import QtQuick
import inir.services
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// A section's pages under its name as words, the open one in full ink (Edit Mode's gallery). One Tab stop: the arrows walk
// them, Enter opens. A long language takes another line.
Flow {
    id: root
    property var pages: []
    property string current: ""
    signal picked(string page)

    readonly property int here: root.pages.findIndex(page => page.pageId === root.current)
    property int keyed: Math.max(0, root.here)
    onHereChanged: if (root.here >= 0) root.keyed = root.here
    spacing: 0
    leftPadding: -PrismTheme.dp(9)

    function walk(to: int): void {
        if (to < 0 || to >= tabs.count) return
        root.keyed = to
        tabs.itemAt(to).forceActiveFocus(Qt.TabFocusReason)
    }

    Repeater {
        id: tabs
        model: root.pages
        delegate: Item {
            id: tab
            required property var modelData
            required property int index
            readonly property bool here: tab.index === root.here
            readonly property bool off: PrismModel.isOff(String(tab.modelData.pageId))
            width: word.implicitWidth + PrismTheme.dp(18)
            height: PrismTheme.dp(30)
            activeFocusOnTab: activeFocus || tab.index === root.keyed
            Accessible.role: Accessible.PageTab
            Accessible.name: word.text
            Accessible.selected: tab.here
            Accessible.onPressAction: root.picked(String(tab.modelData.pageId))
            Keys.onReturnPressed: root.picked(String(tab.modelData.pageId))
            Keys.onSpacePressed: root.picked(String(tab.modelData.pageId))
            Keys.onLeftPressed: root.walk(tab.index - 1)
            Keys.onRightPressed: root.walk(tab.index + 1)
            Rectangle {
                anchors.fill: parent
                visible: tab.activeFocus
                radius: IrisStyle.radiusChip
                color: "transparent"
                border.width: PrismTheme.dp(2)
                border.color: PrismTheme.ink
            }
            PrismText {
                id: word
                anchors.centerIn: parent
                text: Translation.tr(String(tab.modelData.name)) + (tab.off ? " · " + Translation.tr("Off") : "")
                color: tab.here || area.containsMouse ? PrismTheme.ink : tab.off ? PrismTheme.ink3 : PrismTheme.ink2
                font.pixelSize: PrismTheme.head
                font.weight: Font.Bold
                Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked(String(tab.modelData.pageId))
            }
        }
    }
}
