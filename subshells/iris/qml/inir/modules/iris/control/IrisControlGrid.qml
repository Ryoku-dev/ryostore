pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.models.quickToggles
import inir.modules.common.widgets
import inir.modules.shared.mediaControls.components
import inir.modules.iris.components
import inir.modules.iris.pieces
import inir.modules.iris.style
import inir.modules.iris.state

Item {
    id: root

    readonly property bool editing: IrisState.controlEdit
    property var targetScreen: null
    property string picker: ""
    function takePickerRequest(): void {
        const wanted = IrisState.controlPickerRequest
        if (wanted.length === 0) return
        root.picker = wanted === "none" ? "" : wanted
        IrisState.controlPickerRequest = ""
    }
    Connections {
        target: IrisState
        function onControlPickerRequestChanged(): void { root.takePickerRequest() }
    }
    Component.onCompleted: root.takePickerRequest()
    // Right click on any tile that has a list (Wi-Fi, Bluetooth) opens it, whatever the tile's shape:
    // a small tile toggles on click and had no way to its networks or devices.
    function togglePicker(list: string): void {
        if (list.length === 0 || root.editing) return
        root.picker = root.picker === list ? "" : list
    }
    property string hint: ""
    readonly property real d: IrisStyle.density
    readonly property var monitor: Brightness.getMonitorForScreen(root.targetScreen)

    readonly property int columns: IrisControlOptions.columns
    readonly property real gap: Math.round(8 * root.d)
    // Album sets its controls a size smaller: the keys are drops of colour, not buttons.
    readonly property real unit: Math.round((root.leaf ? (IrisControlOptions.labelled ? 62 : 54) : IrisControlOptions.labelled ? 70 : 64) * root.d)
    readonly property real discMost: Math.round((root.leaf ? 40 : 46) * root.d)
    readonly property real cell: Math.max(1, (root.width - (root.columns - 1) * root.gap) / root.columns)
    // Set by the panel: the tiles are concentric with the body they lie in.
    property real plateRadius: IrisStyle.radiusTile
    readonly property real tileRadius: root.plateRadius
    // A Design that draws the controls itself (AIRISU: boxes on a printed form) gets each one's state; the grid keeps
    // the clicks, the lists, the carrying and the sizes.
    readonly property bool designed: IrisDesign.has("controlTile")
    // Worn with Album's look: no boxes, smaller marks.
    readonly property bool leaf: IrisDesign.wears("controls")
    // The solid accent belongs to a disc: a whole tile that is on wears its wash, so two lit tiles never outweigh the
    // rest of the panel. The looks whose lit plate is their own matter (Prism's white, Gel, Synth, Nothing) keep it.
    readonly property bool washed: !root.designed && IrisStyle.wornAt("control") === "apple"
    // On is a state, not a fill: it stays readable however faint Fills makes the resting plates.
    function litWash(tint: color, level: real): color { return ColorUtils.applyAlpha(tint, level) }
    // Where a wide tile's disc stands and its name starts; the platter's lines keep to the same two columns.
    readonly property real keySide: Math.round(Math.min((root.leaf ? 34 : 38) * root.d, root.unit - 16 * root.d))
    readonly property real keyInset: Math.round((root.unit - root.keySide) / 2)
    readonly property real keyGap: Math.round(10 * root.d)

    property string carrying: ""
    property bool carryingNew: false
    property point carryPoint: Qt.point(0, 0)
    property point grab: Qt.point(0, 0)
    property int dropIndex: -1
    property string resizing: ""
    property string resizeShape: ""

    readonly property var shapes: {
        Config.revision
        const out = ({})
        for (const id of IrisControlOptions.catalogueIds) {
            const wanted = id === root.resizing ? root.resizeShape : (IrisControlOptions.chosen[id] ?? "")
            out[id] = IrisControlOptions.resolveShape(id, wanted, root.columns)
        }
        return out
    }
    readonly property var base: IrisControlOptions.gridModules.filter(id => id !== root.carrying)
    function orderWith(index: int): var {
        if (root.carrying.length === 0 || index < 0) return root.base
        const list = root.base.slice()
        list.splice(index, 0, root.carrying)
        return list
    }
    readonly property var layout: IrisControlOptions.pack(root.orderWith(root.dropIndex), root.shapes, root.columns)
    readonly property var cellIds: IrisControlOptions.catalogueIds.filter(id => IrisControlOptions.kindOf(id) !== "list")

    function rectOf(spot: var): rect {
        return Qt.rect(Math.round(spot.col * (root.cell + root.gap)), Math.round(spot.row * (root.unit + root.gap)),
            Math.round(spot.w * root.cell + (spot.w - 1) * root.gap), Math.round(spot.h * root.unit + (spot.h - 1) * root.gap))
    }
    function shapeLabel(id: string): string {
        const shape = root.shapes[id]
        return shape ? shape.w + "×" + shape.h : ""
    }

    implicitHeight: root.layout.rows > 0
        ? root.layout.rows * root.unit + (root.layout.rows - 1) * root.gap
        : empty.implicitHeight + Math.round(24 * root.d)

    function contains(point: point): bool {
        const reach = Math.round(28 * root.d)
        return point.x > -reach && point.x < root.width + reach && point.y > -reach && point.y < root.height + reach
    }
    function distanceFor(index: int): real {
        const spot = IrisControlOptions.pack(root.orderWith(index), root.shapes, root.columns).placed[root.carrying]
        const r = root.rectOf(spot)
        return Math.hypot(r.x + r.width / 2 - root.carryPoint.x - root.grabCentre.x,
            r.y + r.height / 2 - root.carryPoint.y - root.grabCentre.y)
    }
    // The slot only moves when another one is clearly closer, so cells do not flicker
    // between two places while the pointer sits on a boundary.
    function nearestIndex(): int {
        if (root.overRemove || !root.contains(root.carryPoint)) return -1
        let best = root.base.length
        let bestDistance = Number.POSITIVE_INFINITY
        for (let i = 0; i <= root.base.length; i++) {
            const distance = root.distanceFor(i)
            if (distance < bestDistance - 0.5) { bestDistance = distance; best = i }
        }
        if (root.dropIndex >= 0 && best !== root.dropIndex
                && bestDistance > root.distanceFor(root.dropIndex) - 0.3 * Math.min(root.cell, root.unit))
            return root.dropIndex
        return best
    }
    property point grabCentre: Qt.point(0, 0)
    property int pendingIndex: -1
    property Item removeZone: null
    property bool overRemove: false
    Timer {
        id: dwell
        interval: 90
        onTriggered: root.dropIndex = root.pendingIndex
    }

    function beginCarry(id: string, point: point, offset: point, isNew: bool): void {
        const shape = root.shapes[id]
        const size = root.rectOf({ col: 0, row: 0, w: shape.w, h: shape.h })
        root.grab = offset
        root.grabCentre = Qt.point(size.width / 2 - offset.x, size.height / 2 - offset.y)
        root.carryingNew = isNew
        root.carryPoint = point
        root.overRemove = false
        root.carrying = id
        root.dropIndex = root.nearestIndex()
    }
    function moveCarry(point: point): void {
        if (root.carrying.length === 0) return
        root.carryPoint = point
        let over = false
        if (!root.carryingNew && root.removeZone && root.removeZone.visible) {
            const local = root.mapToItem(root.removeZone, point.x, point.y)
            over = local.x >= 0 && local.y >= 0 && local.x <= root.removeZone.width && local.y <= root.removeZone.height
        }
        root.overRemove = over
        const next = root.nearestIndex()
        if (next === root.dropIndex) { dwell.stop(); return }
        if (root.dropIndex < 0 || next < 0) { dwell.stop(); root.dropIndex = next; return }
        if (dwell.running && root.pendingIndex === next) return
        root.pendingIndex = next
        dwell.restart()
    }
    function endCarry(): void {
        if (dwell.running) { dwell.stop(); root.dropIndex = root.pendingIndex }
        const id = root.carrying
        const index = root.dropIndex
        const isNew = root.carryingNew
        const removing = root.overRemove
        root.carrying = ""
        root.carryingNew = false
        root.overRemove = false
        root.dropIndex = -1
        if (id.length === 0) return
        if (removing) { IrisControlOptions.remove(id); return }
        if (index < 0) return
        const modulesIndex = index < root.base.length
            ? IrisControlOptions.modules.filter(entry => entry !== id).indexOf(root.base[index])
            : IrisControlOptions.modules.filter(entry => entry !== id).length
        if (isNew) IrisControlOptions.add(id, modulesIndex)
        else IrisControlOptions.move(id, modulesIndex)
    }

    IrisEmpty {
        id: empty
        anchors.centerIn: parent
        width: parent.width
        visible: root.layout.rows === 0
        extent: Math.round(64 * root.d)
        glyph: "dashboard_customize"
        text: root.editing ? Translation.tr("Drag controls in from the side")
            : Translation.tr("Nothing here yet. Arrange it from the header.")
    }

    Rectangle {
        id: landing
        readonly property var spot: root.carrying.length > 0 ? root.layout.placed[root.carrying] : undefined
        readonly property rect area: landing.spot ? root.rectOf(landing.spot) : Qt.rect(0, 0, 0, 0)
        visible: landing.spot !== undefined
        x: landing.area.x
        y: landing.area.y
        width: landing.area.width
        height: landing.area.height
        radius: IrisControlOptions.roundControls ? Math.min(width, height) / 2 : root.tileRadius
        color: IrisStyle.tintFillHover(IrisStyle.accent)
        border.width: 0
    }

    Repeater {
        model: ScriptModel { values: root.cellIds }
        delegate: Item {
            id: cell
            required property string modelData
            readonly property string moduleId: cell.modelData
            readonly property bool placed: IrisControlOptions.gridModules.includes(cell.moduleId) || cell.carried
            readonly property var spot: root.layout.placed[cell.moduleId]
            readonly property var shape: root.shapes[cell.moduleId]
            readonly property rect area: cell.spot ? root.rectOf(cell.spot)
                : root.rectOf({ col: 0, row: 0, w: cell.shape.w, h: cell.shape.h })
            readonly property bool carried: root.carrying === cell.moduleId
            readonly property bool reflows: root.editing && IrisStyle.motionEnabled && !cell.carried

            x: cell.carried ? Math.round(root.carryPoint.x - root.grab.x) : cell.area.x
            y: cell.carried ? Math.round(root.carryPoint.y - root.grab.y) : cell.area.y
            width: cell.area.width
            height: cell.area.height
            z: cell.carried ? 20 : 0
            scale: cell.carried ? 1.04 : 1
            visible: cell.placed

            Behavior on x { enabled: cell.reflows; NumberAnimation { duration: IrisStyle.moveDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
            Behavior on y { enabled: cell.reflows; NumberAnimation { duration: IrisStyle.moveDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
            Behavior on width { enabled: cell.reflows; NumberAnimation { duration: IrisStyle.moveDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
            Behavior on height { enabled: cell.reflows; NumberAnimation { duration: IrisStyle.moveDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
            Behavior on scale { NumberAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }

            Loader {
                id: slot
                anchors.fill: parent
                active: cell.placed
                sourceComponent: {
                    const kind = IrisControlOptions.kindOf(cell.moduleId)
                    return kind === "media" ? mediaModule : kind === "level" ? levelModule
                        : kind === "levels" ? levelsModule : kind === "platter" ? platterModule : controlModule
                }
            }
            // Repeater reuses delegates: onLoaded would only see the first id a cell carried.
            Binding { target: slot.item; property: "moduleId"; value: cell.moduleId; when: slot.item !== null }

            RectangularShadow {
                anchors.fill: parent
                z: -1
                visible: cell.carried
                radius: IrisControlOptions.roundControls ? Math.min(width, height) / 2 : root.tileRadius
                blur: Math.round(22 * root.d)
                offset.y: Math.round(6 * root.d)
                color: IrisStyle.shadow
            }

            MouseArea {
                id: carryArea
                anchors.fill: parent
                visible: root.editing
                hoverEnabled: true
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                property point origin: Qt.point(0, 0)
                property bool moved: false
                onEntered: root.hint = Translation.tr(IrisControlOptions.labelOf(cell.moduleId)) + " · " + root.shapeLabel(cell.moduleId)
                onExited: root.hint = ""
                onPressed: mouse => {
                    carryArea.origin = Qt.point(mouse.x, mouse.y)
                    carryArea.moved = false
                }
                onPositionChanged: mouse => {
                    if (!carryArea.pressed) return
                    const point = carryArea.mapToItem(root, mouse.x, mouse.y)
                    if (!carryArea.moved) {
                        if (Math.hypot(mouse.x - carryArea.origin.x, mouse.y - carryArea.origin.y) < 6 * root.d) return
                        carryArea.moved = true
                        root.beginCarry(cell.moduleId, point, carryArea.origin, false)
                        return
                    }
                    root.moveCarry(point)
                }
                onReleased: {
                    if (carryArea.moved) root.endCarry()
                    carryArea.moved = false
                }
                onCanceled: { carryArea.moved = false; root.carrying = ""; root.dropIndex = -1 }
            }

            IrisControlMark {
                id: removeMark
                visible: root.editing && !cell.carried
                x: -Math.round(width / 3)
                y: -Math.round(height / 3)
                glyph: "remove"
                danger: true
                label: Translation.tr("Take %1 out").arg(Translation.tr(IrisControlOptions.labelOf(cell.moduleId)))
                onHoveredOver: hovered => root.hint = hovered ? removeMark.label : ""
                onActivated: IrisControlOptions.remove(cell.moduleId)
            }
            IrisControlMark {
                id: sizeMark
                readonly property var allowed: IrisControlOptions.shapesFor(cell.moduleId, root.columns)
                readonly property bool shown: root.editing && !cell.carried && sizeMark.allowed.length > 1
                    && (carryArea.containsMouse || sizeMark.active || root.resizing === cell.moduleId)
                opacity: sizeMark.shown ? 1 : 0
                visible: sizeMark.opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
                x: cell.width - Math.round(width * 2 / 3)
                y: cell.height - Math.round(height * 2 / 3)
                glyph: "open_in_full"
                label: Translation.tr("Change the size of %1").arg(Translation.tr(IrisControlOptions.labelOf(cell.moduleId)))
                draggable: true
                onActivated: IrisControlOptions.nextShape(cell.moduleId)
                onDragged: point => {
                    const local = sizeMark.mapToItem(cell, point.x, point.y)
                    const wantW = Math.max(1, Math.round(local.x / (root.cell + root.gap)))
                    const wantH = Math.max(1, Math.round(local.y / (root.unit + root.gap)))
                    let best = sizeMark.allowed[0]
                    let bestScore = Number.POSITIVE_INFINITY
                    for (const name of sizeMark.allowed) {
                        const shape = IrisControlOptions.parseShape(name, root.columns)
                        const score = Math.abs(shape.w - wantW) + Math.abs(shape.h - wantH)
                        if (score < bestScore) { bestScore = score; best = name }
                    }
                    root.resizing = cell.moduleId
                    root.resizeShape = best
                }
                onHoveredOver: hovered => root.hint = hovered ? sizeMark.label : ""
                onDropped: {
                    const shape = root.resizeShape
                    root.resizing = ""
                    if (shape.length > 0 && shape !== root.shapes[cell.moduleId]?.name) IrisControlOptions.setShape(cell.moduleId, shape)
                }
            }
        }
    }

    component ControlState: Item {
        id: ctl
        property string moduleId: ""
        // A wide tile's disc is its switch and the rest of the tile its list. Alone, a VPN's disc is the way to the list.
        property bool keyed: false
        readonly property bool lists: ctl.moduleId === "vpn" && !(ctl.keyed && Vpn.available)
        readonly property QtObject model: modelLoader.item
        Loader {
            id: modelLoader
            sourceComponent: ctl.moduleId === "network" ? networkModel
                : ctl.moduleId === "bluetooth" ? bluetoothModel
                : ctl.moduleId === "vpn" ? vpnModel
                : ctl.moduleId === "hotspot" ? hotspotModel
                : ctl.moduleId === "profiles" ? profilesModel
                : ctl.moduleId === "focus" ? focusModel
                : ctl.moduleId === "gameMode" ? gameModeModel
                : ctl.moduleId === "darkMode" ? darkModeModel
                : ctl.moduleId === "nightLight" ? nightLightModel
                : ctl.moduleId === "idle" ? idleModel
                : ctl.moduleId === "audio" ? audioModel
                : ctl.moduleId === "mic" ? micModel
                : ctl.moduleId === "easyEffects" ? easyEffectsModel
                : ctl.moduleId === "musicRecognition" ? musicModel
                : ctl.moduleId === "osk" ? oskModel
                : ctl.moduleId === "snip" ? snipModel
                : ctl.moduleId === "colorPicker" ? colourModel
                : ctl.moduleId === "warp" ? warpModel
                : ctl.moduleId === "antiFlashbang" ? flashModel : null
        }
        readonly property bool recording: ctl.moduleId === "record" && RecorderStatus.isRecording
        readonly property string label: Translation.tr(IrisControlOptions.labelOf(ctl.moduleId))
        // Do Not Disturb is lit while it silences, the same moon as its bubble and the Island's mark (the shared
        // model is "notifications shown": lit meant the opposite, 11-11).
        readonly property bool quiets: ctl.moduleId === "focus"
        readonly property string glyph: ctl.quiets ? "bedtime"
            : ctl.moduleId === "record" ? (ctl.recording ? "stop_circle" : "radio_button_checked")
            : ctl.moduleId === "devices" ? IrisStyle.soundDeviceGlyph(Audio.defaultSink, false)
            : String(ctl.model?.icon ?? IrisControlOptions.glyphOf(ctl.moduleId))
        readonly property string detail: ctl.quiets ? (Notifications.silent ? Translation.tr("On") : Translation.tr("Off"))
            : ctl.moduleId === "devices" ? Audio.friendlyDeviceName(Audio.defaultSink)
            : ctl.moduleId === "record" ? (ctl.recording ? Translation.tr("Recording") : Translation.tr("With sound"))
            : String(ctl.model?.statusText ?? "")
        readonly property bool lit: ctl.quiets ? Notifications.silent
            : ctl.moduleId === "record" ? ctl.recording
            : ctl.moduleId === "devices" ? root.picker === "devices"
            : Boolean(ctl.model?.toggled ?? false)
        // A VPN button with no VPN still opens its list, which says what to add.
        readonly property bool ready: ctl.moduleId === "record" || ctl.moduleId === "devices" || ctl.moduleId === "vpn"
            || Boolean(ctl.model?.available ?? true)
        readonly property color tint: IrisControlOptions.tintFor(ctl.moduleId)
        readonly property color ink: !ctl.ready ? IrisStyle.textTertiary
            : ctl.lit ? IrisStyle.onTintFor(ctl.tint) : IrisStyle.text
        // What a right click (or the chevron of a wide tile) unfolds under the grid: the list of that thing, or
        // the page of its category.
        readonly property string expands: ctl.moduleId === "network" ? "network"
            : ctl.moduleId === "bluetooth" ? "bluetooth"
            : ctl.moduleId === "vpn" ? "vpn"
            : IrisControlOptions.categoryOf(ctl.moduleId) === "display" ? "display"
            : IrisControlOptions.categoryOf(ctl.moduleId) === "system" ? "system"
            : IrisControlOptions.categoryOf(ctl.moduleId) === "sound" ? "devices" : ""
        readonly property bool listOnClick: ["network", "bluetooth", "vpn"].includes(ctl.moduleId)
        // A connection's name when it says something: a cable's is NetworkManager's generic "Wired connection 1",
        // so a wired network reads Ethernet.
        readonly property string caption: ctl.moduleId === "network" && Network.ethernet && !Network.wifi ? Translation.tr("Ethernet")
            : ["network", "bluetooth", "vpn", "hotspot"].includes(ctl.moduleId) && ctl.lit && ctl.detail.length > 0 ? ctl.detail : ctl.label
        function activate(): void {
            if (!ctl.ready || root.editing) return
            if (ctl.moduleId === "devices" || ctl.lists) { root.togglePicker(ctl.moduleId); return }
            if (ctl.moduleId === "record") {
                const args = Directories.recordCommand.slice()
                args.push(...(ctl.recording ? ["--stop"] : ["--fullscreen", "--sound"]))
                Quickshell.execDetached(args)
                RecorderStatus.scheduleQuickCheck()
                if (!ctl.recording) GlobalStates.controlPanelOpen = false
                return
            }
            if (ctl.moduleId === "snip" || ctl.moduleId === "colorPicker") GlobalStates.controlPanelOpen = false
            Audio.playEvent(ctl.lit ? "toggleOff" : "toggleOn")
            ctl.model?.mainAction()
        }
        readonly property string said: ctl.label + (ctl.detail.length > 0 ? " · " + ctl.detail : "")
        onSaidChanged: if (root.hint.startsWith(ctl.label + " · ")) root.hint = ctl.said
        function hover(on: bool): void {
            root.hint = on ? ctl.said
                : (root.hint.startsWith(ctl.label) ? "" : root.hint)
        }
    }

    component Disc: IrisButton {
        id: discButton
        required property var control
        property bool loose: false
        property real size: root.discMost
        implicitWidth: discButton.size
        implicitHeight: discButton.size
        // Control shape names every switch, the platter's too: tiles and discs never mix.
        readonly property real shape: IrisControlOptions.roundControls || root.leaf ? IrisStyle.capsule(height) : IrisStyle.formOf(discButton.size)
        buttonRadius: discButton.shape
        buttonRadiusPressed: discButton.shape
        colBackground: discButton.skinned ? "transparent" : discButton.control.lit ? discButton.control.tint : IrisStyle.fill
        colBackgroundHover: discButton.skinned || !discButton.control.ready ? discButton.colBackground
            : discButton.control.lit ? ColorUtils.mix(discButton.control.tint, IrisStyle.text, 0.85) : IrisStyle.fillHover
        skinPart: root.designed ? "controlTile" : "button"
        skinData: ({ control: discButton.control, shape: "disc", panel: true, loose: discButton.loose })
        gloss: discButton.control.lit
        Accessible.name: discButton.control.label
        Accessible.checkable: true
        Accessible.checked: discButton.control.lit
        onClicked: discButton.control.activate()
        altAction: () => { if (discButton.control.ready) root.togglePicker(discButton.control.expands) }
        onButtonHoveredChanged: if (!root.editing) discButton.control.hover(buttonHovered)
        MaterialSymbol {
            visible: !root.designed
            anchors.centerIn: parent
            text: discButton.control.glyph
            fill: discButton.control.lit ? 1 : 0
            iconSize: Math.round(Math.min(21 * root.d, discButton.size * 0.46))
            color: discButton.control.ink
        }
    }

    // The name under a disc. A switch says its state in its name (SYSTEM.md §4): on, it reads first; off, it steps
    // back. The accent stays on the disc.
    component DiscCaption: IrisText {
        property var control
        visible: IrisControlOptions.labelled
        text: control?.caption ?? ""
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        color: !(control?.ready ?? false) ? IrisStyle.textTertiary : control.lit ? IrisStyle.text : IrisStyle.textSecondary
        font.pixelSize: IrisStyle.typeFootnote
        font.weight: IrisStyle.weight(control?.lit ? Font.DemiBold : Font.Medium)
    }

    component ControlFace: Item {
        id: face
        property string moduleId: ""
        ControlState { id: faceState; moduleId: face.moduleId; keyed: face.wide }
        readonly property bool wide: width >= root.cell * 1.5 && height < root.unit * 1.5
        readonly property bool disc: IrisControlOptions.roundControls && !face.wide
        readonly property real labelHeight: IrisControlOptions.labelled ? Math.round(16 * root.d) : 0

        Disc {
            visible: face.disc
            control: faceState
            loose: true
            size: Math.round(Math.min(root.discMost, face.width - 8 * root.d, face.height - face.labelHeight - 6 * root.d))
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round((face.height - height - face.labelHeight) / 2)
        }
        DiscCaption {
            control: faceState
            visible: face.disc && IrisControlOptions.labelled
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(2 * root.d)
            width: Math.min(implicitWidth, face.width - 4 * root.d)
        }

        IrisButton {
            id: button
            visible: !face.disc
            anchors.fill: parent
            buttonRadius: IrisControlOptions.roundControls ? Math.min(width, height) / 2 : root.tileRadius
            buttonRadiusPressed: button.buttonRadius
            readonly property bool solid: faceState.lit && !face.wide && !root.washed
            gloss: button.solid
            colBackground: button.skinned ? "transparent" : button.solid ? faceState.tint
                : faceState.lit ? (root.washed ? root.litWash(faceState.tint, 0.2) : IrisStyle.tintFill(faceState.tint)) : IrisStyle.fillQuiet
            colBackgroundHover: button.skinned || !faceState.ready ? button.colBackground
                : button.solid ? ColorUtils.mix(faceState.tint, IrisStyle.text, 0.85)
                : faceState.lit ? (root.washed ? root.litWash(faceState.tint, 0.27) : IrisStyle.tintFillHover(faceState.tint)) : IrisStyle.fillHover
            skinPart: root.designed ? "controlTile" : "button"
            skinData: ({ control: faceState, shape: face.wide ? "wide" : "tile", named: IrisControlOptions.labelled,
                open: faceState.expands.length > 0 && root.picker === faceState.expands,
                key: face.wide ? wideDisc.size : 0, chevron: face.wide && faceState.expands.length > 0 && faceState.ready && face.width >= Math.round(170 * root.d) })
            Accessible.name: faceState.label
            Accessible.checkable: true
            Accessible.checked: faceState.lit
            onClicked: {
                if (!faceState.ready || root.editing) return
                if (face.wide && faceState.listOnClick) root.togglePicker(faceState.expands)
                else faceState.activate()
            }
            altAction: () => { if (faceState.ready) root.togglePicker(faceState.expands) }
            onButtonHoveredChanged: if (!root.editing) faceState.hover(buttonHovered)
        }

        ColumnLayout {
            visible: !face.disc && !face.wide && !root.designed
            anchors.centerIn: parent
            width: face.width
            spacing: Math.round(2 * root.d)
            MaterialSymbol {
                Layout.alignment: Qt.AlignHCenter
                text: faceState.glyph
                fill: faceState.lit ? 1 : 0
                iconSize: Math.round((root.washed ? 23 : 21) * root.d)
                color: faceState.lit && root.washed ? faceState.tint : faceState.ink
            }
            IrisText {
                Layout.alignment: Qt.AlignHCenter
                Layout.maximumWidth: face.width - Math.round(8 * root.d)
                visible: IrisControlOptions.labelled
                text: faceState.label
                horizontalAlignment: Text.AlignHCenter
                // A long name fits by one step of the ladder before it elides.
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: IrisStyle.typeCaption
                elide: Text.ElideRight
                color: faceState.lit ? (root.washed ? IrisStyle.text : faceState.ink) : faceState.ready ? IrisStyle.textSecondary : IrisStyle.textTertiary
                font.pixelSize: IrisStyle.typeFootnote
                font.weight: IrisStyle.weight(faceState.lit ? Font.DemiBold : Font.Medium)
            }
        }

        RowLayout {
            visible: face.wide
            // Under a Design's tile it stays only as the hit areas of its key and chevron.
            opacity: root.designed ? 0 : 1
            anchors.fill: parent
            anchors.leftMargin: Math.round((face.height - wideDisc.height) / 2)
            anchors.rightMargin: Math.round(10 * root.d)
            spacing: Math.round(10 * root.d)
            Disc {
                id: wideDisc
                control: faceState
                size: Math.min(root.keySide, Math.round(face.height - 16 * root.d))
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: Number.POSITIVE_INFINITY
                spacing: 0
                IrisText {
                    id: wideName
                    Layout.fillWidth: true
                    // Its room is the column's, never its own width: IrisText binds that to its text (a loop on a font change).
                    Layout.preferredWidth: 0
                    readonly property real room: parent?.width ?? 0
                    text: faceState.label
                    // A name that fits one line a step down takes it; a longer one takes two, as Apple's "Screen
                    // Mirroring" does; one word too long steps down.
                    readonly property real longestWord: {
                        if (nameMetrics.font.pixelSize <= 0) return 0
                        const whole = nameMetrics.advanceWidth(wideName.text)
                        if (whole * IrisStyle.typeMeta <= wideName.room * IrisStyle.typeLabel) return whole
                        return Math.max(0, ...String(wideName.text).split(/\s+/).map(word => nameMetrics.advanceWidth(word)))
                    }
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    lineHeight: 0.9
                    elide: Text.ElideRight
                    color: faceState.ready ? IrisStyle.text : IrisStyle.textTertiary
                    font.pixelSize: wideName.room > 0 && wideName.longestWord > wideName.room
                        ? Math.max(IrisStyle.typeFootnote, Math.floor(IrisStyle.typeLabel * wideName.room / wideName.longestWord)) : IrisStyle.typeLabel
                    font.weight: IrisStyle.weight(Font.DemiBold)
                    FontMetrics {
                        id: nameMetrics
                        font.family: wideName.defaultFont
                        font.pixelSize: IrisStyle.typeLabel
                        font.weight: IrisStyle.weight(Font.DemiBold)
                        font.letterSpacing: IrisStyle.tracking(IrisStyle.typeLabel)
                    }
                }
                IrisText {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: faceState.ready ? faceState.detail : Translation.tr("Unavailable")
                    // A device or network name fits by one step of the ladder before it elides, as the 1×1 names do.
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: IrisStyle.typeCaption
                    elide: Text.ElideRight
                    color: IrisStyle.textSecondary
                    font.pixelSize: IrisStyle.typeFootnote
                }
            }
            MaterialSymbol {
                visible: faceState.expands.length > 0 && faceState.ready && face.width >= Math.round(170 * root.d)
                text: root.picker === faceState.expands ? "expand_less" : "chevron_right"
                iconSize: Math.round(17 * root.d)
                color: root.picker === faceState.expands ? IrisStyle.accent : IrisStyle.textSecondary
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -Math.round(10 * root.d)
                    enabled: parent.visible && !root.editing
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.togglePicker(faceState.expands)
                }
            }
        }
    }

    Component {
        id: controlModule
        ControlFace {}
    }

    Component {
        id: platterModule
        Rectangle {
            id: platter
            property string moduleId: "platter"
            readonly property bool inRow: platter.width > platter.height * 1.8
            // Named tiles: each connection is a line, its disc and its name beside it, so no name is cut under a disc.
            readonly property bool lines: !platter.inRow && !root.designed && IrisControlOptions.labelled && !IrisControlOptions.roundControls
            readonly property int count: Math.max(1, IrisControlOptions.platterIds.length)
            // Album lays no plate, so its keys stand on the grid's own cells, set left like everything on the page.
            readonly property bool open: root.leaf && !platter.inRow
            readonly property real pad: root.leaf ? 0 : Math.round(8 * root.d)
            // Names follow the panel's own switch: a platter beside unnamed tiles is only its discs.
            readonly property real captionHeight: IrisControlOptions.labelled ? Math.round(14 * root.d) : 0
            readonly property real rowGap: platter.open ? root.gap : Math.round(4 * root.d)
            readonly property real slotWidth: platter.open ? (platter.width - root.gap) / 2 : platter.lines ? platter.width - 2 * platter.pad : platter.inRow ? (platter.width - 2 * platter.pad) / platter.count
                : (platter.width - 2 * platter.pad) / 2
            readonly property real discSize: platter.lines
                ? Math.round(Math.min(root.keySide, (platter.height - 2 * platter.pad - (platter.count - 1) * platter.rowGap) / platter.count))
                : platter.open ? Math.round(Math.min(36 * root.d, root.unit - platter.captionHeight - 6 * root.d))
                : Math.round(Math.min(root.discMost, platter.slotWidth - 12 * root.d,
                platter.inRow ? platter.height - 2 * platter.pad - platter.captionHeight
                    : (platter.height - 2 * platter.pad - platter.rowGap) / 2 - platter.captionHeight))
            readonly property string plateKind: "group"
            radius: root.tileRadius
            color: platterPlate.active ? "transparent" : IrisStyle.fillQuiet
            IrisSkin { id: platterPlate; part: "controlPlate"; host: platter; z: -1 }
            Grid {
                anchors.centerIn: parent
                columns: platter.lines ? 1 : platter.inRow ? platter.count : 2
                columnSpacing: platter.open ? root.gap : 0
                rowSpacing: platter.lines && platter.count > 1
                    ? Math.min(Math.round(12 * root.d), (platter.height - 2 * platter.pad - platter.count * platter.discSize) / (platter.count - 1)) : platter.rowGap
                Repeater {
                    model: IrisControlOptions.platterIds
                    delegate: Item {
                        id: platterSlot
                        required property string modelData
                        width: platter.slotWidth
                        height: platter.open ? root.unit : platter.discSize + (platter.lines ? 0 : platter.captionHeight)
                        readonly property real lead: platter.open ? Math.round((height - platter.discSize - platter.captionHeight - Math.round(3 * root.d)) / 2) : 0
                        ControlState { id: slotControl; moduleId: platterSlot.modelData }
                        // The name acts as its disc does; the disc is the one the keyboard reaches.
                        MouseArea {
                            anchors.fill: parent
                            enabled: platter.lines && !root.editing && slotControl.ready
                            hoverEnabled: enabled
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onContainsMouseChanged: slotControl.hover(containsMouse)
                            onClicked: mouse => mouse.button === Qt.RightButton ? root.togglePicker(slotControl.expands) : slotControl.activate()
                        }
                        Disc {
                            id: slotDisc
                            control: slotControl
                            size: platter.discSize
                            y: platterSlot.lead
                            x: platter.open ? 0 : platter.lines ? root.keyInset - platter.pad + Math.round((root.keySide - width) / 2) : Math.round((parent.width - width) / 2)
                        }
                        DiscCaption {
                            control: slotControl
                            x: platter.lines ? root.keyInset - platter.pad + root.keySide + root.keyGap : 0
                            y: platter.lines ? Math.round((parent.height - height) / 2) : parent.height - height - platterSlot.lead
                            // Never its own implicitWidth: fitting changes that, and the width would chase itself.
                            width: platterSlot.width - x
                            horizontalAlignment: platter.lines || platter.open ? Text.AlignLeft : Text.AlignHCenter
                            font.pixelSize: platter.lines ? IrisStyle.typeMeta : IrisStyle.typeFootnote
                            fontSizeMode: Text.HorizontalFit
                            minimumPixelSize: IrisStyle.typeCaption
                        }
                    }
                }
            }
        }
    }

    Component { id: networkModel; NetworkToggle {} }
    Component { id: bluetoothModel; BluetoothToggle {} }
    Component { id: vpnModel; VpnToggle {} }
    Component { id: hotspotModel; HotspotToggle {} }
    Component { id: profilesModel; PowerProfilesToggle {} }
    Component { id: focusModel; NotificationToggle {} }
    Component { id: gameModeModel; GameModeToggle {} }
    Component { id: darkModeModel; DarkModeToggle {} }
    Component { id: nightLightModel; NightLightToggle {} }
    Component { id: idleModel; IdleInhibitorToggle {} }
    Component { id: audioModel; AudioToggle {} }
    Component { id: micModel; MicToggle {} }
    Component { id: easyEffectsModel; EasyEffectsToggle {} }
    Component { id: musicModel; MusicRecognitionToggle {} }
    Component { id: oskModel; OnScreenKeyboardToggle {} }
    Component { id: snipModel; ScreenSnipToggle {} }
    Component { id: colourModel; ColorPickerToggle {} }
    Component { id: warpModel; CloudflareWarpToggle {} }
    Component { id: flashModel; AntiFlashbangToggle {} }

    component LevelSlider: IrisCapsuleSlider {
        id: level
        property string moduleId: ""
        readonly property real brightness: Number(root.monitor?.brightness ?? Number.NaN)
        readonly property bool ready: level.moduleId === "brightness" ? Boolean(root.monitor?.ready) && Number.isFinite(level.brightness)
            : level.moduleId === "microphone" ? Audio.source !== null : true
        vertical: level.height > level.width
        readout: level.ready && level.span >= Math.round(96 * root.d)
        fillColor: IrisControlOptions.sliderFill
        cornerCap: level.vertical && level.thickness > root.capsule && !IrisControlOptions.roundControls ? root.tileRadius : level.thickness / 2
        enabled: level.ready && !root.editing
        opacity: level.ready ? 1 : 0.45
        muted: level.moduleId === "volume" ? (Audio.sink?.audio?.muted ?? false)
            : level.moduleId === "microphone" ? Audio.micMuted : false
        icon: level.moduleId === "brightness" ? "light_mode"
            : level.moduleId === "microphone" ? (level.muted ? "mic_off" : "mic")
            : level.muted ? "volume_off" : (Audio.value ?? 0) < 0.34 ? "volume_mute" : (Audio.value ?? 0) < 0.67 ? "volume_down" : "volume_up"
        value: !level.ready ? 0 : level.moduleId === "brightness" ? level.brightness
            : level.moduleId === "microphone" ? Math.min(1, Audio.micVolume ?? 0) : Math.min(1, Audio.value ?? 0)
        label: Translation.tr(IrisControlOptions.labelOf(level.moduleId))
        Accessible.name: level.label
        onMoved: next => {
            if (level.moduleId === "brightness") root.monitor?.setBrightness(next)
            else if (level.moduleId === "microphone") Audio.setSourceVolume(next)
            else Audio.setSinkVolume(next)
        }
        onIconClicked: {
            if (level.moduleId === "volume") Audio.toggleMute()
            else if (level.moduleId === "microphone") Audio.toggleMicMute()
        }
    }

    readonly property real capsule: root.discMost
    readonly property real bar: Math.round((root.leaf ? 38 : 44) * root.d)

    Component {
        id: levelModule
        Item {
            id: single
            property string moduleId: ""
            readonly property bool upright: single.height > single.width
            LevelSlider {
                moduleId: single.moduleId
                anchors.centerIn: parent
                width: single.upright ? Math.min(single.width, Math.round(56 * root.d)) : single.width
                height: single.upright ? single.height : Math.min(single.height, Math.round(48 * root.d))
            }
        }
    }

    Component {
        id: levelsModule
        Item {
            id: group
            property string moduleId: "levels"
            readonly property var ids: IrisControlOptions.levelIds.filter(id => id !== "microphone" || Audio.source !== null)
            readonly property int count: Math.max(1, group.ids.length)
            readonly property real space: IrisControlOptions.roundControls && !root.leaf ? Math.round(10 * root.d) : root.gap
            readonly property bool upright: group.height >= group.width * 0.6
            readonly property bool stacked: !group.upright && group.height >= group.count * Math.round(30 * root.d) + (group.count - 1) * group.space
            // Beside tiles a level is as wide as they are; beside discs it stays a slim capsule.
            readonly property real along: group.upright ? Math.min(IrisControlOptions.roundControls ? (root.leaf ? root.cell : root.capsule) : root.cell, (group.width - (group.count - 1) * group.space) / group.count)
                : group.stacked ? Math.min(root.bar, (group.height - (group.count - 1) * group.space) / group.count)
                : (group.width - (group.count - 1) * group.space) / group.count
            Grid {
                anchors.centerIn: parent
                columns: group.stacked ? 1 : group.count
                columnSpacing: group.space
                rowSpacing: group.stacked && group.count > 1
                    ? Math.max(group.space, (group.height - group.count * group.along) / (group.count - 1)) : group.space
                Repeater {
                    model: group.ids
                    delegate: LevelSlider {
                        required property string modelData
                        moduleId: modelData
                        width: group.upright ? group.along : group.stacked ? group.width : group.along
                        height: group.upright ? group.height : group.stacked ? group.along : Math.min(group.height, root.bar)
                    }
                }
            }
        }
    }

    Component {
        id: mediaModule
        Rectangle {
            id: nowPlaying
            property string moduleId: "media"
            readonly property bool strip: nowPlaying.height < root.unit * 1.5
            readonly property bool wide: !nowPlaying.strip && nowPlaying.width > nowPlaying.height * 1.6
            readonly property real pad: Math.round((nowPlaying.strip ? 8 : 12) * root.d)
            readonly property bool hasPlayer: MprisController.activePlayer !== null && MprisController.activePlayer !== undefined
            // Nothing playing: the whole tile is a button for the music app you use most.
            readonly property bool offersMusic: !nowPlaying.hasPlayer && IrisPieces.musicAppName.length > 0
            readonly property string plateKind: "media"
            // A Design may draw the whole tile (`controlMedia`); it reads the player and its state from here.
            readonly property alias playback: media
            readonly property bool live: !root.editing
            readonly property bool drawn: songSkin.active
            radius: nowPlaying.strip && IrisControlOptions.roundControls ? height / 2 : root.tileRadius
            color: nowPlaying.hasPlayer && !nowPlaying.drawn && !mediaPlate.active ? IrisStyle.fillQuiet : "transparent"
            clip: true
            IrisSkin { id: mediaPlate; part: "controlPlate"; host: nowPlaying; wanted: !nowPlaying.drawn; visible: nowPlaying.hasPlayer; z: -1 }
            IrisSkin { id: songSkin; part: "controlMedia"; host: nowPlaying; z: 1 }
            PlayerBase { id: media; player: MprisController.activePlayer; positionUpdatesActive: nowPlaying.visible }
            Loader {
                anchors.fill: parent
                active: nowPlaying.hasPlayer && !nowPlaying.drawn && (Config.options?.iris?.player?.artworkBackground ?? true)
                    && MediaArtwork.displaySource.length > 0
                sourceComponent: IrisMediaBackdrop { source: MediaArtwork.displaySource; radius: nowPlaying.radius }
            }
            IrisButton {
                id: openMusic
                anchors.fill: parent
                visible: !nowPlaying.hasPlayer
                buttonRadius: nowPlaying.radius
                buttonRadiusPressed: nowPlaying.radius
                colBackground: nowPlaying.drawn ? "transparent" : IrisStyle.fillQuiet
                readonly property bool live: nowPlaying.offersMusic && !root.editing && IrisPieces.musicLaunch !== "opening"
                colBackgroundHover: openMusic.live ? IrisStyle.fillHover : openMusic.colBackground
                pointingHandCursor: openMusic.live
                rippleEnabled: openMusic.live
                pressScaleEnabled: openMusic.live
                Accessible.name: IrisPieces.musicDetail
                onClicked: if (openMusic.live) IrisPieces.openMusic()
            }
            // One group in the middle of the tile: the app it offers, the state, and what a tap does or did.
            GridLayout {
                id: idle
                readonly property bool across: nowPlaying.strip || nowPlaying.wide
                readonly property real side: nowPlaying.strip ? Math.min(nowPlaying.height - 2 * nowPlaying.pad, Math.round(44 * root.d))
                    : Math.round((nowPlaying.wide ? 60 : 52) * root.d)
                readonly property real room: nowPlaying.width - 2 * nowPlaying.pad - (idle.across ? idle.side + idle.columnSpacing : 0)
                visible: !nowPlaying.hasPlayer && !nowPlaying.drawn
                anchors.centerIn: parent
                flow: idle.across ? GridLayout.LeftToRight : GridLayout.TopToBottom
                columns: idle.across ? 2 : 1
                rows: idle.across ? 1 : 2
                columnSpacing: Math.round(10 * root.d)
                rowSpacing: Math.round(6 * root.d)
                IrisArtwork {
                    Layout.preferredWidth: idle.side
                    Layout.preferredHeight: idle.side
                    Layout.alignment: Qt.AlignCenter
                    appIcon: IrisPieces.musicAppIcon
                    opacity: IrisPieces.musicLaunch === "opening" ? 0.55 : 1
                    Behavior on opacity { NumberAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }
                }
                ColumnLayout {
                    Layout.alignment: idle.across ? Qt.AlignVCenter : Qt.AlignHCenter
                    spacing: Math.round(2 * root.d)
                    IrisText {
                        Layout.alignment: idle.across ? Qt.AlignLeft : Qt.AlignHCenter
                        Layout.maximumWidth: idle.room
                        text: Translation.tr("Not playing")
                        font.pixelSize: nowPlaying.wide ? IrisStyle.typeBody : IrisStyle.typeLabel
                        font.weight: IrisStyle.weight(Font.DemiBold)
                        elide: Text.ElideRight
                    }
                    IrisText {
                        Layout.alignment: idle.across ? Qt.AlignLeft : Qt.AlignHCenter
                        Layout.maximumWidth: idle.room
                        text: IrisPieces.musicDetail
                        color: IrisPieces.musicLaunch === "failed" ? IrisStyle.danger : IrisStyle.textSecondary
                        font.pixelSize: IrisStyle.typeMeta
                        elide: Text.ElideRight
                    }
                }
            }
            // The cover as the tile's light: from its left side in a row, from its top in a square, gone where the words start.
            IrisArtwork {
                id: leadCover
                readonly property bool leads: IrisStyle.coverMelts && !nowPlaying.drawn && nowPlaying.hasPlayer && !recordSkin.active && coverSlot.source.toString().length > 0
                visible: leadCover.leads
                source: leadCover.leads ? coverSlot.source : ""
                width: playing.across ? Math.round(nowPlaying.height * 1.3) : nowPlaying.width
                // On a square tile the last points stop where the title starts, however many lines it takes.
                height: playing.across ? nowPlaying.height : Math.round(playing.y + words.y + title.y)
                radius: nowPlaying.radius
                melt: 1
                way: playing.across ? 0 : 90
                start: playing.across ? 0.5 : 0.34
                end: 1
            }
            // A strip and a wide tile set the cover, the words and the keys in one row. A square tile sets the cover as
            // large as the keys under it leave room for, with the title beside it, so no corner of the tile stays empty.
            GridLayout {
                id: playing
                readonly property bool across: nowPlaying.strip || nowPlaying.wide
                readonly property real keysHeight: Math.round(30 * root.d)
                visible: nowPlaying.hasPlayer && !nowPlaying.drawn
                anchors.fill: parent
                anchors.margins: nowPlaying.pad
                flow: GridLayout.LeftToRight
                columns: playing.across ? 3 : leadCover.leads ? 1 : 2
                columnSpacing: Math.round((playing.across ? 12 : 10) * root.d)
                rowSpacing: Math.round(6 * root.d)
                // A Design that prints a record its own way (IrisDesign part `recordCover`) draws the cover; it reads
                // `source`, `artist` and `circular` from here.
                Item {
                    id: coverSlot
                    visible: playing.across || !leadCover.leads
                    readonly property real side: playing.across ? nowPlaying.height - 2 * nowPlaying.pad
                        : Math.max(Math.round(40 * root.d), Math.min(Math.round(playing.width * 0.5),
                            playing.height - playing.keysHeight - playing.rowSpacing))
                    readonly property url source: MediaArtwork.displaySource
                    readonly property bool circular: IrisStyle.coverRound && !nowPlaying.wide
                    readonly property string artist: String(media.effectiveArtist ?? "")
                    Layout.preferredWidth: leadCover.leads ? leadCover.width - nowPlaying.pad - playing.columnSpacing : side
                    Layout.preferredHeight: side
                    Layout.alignment: playing.across ? Qt.AlignVCenter : Qt.AlignLeft | Qt.AlignTop
                    IrisArtwork {
                        anchors.fill: parent
                        visible: !recordSkin.active && !leadCover.leads
                        source: coverSlot.source
                        circular: coverSlot.circular
                        radius: circular ? width / 2 : IrisStyle.radiusTile
                    }
                    IrisSkin { id: recordSkin; part: "recordCover"; host: coverSlot }
                }
                ColumnLayout {
                    id: words
                    Layout.fillWidth: true
                    Layout.fillHeight: !nowPlaying.strip
                    Layout.maximumWidth: Number.POSITIVE_INFINITY
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 0
                    Item { Layout.fillHeight: true; visible: !nowPlaying.strip }
                    IrisText {
                        id: title
                        Layout.fillWidth: true
                        text: media.effectiveTitle
                        font.pixelSize: nowPlaying.wide ? IrisStyle.typeBody : IrisStyle.typeLabel
                        font.weight: IrisStyle.weight(Font.DemiBold)
                        wrapMode: playing.across ? Text.NoWrap : Text.Wrap
                        // Two lines at most, so the artist under it is always read whole.
                        maximumLineCount: playing.across ? 1 : 2
                        elide: Text.ElideRight
                    }
                    IrisText {
                        Layout.fillWidth: true
                        text: media.effectiveArtist
                        color: IrisStyle.textSecondary
                        font.pixelSize: IrisStyle.typeMeta
                        elide: Text.ElideRight
                    }
                    Transport {
                        visible: nowPlaying.wide
                        Layout.fillWidth: true
                        Layout.topMargin: Math.round(4 * root.d)
                        player: media
                        live: true
                    }
                    Item { Layout.fillHeight: true; visible: !playing.across && !leadCover.leads }
                }
                Transport {
                    visible: nowPlaying.strip
                    Layout.preferredWidth: Math.round(112 * root.d)
                    player: media
                    live: true
                }
                Transport {
                    visible: !playing.across
                    Layout.columnSpan: playing.columns
                    Layout.fillWidth: true
                    player: media
                    live: true
                }
            }
        }
    }

    component Transport: RowLayout {
        id: transport
        property var player: null
        property bool live: false
        spacing: 0
        Repeater {
            model: [
                { glyph: "fast_rewind", action: "previous" },
                { glyph: transport.player?.effectiveIsPlaying ? "pause" : "play_arrow", action: "toggle" },
                { glyph: "fast_forward", action: "next" }
            ]
            IrisButton {
                id: transportButton
                required property var modelData
                Layout.fillWidth: true
                quiet: true
                enabled: transport.live && !root.editing
                implicitHeight: Math.round(30 * root.d)
                buttonRadius: IrisStyle.capsule(height)
                Accessible.name: transportButton.modelData.action
                onClicked: transportButton.modelData.action === "previous" ? transport.player.previous()
                    : transportButton.modelData.action === "next" ? transport.player.next() : transport.player.togglePlaying()
                MaterialSymbol {
                    anchors.centerIn: parent
                    text: transportButton.modelData.glyph
                    fill: 1
                    iconSize: Math.round((transportButton.modelData.action === "toggle" ? 26 : 20) * root.d)
                    color: transport.live ? IrisStyle.text : IrisStyle.textTertiary
                }
            }
        }
    }
}
