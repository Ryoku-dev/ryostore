pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.background.widgets
import inir.modules.waffle.looks

Item {
    id: root

    property Item widget: null
    property bool overlay: false
    property rect room: Qt.rect(0, 0, 1920, 1080)
    anchors.fill: root.overlay ? undefined : parent

    readonly property bool selected: root.widget?.editSelected ?? false
    readonly property bool hovered: (root.widget?.editHovered ?? false) && !root.selected
    readonly property bool carried: root.widget?.isDragging ?? false
    readonly property bool locked: root.widget?.locked ?? false
    readonly property var card: DesktopEditStage.cardFor(root.widget?.outputName ?? "", root.widget?.scaledScreenWidth ?? 0,
        root.widget?.scaledScreenHeight ?? 0)
    readonly property real k: root.overlay ? root.card.s : 1
    readonly property real gap: Lattice.space2
    readonly property real boxRadius: Math.max(Lattice.radiusSmall,
        Math.round((root.widget?.widgetCardRadius ?? Lattice.radiusCard) * (root.widget?.scaleFactor ?? 1)) * root.k)
    readonly property string name: {
        const key = String(root.widget?.configEntryName ?? "")
        if (DesktopWidgetRegistry.has(key)) return Translation.tr(DesktopWidgetRegistry.nameOf(key))
        const words = key.split(".").pop().replace(/([A-Z])/g, " $1").toLowerCase().trim()
        return words.charAt(0).toUpperCase() + words.slice(1)
    }
    readonly property string glyph: root.locked ? "lock" : (root.widget?.identityGlyph ?? "widgets")
    readonly property var sizes: ["small", "medium", "large"].filter(size => (root.widget?.sizeChoices ?? []).includes(size))

    RectangularShadow {
        z: -1
        visible: root.carried && !root.overlay && (root.widget?.platedNow ?? false)
        y: Lattice.s(8) / Math.max(0.2, root.card.s)
        width: root.width
        height: root.height
        radius: root.boxRadius
        blur: Lattice.s(28) / Math.max(0.2, root.card.s)
        spread: -Lattice.s(4) / Math.max(0.2, root.card.s)
        color: Lattice.shadow
    }

    property real lit: root.overlay ? (root.selected ? 1 : root.hovered ? 0.6 : 0) : 0
    Behavior on lit { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.OutCubic } }
    Rectangle {
        visible: root.lit > 0.01
        anchors.fill: parent
        anchors.margins: -root.gap
        radius: root.boxRadius + root.gap
        color: root.selected ? Lattice.selected : Lattice.subtleHover
        opacity: root.lit
    }
    Rectangle {
        visible: root.overlay && root.selected && !root.carried
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height + root.gap + Lattice.space1
        width: Lattice.s(32)
        height: Lattice.s(3)
        radius: height / 2
        color: root.locked ? Lattice.strong : Lattice.accent
    }

    readonly property bool grips: root.overlay && root.selected && !root.locked && !root.carried
        && (root.widget?.sized ?? false) && (root.widget?.freeAllowed ?? false)
    component EdgeGrip: Item {
        id: grip
        property bool horizontal: true
        visible: root.grips
        width: grip.horizontal ? Lattice.s(20) : Lattice.s(48)
        height: grip.horizontal ? Lattice.s(48) : Lattice.s(20)
        x: grip.horizontal ? root.width + root.gap - width / 2 : (root.width - width) / 2
        y: grip.horizontal ? (root.height - height) / 2 : root.height + root.gap - height / 2
        Rectangle {
            anchors.centerIn: parent
            width: grip.horizontal ? Lattice.s(6) : Lattice.s(32)
            height: grip.horizontal ? Lattice.s(32) : Lattice.s(6)
            radius: Math.min(width, height) / 2
            color: gripArea.containsMouse || gripArea.pressed ? Lattice.accent : Lattice.text
            border.width: 1
            border.color: Lattice.sheet
        }
        MouseArea {
            id: gripArea
            anchors.fill: parent
            hoverEnabled: true
            preventStealing: true
            cursorShape: grip.horizontal ? Qt.SizeHorCursor : Qt.SizeVerCursor
            property point at
            property real startWidth: 0
            property real startHeight: 0
            onPressed: mouse => {
                gripArea.at = gripArea.mapToItem(null, mouse.x, mouse.y)
                gripArea.startWidth = root.widget.width
                gripArea.startHeight = root.widget.height
                root.widget.beginFreeSize()
            }
            onPositionChanged: mouse => {
                if (!gripArea.pressed) return
                const p = gripArea.mapToItem(null, mouse.x, mouse.y)
                const s = Math.max(0.2, root.card.s)
                root.widget.previewFreeSize(grip.horizontal ? gripArea.startWidth + (p.x - gripArea.at.x) / s : gripArea.startWidth,
                    grip.horizontal ? gripArea.startHeight : gripArea.startHeight + (p.y - gripArea.at.y) / s)
            }
            onReleased: root.widget.commitFreeSize()
            onCanceled: root.widget.cancelFreeSize()
        }
    }
    EdgeGrip { horizontal: true }
    EdgeGrip { horizontal: false }

    readonly property real topNow: (root.parent?.y ?? 0) + root.y
    readonly property real leftNow: (root.parent?.x ?? 0) + root.x
    readonly property real roomTop: Math.max(root.room.y, root.card.y + (root.widget?.placement.zoneTop ?? 0) * root.card.s)
    readonly property real roomBottom: Math.min(root.room.y + root.room.height,
        root.card.y + (root.widget?.placement.zoneBottom ?? (root.widget?.scaledScreenHeight ?? 1080)) * root.card.s)
    readonly property real roomLeft: Math.max(root.room.x, root.card.x + (root.widget?.placement.zoneLeft ?? 0) * root.card.s)
    readonly property real roomRight: Math.min(root.room.x + root.room.width,
        root.card.x + (root.widget?.placement.zoneRight ?? (root.widget?.scaledScreenWidth ?? 1920)) * root.card.s)
    function inside(x: real, w: real): real {
        return Math.max(root.roomLeft + Lattice.space3, Math.min(root.roomRight - Lattice.space3 - w, x))
    }
    readonly property real reach: root.gap + Lattice.space4
    readonly property string barAt: root.topNow - bar.height - root.reach >= root.roomTop ? "above"
        : root.topNow + root.height + root.reach + bar.height <= root.roomBottom ? "below" : "inside"
    readonly property bool chipBelow: root.topNow - chip.height - root.reach < root.roomTop

    LSurface {
        id: chip
        readonly property bool shown: root.overlay && root.hovered && !root.carried
        property real show: chip.shown ? 1 : 0
        Behavior on show { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.OutCubic } }
        visible: chip.show > 0.01
        opacity: chip.show
        level: "flyout"
        blurred: false
        elevation: 12
        radius: Lattice.radiusControl
        color: Lattice.neutral(Lattice.dark ? 0.17 : 0.985, 1)
        width: chipRow.implicitWidth + Lattice.space4 * 2
        height: Lattice.s(28)
        x: Math.round(root.inside(root.leftNow + (root.width - width) / 2, width) - root.leftNow)
        y: Math.round(root.chipBelow ? root.height + root.reach - (1 - chip.show) * Lattice.space2
            : -root.reach - height + (1 - chip.show) * Lattice.space2)
        Row {
            id: chipRow
            anchors.centerIn: parent
            spacing: Lattice.space3
            LGlyph {
                anchors.verticalCenter: parent.verticalCenter
                text: root.glyph
                filled: true
                color: Lattice.textSecondary
            }
            LText {
                anchors.verticalCenter: parent.verticalCenter
                kind: "caption"
                strong: true
                text: root.name
            }
        }
    }

    property real rise: root.overlay && root.selected && !root.carried ? 1 : 0
    Behavior on rise { NumberAnimation { duration: Lattice.calm; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.decelerate } }
    LSurface {
        id: bar
        visible: root.rise > 0.01
        enabled: root.selected
        opacity: root.rise
        level: "flyout"
        blurred: false
        radius: Lattice.radiusCard
        elevation: 16
        width: keys.implicitWidth + Lattice.space2 * 2
        height: Lattice.controlHeight + Lattice.space2 * 2
        x: Math.round(root.inside(root.leftNow + (root.width - width) / 2, width) - root.leftNow)
        y: Math.round(root.barAt === "above" ? -root.reach - height + (1 - root.rise) * Lattice.space4
            : root.barAt === "below" ? root.height + root.reach - (1 - root.rise) * Lattice.space4
            : root.reach)

        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        Row {
            id: keys
            anchors.centerIn: parent
            spacing: Lattice.space1
            Row {
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: Lattice.space3
                rightPadding: Lattice.space3
                spacing: Lattice.space3
                LGlyph {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.glyph
                    filled: true
                    color: root.locked ? Lattice.textSecondary : Lattice.accent
                }
                LText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, Lattice.s(180))
                    strong: true
                    text: root.name
                }
            }
            LDivider {
                anchors.verticalCenter: parent.verticalCenter
                vertical: true
                visible: sizeKeys.visible || plateKey.visible
            }
            Item {
                width: Lattice.space1
                height: 1
                visible: sizeKeys.visible
            }
            LSegmented {
                id: sizeKeys
                anchors.verticalCenter: parent.verticalCenter
                visible: root.sizes.length > 1 && !root.locked
                width: root.sizes.length * Lattice.s(32) + sizeKeys.inset * 2
                options: root.sizes.map(size => ({ value: size, label: size.charAt(0).toUpperCase() }))
                current: root.widget?.freeSized ? "" : (root.widget?.sizeClass ?? "")
                accessibleName: Translation.tr("Size")
                onPicked: value => root.widget.commitSize(value)
            }
            Item {
                width: Lattice.space1
                height: 1
                visible: sizeKeys.visible
            }
            LButton {
                id: plateKey
                anchors.verticalCenter: parent.verticalCenter
                kind: "subtle"
                visible: !root.locked && (root.widget?.plateOffered ?? false)
                icon: "layer"
                checkable: true
                checked: root.widget?.showBackground ?? false
                tip: checked ? Translation.tr("Hide background") : Translation.tr("Show background")
                onClicked: root.widget.setPlate(!root.widget.showBackground)
            }
            LButton {
                anchors.verticalCenter: parent.verticalCenter
                kind: "subtle"
                icon: "options"
                checkable: true
                checked: (root.widget?.quickControlsOpen ?? false) && root.widget?.quickTab !== root.widget?._arrangeTab
                tip: Translation.tr("Edit")
                onClicked: checked ? root.widget.closeQuickControls() : root.widget.openQuickControls("widget")
            }
            LButton {
                anchors.verticalCenter: parent.verticalCenter
                kind: "subtle"
                icon: root.locked ? "lock-closed" : "lock-open"
                checkable: true
                checked: root.locked
                tip: root.locked ? Translation.tr("Unlock") : Translation.tr("Lock")
                onClicked: root.widget._setOutputValue("locked", !root.locked)
            }
            LButton {
                anchors.verticalCenter: parent.verticalCenter
                kind: "subtle"
                visible: !root.locked
                icon: "subtract-circle"
                tip: Translation.tr("Put back")
                onClicked: {
                    GlobalStates.clearDesktopWidgetSelection()
                    root.widget.takeAway()
                }
            }
        }
    }
}
