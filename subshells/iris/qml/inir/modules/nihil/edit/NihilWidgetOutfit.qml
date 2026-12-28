pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.background.widgets
import inir.modules.nihil.style

// What a desktop widget wears while the desktop is arranged under NiHiL (the family's part `widgetOutfit`): under the
// pointer a hairline and its name; chosen, a lit ring and a floating pill of glass (its name, S M L, the plate, its
// controls, the lock, back on the shelf). NihilEditDesk draws it over the card at true size (`overlay`); the one in
// the card keeps only the ring.
Item {
    id: root

    property Item widget: null
    property bool hostedElsewhere: false
    property bool overlay: false
    property rect room: Qt.rect(0, 0, 1920, 1080)
    anchors.fill: root.overlay ? undefined : parent
    readonly property bool dressed: root.overlay || !root.hostedElsewhere
    function hitOf(item: Item, live: bool): rect {
        return live && item ? Qt.rect(root.leftNow + item.x, root.topNow + item.y, item.width, item.height) : Qt.rect(0, 0, 0, 0)
    }
    readonly property rect keysRect: root.hitOf(bar.item, bar.item?.visible === true && bar.item.enabled)
    readonly property rect rightGripRect: root.hitOf(rightGrip.item, root.grips)
    readonly property rect bottomGripRect: root.hitOf(bottomGrip.item, root.grips)

    readonly property bool selected: root.widget?.editSelected ?? false
    readonly property bool hovered: (root.widget?.editHovered ?? false) && !root.selected
    readonly property bool carried: root.widget?.isDragging ?? false
    readonly property bool locked: root.widget?.locked ?? false
    readonly property var card: DesktopEditStage.cardFor(root.widget?.outputName ?? "", root.widget?.scaledScreenWidth ?? 0,
        root.widget?.scaledScreenHeight ?? 0)
    readonly property real hair: root.overlay ? 1 : 1 / Math.max(0.2, root.card.s)
    readonly property real gap: NihilStyle.s(5) * root.hair
    readonly property real cardRadius: Math.round((root.widget?.widgetCardRadius ?? NihilStyle.radiusCard) * (root.widget?.scaleFactor ?? 1))
        * (root.overlay ? root.card.s : 1)
    readonly property string name: {
        const key = String(root.widget?.configEntryName ?? "")
        if (DesktopWidgetRegistry.has(key)) return Translation.tr(DesktopWidgetRegistry.nameOf(key))
        const words = key.split(".").pop().replace(/([A-Z])/g, " $1").toLowerCase().trim()
        return words.charAt(0).toUpperCase() + words.slice(1)
    }
    readonly property var sizes: root.widget?.sizeChoices ?? []
    readonly property string size: root.widget?.sizeClass ?? ""

    property real lit: root.dressed ? (root.selected ? 1 : root.hovered ? 0.6 : 0) : 0
    Behavior on lit { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
    Rectangle {
        visible: root.lit > 0.01
        anchors.fill: parent
        anchors.margins: -root.gap
        radius: root.cardRadius + root.gap
        color: "transparent"
        border.width: (root.selected ? 2 : 1) * root.hair
        border.color: root.locked ? NihilStyle.danger : root.selected ? NihilStyle.accent : Qt.alpha(NihilStyle.text, 0.45)
        opacity: root.lit
        antialiasing: true
    }

    // Free size: the right and bottom edges take any size; S, M or L puts the class back.
    readonly property bool grips: root.overlay && root.selected && !root.locked && !root.carried && (root.widget?.sized ?? false) && (root.widget?.freeAllowed ?? false)
    component EdgeGrip: Item {
        id: grip
        property bool horizontal: true
        visible: root.grips
        width: grip.horizontal ? NihilStyle.s(20) : NihilStyle.s(48)
        height: grip.horizontal ? NihilStyle.s(48) : NihilStyle.s(20)
        x: grip.horizontal ? root.width + root.gap - width / 2 : (root.width - width) / 2
        y: grip.horizontal ? (root.height - height) / 2 : root.height + root.gap - height / 2
        Rectangle {
            anchors.centerIn: parent
            width: grip.horizontal ? NihilStyle.s(5) : NihilStyle.s(30)
            height: grip.horizontal ? NihilStyle.s(30) : NihilStyle.s(5)
            radius: width / 2
            color: gripArea.containsMouse || gripArea.pressed ? NihilStyle.accent : NihilStyle.text
            border.width: 1
            border.color: NihilStyle.background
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
    // Every widget wears an outfit while arranging; only what is in use is built: the grips while it can be sized, the
    // name while it is under the pointer, the pill while it is chosen (each kept to the end of its way out).
    Loader { id: rightGrip; active: root.grips; sourceComponent: EdgeGrip { horizontal: true } }
    Loader { id: bottomGrip; active: root.grips; sourceComponent: EdgeGrip { horizontal: false } }

    // ── Room round the widget, in this item's pixels ──
    readonly property real topNow: root.overlay ? (root.parent?.y ?? 0) + root.y : (root.widget?.y ?? 0)
    readonly property real leftNow: root.overlay ? (root.parent?.x ?? 0) + root.x : (root.widget?.x ?? 0)
    readonly property real roomTop: root.overlay ? root.room.y : (root.widget?.placement.safeTop ?? 0)
    readonly property real roomBottom: root.overlay ? root.room.y + root.room.height : (root.widget?.placement.safeBottom ?? 1080)
    readonly property real roomLeft: root.overlay ? root.room.x : 0
    readonly property real roomRight: root.overlay ? root.room.x + root.room.width : (root.widget?.scaledScreenWidth ?? 1920)
    function inside(x: real, w: real): real {
        return Math.max(root.roomLeft + 2 * root.gap, Math.min(root.roomRight - 2 * root.gap - w, x))
    }
    readonly property real barHeight: (bar.item?.height ?? 0) * root.hair
    readonly property real barWidth: (bar.item?.width ?? 0) * root.hair
    readonly property string barAt: root.topNow - root.barHeight - 2 * root.gap >= root.roomTop ? "above"
        : root.topNow + root.height + 2 * root.gap + root.barHeight <= root.roomBottom ? "below" : "inside"
    readonly property bool chipBelow: root.topNow + root.height + 2 * root.gap + NihilStyle.s(26) * root.hair <= root.roomBottom

    // ── Its name, under the pointer ──
    property real chipShow: root.dressed && root.hovered && !root.carried ? 1 : 0
    Behavior on chipShow { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
    Loader {
        active: root.chipShow > 0.01
        sourceComponent: Rectangle {
                id: chip
                opacity: root.chipShow
                width: chipRow.implicitWidth + NihilStyle.s(20)
                height: NihilStyle.s(26)
                radius: height / 2
                scale: root.hair * (0.94 + 0.06 * root.chipShow)
                transformOrigin: root.chipBelow ? Item.Top : Item.Bottom
                x: root.inside(root.leftNow + (root.width - chip.width * root.hair) / 2, chip.width * root.hair) - root.leftNow
                    + (chip.width * root.hair - chip.width) / 2
                y: root.chipBelow ? root.height + 2 * root.gap : -2 * root.gap - chip.height
                color: NihilStyle.menuBackground
                border.width: 1
                border.color: NihilStyle.border
                Row {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: NihilStyle.s(6)
                    NIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.locked ? "lock" : (root.widget?.identityGlyph ?? "widgets")
                        size: NihilStyle.s(13)
                        color: NihilStyle.textSecondary
                    }
                    NText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.name
                        font.pixelSize: NihilStyle.textCaption
                        font.weight: Font.DemiBold
                    }
                }
            }
    }

    // Places it on one of nine spots of its screen, a margin in from the edges. The drop plan keeps it clear of the bar
    // and the dock, as a drag would.
    function placeAt(col: int, row: int): void {
        const w = root.widget
        if (!w || w.screenWidth <= 0 || w.screenHeight <= 0) return
        const margin = NihilStyle.s(24)
        const along = (room, size, i) => i === 0 ? margin : i === 1 ? (room - size) / 2 : room - size - margin
        const plan = w._planDrop(along(w.screenWidth, w.width, col), along(w.screenHeight, w.height, row))
        w._setOutputValues({ x: plan.x, y: plan.y, placementStrategy: "free" })
    }

    // ── Chosen: a floating pill ──
    component Key: NButton {
        property bool chosen: false
        implicitWidth: NihilStyle.s(32)
        implicitHeight: NihilStyle.s(32)
        iconSize: NihilStyle.s(16)
        radius: height / 2
        tone: "transparent"
        highlighted: chosen
    }
    property real rise: root.dressed && root.selected && !root.carried ? 1 : 0
    Behavior on rise { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
    Loader {
        id: bar
        active: root.dressed && (root.selected || root.rise > 0.01)
        sourceComponent: NGlass {
                id: pill
                visible: root.rise > 0.01
                enabled: root.selected
                opacity: Math.min(1, root.rise * 1.6)
                width: barRow.implicitWidth + NihilStyle.s(10)
                height: NihilStyle.s(42)
                radius: height / 2
                tint: NihilStyle.menuBackground
                scale: root.hair * (0.9 + 0.1 * root.rise)
                transformOrigin: root.barAt === "below" ? Item.Top : Item.Bottom
                x: root.inside(root.leftNow + (root.width - root.barWidth) / 2, root.barWidth) - root.leftNow + (root.barWidth - pill.width) / 2
                y: root.barAt === "above" ? -2 * root.gap - pill.height + (1 - root.rise) * NihilStyle.s(8) * root.hair
                    : root.barAt === "below" ? root.height + 2 * root.gap - (1 - root.rise) * NihilStyle.s(8) * root.hair
                    : 2 * root.gap
                MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
                Row {
                    id: barRow
                    anchors.centerIn: parent
                    spacing: NihilStyle.s(2)
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        leftPadding: NihilStyle.s(10)
                        rightPadding: NihilStyle.s(8)
                        spacing: NihilStyle.s(7)
                        NIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.locked ? "lock" : (root.widget?.identityGlyph ?? "widgets")
                            size: NihilStyle.s(15)
                            color: root.locked ? NihilStyle.danger : NihilStyle.accent
                        }
                        NText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.name
                            font.pixelSize: NihilStyle.textSmall
                            font.weight: Font.DemiBold
                        }
                    }
                    // S M L on one track; the chosen size is a plate sliding inside it.
                    Rectangle {
                        id: sizeTrack
                        readonly property var shown: ["small", "medium", "large"].filter(size => root.sizes.includes(size))
                        readonly property int chosenIndex: Math.max(0, sizeTrack.shown.indexOf(root.size))
                        readonly property real cell: NihilStyle.s(28)
                        anchors.verticalCenter: parent.verticalCenter
                        visible: root.sizes.length > 1 && !root.locked
                        width: sizeTrack.shown.length * sizeTrack.cell + NihilStyle.s(6)
                        height: NihilStyle.s(32)
                        radius: height / 2
                        color: NihilStyle.fill
                        Rectangle {
                            x: NihilStyle.s(3) + sizeTrack.chosenIndex * sizeTrack.cell
                            y: NihilStyle.s(3)
                            width: sizeTrack.cell
                            height: sizeTrack.height - NihilStyle.s(6)
                            radius: height / 2
                            color: root.widget?.freeSized ? NihilStyle.fillPressed : NihilStyle.accent
                            Behavior on x { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                        }
                        Row {
                            x: NihilStyle.s(3)
                            y: NihilStyle.s(3)
                            Repeater {
                                model: sizeTrack.shown
                                delegate: MouseArea {
                                    id: sizeKey
                                    required property string modelData
                                    readonly property bool chosen: root.size === sizeKey.modelData
                                    width: sizeTrack.cell
                                    height: sizeTrack.height - NihilStyle.s(6)
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    Accessible.role: Accessible.Button
                                    Accessible.name: root.widget?.sizeLabels?.[sizeKey.modelData] ?? sizeKey.modelData
                                    onClicked: if (!sizeKey.chosen || root.widget.freeSized) root.widget.commitSize(sizeKey.modelData)
                                    NText {
                                        anchors.centerIn: parent
                                        text: sizeKey.modelData.charAt(0).toUpperCase()
                                        font.pixelSize: NihilStyle.textCaption
                                        font.weight: sizeKey.chosen ? Font.Bold : Font.Medium
                                        color: sizeKey.chosen && !(root.widget?.freeSized ?? false) ? NihilStyle.accentText
                                            : sizeKey.containsMouse ? NihilStyle.text : NihilStyle.textSecondary
                                    }
                                }
                            }
                        }
                    }
                    // Where on its screen it stands: nine spots on a pad, the one it stands nearest lit.
                    Grid {
                        id: placePad
                        readonly property real cell: NihilStyle.s(10)
                        readonly property var names: [Translation.tr("Top left"), Translation.tr("Top"), Translation.tr("Top right"),
                            Translation.tr("Left"), Translation.tr("Centre"), Translation.tr("Right"),
                            Translation.tr("Bottom left"), Translation.tr("Bottom"), Translation.tr("Bottom right")]
                        readonly property int at: {
                            const w = root.widget
                            if (!w || w.screenWidth <= 0 || w.screenHeight <= 0) return -1
                            const col = NihilStyle.clamp(Math.floor((w.x + w.width / 2) / w.screenWidth * 3), 0, 2)
                            const row = NihilStyle.clamp(Math.floor((w.y + w.height / 2) / w.screenHeight * 3), 0, 2)
                            return row * 3 + col
                        }
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !root.locked
                        leftPadding: NihilStyle.s(6)
                        rightPadding: NihilStyle.s(2)
                        columns: 3
                        Repeater {
                            model: 9
                            delegate: MouseArea {
                                id: spot
                                required property int index
                                readonly property bool lit: placePad.at === spot.index
                                width: placePad.cell
                                height: placePad.cell
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                Accessible.role: Accessible.Button
                                Accessible.name: placePad.names[spot.index]
                                onClicked: root.placeAt(spot.index % 3, Math.floor(spot.index / 3))
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: spot.lit || spot.containsMouse ? NihilStyle.s(6) : NihilStyle.s(4)
                                    height: width
                                    radius: width / 2
                                    color: spot.lit ? NihilStyle.accent : spot.containsMouse ? NihilStyle.text : NihilStyle.textTertiary
                                    Behavior on width { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
                                }
                            }
                        }
                    }
                    Item { width: NihilStyle.s(2); height: 1 }
                    Key {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !root.locked && (root.widget?.plateOffered ?? false)
                        icon: "layers"
                        chosen: root.widget?.showBackground ?? false
                        Accessible.name: chosen ? Translation.tr("Hide background") : Translation.tr("Show background")
                        onClicked: root.widget.setPlate(!root.widget.showBackground)
                    }
                    Key {
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "tune"
                        chosen: (root.widget?.quickControlsOpen ?? false) && root.widget?.quickTab !== root.widget?._arrangeTab
                        Accessible.name: Translation.tr("Edit")
                        onClicked: chosen ? root.widget.closeQuickControls() : root.widget.openQuickControls("widget")
                    }
                    Key {
                        anchors.verticalCenter: parent.verticalCenter
                        icon: root.locked ? "lock" : "lock_open"
                        chosen: root.locked
                        Accessible.name: root.locked ? Translation.tr("Unlock") : Translation.tr("Lock")
                        onClicked: root.widget._setOutputValue("locked", !root.locked)
                    }
                    Key {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !root.locked
                        icon: "remove"
                        Accessible.name: Translation.tr("Put back")
                        onClicked: {
                            GlobalStates.clearDesktopWidgetSelection()
                            root.widget.takeAway()
                        }
                    }
                }
            }
    }
}
