pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common
import inir.services
import inir.modules.nihil.style
import inir.modules.nihil.state

// The dock's strip of glass: the pinned apps, a hairline, the running ones, the key to the app grid. Icons swell under
// the pointer, a pinned icon dragged along the strip takes a new place, an app clicked without a window bounces until
// its window comes. Running apps carry a mark for each window on the side towards the screen's edge, the focused one
// in the accent.
NGlass {
    blurArea: "dock"
    id: root

    required property string output
    required property string edge
    property var options: Config.options?.nihil?.dock
    signal menuAsked(var app, point at)
    // The app under the pointer and its key, or null when the pointer leaves.
    signal pointed(var app, var key)

    readonly property bool vertical: root.edge !== "bottom"
    readonly property var dash: Config.options?.nihil?.dash
    readonly property var activeWorkspace: NihilState.workspacesOn(root.output).find(ws => ws.is_active)
    // Pinned apps, a separator, the running ones; a separator only between two groups.
    readonly property var entries: {
        const list = (TaskbarApps.apps ?? []).filter(app => app.appId !== "SEPARATOR")
        const pinned = list.filter(app => app.pinned)
        const running = list.filter(app => !app.pinned)
        return pinned.length > 0 && running.length > 0 ? [...pinned, { appId: "SEPARATOR" }, ...running] : [...pinned, ...running]
    }
    readonly property var pinnedIds: (TaskbarApps.apps ?? []).filter(app => app.pinned).map(app => app.appId)
    readonly property bool gridKey: (Config.options?.nihil?.modules?.appGrid ?? true) && (root.options?.appGrid ?? true)

    readonly property real iconSize: NihilStyle.s(root.options?.iconSize ?? 36)
    readonly property real magnify: NihilStyle.clamp(Number(root.options?.magnify ?? 0.18), 0, 1)
    // Whole pixels: a cell of 52.8 put every icon between two pixels, and the dock read soft beside the sharp dash.
    // The glass keeps its body as the icons shrink: smaller icons sit in more air, never in a thinner dock.
    readonly property real inset: Math.round(NihilStyle.clamp(root.iconSize * 0.25, NihilStyle.s(8), NihilStyle.s(14)))
    readonly property real cell: Math.round(Math.max(root.iconSize * 1.3, NihilStyle.s(46)))
    readonly property real across: root.cell + root.inset
    // How far a swollen icon reaches past the glass.
    readonly property real reach: root.iconSize * root.magnify
    // A swollen icon is drawn from a picture decoded at its largest and scaled down, never from the small one scaled up.
    readonly property real bigSize: Math.round(root.iconSize * (1 + root.magnify))
    readonly property string tone: root.options?.tone ?? "default"
    // "float" stands clear of the edge; "attached" sits on it, its outer corners past the screen; "panel" runs the whole
    // side with its icons in the middle.
    readonly property string shape: ["attached", "panel"].includes(root.options?.style) ? root.options.style : "float"
    // The length of the whole side, for "panel".
    property real span: 0
    // How far the glass reaches past the screen's edge, so only its inner corners are round.
    readonly property real overhang: root.shape === "attached" ? root.radius : 0
    readonly property real length: root.vertical ? row.implicitHeight + root.inset : row.implicitWidth + root.inset
    readonly property real stretch: root.shape === "panel" ? Math.max(root.span, root.length) : root.length

    implicitWidth: root.vertical ? root.across + root.overhang : root.stretch
    implicitHeight: root.vertical ? root.stretch : root.across + root.overhang
    radius: root.shape === "panel" ? 0 : Math.min(NihilStyle.s(root.options?.radius ?? 22), root.across / 2)
    // In the scheme's own tone the glass keeps the floor that holds its marks over the picture.
    tint: NihilStyle.panelTint(root.tone, root.options?.opacity ?? 0.6)
    readonly property color stripInk: NihilStyle.panelInk(root.tone)
    readonly property color stripAccent: NihilStyle.panelAccent(root.tone, root.tint)
    followPointer: true

    // Where the pointer is along the strip, -1 while it is away; `swellAt` keeps its last place, so the icons settle
    // where it left. Along the strip the swell follows the pointer at once; it grows and settles as the pointer comes and
    // goes (`presence`), never with a jump. Only the icon under it and its two neighbours swell, so none overlaps another.
    property real pointer: -1
    property real swellAt: -1
    property real presence: root.pointer >= 0 ? 1 : 0
    Behavior on presence { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
    HoverHandler {
        onPointChanged: {
            root.pointer = hovered ? (root.vertical ? point.position.y : point.position.x) : -1
            if (root.pointer >= 0) root.swellAt = root.pointer
        }
        onHoveredChanged: if (!hovered) root.pointer = -1
    }
    function swell(center: real): real {
        if (root.swellAt < 0 || root.magnify <= 0 || root.presence <= 0 || drag.key) return 1
        const d = Math.abs(center - root.swellAt) / (root.cell * 1.6)
        return d >= 1 ? 1 : 1 + root.magnify * root.presence * (Math.cos(d * Math.PI) + 1) / 2
    }

    function windowsOf(app: var): var {
        if (!CompositorService.isJay) return NihilState.windowsOfApp(app.appId)
        return (app.toplevels ?? []).map(t => ({
            handle: t, title: t.title ?? "", app_id: t.appId ?? app.appId,
            is_focused: t.activated === true,
            here: typeof CompositorService.jayToplevelOnOutput === "function"
                && CompositorService.jayToplevelOnOutput(t, root.output)
        }))
    }
    function launch(app: var): void {
        const entry = AppSearch.lookupDesktopEntry(app.appId)
        if (!entry) return
        AppSearch.launchEntry(entry)
        root.starting = Object.assign({}, root.starting, { [app.appId]: Date.now() })
        settle.restart()
    }
    function press(app: var): void {
        const windows = root.windowsOf(app)
        const mode = root.dash?.click ?? "activate"
        if (windows.length === 0 || mode === "newWindow") { root.launch(app); return }
        if (CompositorService.isJay) {
            const here = windows.filter(win => win.here)
            const pool = (mode === "preferCurrent" || mode === "workspaceFirst") && here.length > 0 ? here : windows
            const focused = pool.findIndex(win => win.is_focused)
            pool[(focused + 1) % pool.length].handle?.activate()
            return
        }
        const here = windows.filter(win => win.workspace_id === root.activeWorkspace?.id)
        if (mode === "workspaceFirst" && here.length === 0) {
            NiriService.switchToWorkspaceById(windows[0].workspace_id)
            return
        }
        const recent = NiriService.mruWindowIds ?? []
        const pool = mode === "preferCurrent" && here.length > 0 ? here : windows
        const rank = id => { const at = recent.indexOf(id); return at < 0 ? recent.length : at }
        const best = pool.slice().sort((a, b) => rank(a.id) - rank(b.id))[0]
        // A click on the app already in front sends its window away, the way a dock does.
        if (best.is_focused && pool.length === 1 && (root.options?.clickMinimizes ?? true)) MinimizedWindows.minimize(best.id)
        else NiriService.focusWindow(best.id)
    }
    // One notch steps once; a touchpad's small steps add up to a notch first.
    property real wheelRest: 0
    function wheeled(app: var, wheel: var): void {
        const mode = root.dash?.scroll ?? "cycleWindowsAll"
        if ((CompositorService.isJay && mode === "workspace")
            || (mode !== "workspace" && mode !== "cycleWindows" && mode !== "cycleWindowsAll")) {
            wheel.accepted = false
            return
        }
        root.wheelRest += wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x
        if (Math.abs(root.wheelRest) < 120)
            return
        const by = root.wheelRest > 0 ? -1 : 1
        root.wheelRest = 0
        if (mode === "workspace") NihilState.stepWorkspace(root.output, by)
        else root.cycle(app, by)
    }
    function cycle(app: var, by: int): void {
        const everywhere = (root.dash?.scroll ?? "cycleWindowsAll") === "cycleWindowsAll"
        const windows = root.windowsOf(app).filter(win => everywhere || (CompositorService.isJay
            ? win.here : win.workspace_id === root.activeWorkspace?.id))
        if (windows.length === 0) return
        const at = windows.findIndex(win => win.is_focused)
        const next = windows[at < 0 ? (by < 0 ? windows.length - 1 : 0) : (at + by + windows.length) % windows.length]
        if (CompositorService.isJay) next.handle?.activate()
        else NiriService.focusWindow(next.id)
    }

    // Apps asked to start, by id, with when they were asked; each one leaves once its window shows or after a while.
    property var starting: ({})
    Timer {
        id: settle
        interval: 500
        repeat: true
        running: Object.keys(root.starting).length > 0
        onTriggered: {
            const now = Date.now()
            const next = {}
            for (const id in root.starting)
                if (now - root.starting[id] < 8000 && NihilState.windowsOfApp(id).length === 0) next[id] = root.starting[id]
            root.starting = next
        }
    }

    // A pinned icon being dragged, and the place it would take.
    QtObject {
        id: drag
        property var key: null
        property int target: -1
        function finish(): void {
            if (drag.key && drag.target >= 0) {
                const ids = root.pinnedIds.slice()
                const from = ids.indexOf(drag.key.app.appId)
                if (from >= 0 && from !== drag.target) {
                    ids.splice(drag.target, 0, ids.splice(from, 1)[0])
                    const stored = Config.options?.apps?.pinned ?? []
                    Config.setNestedValue(["apps", "pinned"], ids.map(id =>
                        stored.find(p => String(p).toLowerCase() === id) ?? id))
                }
            }
            drag.key = null
            drag.target = -1
        }
    }

    Grid {
        id: row
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: !root.vertical ? 0 : root.edge === "left" ? root.overhang / 2 : -root.overhang / 2
        anchors.verticalCenterOffset: root.vertical ? 0 : -root.overhang / 2
        columns: root.vertical ? 1 : -1
        rows: root.vertical ? -1 : 1

        Repeater {
            // Keyed by app: every change of a window (focus, title) built the list anew, and a plain list rebuilt every
            // icon with it, so a preview lost the icon it stood on and a swell or a drag started over.
            model: ScriptModel { values: root.entries; objectProp: "appId" }
            Item {
                id: slot
                required property var modelData
                required property int index
                readonly property bool separator: slot.modelData.appId === "SEPARATOR"
                width: root.vertical ? root.cell : slot.separator ? root.inset * 2 : root.cell
                height: root.vertical ? (slot.separator ? root.inset * 2 : root.cell) : root.cell

                Rectangle {
                    visible: slot.separator
                    anchors.centerIn: parent
                    width: root.vertical ? root.iconSize * 0.6 : 1
                    height: root.vertical ? 1 : root.iconSize * 0.6
                    color: Qt.alpha(root.stripInk, 0.16)
                }

                MouseArea {
                    id: key
                    readonly property var app: slot.modelData
                    readonly property var windows: root.windowsOf(key.app)
                    readonly property bool urgent: key.windows.some(win => win.is_urgent)
                    readonly property bool launching: !!root.starting[key.app.appId]
                    readonly property real center: (root.vertical ? row.y + slot.y : row.x + slot.x) + (root.vertical ? slot.height : slot.width) / 2
                    readonly property bool dragged: drag.key === key
                    // The pointer is over this icon's span of the strip. It is read from the strip's hover and not from
                    // this area's: the area lost its hover for a moment each time the window's input changed, as a preview
                    // opened, and the preview closed again.
                    readonly property bool under: !slot.separator && root.pointer >= 0
                        && Math.abs(root.pointer - key.center) < (root.vertical ? slot.height : slot.width) / 2
                    property real pressAt: 0
                    property real shift: 0
                    property bool moved: false

                    visible: !slot.separator
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    Accessible.role: Accessible.Button
                    Accessible.name: AppSearch.lookupDesktopEntry(key.app.appId)?.name ?? key.app.appId
                    onUnderChanged: root.pointed(key.under ? key.app : null, key)
                    onPressed: mouse => {
                        key.pressAt = root.vertical ? mouse.y : mouse.x
                        key.moved = false
                        root.pointed(null, key)
                    }
                    onPositionChanged: mouse => {
                        if (!key.pressed || !(mouse.buttons & Qt.LeftButton) || !key.app.pinned) return
                        const moved = (root.vertical ? mouse.y : mouse.x) - key.pressAt
                        if (!key.dragged && Math.abs(moved) < NihilStyle.s(8)) return
                        drag.key = key
                        key.moved = true
                        key.shift = moved
                        const at = Math.round((key.center + moved - (root.vertical ? row.y : row.x) - root.cell / 2) / root.cell)
                        drag.target = NihilStyle.clamp(at, 0, root.pinnedIds.length - 1)
                    }
                    onReleased: {
                        if (key.dragged) {
                            key.shift = 0
                            drag.finish()
                        }
                    }
                    onClicked: mouse => {
                        if (key.moved) return
                        if (mouse.button === Qt.MiddleButton) root.launch(key.app)
                        else if (mouse.button === Qt.RightButton) root.menuAsked(key.app, key.mapToItem(null, mouse.x, mouse.y))
                        else root.press(key.app)
                    }
                    onWheel: wheel => root.wheeled(key.app, wheel)

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: root.inset / 4
                        radius: NihilStyle.r(14)
                        color: key.urgent ? Qt.alpha(root.stripAccent, 0.22) : "transparent"
                    }

                    NAppIcon {
                        id: icon
                        readonly property real grow: key.dragged ? 1.08 : root.swell(key.center)
                        anchors.centerIn: parent
                        appId: key.app.appId
                        size: root.iconSize
                        visible: !big.visible
                        opacity: key.dragged ? 0.85 : 1
                        transformOrigin: root.edge === "left" ? Item.Left : root.edge === "right" ? Item.Right : Item.Bottom
                        // A press sinks the icon a little and lets it back, on its own easing.
                        property real sink: key.pressed && !key.dragged ? 0.92 : 1
                        Behavior on sink { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
                        scale: icon.grow * icon.sink
                        // A pinned icon follows the hand while dragged; a starting app hops away from the edge.
                        transform: Translate {
                            x: root.vertical ? (root.edge === "left" ? hop.offset : -hop.offset) : key.shift
                            y: root.vertical ? key.shift : -hop.offset
                        }
                    }
                    // The same icon while it is swollen: decoded large and mipmapped, so it stays sharp at every size. It
                    // stands on the small one's foot (the side towards the edge), where both scale from.
                    NAppIcon {
                        id: big
                        readonly property real over: root.bigSize / root.iconSize
                        visible: root.bigSize > root.iconSize && icon.scale > 1.005
                        appId: key.app.appId
                        size: root.bigSize
                        width: root.bigSize
                        height: root.bigSize
                        mipmap: true
                        x: root.edge === "left" ? icon.x : root.edge === "right" ? icon.x + icon.width - width : icon.x + (icon.width - width) / 2
                        y: root.vertical ? icon.y + (icon.height - height) / 2 : icon.y + icon.height - height
                        opacity: icon.opacity
                        transformOrigin: icon.transformOrigin
                        scale: icon.scale / big.over
                        transform: Translate {
                            x: root.vertical ? (root.edge === "left" ? hop.offset : -hop.offset) : key.shift
                            y: root.vertical ? key.shift : -hop.offset
                        }
                    }
                    QtObject {
                        id: hop
                        property real offset: 0
                    }
                    SequentialAnimation {
                        running: key.launching && root.visible && root.opacity > 0 && NihilStyle.motion > 0
                        loops: Animation.Infinite
                        onStopped: hop.offset = 0
                        NumberAnimation { target: hop; property: "offset"; to: root.iconSize * 0.28; duration: NihilStyle.ms(260); easing.type: Easing.OutQuad }
                        NumberAnimation { target: hop; property: "offset"; to: 0; duration: NihilStyle.ms(340); easing.type: Easing.OutCubic }
                        PauseAnimation { duration: NihilStyle.ms(180) }
                    }

                    // Running marks, on the side towards the edge of the screen, one for each window up to four, the
                    // focused one in the accent: dots, the focused one drawn long, or a line, cut in dashes for more than one.
                    Grid {
                        id: marks
                        readonly property bool line: (root.dash?.runningStyle ?? "dot") === "line"
                        readonly property int count: Math.min(key.windows.length, 4)
                        visible: (root.dash?.runningDots ?? true) && key.windows.length > 0 && !key.dragged
                        columns: root.vertical ? 1 : -1
                        rows: root.vertical ? -1 : 1
                        spacing: NihilStyle.s(3)
                        x: root.vertical ? (root.edge === "left" ? NihilStyle.s(1) : parent.width - width - NihilStyle.s(1)) : (parent.width - width) / 2
                        y: root.vertical ? (parent.height - height) / 2 : parent.height - height - NihilStyle.s(1)
                        Repeater {
                            model: marks.count
                            Rectangle {
                                required property int index
                                readonly property bool lit: key.windows[index]?.is_focused ?? false
                                readonly property real long_: marks.line ? (marks.count > 1 ? NihilStyle.s(8) : root.iconSize * 0.42)
                                    : lit ? NihilStyle.s(12) : NihilStyle.s(4)
                                width: root.vertical ? NihilStyle.s(4) : long_
                                height: root.vertical ? long_ : NihilStyle.s(4)
                                radius: NihilStyle.s(2)
                                color: lit ? root.stripAccent : Qt.alpha(root.stripInk, 0.62)
                                Behavior on width { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
                                Behavior on height { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
                            }
                        }
                    }
                }

                // Where a dragged icon would land.
                Rectangle {
                    visible: drag.key !== null && drag.key !== key && !slot.separator && root.pinnedIds[drag.target] === slot.modelData.appId
                    width: root.vertical ? root.iconSize * 0.7 : NihilStyle.s(3)
                    height: root.vertical ? NihilStyle.s(3) : root.iconSize * 0.7
                    radius: NihilStyle.s(2)
                    color: root.stripAccent
                    readonly property bool after: drag.target > root.pinnedIds.indexOf(drag.key?.app?.appId ?? "")
                    x: root.vertical ? (parent.width - width) / 2 : (after ? parent.width - width : 0)
                    y: root.vertical ? (after ? parent.height - height : 0) : (parent.height - height) / 2
                }
            }
        }

        Item {
            visible: root.gridKey && root.entries.length > 0
            width: root.vertical ? root.cell : root.inset * 2
            height: root.vertical ? root.inset * 2 : root.cell
            Rectangle {
                anchors.centerIn: parent
                width: root.vertical ? root.iconSize * 0.6 : 1
                height: root.vertical ? 1 : root.iconSize * 0.6
                color: Qt.alpha(root.stripInk, 0.16)
            }
        }
        NButton {
            visible: root.gridKey
            width: root.cell
            height: root.cell
            tone: "transparent"
            ink: root.stripInk
            hoverFill: Qt.alpha(root.stripInk, 0.11)
            hoverBorder: Qt.alpha(root.stripInk, 0.1)
            icon: "apps"
            iconSize: root.iconSize * 0.56
            Accessible.name: Translation.tr("Show apps")
            onClicked: {
                NihilState.askedOn = root.output
                NihilState.toggleOverview("apps")
            }
        }
    }
}
