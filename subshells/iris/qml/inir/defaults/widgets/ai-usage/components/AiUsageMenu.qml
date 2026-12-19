pragma ComponentBehavior: Bound

// One dropdown shared by the agent and period pickers: options, a current
// marker, hover and a picked signal. The page owns the veil and the position,
// so the menu only draws itself.
import QtQuick
import Quickshell
import Quickshell.Widgets
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

IrisSurface {
    id: root

    property bool open: false
    property var options: []
    property string currentValue: ""
    property real menuWidth: 172
    property int rowHeight: Math.round(30 * IrisStyle.density)
    property bool boldCurrent: true
    property Item returnFocus: null
    property string _hoveredValue: ""
    readonly property int highlightedIndex: {
        const hovered = root.options.findIndex(option => String(option?.value ?? "") === root._hoveredValue)
        return root._hoveredValue.length > 0 && hovered >= 0 ? hovered
            : root.options.findIndex(option => String(option?.value ?? "") === root.currentValue)
    }
    signal picked(string value)
    onOpenChanged: {
        root._hoveredValue = ""
        if (root.open)
            root.forceActiveFocus(Qt.PopupFocusReason)
        else if (root.returnFocus?.visible && root.returnFocus.enabled)
            root.returnFocus.forceActiveFocus(Qt.PopupFocusReason)
    }
    Accessible.role: Accessible.List

    function pick(index: int): void {
        if (index < 0 || index >= root.options.length) return
        root.open = false
        root.picked(String(root.options[index].value))
    }

    Keys.onPressed: event => {
        if (!root.open) return
        const size = root.options.length
        if (event.key === Qt.Key_Escape) {
            root.open = false
        } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
            const forward = event.key === Qt.Key_Tab && !(event.modifiers & Qt.ShiftModifier)
            const next = root.returnFocus?.nextItemInFocusChain(forward)
            root.open = false
            if (next) next.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason)
        } else if (size > 0 && (event.key === Qt.Key_Down || event.key === Qt.Key_Up
                                || event.key === Qt.Key_Home || event.key === Qt.Key_End)) {
            const current = root.highlightedIndex
            let index = event.key === Qt.Key_Home ? 0 : size - 1
            if (event.key === Qt.Key_Down) index = (current + 1) % size
            if (event.key === Qt.Key_Up && current >= 0) index = (current + size - 1) % size
            root._hoveredValue = String(root.options[index].value)
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            root.pick(Math.max(0, root.highlightedIndex))
        } else {
            return
        }
        event.accepted = true
    }

    visible: root.open
    raised: true
    outlined: true
    width: Math.round(root.menuWidth * IrisStyle.density)
    height: column.implicitHeight + 2 * Math.round(6 * IrisStyle.density)
    radius: IrisStyle.radiusTile

    // One background serves hover and selection. Independent row fills could
    // touch and merge when the selected row sat beside the hovered row.
    Rectangle {
        readonly property int inset: Math.round(2 * IrisStyle.density)
        x: column.x
        y: column.y + root.highlightedIndex * root.rowHeight + inset
        width: column.width
        height: Math.max(0, root.rowHeight - 2 * inset)
        visible: root.highlightedIndex >= 0
        radius: IrisStyle.radiusSmall
        color: IrisStyle.fillHover
    }

    Column {
        id: column
        x: Math.round(6 * IrisStyle.density)
        y: Math.round(6 * IrisStyle.density)
        width: root.width - 2 * Math.round(6 * IrisStyle.density)

        Repeater {
            model: root.options
            Item {
                id: row
                required property var modelData
                required property int index
                width: column.width
                height: root.rowHeight
                readonly property bool current: String(modelData?.value ?? "") === root.currentValue
                Accessible.role: Accessible.ListItem
                Accessible.name: String(row.modelData?.label ?? "")
                Accessible.onPressAction: root.pick(row.index)

                IrisText {
                    anchors.left: parent.left
                    anchors.leftMargin: Math.round(9 * IrisStyle.density)
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(row.modelData?.label ?? "")
                    font.pixelSize: IrisStyle.typeLabel
                    font.weight: IrisStyle.weight(
                        row.current && root.boldCurrent ? Font.DemiBold : Font.Medium)
                    color: row.current ? IrisStyle.accent : IrisStyle.text
                }
                MaterialSymbol {
                    anchors.right: parent.right
                    anchors.rightMargin: Math.round(9 * IrisStyle.density)
                    anchors.verticalCenter: parent.verticalCenter
                    visible: row.current
                    text: "check"
                    iconSize: Math.round(14 * IrisStyle.density)
                    color: IrisStyle.accent
                }
                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root._hoveredValue = String(row.modelData?.value ?? "")
                    onExited: {
                        if (root._hoveredValue === String(row.modelData?.value ?? ""))
                            root._hoveredValue = ""
                    }
                     onClicked: root.pick(row.index)
                }
            }
        }
    }
}
