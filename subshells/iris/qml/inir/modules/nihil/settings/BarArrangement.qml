pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.nihil.style
import "../bar/BarParts.js" as Parts

Item {
    id: root

    required property var host

    readonly property var zones: ["start", "centerLeft", "center", "centerRight", "end", "off"]
    readonly property var order: Parts.arranged(root.host.read("panel.order"))
    readonly property var places: {
        const found = {}
        for (const id of Parts.ids)
            found[id] = Parts.placeOf(root.host.read("panel.parts." + id), id)
        return found
    }
    readonly property var shown: ({
        media: Config.options?.nihil?.modules?.media ?? true,
        focus: Config.options?.nihil?.modules?.focus ?? true,
        calculator: Config.options?.nihil?.modules?.calculator ?? true,
        clipboard: (Config.options?.enabledPanels ?? []).includes("nClipboard"),
        wallpapers: (Config.options?.enabledPanels ?? []).includes("nWallpapers"),
        weather: Weather.enabled,
        notifications: (Config.options?.enabledPanels ?? []).includes("nToday")
    })

    property string held: ""
    property bool heldByKeys: false
    property string dropZone: ""
    property int dropIndex: -1
    property string current: ""
    property string pointed: ""

    readonly property real chipHeight: NihilStyle.s(32)
    readonly property real gap: NihilStyle.s(6)
    readonly property real pad: NihilStyle.s(8)
    readonly property real lead: Math.ceil(Math.max(...root.zones.map(zone => leadMetrics.advanceWidth(root.zoneName(zone))))) + NihilStyle.s(22)

    FontMetrics {
        id: leadMetrics
        font.family: NihilStyle.fontFamily
        font.pixelSize: NihilStyle.textCaption
        font.weight: Font.Medium
    }
    FontMetrics {
        id: chipMetrics
        font.family: NihilStyle.fontFamily
        font.pixelSize: NihilStyle.textSmall
        font.weight: Font.Medium
    }

    function zoneName(zone: string): string {
        if (zone === "off") return Translation.tr("Hidden")
        if (zone === "centerLeft") return NihilStyle.barVertical ? Translation.tr("Upper centre") : Translation.tr("Centre left")
        if (zone === "centerRight") return NihilStyle.barVertical ? Translation.tr("Lower centre") : Translation.tr("Centre right")
        if (zone === "center") return Translation.tr("Centre")
        if (NihilStyle.barVertical) return zone === "start" ? Translation.tr("Top") : Translation.tr("Bottom")
        return zone === "start" ? Translation.tr("Left") : Translation.tr("Right")
    }

    function chipWidth(id: string): real {
        return Math.ceil(chipMetrics.advanceWidth(Translation.tr(Parts.find(id).label))) + NihilStyle.s(12) + NihilStyle.s(16) + NihilStyle.s(8) + NihilStyle.s(14)
    }

    function members(zone: string): var {
        return root.order.filter(id => id !== root.held && root.places[id] === zone)
    }

    readonly property var plan: {
        const rects = {}
        const bands = {}
        const left = root.pad + root.lead
        const right = root.width - root.pad
        let slot = null
        let y = 0
        for (const zone of root.zones) {
            const top = y
            const list = root.members(zone)
            if (root.held.length > 0 && root.dropZone === zone)
                list.splice(Math.max(0, Math.min(root.dropIndex, list.length)), 0, "")
            let x = left
            let row = top + root.pad
            for (const id of list) {
                const width = Math.max(0, Math.min(root.chipWidth(id || root.held), right - left))
                if (x > left && x + width > right) {
                    x = left
                    row += root.chipHeight + root.gap
                }
                if (id) rects[id] = Qt.rect(x, row, width, root.chipHeight)
                else slot = Qt.rect(x, row, width, root.chipHeight)
                x += width + root.gap
            }
            y = row + root.chipHeight + root.pad
            bands[zone] = { y: top, height: y - top }
            y += zone === "end" ? NihilStyle.s(12) : zone === "off" ? 0 : 1
        }
        return { rects: rects, bands: bands, slot: slot, track: bands.end.y + bands.end.height, height: y }
    }

    function aim(x: real, y: real): void {
        const bands = root.plan.bands
        let zone = "off"
        for (let i = 0; i < root.zones.length - 1; ++i) {
            const here = bands[root.zones[i]]
            const next = bands[root.zones[i + 1]]
            if (y < (here.y + here.height + next.y) / 2) {
                zone = root.zones[i]
                break
            }
        }
        let index = 0
        for (const id of root.members(zone)) {
            const spot = root.plan.rects[id]
            if (y > spot.y + spot.height + root.gap / 2 || (y >= spot.y - root.gap / 2 && x > spot.x + spot.width / 2))
                ++index
        }
        if (root.dropZone !== zone) root.dropZone = zone
        if (root.dropIndex !== index) root.dropIndex = index
    }

    function place(id: string, zone: string, index: int): void {
        const order = root.order.filter(part => part !== id)
        const members = order.filter(part => root.places[part] === zone)
        if (root.places[id] === zone && root.order.filter(part => root.places[part] === zone).indexOf(id) === index)
            return
        const at = index < members.length ? order.indexOf(members[index])
            : members.length > 0 ? order.indexOf(members[members.length - 1]) + 1 : order.length
        order.splice(at, 0, id)
        const updates = {}
        if (JSON.stringify(order) !== JSON.stringify(root.order)) updates["panel.order"] = order
        if (root.places[id] !== zone) updates["panel.parts." + id] = zone
        if (Object.keys(updates).length > 0) root.host.writeAll(updates)
    }

    function lift(id: string, byKeys: bool): void {
        const zone = root.places[id]
        root.dropZone = zone
        root.dropIndex = root.order.filter(part => root.places[part] === zone).indexOf(id)
        root.heldByKeys = byKeys
        root.held = id
        root.current = id
    }

    function drop(): void {
        const id = root.held
        const zone = root.dropZone
        const index = root.dropIndex
        root.settle()
        if (id.length > 0 && zone.length > 0) root.place(id, zone, index)
    }

    function settle(): void {
        root.held = ""
        root.heldByKeys = false
        root.dropZone = ""
        root.dropIndex = -1
    }

    function step(delta: int): void {
        const stops = []
        for (const zone of root.zones)
            for (let i = 0; i <= root.members(zone).length; ++i) stops.push({ zone: zone, index: i })
        const at = stops.findIndex(stop => stop.zone === root.dropZone && stop.index === root.dropIndex)
        const next = stops[Math.max(0, Math.min(stops.length - 1, at + delta))]
        root.dropZone = next.zone
        root.dropIndex = next.index
    }

    function leap(delta: int): void {
        const at = root.zones.indexOf(root.dropZone) + delta
        if (at < 0 || at >= root.zones.length) return
        const zone = root.zones[at]
        root.dropIndex = Math.min(root.dropIndex, root.members(zone).length)
        root.dropZone = zone
    }

    function walk(delta: int): void {
        const seen = root.zones.reduce((all, zone) => all.concat(root.members(zone)), [])
        const at = seen.indexOf(root.current)
        root.current = seen[Math.max(0, Math.min(seen.length - 1, at < 0 ? 0 : at + delta))] ?? ""
    }

    function walkZones(delta: int): void {
        const from = root.zones.indexOf(root.places[root.current] ?? "start")
        const index = Math.max(0, root.members(root.places[root.current] ?? "start").indexOf(root.current))
        for (let at = from + delta; at >= 0 && at < root.zones.length; at += delta) {
            const list = root.members(root.zones[at])
            if (list.length > 0) {
                root.current = list[Math.min(index, list.length - 1)]
                return
            }
        }
    }

    readonly property string told: {
        if (root.heldByKeys) return Translation.tr("Arrows move it, Enter sets it down, Esc puts it back")
        const id = root.pointed || (root.activeFocus ? root.current : "")
        const part = id ? Parts.find(id) : null
        if (part && root.shown[id] === false && root.places[id] !== "off")
            return Translation.tr("%1 is off in Modules: the bar shows it once it is on").arg(Translation.tr(part.label))
        if (part?.note) return Translation.tr(part.note)
        return Translation.tr("Keys: arrows choose, Enter lifts, Delete hides")
    }
    property bool animated: false
    onWidthChanged: if (!root.animated && root.width > 0) warm.restart()
    Timer {
        id: warm
        interval: 120
        onTriggered: root.animated = true
    }

    implicitHeight: root.plan.height + NihilStyle.s(10) + Math.ceil(chipMetrics.lineSpacing)
    activeFocusOnTab: true
    Accessible.role: Accessible.List
    Accessible.name: Translation.tr("What the bar holds")

    onActiveFocusChanged: {
        if (root.activeFocus && !root.order.includes(root.current))
            root.current = root.zones.reduce((all, zone) => all.concat(root.members(zone)), [])[0] ?? ""
        if (!root.activeFocus && root.heldByKeys) root.settle()
    }

    Keys.onPressed: event => {
        const back = event.key === Qt.Key_Left || event.key === Qt.Key_Up
        const arrow = back || event.key === Qt.Key_Right || event.key === Qt.Key_Down
        const across = event.key === Qt.Key_Up || event.key === Qt.Key_Down
        if (root.heldByKeys) {
            if (arrow) across ? root.leap(back ? -1 : 1) : root.step(back ? -1 : 1)
            else if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) root.drop()
            else if (event.key === Qt.Key_Escape) root.settle()
            else return
        } else if (arrow) {
            across ? root.walkZones(back ? -1 : 1) : root.walk(back ? -1 : 1)
        } else if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key) && root.current) {
            root.lift(root.current, true)
        } else if ([Qt.Key_Delete, Qt.Key_Backspace].includes(event.key) && root.current && root.places[root.current] !== "off") {
            root.place(root.current, "off", root.members("off").length)
        } else {
            return
        }
        event.accepted = true
    }

    DragEscape {
        id: dragEscape
        active: root.held.length > 0 && !root.heldByKeys
        onCancel: root.settle()
    }

    Rectangle {
        width: root.width
        height: root.plan.track
        radius: NihilStyle.r(16)
        color: NihilStyle.inset
        border.width: 1
        border.color: NihilStyle.border
        Behavior on height { enabled: root.animated; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
    }

    Repeater {
        model: root.zones.slice(1, -1)
        delegate: Rectangle {
            required property string modelData
            x: root.pad
            y: root.plan.bands[modelData].y - 1
            width: root.width - root.pad * 2
            height: 1
            color: NihilStyle.border
            Behavior on y { enabled: root.animated; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
        }
    }

    Repeater {
        model: root.zones
        delegate: Item {
            id: band
            required property string modelData
            readonly property var area: root.plan.bands[band.modelData]
            readonly property bool aimed: root.held.length > 0 && root.dropZone === band.modelData
            x: 0
            y: band.area.y
            width: root.width
            height: band.area.height
            Behavior on y { enabled: root.animated; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            NText {
                x: root.pad + NihilStyle.s(10)
                y: Math.round(root.pad + (root.chipHeight - height) / 2)
                width: root.lead - NihilStyle.s(14)
                text: root.zoneName(band.modelData)
                elide: Text.ElideRight
                font.pixelSize: NihilStyle.textCaption
                font.weight: Font.Medium
                color: band.aimed ? NihilStyle.text : NihilStyle.textSecondary
                Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
            }
            NText {
                visible: root.members(band.modelData).length === 0 && !band.aimed
                x: root.pad + root.lead
                y: Math.round(root.pad + (root.chipHeight - height) / 2)
                width: root.width - x - root.pad
                text: band.modelData === "off" ? Translation.tr("Drop a part here to hide it") : Translation.tr("Drop a part here")
                elide: Text.ElideRight
                font.pixelSize: NihilStyle.textSmall
                color: NihilStyle.textTertiary
            }
        }
    }

    Rectangle {
        readonly property rect spot: root.plan.slot ?? Qt.rect(0, 0, 0, 0)
        visible: root.held.length > 0 && !root.heldByKeys && root.plan.slot !== null
        x: spot.x
        y: spot.y
        width: spot.width
        height: spot.height
        radius: height / 2
        color: Qt.alpha(NihilStyle.accent, 0.14)
        border.width: 1
        border.color: Qt.alpha(NihilStyle.accent, 0.6)
    }

    Repeater {
        model: Parts.list
        delegate: Item {
            id: chip
            required property var modelData
            readonly property string part: chip.modelData.id
            readonly property string chosen: String(Config.options?.nihil?.panel?.icons?.[chip.part] ?? "")
            readonly property bool lifted: root.held === chip.part
            readonly property bool dragged: chip.lifted && !root.heldByKeys
            readonly property bool hidden: root.places[chip.part] === "off"
            readonly property bool dim: root.shown[chip.part] === false && !chip.hidden
            readonly property rect spot: root.plan.rects[chip.part] ?? root.plan.slot ?? Qt.rect(0, 0, 0, 0)
            readonly property color ink: chip.lifted ? NihilStyle.accentText : chip.hidden ? NihilStyle.textSecondary : NihilStyle.text

            width: chip.spot.width
            height: root.chipHeight
            z: chip.dragged ? 3 : 1
            Binding { target: chip; property: "x"; value: chip.spot.x; when: !chip.dragged; restoreMode: Binding.RestoreNone }
            Binding { target: chip; property: "y"; value: chip.spot.y; when: !chip.dragged; restoreMode: Binding.RestoreNone }
            Behavior on x { enabled: root.animated && !chip.dragged; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            Behavior on y { enabled: root.animated && !chip.dragged; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            onXChanged: if (chip.dragged) root.aim(chip.x + chip.width / 2, chip.y + chip.height / 2)
            onYChanged: if (chip.dragged) root.aim(chip.x + chip.width / 2, chip.y + chip.height / 2)

            Rectangle {
                id: face
                anchors.fill: parent
                radius: height / 2
                color: chip.lifted ? NihilStyle.accent : chip.hidden ? "transparent" : grip.containsMouse ? NihilStyle.fillHover : NihilStyle.fill
                border.width: 1
                border.color: chip.lifted ? "transparent" : chip.hidden || grip.containsMouse ? NihilStyle.border : "transparent"
                scale: chip.dragged ? 1.04 : 1
                Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                Behavior on scale { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }

                Row {
                    x: NihilStyle.s(12)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: NihilStyle.s(8)
                    opacity: chip.dim && !chip.lifted ? 0.5 : 1
                    Item {
                        anchors.verticalCenter: parent.verticalCenter
                        width: NihilStyle.s(16)
                        height: width
                        NLogo {
                            visible: chip.part === "logo" && !chip.chosen
                            anchors.centerIn: parent
                            size: NihilStyle.s(17)
                            ink: chip.lifted ? NihilStyle.accentText : "transparent"
                        }
                        Loader {
                            anchors.centerIn: parent
                            active: chip.chosen === "distro"
                            sourceComponent: DistributionMark { size: NihilStyle.s(16); ink: chip.ink }
                        }
                        NIcon {
                            visible: chip.chosen !== "distro" && (chip.chosen.length > 0 || chip.part !== "logo")
                            anchors.centerIn: parent
                            text: chip.chosen || chip.modelData.glyph
                            size: NihilStyle.s(16)
                            color: chip.ink
                        }
                    }
                    NText {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, chip.width - NihilStyle.s(12) - NihilStyle.s(16) - NihilStyle.s(8) - NihilStyle.s(14))
                        text: Translation.tr(chip.modelData.label)
                        elide: Text.ElideRight
                        font.pixelSize: NihilStyle.textSmall
                        font.weight: Font.Medium
                        color: chip.ink
                    }
                }
            }

            NFocusRing {
                shown: root.activeFocus && root.current === chip.part
                round: chip.height / 2
            }

            MouseArea {
                id: grip
                anchors.fill: parent
                hoverEnabled: true
                enabled: !dragEscape.letGo
                cursorShape: chip.dragged ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                drag.target: chip
                drag.minimumX: 0
                drag.maximumX: root.width - chip.width
                drag.minimumY: -chip.height / 2
                drag.maximumY: root.plan.height - chip.height / 2
                onContainsMouseChanged: {
                    if (grip.containsMouse) root.pointed = chip.part
                    else if (root.pointed === chip.part) root.pointed = ""
                }
                onPressed: root.current = chip.part
                drag.onActiveChanged: if (grip.drag.active) root.lift(chip.part, false)
                onReleased: if (chip.dragged) root.drop()
                onCanceled: if (chip.dragged) root.settle()
            }
        }
    }

    NText {
        id: footer
        y: root.plan.height + NihilStyle.s(10)
        width: root.width
        text: root.told
        elide: Text.ElideRight
        font.pixelSize: NihilStyle.textSmall
        color: NihilStyle.textSecondary
    }
}
