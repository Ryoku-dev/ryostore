pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.pieces
import inir.modules.iris.style

// Settings › Bar: the bar's three zones side by side, in the order the edge holds them. Drag a piece within a zone or
// into another; Alt and the arrows move the one in focus (Up and Down along its zone, Left and Right to the next zone),
// Delete takes it off. A zone's "Add" opens the rest under the zones, in the bar's groups. A piece's mark wears the
// tone its plate wears on the bar.
//   spec.current()  [start, centre, end], read the way the bar reads them (the Island always in one)
//   spec.choices    { value, label, glyph, description, category }, every piece a zone can hold
//   spec.groups     { id, label } in the order the picker shows them
//   spec.why(id)    { say, waits }: why a placed piece is not on the bar now ("" when it is); waits, it comes by itself
//   spec.tonal()    the bar wears its group tones; spec.fixed lists the ids that move but never come off
Item {
    id: root

    property var spec: ({})
    readonly property real d: IrisStyle.settingsDensity
    readonly property var zones: {
        Config.revision
        const read = Array.from(root.spec.current?.() ?? [])
        return IrisOptions.normalizeBarZones(read)
    }
    readonly property var choices: Array.from(root.spec.choices ?? [])
    readonly property var placed: [].concat(...root.zones)
    readonly property var rest: root.choices.filter(choice => IrisPieces.repeatable(String(choice.value)) || !root.placed.includes(String(choice.value)))
    readonly property var fixed: Array.from(root.spec.fixed ?? [])
    readonly property bool upright: { Config.revision; return ["left", "right"].includes(String(Config.options?.iris?.bar?.position ?? "top")) }
    readonly property var names: root.upright ? ["Top", "Upper centre", "Middle", "Lower centre", "Bottom"] : ["Left", "Centre left", "Centre", "Centre right", "Right"]
    readonly property var addNames: root.names.map(label => Translation.tr("Add") + " · " + Translation.tr(label))
    readonly property var marks: root.upright ? ["align_vertical_top", "north", "align_vertical_center", "south", "align_vertical_bottom"]
        : ["align_horizontal_left", "west", "align_horizontal_center", "east", "align_horizontal_right"]
    readonly property bool tonal: { Config.revision; return Boolean(root.spec.tonal?.() ?? false) }
    readonly property real rowHeight: Math.round(44 * root.d)
    readonly property real pad: Math.round(6 * root.d)
    readonly property int across: root.width >= Math.round(910 * root.d) ? 5 : root.width >= Math.round(390 * root.d) ? 2 : 1
    property int addingTo: -1
    // A drag: the piece lifted (from), where it would land (to), and the pointer in this item's space.
    property int fromZone: -1
    property int fromIndex: -1
    property int toZone: -1
    property int toIndex: -1
    property string lifted: ""
    property point grab: Qt.point(0, 0)
    property point pointer: Qt.point(0, 0)
    property real liftedWidth: 0

    function choiceOf(id: string): var {
        if (id === "|") return { value: id, label: "Space", glyph: "space_bar" }
        return root.choices.find(choice => String(choice.value) === IrisPieces.barKind(id)) ?? ({ value: id, label: id })
    }
    function write(next: var): void { IrisOptions.commit(root.spec, next) }
    function moveTo(fz: int, fi: int, tz: int, ti: int): void {
        if (fz < 0 || fz >= root.zones.length || tz < 0 || tz >= root.zones.length || fi < 0 || fi >= root.zones[fz].length) return
        const next = root.zones.map(list => list.slice())
        const moved = next[fz].splice(fi, 1)[0]
        const at = Math.max(0, Math.min(ti, next[tz].length))
        if (fz === tz && at === fi) return
        next[tz].splice(at, 0, moved)
        root.write(next)
        root.refocus(tz, moved)
    }
    function remove(z: int, i: int): void {
        const id = root.zones[z]?.[i]
        if (id === undefined || root.fixed.includes(id)) return
        const next = root.zones.map(list => list.slice())
        next[z].splice(i, 1)
        root.write(next)
        if (next[z].length > 0) root.refocus(z, next[z][Math.min(i, next[z].length - 1)])
    }
    function add(z: int, id: string): void {
        if (z < 0 || !IrisPieces.repeatable(id) && root.placed.includes(id)) return
        const next = root.zones.map(list => list.slice())
        next[z].push(IrisPieces.nextBarId(id, root.placed))
        root.write(next)
        if (root.rest.length === 0) root.addingTo = -1
    }
    function refocus(z: int, id: string): void {
        root.focusZone = z
        root.focusId = id
        focusLater.restart()
    }
    property int focusZone: -1
    property string focusId: ""
    Timer { id: focusLater; interval: 0; onTriggered: cards.itemAt(root.focusZone)?.focusRow(root.focusId) }
    function slotOf(z: int, i: int): int {
        if (root.fromZone < 0 || root.toZone < 0) return i
        if (z === root.fromZone && z === root.toZone) {
            if (i === root.fromIndex) return root.toIndex
            if (root.fromIndex < root.toIndex && i > root.fromIndex && i <= root.toIndex) return i - 1
            if (root.fromIndex > root.toIndex && i >= root.toIndex && i < root.fromIndex) return i + 1
            return i
        }
        if (z === root.fromZone) return i > root.fromIndex ? i - 1 : i
        if (z === root.toZone) return i >= root.toIndex ? i + 1 : i
        return i
    }
    // Rows a zone shows: one leaves the zone it was lifted from and takes a place in the one under the pointer.
    function slotsOf(z: int): int {
        const count = root.zones[z].length
        if (root.fromZone < 0 || root.fromZone === root.toZone) return count
        return count + (z === root.toZone ? 1 : 0) - (z === root.fromZone ? 1 : 0)
    }
    function lift(z: int, i: int, row: Item, at: point): void {
        const corner = row.mapToItem(root, 0, 0)
        root.grab = Qt.point(at.x - corner.x, at.y - corner.y)
        root.liftedWidth = row.width
        root.lifted = root.zones[z][i]
        root.pointer = at
        root.fromIndex = i
        root.toIndex = i
        root.toZone = z
        root.fromZone = z
    }
    // The zone under the pointer, or the nearest when it is between them; the place is where the lifted row's
    // middle sits in that zone's rows.
    function aim(at: point): void {
        root.pointer = at
        let best = -1, nearest = Infinity
        for (let z = 0; z < root.zones.length; z++) {
            const card = cards.itemAt(z)
            if (!card) continue
            const corner = card.mapToItem(root, 0, 0)
            const dx = Math.max(corner.x - at.x, 0, at.x - corner.x - card.width)
            const dy = Math.max(corner.y - at.y, 0, at.y - corner.y - card.height)
            const distance = dx * dx + dy * dy
            if (distance < nearest) { nearest = distance; best = z }
        }
        if (best < 0) return
        const middle = cards.itemAt(best).rowsAt(at.y - root.grab.y + root.rowHeight / 2)
        const room = root.zones[best].length - (best === root.fromZone ? 1 : 0)
        root.toIndex = Math.max(0, Math.min(room, Math.floor(middle / root.rowHeight)))
        root.toZone = best
    }
    function land(): void {
        const fz = root.fromZone, fi = root.fromIndex, tz = root.toZone, ti = root.toIndex
        root.moveTo(fz, fi, tz, ti)
        root.settle()
    }
    function settle(): void {
        root.fromZone = -1
        root.toZone = -1
        root.fromIndex = -1
        root.toIndex = -1
        root.lifted = ""
    }

    implicitHeight: body.implicitHeight
    Keys.onEscapePressed: event => {
        if (root.fromZone >= 0) root.settle()
        else if (root.addingTo >= 0) root.addingTo = -1
        else { event.accepted = false; return }
        event.accepted = true
    }

    ColumnLayout {
        id: body
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Math.round(8 * root.d)

        GridLayout {
            Layout.fillWidth: true
            columns: root.across
            columnSpacing: Math.round(8 * root.d)
            rowSpacing: Math.round(8 * root.d)

            Repeater {
                id: cards
                model: root.zones.length
                IrisBarZone {}
            }
        }

        IrisBarPicker {
            Layout.fillWidth: true
        }
    }

    // The lifted piece, under the pointer while it travels; the zones show where it would land.
    Rectangle {
        id: ghost
        visible: root.fromZone >= 0
        z: 10
        x: Math.max(0, Math.min(root.width - ghost.width, root.pointer.x - root.grab.x))
        y: root.pointer.y - root.grab.y
        width: root.liftedWidth
        height: root.rowHeight
        radius: IrisStyle.radiusTile
        color: IrisStyle.surfaceHighestOpaque
        border.width: 1
        border.color: IrisStyle.hairlineStrong
        IrisBarMark {
            id: ghostMark
            anchors.left: parent.left
            anchors.leftMargin: Math.round(8 * root.d)
            anchors.verticalCenter: parent.verticalCenter
            kind: root.lifted
        }
        IrisText {
            anchors.left: ghostMark.right
            anchors.leftMargin: Math.round(10 * root.d)
            anchors.right: parent.right
            anchors.rightMargin: Math.round(10 * root.d)
            anchors.verticalCenter: parent.verticalCenter
            text: Translation.tr(String(root.choiceOf(root.lifted).label))
            font.pixelSize: IrisStyle.typeBody
            elide: Text.ElideRight
        }
    }

    component IrisBarZone: Rectangle {
        id: card
        required property int index
        readonly property var kinds: root.zones[card.index]
        readonly property bool aimed: root.fromZone >= 0 && root.toZone === card.index
        readonly property bool adding: root.addingTo === card.index

        function focusRow(id: string): void {
            for (let i = 0; i < rows.count; i++) {
                const row = rows.itemAt(i)
                if (row && row.modelData === id) { row.forceActiveFocus(); return }
            }
        }
        function rowsAt(y: real): real { return list.mapFromItem(root, 0, y).y }

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        implicitHeight: column.implicitHeight + 2 * root.pad
        radius: IrisStyle.radiusTile
        color: card.aimed ? IrisStyle.tintFill(IrisStyle.accent) : IrisStyle.fillQuiet
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }

        Column {
            id: column
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: root.pad

            Row {
                height: Math.round(30 * root.d)
                leftPadding: Math.round(8 * root.d)
                spacing: Math.round(8 * root.d)
                MaterialSymbol {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.marks[card.index]
                    iconSize: Math.round(18 * root.d)
                    color: card.aimed ? IrisStyle.accent : IrisStyle.muted
                }
                IrisText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Translation.tr(root.names[card.index])
                    color: IrisStyle.subtext
                    font.pixelSize: IrisStyle.typeMeta
                    font.weight: IrisStyle.weight(Font.DemiBold)
                }
            }

            Item {
                id: list
                width: parent.width
                height: Math.max(1, root.slotsOf(card.index)) * root.rowHeight
                Behavior on height { NumberAnimation { duration: IrisStyle.duration(180); easing.type: IrisStyle.feedbackEasing } }

                IrisText {
                    anchors.centerIn: parent
                    visible: root.slotsOf(card.index) === 0
                    text: Translation.tr("Drag a piece here")
                    color: IrisStyle.muted
                    font.pixelSize: IrisStyle.typeMeta
                }

                // Where the lifted piece would land.
                Rectangle {
                    visible: card.aimed
                    x: 0
                    y: root.toIndex * root.rowHeight
                    width: list.width
                    height: root.rowHeight
                    radius: IrisStyle.radiusTile
                    color: IrisStyle.tintFill(IrisStyle.accent)
                    border.width: 1
                    border.color: IrisStyle.tintBorder(IrisStyle.accent)
                    Behavior on y { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
                }

                Repeater {
                    id: rows
                    model: ScriptModel { values: card.kinds }
                    IrisBarRow { zone: card.index }
                }
            }

            IrisButton {
                visible: root.rest.length > 0
                width: parent.width
                height: Math.round(40 * root.d)
                quiet: true
                selected: card.adding
                buttonRadius: IrisStyle.radiusTile
                Accessible.name: root.addNames[card.index]
                onClicked: root.addingTo = card.adding ? -1 : card.index
                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: Math.round(8 * root.d)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Math.round(10 * root.d)
                    MaterialSymbol {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.round(28 * root.d)
                        horizontalAlignment: Text.AlignHCenter
                        text: "add_circle"
                        iconSize: Math.round(20 * root.d)
                        color: IrisStyle.accent
                    }
                    IrisText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Translation.tr("Add")
                        color: IrisStyle.accent
                        font.pixelSize: IrisStyle.typeBody
                        font.weight: IrisStyle.weight(Font.DemiBold)
                    }
                }
            }
        }
    }

    component IrisBarRow: Item {
        id: row
        required property string modelData
        required property int index
        required property int zone
        readonly property var choice: root.choiceOf(row.modelData)
        readonly property bool lifted: root.fromZone === row.zone && root.fromIndex === row.index
        readonly property var reason: { Config.revision; return root.spec.why?.(row.modelData) ?? ({ say: "", waits: false }) }
        readonly property string why: String(row.reason.say ?? "")
        readonly property bool missing: row.why.length > 0 && row.reason.waits !== true
        readonly property bool fixed: root.fixed.includes(row.modelData)

        width: parent?.width ?? 0
        height: root.rowHeight
        y: root.slotOf(row.zone, row.index) * root.rowHeight
        opacity: row.lifted ? 0 : 1
        Behavior on y {
            enabled: !row.lifted
            NumberAnimation { duration: IrisStyle.duration(180); easing.type: IrisStyle.feedbackEasing }
        }

        activeFocusOnTab: true
        Accessible.role: Accessible.ListItem
        Accessible.name: Translation.tr(String(row.choice.label))
        Accessible.description: row.why.length > 0 ? Translation.tr(row.why) : Translation.tr(root.names[row.zone])
        Keys.onPressed: event => {
            const alt = (event.modifiers & Qt.AltModifier) !== 0
            if (alt && (event.key === Qt.Key_Up || event.key === Qt.Key_Down)) {
                root.moveTo(row.zone, row.index, row.zone, row.index + (event.key === Qt.Key_Up ? -1 : 1))
                event.accepted = true
            } else if (alt && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
                const to = row.zone + (event.key === Qt.Key_Left ? -1 : 1)
                if (to >= 0 && to < root.zones.length) root.moveTo(row.zone, row.index, to, Math.min(row.index, root.zones[to].length))
                event.accepted = true
            } else if (event.key === Qt.Key_Delete && !row.fixed) {
                root.remove(row.zone, row.index)
                event.accepted = true
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: IrisStyle.radiusTile
            color: IrisStyle.fill
            opacity: row.activeFocus ? 0.8 : grip.containsMouse ? 0.5 : 0
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
        }

        IrisBarMark {
            id: mark
            anchors.left: parent.left
            anchors.leftMargin: Math.round(8 * root.d)
            anchors.verticalCenter: parent.verticalCenter
            kind: row.modelData
            dim: row.missing
        }
        Column {
            anchors.left: mark.right
            anchors.leftMargin: Math.round(10 * root.d)
            anchors.right: remove.visible ? remove.left : parent.right
            anchors.rightMargin: remove.visible ? Math.round(2 * root.d) : Math.round(10 * root.d)
            anchors.verticalCenter: parent.verticalCenter
            IrisText {
                width: parent.width
                text: Translation.tr(String(row.choice.label))
                color: row.missing ? IrisStyle.muted : IrisStyle.text
                font.pixelSize: IrisStyle.typeBody
                elide: Text.ElideRight
            }
            IrisText {
                visible: row.why.length > 0
                width: parent.width
                text: Translation.tr(row.why)
                color: IrisStyle.muted
                font.pixelSize: IrisStyle.typeFootnote
                elide: Text.ElideRight
            }
        }

        MouseArea {
            id: grip
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: remove.visible ? remove.left : parent.right
            hoverEnabled: true
            preventStealing: true
            cursorShape: root.fromZone >= 0 ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property point pressedAt: Qt.point(0, 0)
            // One lift per press: Escape drops the piece back and the rest of that press moves nothing.
            property bool spent: false
            onPressed: mouse => {
                row.forceActiveFocus()
                grip.pressedAt = Qt.point(mouse.x, mouse.y)
                grip.spent = false
            }
            onPositionChanged: mouse => {
                if (!grip.pressed) return
                if (root.fromZone < 0) {
                    if (grip.spent || Math.hypot(mouse.x - grip.pressedAt.x, mouse.y - grip.pressedAt.y) < Qt.styleHints.startDragDistance) return
                    grip.spent = true
                    root.lift(row.zone, row.index, row, grip.mapToItem(root, grip.pressedAt.x, grip.pressedAt.y))
                }
                root.aim(grip.mapToItem(root, mouse.x, mouse.y))
            }
            onReleased: if (root.fromZone >= 0) root.land()
            onCanceled: root.settle()
        }

        IrisIconButton {
            id: remove
            visible: !row.fixed
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Math.round(30 * root.d)
            iconSize: Math.round(16 * root.d)
            materialIcon: "close"
            Accessible.name: Translation.tr("Remove %1").arg(Translation.tr(String(row.choice.label)))
            onClicked: root.remove(row.zone, row.index)
        }
    }

    // A piece's mark: its glyph on the plate it wears on the bar, its group's tone when the bar wears tones.
    component IrisBarMark: Rectangle {
        id: mark
        property string kind: ""
        property bool dim: false
        readonly property bool toned: root.tonal && !mark.dim && mark.kind !== "|"
        width: Math.round(28 * root.d)
        height: width
        radius: IrisStyle.iconRadius(width)
        color: mark.toned ? IrisPieces.barTone(mark.kind) : IrisStyle.fillQuiet
        MaterialSymbol {
            anchors.centerIn: parent
            text: String(root.choiceOf(mark.kind).glyph ?? "circle")
            iconSize: Math.round(18 * root.d)
            color: mark.dim ? IrisStyle.muted : mark.toned ? IrisStyle.text : IrisStyle.accent
        }
    }

    // What is left, in the bar's groups, two across when there is room; a tap adds it to the zone that opened it.
    component IrisBarPicker: ColumnLayout {
        id: picker
        readonly property int across: picker.width >= Math.round(560 * root.d) ? 2 : 1
        visible: root.addingTo >= 0 && root.rest.length > 0
        spacing: Math.round(10 * root.d)

        IrisText {
            Layout.leftMargin: Math.round(8 * root.d)
            text: root.addNames[Math.max(0, root.addingTo)]
            color: IrisStyle.subtext
            font.pixelSize: IrisStyle.typeMeta
            font.weight: IrisStyle.weight(Font.DemiBold)
        }
        Repeater {
            model: picker.visible ? Array.from(root.spec.groups ?? []) : []
            ColumnLayout {
                id: band
                required property var modelData
                readonly property var members: root.rest.filter(choice => String(choice.category ?? "") === String(band.modelData.id))
                visible: band.members.length > 0
                Layout.fillWidth: true
                spacing: Math.round(4 * root.d)

                IrisText {
                    Layout.leftMargin: Math.round(8 * root.d)
                    text: Translation.tr(String(band.modelData.label ?? ""))
                    color: IrisStyle.muted
                    font.pixelSize: IrisStyle.typeFootnote
                    font.weight: IrisStyle.weight(Font.DemiBold)
                }
                GridLayout {
                    Layout.fillWidth: true
                    columns: picker.across
                    columnSpacing: Math.round(4 * root.d)
                    rowSpacing: Math.round(2 * root.d)
                    Repeater {
                        model: band.members
                        IrisButton {
                            id: option
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            implicitHeight: Math.round(52 * root.d)
                            quiet: true
                            buttonRadius: IrisStyle.radiusTile
                            Accessible.name: Translation.tr("Add %1").arg(Translation.tr(String(option.modelData.label)))
                            Accessible.description: Translation.tr(String(option.modelData.description ?? ""))
                            onClicked: root.add(root.addingTo, String(option.modelData.value))
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Math.round(8 * root.d)
                                anchors.rightMargin: Math.round(8 * root.d)
                                spacing: Math.round(10 * root.d)
                                IrisBarMark { kind: String(option.modelData.value) }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Math.round(2 * root.d)
                                    IrisText {
                                        Layout.fillWidth: true
                                        text: Translation.tr(String(option.modelData.label))
                                        font.pixelSize: IrisStyle.typeBody
                                        elide: Text.ElideRight
                                    }
                                    IrisText {
                                        visible: text.length > 0
                                        Layout.fillWidth: true
                                        text: Translation.tr(String(option.modelData.description ?? ""))
                                        color: IrisStyle.muted
                                        font.pixelSize: IrisStyle.typeMeta
                                        elide: Text.ElideRight
                                    }
                                }
                                MaterialSymbol {
                                    text: "add"
                                    iconSize: Math.round(18 * root.d)
                                    color: IrisStyle.accent
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
