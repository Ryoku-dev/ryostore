pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.shared.background.widgets

// What a desktop widget wears while the desktop is arranged under Material (the family's part `widgetOutfit`): under
// the pointer an outline and its name; chosen, a primary ring and a floating toolbar (its name, its size, its controls,
// the lock, back on the shelf). The edit window (MaterialEditDesk) draws it over the card at true size (`overlay`),
// where the neighbours can't take its clicks; the one in the card then keeps only the lifted shadow.
Item {
    id: root

    property Item widget: null
    property bool hostedElsewhere: false
    property bool overlay: false
    // The overlay's room on screen: the toolbar and the name stay inside it.
    property rect room: Qt.rect(0, 0, 1920, 1080)
    property real toolbarTopReserve: 0
    anchors.fill: root.overlay ? undefined : parent
    readonly property bool dressed: root.overlay || !root.hostedElsewhere
    // Where the toolbar and the grips take the pointer, in the edit window's pixels (its input mask). A mask made from
    // the items themselves went stale: a Region re-reads its item on the item's own x, y and size, and a moved widget
    // moves only their parent.
    function hitOf(item: Item, live: bool): rect {
        return live ? Qt.rect(root.leftNow + item.x, root.topNow + item.y, item.width, item.height) : Qt.rect(0, 0, 0, 0)
    }
    readonly property rect keysRect: root.hitOf(bar, bar.visible && bar.enabled)
    readonly property rect rightGripRect: root.hitOf(rightGrip, root.grips)
    readonly property rect bottomGripRect: root.hitOf(bottomGrip, root.grips)

    readonly property bool selected: root.widget?.editSelected ?? false
    readonly property bool hovered: (root.widget?.editHovered ?? false) && !root.selected
    readonly property bool carried: root.widget?.isDragging ?? false
    readonly property bool locked: root.widget?.locked ?? false
    readonly property var card: DesktopEditStage.cardFor(root.widget?.outputName ?? "", root.widget?.scaledScreenWidth ?? 0,
        root.widget?.scaledScreenHeight ?? 0)
    // In the card everything is drawn 1/s so it reads at true size; over it, it already is.
    readonly property real hair: root.overlay ? 1 : 1 / Math.max(0.2, root.card.s)
    readonly property real gap: 5 * root.hair
    readonly property real cardRadius: Math.round((root.widget?.widgetCardRadius ?? Appearance.rounding.normal) * (root.widget?.scaleFactor ?? 1))
        * (root.overlay ? root.card.s : 1)
    readonly property string name: {
        const key = String(root.widget?.configEntryName ?? "")
        if (DesktopWidgetRegistry.has(key)) return Translation.tr(DesktopWidgetRegistry.nameOf(key))
        const words = key.split(".").pop().replace(/([A-Z])/g, " $1").toLowerCase().trim()
        return words.charAt(0).toUpperCase() + words.slice(1)
    }
    readonly property var sizes: root.widget?.sizeChoices ?? []
    readonly property string size: root.widget?.sizeClass ?? ""

    property real lit: root.dressed ? (root.selected ? 1 : root.hovered ? 0.7 : 0) : 0
    Behavior on lit { NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Easing.OutCubic } }
    Rectangle {
        visible: root.lit > 0.01
        anchors.fill: parent
        anchors.margins: -root.gap
        radius: root.cardRadius + root.gap
        color: "transparent"
        border.width: (root.selected ? 2.5 : 1.5) * root.hair
        border.color: root.locked ? Appearance.colors.colError
            : root.selected ? Appearance.colors.colPrimary : Appearance.colors.colOutline
        opacity: root.lit
        antialiasing: true
    }

    // Free size (10-25): the right and bottom edges take any size, S, M or L puts the class back. Drawn in the edit
    // window, where the card's neighbours and the deselect area can't take the press.
    readonly property bool grips: root.overlay && root.selected && !root.locked && !root.carried && (root.widget?.sized ?? false) && (root.widget?.freeAllowed ?? false)
    // The grip's whole box takes the press (it is the edit window's input region); the pill is what shows.
    component EdgeGrip: Item {
        id: grip
        property bool horizontal: true
        visible: root.grips
        width: grip.horizontal ? 20 : 48
        height: grip.horizontal ? 48 : 20
        x: grip.horizontal ? root.width + root.gap - width / 2 : (root.width - width) / 2
        y: grip.horizontal ? (root.height - height) / 2 : root.height + root.gap - height / 2
        Rectangle {
            anchors.centerIn: parent
            width: grip.horizontal ? 6 : 32
            height: grip.horizontal ? 32 : 6
            radius: 3
            color: gripArea.containsMouse || gripArea.pressed ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer0
            border.width: 1
            border.color: Appearance.colors.colLayer0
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
                const k = Math.max(0.2, root.card.s)
                root.widget.previewFreeSize(grip.horizontal ? gripArea.startWidth + (p.x - gripArea.at.x) / k : gripArea.startWidth,
                    grip.horizontal ? gripArea.startHeight : gripArea.startHeight + (p.y - gripArea.at.y) / k)
            }
            onReleased: root.widget.commitFreeSize()
            onCanceled: root.widget.cancelFreeSize()
        }
    }
    EdgeGrip { id: rightGrip; horizontal: true }
    EdgeGrip { id: bottomGrip; horizontal: false }

    RectangularShadow {
        z: -1
        visible: root.carried && !root.overlay && (root.widget?.platedNow ?? false)
        y: 12 * root.hair
        width: root.width
        height: root.height
        radius: root.cardRadius
        blur: 32 * root.hair
        spread: -4 * root.hair
        color: ColorUtils.applyAlpha(Appearance.colors.colShadow, 0.55)
    }

    // ── Room round the widget, in this item's pixels ──
    readonly property real topNow: root.overlay ? (root.parent?.y ?? 0) + root.y : (root.widget?.y ?? 0)
    readonly property real leftNow: root.overlay ? (root.parent?.x ?? 0) + root.x : (root.widget?.x ?? 0)
    readonly property real safeTop: root.widget?.placement.zoneTop ?? 0
    readonly property real safeBottom: root.widget?.placement.zoneBottom ?? (root.widget?.scaledScreenHeight ?? 1080)
    readonly property real safeLeft: root.widget?.placement.zoneLeft ?? 0
    readonly property real safeRight: root.widget?.placement.zoneRight ?? (root.widget?.scaledScreenWidth ?? 1920)
    readonly property real roomTop: root.overlay ? Math.max(root.room.y, root.card.y + root.safeTop * root.card.s) : root.safeTop
    readonly property real roomBottom: root.overlay ? Math.min(root.room.y + root.room.height, root.card.y + root.safeBottom * root.card.s)
        : root.safeBottom
    readonly property real roomLeft: root.overlay ? Math.max(root.room.x, root.card.x + root.safeLeft * root.card.s) : root.safeLeft
    readonly property real roomRight: root.overlay ? Math.min(root.room.x + root.room.width, root.card.x + root.safeRight * root.card.s)
        : root.safeRight
    function inside(x: real, w: real): real {
        return Math.max(root.roomLeft + 2 * root.gap, Math.min(root.roomRight - 2 * root.gap - w, x))
    }
    readonly property real barHeight: bar.height * root.hair
    readonly property real barWidth: bar.width * root.hair
    // Only the chosen outfit needs the other widgets' geometry. DesktopArrange
    // already owns it, in desktop pixels; project it into the edit card once
    // per placement, without moving any widget or changing its saved layout.
    readonly property Item neighbourSource: root.dressed && root.selected && !root.carried ? root.widget : null
    property var neighbours: []
    function refreshNeighbours(): void {
        const widget = root.neighbourSource
        root.neighbours = widget ? DesktopArrange.othersOf(widget.outputName, widget.editInstanceKey, widget.stack?.id ?? "") : []
    }
    onNeighbourSourceChanged: root.refreshNeighbours()
    Component.onCompleted: root.refreshNeighbours()
    Connections {
        target: root.neighbourSource ? DesktopArrange : null
        function onMoved(output: string, key: string): void {
            const widget = root.neighbourSource
            if (widget && output === widget.outputName && key !== widget.editInstanceKey)
                root.refreshNeighbours()
        }
    }

    function placeBar(): var {
        const w = root.barWidth, h = root.barHeight, gap = 2 * root.gap
        const preferred = root.inside(root.leftNow + (root.width - w) / 2, w)
        const above = root.topNow - h - gap
        const below = root.topNow + root.height + gap
        const inside = Math.max(root.roomTop, Math.min(root.roomBottom - h, root.topNow + gap))
        const positions = []
        if (above >= root.roomTop) positions.push({ side: "above", y: above })
        if (below + h <= root.roomBottom) positions.push({ side: "below", y: below })
        const left = root.leftNow - w - gap, right = root.leftNow + root.width + gap
        if (left >= root.roomLeft + gap) positions.push({ side: "left", x: left })
        if (right + w <= root.roomRight - gap) positions.push({ side: "right", x: right })
        // The reduced desktop can leave free space outside its card. Use it
        // before obscuring the chosen widget or a shell body in a crowded card.
        const projected = root.overlay && root.card.p > 0
        if (projected) {
            const overCard = root.card.y - h - gap
            if (overCard >= Math.max(root.room.y, root.toolbarTopReserve))
                positions.push({ side: "above", y: overCard })
        }
        positions.push({ side: "inside", y: inside })

        const s = root.overlay ? root.card.s : 1
        const ox = root.overlay ? root.card.x : 0, oy = root.overlay ? root.card.y : 0
        const bodies = projected && root.neighbourSource ? DesktopArrange.bodiesOf(root.neighbourSource.outputName) : []
        const boxes = root.neighbours.concat(bodies).map(r => ({ x: ox + r.x * s, y: oy + r.y * s, w: r.w * s, h: r.h * s }))
        let best = null
        let bestOverlap = Infinity
        for (const position of positions) {
            const horizontal = position.y !== undefined
            const fixed = horizontal ? position.y : position.x
            const size = horizontal ? w : h
            const anchor = horizontal ? root.leftNow : root.topNow
            const span = horizontal ? root.width : root.height
            const clamp = value => horizontal ? root.inside(value, w)
                : Math.max(root.roomTop, Math.min(root.roomBottom - h, value))
            const centre = clamp(anchor + (span - size) / 2)
            const blockers = boxes.filter(r => horizontal ? fixed < r.y + r.h && fixed + h > r.y
                : fixed < r.x + r.w && fixed + w > r.x)
            const choices = [centre]
            for (const r of blockers) {
                // Shift along this edge if a neighbouring widget leaves a gap.
                const start = horizontal ? r.x : r.y
                const extent = horizontal ? r.w : r.h
                for (const value of [clamp(start - size - root.gap), clamp(start + extent + root.gap)]) {
                    if (value < anchor + span && value + size > anchor)
                        choices.push(value)
                }
            }
            choices.sort((a, b) => Math.abs(a - centre) - Math.abs(b - centre))
            for (const value of choices) {
                const x = horizontal ? value : fixed, y = horizontal ? fixed : value
                const overlap = blockers.reduce((area, r) => area + Math.max(0, Math.min(x + w, r.x + r.w) - Math.max(x, r.x))
                    * Math.max(0, Math.min(y + h, r.y + r.h) - Math.max(y, r.y)), 0)
                if (overlap === 0) return { side: position.side, x: x, y: y }
                if (overlap < bestOverlap) {
                    bestOverlap = overlap
                    best = { side: position.side, x: x, y: y }
                }
            }
        }
        return best ?? { side: "inside", x: preferred, y: inside }
    }
    readonly property var barPlacement: root.placeBar()
    readonly property string barAt: root.barPlacement.side
    readonly property bool chipBelow: root.topNow + root.height + 2 * root.gap + chip.height * root.hair <= root.roomBottom

    // ── Its name, under the pointer ──
    Rectangle {
        id: chip
        readonly property bool shown: root.dressed && root.hovered && !root.carried
        property real show: chip.shown ? 1 : 0
        Behavior on show { NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Easing.OutCubic } }
        visible: chip.show > 0.01
        opacity: chip.show
        width: chipRow.implicitWidth + 20
        height: 26
        radius: Math.min(height / 2, Appearance.rounding.full)
        scale: root.hair * (0.92 + 0.08 * chip.show)
        transformOrigin: root.chipBelow ? Item.Top : Item.Bottom
        x: root.inside(root.leftNow + (root.width - chip.width * root.hair) / 2, chip.width * root.hair) - root.leftNow
            + (chip.width * root.hair - chip.width) / 2
        y: root.chipBelow ? root.height + 2 * root.gap : -2 * root.gap - chip.height
        color: Appearance.colors.colSecondaryContainer
        Row {
            id: chipRow
            anchors.centerIn: parent
            spacing: 6
            MaterialSymbol {
                anchors.verticalCenter: parent.verticalCenter
                text: root.locked ? "lock" : (root.widget?.identityGlyph ?? "widgets")
                iconSize: 14
                fill: 1
                color: Appearance.colors.colOnSecondaryContainer
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.name
                font.pixelSize: Appearance.font.pixelSize.smaller
                font.weight: Font.DemiBold
                color: Appearance.colors.colOnSecondaryContainer
            }
        }
    }

    // ── Chosen: a floating toolbar ──
    component Key: RippleButton {
        id: key
        property string glyph
        property bool selected: false
        property bool danger: false
        implicitWidth: 32
        implicitHeight: 32
        buttonRadius: key.selected ? Appearance.rounding.small : Appearance.rounding.full
        colBackground: key.selected ? Appearance.colors.colSecondaryContainer : "transparent"
        colBackgroundHover: key.selected ? Appearance.colors.colSecondaryContainerHover
            : key.danger ? ColorUtils.transparentize(Appearance.colors.colError, 0.84) : Appearance.colors.colLayer3Hover
        colRipple: key.selected ? Appearance.colors.colSecondaryContainerActive : Appearance.colors.colLayer3Active
        Behavior on buttonRadius { NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Easing.OutCubic } }
        contentItem: MaterialSymbol {
            anchors.centerIn: parent
            text: key.glyph
            iconSize: 18
            fill: key.selected ? 1 : 0
            color: key.selected ? Appearance.colors.colOnSecondaryContainer
                : key.danger && key.hovered ? Appearance.colors.colError : Appearance.colors.colOnLayer2
        }
    }
    property real rise: root.dressed && root.selected && !root.carried ? 1 : 0
    Behavior on rise { NumberAnimation { duration: Appearance.animation.elementMove.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animationCurves.expressiveFastSpatial } }
    Rectangle {
        id: bar
        visible: root.rise > 0.01
        enabled: root.selected
        opacity: Math.min(1, root.rise * 1.6)
        width: barRow.implicitWidth + 8
        height: 40
        radius: Math.min(height / 2, Appearance.rounding.full)
        color: Appearance.colors.colLayer2
        scale: root.hair * (0.86 + 0.14 * root.rise)
        transformOrigin: root.barAt === "below" ? Item.Top : Item.Bottom
        x: root.barPlacement.x - root.leftNow + (root.barWidth - bar.width) / 2
        y: root.barPlacement.y - root.topNow + (root.barAt === "below" ? -(1 - root.rise) * 10 * root.hair
            : root.barHeight - bar.height + (root.barAt === "above" ? (1 - root.rise) * 10 * root.hair : 0))
        StyledRectangularShadow { target: bar; z: -1 }
        // The press lands here, never on the widget or the card under it.
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        Row {
            id: barRow
            anchors.centerIn: parent
            spacing: 2
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: nameRow.implicitWidth + 20
                height: 32
                radius: Math.min(height / 2, Appearance.rounding.full)
                color: root.locked ? Appearance.colors.colErrorContainer : Appearance.colors.colSecondaryContainer
                Row {
                    id: nameRow
                    anchors.centerIn: parent
                    spacing: 6
                    MaterialSymbol {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.locked ? "lock" : (root.widget?.identityGlyph ?? "widgets")
                        iconSize: 16
                        fill: 1
                        color: root.locked ? Appearance.colors.colOnErrorContainer : Appearance.colors.colOnSecondaryContainer
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.name
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        font.weight: Font.DemiBold
                        color: root.locked ? Appearance.colors.colOnErrorContainer : Appearance.colors.colOnSecondaryContainer
                    }
                }
            }
            // S M L as one segmented track; the chosen size is a pill sliding inside it, every key the same size.
            Rectangle {
                id: sizeTrack
                readonly property var shown: ["small", "medium", "large"].filter(size => root.sizes.includes(size))
                readonly property int chosenIndex: Math.max(0, sizeTrack.shown.indexOf(root.size))
                readonly property real cell: 26
                anchors.verticalCenter: parent.verticalCenter
                visible: root.sizes.length > 1 && !root.locked
                width: sizeTrack.shown.length * sizeTrack.cell + 6
                height: 32
                radius: Math.min(height / 2, Appearance.rounding.full)
                color: Appearance.colors.colLayer3
                Rectangle {
                    x: 3 + sizeTrack.chosenIndex * sizeTrack.cell
                    y: 3
                    width: sizeTrack.cell
                    height: sizeTrack.height - 6
                    radius: Math.min(height / 2, Appearance.rounding.full)
                    color: Appearance.colors.colPrimary
                    Behavior on x { NumberAnimation { duration: Appearance.animation.elementMove.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animationCurves.expressiveFastSpatial } }
                }
                Row {
                    x: 3
                    y: 3
                    Repeater {
                        model: sizeTrack.shown
                        delegate: RippleButton {
                            id: sizeKey
                            required property string modelData
                            readonly property bool chosen: root.size === sizeKey.modelData
                            implicitWidth: sizeTrack.cell
                            implicitHeight: sizeTrack.height - 6
                            buttonRadius: Math.min(height / 2, Appearance.rounding.full)
                            colBackground: "transparent"
                            colBackgroundHover: sizeKey.chosen ? "transparent" : Appearance.colors.colLayer3Hover
                            colRipple: sizeKey.chosen ? Appearance.colors.colPrimaryActive : Appearance.colors.colLayer3Active
                            Accessible.name: root.widget?.sizeLabels?.[sizeKey.modelData] ?? sizeKey.modelData
                            // A free size (from the handles) goes back to the class even when it is the same one.
                            onClicked: if (!sizeKey.chosen || root.widget.freeSized) root.widget.commitSize(sizeKey.modelData)
                            contentItem: StyledText {
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                text: sizeKey.modelData.charAt(0).toUpperCase()
                                font.pixelSize: Appearance.font.pixelSize.smaller
                                font.weight: sizeKey.chosen ? Font.Bold : Font.Medium
                                color: sizeKey.chosen ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer3
                                Behavior on color { ColorAnimation { duration: Appearance.animation.elementMoveFast.duration } }
                            }
                        }
                    }
                }
            }
            Item { width: 2; height: 1 }
            Key {
                anchors.verticalCenter: parent.verticalCenter
                visible: !root.locked && (root.widget?.plateOffered ?? false)
                glyph: root.widget?.showBackground ? "layers" : "layers_clear"
                selected: root.widget?.showBackground ?? false
                Accessible.name: selected ? Translation.tr("Hide background") : Translation.tr("Show background")
                onClicked: root.widget.setPlate(!root.widget.showBackground)
            }
            Key {
                anchors.verticalCenter: parent.verticalCenter
                glyph: "tune"
                selected: (root.widget?.quickControlsOpen ?? false) && root.widget?.quickTab !== root.widget?._arrangeTab
                Accessible.name: Translation.tr("Edit")
                onClicked: selected ? root.widget.closeQuickControls() : root.widget.openQuickControls("widget")
            }
            Key {
                anchors.verticalCenter: parent.verticalCenter
                glyph: root.locked ? "lock" : "lock_open"
                selected: root.locked
                Accessible.name: root.locked ? Translation.tr("Unlock") : Translation.tr("Lock")
                onClicked: root.widget._setOutputValue("locked", !root.locked)
            }
            Key {
                anchors.verticalCenter: parent.verticalCenter
                visible: !root.locked
                glyph: "remove"
                danger: true
                Accessible.name: Translation.tr("Put back")
                onClicked: {
                    GlobalStates.clearDesktopWidgetSelection()
                    root.widget.takeAway()
                }
            }
        }
    }
}
