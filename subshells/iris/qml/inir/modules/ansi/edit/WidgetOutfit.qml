pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.shared.background.widgets
import inir.modules.ansi.style

// What a desktop widget wears while the desktop is arranged: under the pointer its corners and its name; chosen, its
// corners lit and a pane of keys (its size, where on the screen it stands, its ground, its options, the lock, away). The
// desk draws it over the card at true size (`overlay`); the one on the card itself draws nothing.
Item {
    id: root

    property Item widget: null
    property bool hostedElsewhere: false
    property bool overlay: false
    property rect room: Qt.rect(0, 0, 1920, 1080)
    anchors.fill: root.overlay ? undefined : parent

    readonly property bool dressed: root.overlay || !root.hostedElsewhere
    readonly property bool selected: root.widget?.editSelected ?? false
    readonly property bool hovered: (root.widget?.editHovered ?? false) && !root.selected
    readonly property bool carried: root.widget?.isDragging ?? false
    readonly property bool locked: root.widget?.locked ?? false
    readonly property var card: DesktopEditStage.cardFor(root.widget?.outputName ?? "", root.widget?.scaledScreenWidth ?? 0, root.widget?.scaledScreenHeight ?? 0)
    readonly property real k: Math.max(0.2, root.card.s)
    readonly property color tone: root.locked ? Tui.red : root.selected ? Tui.accent : Tui.fg
    readonly property string name: {
        const key = String(root.widget?.configEntryName ?? "")
        return DesktopWidgetRegistry.has(key) ? Translation.tr(DesktopWidgetRegistry.nameOf(key)) : String(root.widget?.displayName ?? key)
    }
    readonly property var sizes: ["small", "medium", "large"].filter(size => (root.widget?.sizeChoices ?? []).includes(size))

    // Rectangles of the window that take the pointer.
    function hitOf(item: Item, live: bool): rect {
        return live && item ? Qt.rect((root.parent?.x ?? 0) + root.x + item.x, (root.parent?.y ?? 0) + root.y + item.y, item.width, item.height) : Qt.rect(0, 0, 0, 0)
    }
    readonly property rect keysRect: root.hitOf(keys.item, keys.item?.visible === true)
    readonly property rect rightGripRect: root.hitOf(rightGrip.item, root.grips)
    readonly property rect bottomGripRect: root.hitOf(bottomGrip.item, root.grips)

    // ── Its corners ─────────────────────────────────────────────────────
    readonly property int reach: Math.round(Tui.cw * 0.75)
    Repeater {
        model: root.dressed && root.overlay && (root.selected || root.hovered) ? 4 : 0
        Item {
            id: corner
            required property int index
            readonly property bool low: corner.index > 1
            readonly property bool far: corner.index % 2 === 1
            readonly property int thick: root.selected ? 2 : 1
            width: Tui.cw * 2
            height: Tui.ch
            x: corner.far ? root.width + root.reach - width : -root.reach
            y: corner.low ? root.height + root.reach - height : -root.reach
            Rectangle { width: parent.width; height: corner.thick; y: corner.low ? parent.height - height : 0; color: root.tone }
            Rectangle { height: parent.height; width: corner.thick; x: corner.far ? parent.width - width : 0; color: root.tone }
        }
    }

    // ── Its edges, for any size ─────────────────────────────────────────
    readonly property bool grips: root.overlay && root.selected && !root.locked && !root.carried && (root.widget?.sized ?? false) && (root.widget?.freeAllowed ?? false)
    component Grip: MouseArea {
        id: grip
        property bool across: true
        property point from
        property size was
        width: grip.across ? Tui.cw * 2 : Tui.cw * 6
        height: grip.across ? Tui.ch * 3 : Tui.ch
        x: grip.across ? root.width + root.reach - width / 2 : (root.width - width) / 2
        y: grip.across ? (root.height - height) / 2 : root.height + root.reach - height / 2
        hoverEnabled: true
        preventStealing: true
        cursorShape: grip.across ? Qt.SizeHorCursor : Qt.SizeVerCursor
        Accessible.role: Accessible.Grip
        Accessible.name: grip.across ? Translation.tr("Width") : Translation.tr("Height")
        onPressed: mouse => {
            grip.from = grip.mapToItem(null, mouse.x, mouse.y)
            grip.was = Qt.size(root.widget.width, root.widget.height)
            root.widget.beginFreeSize()
        }
        onPositionChanged: mouse => {
            if (!grip.pressed) return
            const at = grip.mapToItem(null, mouse.x, mouse.y)
            root.widget.previewFreeSize(grip.across ? grip.was.width + (at.x - grip.from.x) / root.k : grip.was.width, grip.across ? grip.was.height : grip.was.height + (at.y - grip.from.y) / root.k)
        }
        onReleased: root.widget.commitFreeSize()
        onCanceled: root.widget.cancelFreeSize()
        Rectangle {
            anchors.centerIn: parent
            width: grip.across ? Math.round(Tui.cw / 2) : Tui.cw * 4
            height: grip.across ? Tui.ch * 2 : Math.round(Tui.cw / 2)
            color: grip.containsMouse || grip.pressed ? Tui.accent : Tui.fg
        }
    }
    Loader { id: rightGrip; active: root.grips; sourceComponent: Grip {} }
    Loader { id: bottomGrip; active: root.grips; sourceComponent: Grip { across: false } }

    // ── Where there is room for its keys ────────────────────────────────
    readonly property real above: (root.parent?.y ?? 0) + root.y - root.room.y
    readonly property real below: root.room.y + root.room.height - (root.parent?.y ?? 0) - root.y - root.height
    function inside(width: real): real {
        const left = (root.parent?.x ?? 0) + root.x
        return Math.round(Math.max(root.room.x + Tui.cw, Math.min(root.room.x + root.room.width - Tui.cw - width, left + (root.width - width) / 2)) - left)
    }

    Loader {
        id: chip
        active: root.overlay && root.hovered && !root.carried
        x: root.inside(width)
        y: root.above > Tui.ch * 2 ? -root.reach - Tui.ch - 2 : root.height + root.reach + 2
        sourceComponent: Rectangle {
            width: Math.ceil(called.implicitWidth / Tui.cw + 2) * Tui.cw
            height: Tui.ch
            color: root.locked ? Tui.red : Tui.fg
            TText { id: called; x: Tui.cw; label: true; say: root.name; color: Tui.inkOn(parent.color); font.bold: true }
        }
    }

    // One of nine places of the screen, a margin in; the drop plan keeps it clear of the lines, as a drag would.
    function placeAt(col: int, row: int): void {
        const w = root.widget
        if (!w || w.screenWidth <= 0 || w.screenHeight <= 0) return
        const along = (room, size, i) => i === 0 ? 24 : i === 1 ? (room - size) / 2 : room - size - 24
        const plan = w._planDrop(along(w.screenWidth, w.width, col), along(w.screenHeight, w.height, row))
        w._setOutputValues({ x: plan.x, y: plan.y, placementStrategy: "free" })
    }
    readonly property int spot: {
        const w = root.widget
        if (!w || w.screenWidth <= 0 || w.screenHeight <= 0) return -1
        const third = (at, size, room) => Tui.clamp(Math.floor((at + size / 2) / room * 3), 0, 2)
        return third(w.y, w.height, w.screenHeight) * 3 + third(w.x, w.width, w.screenWidth)
    }
    readonly property var spots: [Translation.tr("Top left"), Translation.tr("Top"), Translation.tr("Top right"), Translation.tr("Left"), Translation.tr("Centre"),
        Translation.tr("Right"), Translation.tr("Bottom left"), Translation.tr("Bottom"), Translation.tr("Bottom right")]

    // ── Chosen: its keys ────────────────────────────────────────────────
    Loader {
        id: keys
        active: root.overlay && root.selected && !root.carried
        sourceComponent: TFrame {
            id: pane
            ground: true
            groundColor: Qt.alpha(Tui.bg, Math.max(0.94, Tui.opacity))
            kind: Tui.frame === "none" ? "light" : Tui.frame
            focused: true
            tone: root.tone
            titleTone: root.tone
            title: root.name
            status: root.locked ? Translation.tr("Locked") : ""
            readonly property int wide: Math.max(sizes.visible ? sizes.implicitWidth : 0, deeds.implicitWidth, Tui.cw * (root.name.length + 6)) + (pad.visible ? pad.width + Tui.cw * 2 : 0)
            width: Math.ceil(pane.wide / Tui.cw) * Tui.cw + pane.insetX * 2
            height: Tui.ch * (sizes.visible || pad.visible ? 4 : 3)
            x: root.inside(width)
            y: root.above >= height + root.reach + Tui.ch / 2 ? -root.reach - Math.round(Tui.ch / 3) - height
                : root.below >= height + root.reach + Tui.ch / 2 ? root.height + root.reach + Math.round(Tui.ch / 3) : root.reach
            MouseArea { parent: pane; anchors.fill: parent; z: -1; acceptedButtons: Qt.AllButtons }
            TSegmented {
                id: sizes
                visible: root.sizes.length > 1 && !root.locked
                focusable: false
                options: root.sizes.map(size => ({ value: size, label: root.widget?.sizeLabels?.[size] ?? size }))
                current: root.widget?.freeSized ? "" : root.widget?.sizeClass
                accessibleName: Translation.tr("Size")
                onPicked: value => root.widget.commitSize(value)
            }
            Row {
                id: deeds
                y: sizes.visible || pad.visible ? Tui.ch : 0
                TCheck {
                    visible: !root.locked && (root.widget?.plateOffered ?? false)
                    held: root.widget?.showBackground ?? false
                    words: Translation.tr("Background")
                    onClicked: root.widget.setPlate(!held)
                }
                TCheck { held: root.locked; words: Translation.tr("Lock"); onClicked: root.widget._setOutputValue("locked", !root.locked) }
                TButton {
                    plain: true
                    focusable: false
                    label: Translation.tr("Options")
                    on: root.widget?.quickControlsOpen ?? false
                    onClicked: on ? root.widget.closeQuickControls() : root.widget.openQuickControls("widget")
                }
                TButton {
                    visible: !root.locked
                    plain: true
                    focusable: false
                    danger: true
                    label: "x"
                    name: Translation.tr("Put back")
                    onClicked: { GlobalStates.clearDesktopWidgetSelection(); root.widget.takeAway() }
                }
            }
            // The screen in nine: where it stands is the one filled.
            Grid {
                id: pad
                visible: !root.locked
                anchors.right: parent.right
                columns: 3
                Repeater {
                    model: root.spots
                    THand {
                        id: spot
                        required property string modelData
                        required property int index
                        width: Tui.cw * 2
                        height: Math.floor(Tui.ch * 2 / 3)
                        Accessible.role: Accessible.Button
                        Accessible.name: spot.modelData
                        onClicked: root.placeAt(spot.index % 3, Math.floor(spot.index / 3))
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 1
                            color: root.spot === spot.index ? Tui.accent : spot.over ? Tui.soft : Tui.track
                        }
                    }
                }
            }
        }
    }
}
