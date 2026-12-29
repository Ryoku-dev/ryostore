import QtQuick
import QtQuick.Controls

Popup {
    id: root

    property var rows: []
    property bool above: false
    property int start: -1
    readonly property alias list: list
    signal chosen(var row)

    function openAt(item: Item, xAt: real, yAt: real): void {
        const p = item.mapToItem(root.parent, xAt, yAt)
        root.x = p.x
        root.y = p.y
        root.open()
    }
    function openBelow(item: Item): void {
        const p = item.mapToItem(root.parent, 0, item.height + Lattice.space1)
        root.x = p.x
        root.y = p.y
        root.open()
    }

    padding: 0
    modal: false
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    margins: Lattice.space3
    implicitWidth: list.implicitWidth
    implicitHeight: list.implicitHeight

    background: LSurface {
        level: "flyout"
        radius: Lattice.radiusCard
        blurred: false
        color: Lattice.neutral(Lattice.dark ? 0.17 : 0.985, 1)
    }
    contentItem: LMenuList {
        id: list
        rows: root.rows
        focus: true
        onChosen: row => {
            root.chosen(row)
            if (!row.keep) root.close()
        }
    }
    onAboutToShow: list.current = root.start
    onOpened: list.forceActiveFocus()

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Lattice.brisk; easing.type: Easing.OutCubic }
        NumberAnimation { property: "y"; from: root.y + (root.above ? Lattice.space3 : -Lattice.space3); to: root.y; duration: Lattice.calm; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.decelerate }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Lattice.quick }
    }
}
