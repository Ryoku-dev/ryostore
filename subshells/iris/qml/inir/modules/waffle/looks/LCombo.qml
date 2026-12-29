pragma ComponentBehavior: Bound

import QtQuick
import inir.services

Item {
    id: root

    property var options: []
    property var current
    property string accessibleName: ""
    property string placeholder: ""
    signal picked(var value)

    readonly property var chosen: root.options.find(option => option.value === root.current) ?? null
    readonly property bool hovered: pointer.hovered
    readonly property int at: root.options.findIndex(option => option.value === root.current)

    implicitWidth: Math.max(Lattice.s(160), Math.min(Lattice.s(320), measure.implicitWidth + Lattice.space4 * 2 + Lattice.space7 + (root.options.some(o => o.icon) ? Lattice.iconSize + Lattice.space3 : 0)))
    implicitHeight: Lattice.controlHeight
    activeFocusOnTab: root.enabled
    Accessible.role: Accessible.ComboBox
    Accessible.name: root.accessibleName

    function step(by: int): void {
        if (!root.options.length) return
        const next = Lattice.clamp(root.at + by, 0, root.options.length - 1)
        if (next !== root.at) root.picked(root.options[next].value)
    }
    function show(): void {
        menu.parent = root.Window.window?.contentItem ?? root
        menu.start = root.at
        menu.openBelow(root)
    }
    Keys.onSpacePressed: event => { root.show(); event.accepted = true }
    Keys.onReturnPressed: event => { root.show(); event.accepted = true }
    Keys.onUpPressed: root.step(-1)
    Keys.onDownPressed: event => {
        if (event.modifiers & Qt.AltModifier) root.show()
        else root.step(1)
    }

    Column {
        id: measure
        visible: false
        Repeater {
            model: root.options
            LText { required property var modelData; text: Translation.tr(String(modelData?.label ?? "")) }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Lattice.radiusControl
        color: !root.enabled ? Lattice.fillDisabled : pointer.held ? Lattice.fillPressed : root.hovered ? Lattice.fillHover : Lattice.fill
        border.width: 1
        border.color: Lattice.strokeControl
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: Lattice.radiusControl
            anchors.rightMargin: Lattice.radiusControl
            height: 1
            color: Lattice.strokeEdge
            opacity: 0.6
        }
    }
    Row {
        anchors.left: parent.left
        anchors.leftMargin: Lattice.space4
        anchors.right: chevron.left
        anchors.rightMargin: Lattice.space3
        anchors.verticalCenter: parent.verticalCenter
        spacing: Lattice.space3
        LGlyph {
            anchors.verticalCenter: parent.verticalCenter
            visible: String(root.chosen?.icon ?? "").length > 0
            text: String(root.chosen?.icon ?? "")
        }
        LText {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, parent.width)
            text: root.chosen ? Translation.tr(String(root.chosen.label ?? "")) : root.placeholder
            color: !root.enabled ? Lattice.textDisabled : root.chosen ? Lattice.text : Lattice.textTertiary
        }
    }
    LIcon {
        id: chevron
        anchors.right: parent.right
        anchors.rightMargin: Lattice.space4
        anchors.verticalCenter: parent.verticalCenter
        name: "chevron-down"
        size: Lattice.s(12)
        color: root.enabled ? Lattice.textSecondary : Lattice.textDisabled
        transform: Translate { y: pointer.held ? Lattice.space1 : 0 }
    }
    LPointer {
        id: pointer
        anchors.fill: parent
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.show()
    }
    LFocusRing { round: Lattice.radiusControl }

    LMenu {
        id: menu
        width: Math.max(root.width, implicitWidth)
        rows: root.options.map(option => ({ label: Translation.tr(String(option.label ?? "")), icon: option.icon ?? "", checked: option.value === root.current, value: option.value }))
        onChosen: row => root.picked(row.value)
    }
}
