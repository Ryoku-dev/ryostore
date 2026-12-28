pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style

// A column of cards the person arranges where they stand: each card at its own height, and while `arranging` a card is
// dragged to its place (or moved with Alt and the arrows), taken off by its corner, or changed by its own key. The cards
// are the holder's: it gives the order and the component, and writes what the person decided.
//   order            the ids shown, top to bottom
//   card             the component of one card; it reads `piece` (its id) and `arranging`
//   nameOf(id)       what the card is called, for a screen reader
//   optionOf(id)     { glyph, name, run } for a card with a second form, or null
Item {
    id: root

    property var order: []
    property Component card
    property bool arranging: false
    property var nameOf: id => id
    property var optionOf: id => null
    property real d: IrisStyle.density
    property real gap: Math.round(12 * root.d)
    property real radius: IrisStyle.radiusCard
    // The corner keys: the ink's own colour with the ground's on it, so they read over any card.
    property color keyFace: IrisStyle.text
    property color keyInk: IrisStyle.surfaceOpaque
    signal arranged(var order)

    readonly property var pieces: Array.from(root.order ?? [], String)
    property var heights: ({})
    property string held: ""
    property int heldTo: -1
    // The card the keys are on: a move or a removal rebuilds the order and the focus comes back to it.
    property string keyed: ""
    // The order as it would be let go now.
    readonly property var preview: {
        const from = root.pieces.indexOf(root.held)
        if (from < 0 || root.heldTo < 0) return root.pieces
        const next = root.pieces.filter(id => id !== root.held)
        next.splice(root.heldTo, 0, root.held)
        return next
    }
    // A card with nothing to say takes no room, nor the gap after it.
    readonly property var places: {
        const out = ({})
        let y = 0
        for (const id of root.preview) {
            const tall = root.heights[id] ?? 0
            out[id] = y
            if (tall > 0) y += tall + root.gap
        }
        out[""] = Math.max(0, y - root.gap)
        return out
    }
    implicitHeight: root.places[""]

    function measured(id: string, tall: real): void {
        if (root.heights[id] === tall) return
        root.heights = Object.assign({}, root.heights, { [id]: tall })
    }
    function slotOf(id: string): Item {
        for (let i = 0; i < slots.count; i++) if (slots.itemAt(i)?.modelData === id) return slots.itemAt(i)
        return null
    }
    function refocus(id: string): void {
        root.keyed = id
        Qt.callLater(() => root.slotOf(root.keyed)?.forceActiveFocus(Qt.TabFocusReason))
    }
    function move(id: string, to: int): void {
        const from = root.pieces.indexOf(id)
        if (from < 0 || to < 0 || to >= root.pieces.length || to === from) return
        const next = root.pieces.filter(other => other !== id)
        next.splice(to, 0, id)
        root.arranged(next)
    }
    function remove(id: string): void {
        const at = root.pieces.indexOf(id)
        const next = root.pieces.filter(other => other !== id)
        const keys = root.keyed === id
        root.arranged(next)
        if (keys) root.refocus(next[Math.min(at, next.length - 1)] ?? "")
    }
    // Where the held card would land: past every card whose middle its own middle has crossed.
    function aim(middle: real): void {
        const others = root.pieces.filter(id => id !== root.held)
        let y = 0, to = 0
        for (const id of others) {
            const tall = root.heights[id] ?? 0
            if (middle < y + tall / 2) break
            y += tall + root.gap
            to++
        }
        root.heldTo = to
    }
    onArrangingChanged: if (!root.arranging) { root.held = ""; root.heldTo = -1; root.keyed = "" }

    component CornerKey: Rectangle {
        id: key
        property string glyph: ""
        property string name: ""
        signal pressed()
        width: Math.round(24 * root.d)
        height: width
        radius: IrisStyle.capsule(width)
        color: keyArea.containsMouse || key.activeFocus ? IrisStyle.accent : root.keyFace
        activeFocusOnTab: visible
        Accessible.role: Accessible.Button
        Accessible.name: key.name
        Accessible.onPressAction: key.pressed()
        Keys.onReturnPressed: key.pressed()
        Keys.onSpacePressed: key.pressed()
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
        MaterialSymbol {
            anchors.centerIn: parent
            text: key.glyph
            iconSize: Math.round(16 * root.d)
            color: keyArea.containsMouse || key.activeFocus ? IrisStyle.onTintFor(IrisStyle.accent) : root.keyInk
        }
        MouseArea {
            id: keyArea
            anchors.fill: parent
            anchors.margins: -Math.round(5 * root.d)
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: key.pressed()
        }
    }

    Repeater {
        id: slots
        model: ScriptModel { values: root.pieces }
        delegate: Item {
            id: slot
            required property string modelData
            required property int index
            readonly property bool lifted: root.held === slot.modelData
            readonly property var option: root.arranging ? root.optionOf(slot.modelData) : null
            readonly property real tall: Math.round(face.item?.implicitHeight ?? 0)
            property bool settled: false
            property real dragY: 0
            onTallChanged: root.measured(slot.modelData, slot.tall)
            Component.onCompleted: {
                root.measured(slot.modelData, slot.tall)
                Qt.callLater(() => slot.settled = true)
            }

            width: root.width
            height: slot.tall
            visible: slot.tall > 0
            y: slot.lifted ? slot.dragY : root.places[slot.modelData] ?? 0
            z: slot.lifted ? 2 : 1
            Behavior on y {
                enabled: slot.settled && root.arranging && !slot.lifted && IrisStyle.motionEnabled
                NumberAnimation { duration: 220; easing.type: IrisStyle.feedbackEasing }
            }

            activeFocusOnTab: activeFocus || root.arranging
            Accessible.role: root.arranging ? Accessible.ListItem : Accessible.Grouping
            Accessible.name: String(root.nameOf(slot.modelData))
            onActiveFocusChanged: if (slot.activeFocus) root.keyed = slot.modelData
            Keys.enabled: root.arranging
            Keys.onPressed: event => {
                const step = event.key === Qt.Key_Up ? -1 : event.key === Qt.Key_Down ? 1 : 0
                if (step !== 0 && (event.modifiers & Qt.AltModifier)) {
                    root.move(slot.modelData, slot.index + step)
                    root.refocus(slot.modelData)
                    event.accepted = true
                } else if (step !== 0) {
                    const next = root.pieces[slot.index + step]
                    if (next !== undefined) root.refocus(next)
                    event.accepted = true
                } else if (event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) {
                    root.remove(slot.modelData)
                    event.accepted = true
                }
            }

            Loader {
                id: face
                readonly property string piece: slot.modelData
                width: slot.width
                sourceComponent: root.card
                enabled: !root.arranging
                opacity: slot.lifted ? 0.92 : 1
            }
            Rectangle {
                anchors.fill: parent
                visible: root.arranging && (slot.lifted || slot.activeFocus || grab.containsMouse)
                radius: root.radius
                color: "transparent"
                border.width: slot.lifted || slot.activeFocus ? 2 : 1
                border.color: slot.lifted || slot.activeFocus ? IrisStyle.accent : IrisStyle.hairlineStrong
            }
            MouseArea {
                id: grab
                anchors.fill: parent
                enabled: root.arranging
                visible: enabled
                hoverEnabled: true
                preventStealing: true
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                property real from: 0
                onPressed: mouse => {
                    slot.forceActiveFocus()
                    grab.from = mouse.y
                    slot.dragY = slot.y
                    root.heldTo = slot.index
                    root.held = slot.modelData
                }
                onPositionChanged: mouse => {
                    if (!grab.pressed) return
                    slot.dragY = Math.max(-root.gap, Math.min(root.height - slot.height + root.gap, slot.mapToItem(root, 0, mouse.y).y - grab.from))
                    root.aim(slot.dragY + slot.height / 2)
                }
                onReleased: {
                    const id = root.held, to = root.heldTo
                    root.held = ""
                    root.heldTo = -1
                    root.move(id, to)
                }
                onCanceled: { root.held = ""; root.heldTo = -1 }
            }
            // The way out on the card's near corner, half off it, so it covers none of what the card says.
            CornerKey {
                visible: root.arranging && !slot.lifted
                x: -Math.round(8 * root.d)
                y: -Math.round(8 * root.d)
                glyph: "remove"
                name: Translation.tr("Remove %1").arg(String(root.nameOf(slot.modelData)))
                onPressed: root.remove(slot.modelData)
            }
            CornerKey {
                visible: slot.option !== null && !slot.lifted
                anchors.right: parent.right
                anchors.rightMargin: Math.round(10 * root.d)
                y: Math.round(Math.min(10 * root.d, (slot.height - height) / 2))
                glyph: String(slot.option?.glyph ?? "")
                name: String(slot.option?.name ?? "")
                onPressed: slot.option.run()
            }
        }
    }
}
