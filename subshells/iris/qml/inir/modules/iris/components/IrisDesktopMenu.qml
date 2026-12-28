pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.field as Field
import inir.modules.iris.frame
import inir.modules.iris.state

Loader {
    id: root

    property var model: []
    // Several menus can be alive at once (one closing as another opens): each leases the chassis under its own key.
    readonly property string leaseKey: "menu:" + Math.random().toString(36).slice(2, 10)
    // What the open menu shows, fixed when it opens: a live model rebuilt the rows while the popup was
    // mapped, the popup resized, and its input landed rows away from what was drawn.
    property var shown: []
    property Item anchorItem: parent
    // "" opens at the point, up/down/left/right beside the anchor, "over" lays entry `overIndex` on the anchor (a pop-up
    // button: what is chosen opens under the pointer, its text where the button's text was, `overTextX` into the anchor).
    property string opensToward: ""
    property int overIndex: -1
    property real overTextX: 0
    // Where the opening click landed, in the anchor's coordinates. A Niri window cannot know where it sits on screen, so
    // a menu anchored in one places itself from the pointer: the screen position under it, less this point.
    property point pointerAt: Qt.point(-1, -1)
    // A menu where no entry carries a mark gives its text the whole row instead of an empty column.
    readonly property bool marked: (root.shown ?? []).some(entry => String(entry?.iconName ?? "").length > 0
        || String(entry?.image ?? "").length > 0 || String(entry?.tint ?? "").length > 0)
    readonly property real d: IrisStyle.density
    readonly property bool compact: IrisStyle.menuCompact
    // Album's menus are a desktop's own: a line of text, never a card (macOS: 13 px on short rows).
    readonly property bool album: IrisDesign.album
    readonly property real rowHeight: Math.round((root.compact ? (root.album ? 24 : 28) : 30) * root.d)
    readonly property int textSize: root.album && root.compact ? IrisStyle.typeLabel - 1 : IrisStyle.typeBody
    readonly property real glyphSize: Math.round((root.compact ? 15 : 16) * root.d)
    readonly property real pad: Math.round((root.compact ? 4 : 6) * root.d)
    readonly property real separatorHeight: Math.round((root.compact ? 9 : 11) * root.d)
    readonly property real headerHeight: Math.round((root.compact ? 34 : 38) * root.d)
    // A hero's wallpaper decodes at the menu's widest, whatever this menu's width: one size per screen, so a copy kept
    // warm outside the popup (IrisDesktopMenuPart) is the same cached image, and the hero shows on the menu's first frame.
    function heroDecodeSize(screen: var, dpr: real): size {
        const w = Math.round((root.album ? 96 : 320) * root.d * (dpr > 0 ? dpr : 1))
        return Qt.size(w, Math.round(w * (screen?.height ?? 1080) / Math.max(1, screen?.width ?? 1920)))
    }

    function requestOpen(): void {
        const other = GlobalStates.activeContextMenu
        if (other && other !== root && !openAfterOther.waited) {
            other.active = false
            openAfterOther.waited = true
            openAfterOther.restart()
            return
        }
        openAfterOther.waited = false
        closeFallback.stop()
        // The rows exist before the window does, so its first frame (and the entry it lights) is the right one.
        root.shown = root.model
        // The click that asks again has usually already ended this popup's grab; moving a popup the
        // compositor dismissed left a ghost that opened anywhere and could not be closed.
        if (root.active) {
            root.active = false
            openAgain.restart()
            return
        }
        root.active = true
    }
    // Wayland parents a new grabbing popup to the topmost one: open only once the other is gone.
    Timer { id: openAfterOther; property bool waited: false; interval: 50; onTriggered: root.requestOpen() }
    Timer { id: openAgain; interval: 80; onTriggered: root.active = true }
    function close(): void {
        if (root.item) root.item.dismiss()
        else root.active = false
    }
    Timer {
        id: closeFallback
        interval: IrisStyle.duration(IrisStyle.recedeDuration) + 250
        onTriggered: root.active = false
    }

    // A grabbing popup left open under the region selector steals its input and resizes it.
    Connections {
        target: GlobalStates
        function onRegionSelectorOpenChanged(): void { if (GlobalStates.regionSelectorOpen) root.active = false }
    }

    active: false
    onActiveChanged: {
        if (active) root.shown = root.model
        if (active) {
            GlobalStates.activeContextMenu = root
            GlobalStates.activeContextMenuCount++
        } else {
            if (GlobalStates.activeContextMenu === root) GlobalStates.activeContextMenu = null
            GlobalStates.activeContextMenuCount--
        }
    }

    // A full-screen Overlay layer, not an xdg-popup: the menu is drawn where the surface already is,
    // so input can never land elsewhere, and the rest of the surface is the outside click.
    sourceComponent: PanelWindow {
        id: popup
        readonly property var anchorWindow: root.anchorItem?.QsWindow.window ?? null
        screen: popup.anchorWindow?.screen ?? null
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell:iris-menu"
        Field.IrisBlurRegion {
            id: placeBlur
            window: popup
            shapes: menu.blurShapes
            windowWidth: popup.width
            windowHeight: popup.height
        }
        WlrLayershell.keyboardFocus: PolkitService.active ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
        anchors { top: true; bottom: true; left: true; right: true }
        // Counted for as long as the popup exists, so a menu unloaded with its page never keeps a host off the keyboard.
        Component.onCompleted: IrisState.menusUp++
        Component.onDestruction: IrisState.menusUp = Math.max(0, IrisState.menusUp - 1)
        // It goes with the window that opened it: Settings put away by its key left the menu over the desktop.
        Connections {
            target: popup.anchorWindow
            ignoreUnknownSignals: true
            function onVisibleChanged(): void { if (!popup.anchorWindow.visible) root.close() }
        }

        readonly property real edge: Math.round(8 * root.d)
        readonly property real gap: Math.round(6 * root.d)

        // Where a layer window sits on its output follows from its anchors, size and margins; a Niri window's from the
        // pointer (`pointerAt`), once it is over this layer.
        readonly property bool anchorPlaced: popup.anchorWindow?.anchors !== undefined
        property point pointerOrigin: Qt.point(NaN, NaN)
        readonly property bool placed: popup.anchorPlaced || Number.isFinite(popup.pointerOrigin.x) || pointerWait.expired
        Timer { id: pointerWait; property bool expired: false; interval: 250; running: !popup.anchorPlaced; onTriggered: expired = true }
        function takePointer(px: real, py: real): void {
            if (popup.anchorPlaced || Number.isFinite(popup.pointerOrigin.x) || root.pointerAt.x < 0 || !root.anchorItem) return
            const at = root.anchorItem.mapToItem(null, root.pointerAt.x, root.pointerAt.y)
            popup.pointerOrigin = Qt.point(Math.round(px - at.x), Math.round(py - at.y))
        }
        function originOf(w: var): point {
            if (!w || !w.screen) return Qt.point(0, 0)
            if (w === popup.anchorWindow && Number.isFinite(popup.pointerOrigin.x)) return popup.pointerOrigin
            const a = w.anchors ?? ({})
            const m = w.margins ?? ({})
            const x = a.left ? Number(m.left ?? 0) : a.right ? w.screen.width - w.width - Number(m.right ?? 0) : (w.screen.width - w.width) / 2
            const y = a.top ? Number(m.top ?? 0) : a.bottom ? w.screen.height - w.height - Number(m.bottom ?? 0) : (w.screen.height - w.height) / 2
            return Qt.point(x, y)
        }
        readonly property rect target: {
            void (popup.width + popup.height)
            const item = root.anchorItem
            if (!item) return Qt.rect(popup.width / 2, popup.height / 2, 1, 1)
            const o = popup.originOf(popup.anchorWindow)
            const p = item.mapToItem(null, 0, 0)
            return Qt.rect(o.x + p.x, o.y + p.y, root.opensToward.length > 0 ? item.width : 1, root.opensToward.length > 0 ? item.height : 1)
        }
        // A menu from a piece or a capsule is placed as every body that opens from one (IrisFrame.place, as the Control
        // Center and the cards): the theme's air from what opened it, inside the frame, flipping where the screen says.
        readonly property bool fromEdge: ["up", "down", "left", "right"].includes(root.opensToward)
        readonly property var besides: popup.fromEdge ? IrisFrame.besides(popup.screen?.name ?? "", popup.target, true) : []
        readonly property var placement: popup.fromEdge
            ? IrisFrame.place(popup.target, menu.width, menu.height, popup.width, popup.height, menu.baseRadius, popup.besides, IrisFrame.bodyAir, popup.screen?.name ?? "") : null
        readonly property string toward: popup.placement
            ? (popup.placement.sideways ? (popup.placement.towardsLeft ? "left" : "right") : (popup.placement.towardsUp ? "up" : "down"))
            : root.opensToward
        // At the pointer: the frame's air at the sides, and clear of the Island and the Dock above and below.
        readonly property real roomLeft: IrisFrame.wallOn("left") + IrisFrame.musicReach("left") + IrisFrame.bodyMargin
        readonly property real roomRight: popup.width - IrisFrame.wallOn("right") - IrisFrame.musicReach("right") - IrisFrame.bodyMargin
        readonly property real roomTop: IrisFrame.safeInset("top", popup.screen?.name ?? "") + IrisFrame.bodyMargin
        readonly property real roomBottom: popup.height - IrisFrame.safeInset("bottom", popup.screen?.name ?? "") - IrisFrame.bodyMargin
        function clampX(x: real): real { return Math.round(Math.max(popup.roomLeft, Math.min(popup.roomRight - menu.width, x))) }
        function clampY(y: real): real { return Math.round(Math.max(popup.roomTop, Math.min(popup.roomBottom - menu.height, y))) }
        readonly property bool flipX: root.opensToward.length === 0 && popup.target.x + menu.width > popup.roomRight
        readonly property bool flipY: root.opensToward.length === 0 && popup.target.y + menu.height > popup.roomBottom

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            hoverEnabled: !popup.anchorPlaced
            // The layer maps under a pointer that has not moved: its entry already says where it is.
            onEntered: popup.takePointer(mouseX, mouseY)
            onPositionChanged: mouse => popup.takePointer(mouse.x, mouse.y)
            onPressed: root.close()
        }
        // The entry laid over the anchor, measured from the menu's top: rows, separators and headers above it.
        readonly property real overTop: {
            let top = root.pad
            const list = root.shown ?? []
            for (let i = 0; i < Math.min(root.overIndex, list.length); i++) {
                const type = list[i]?.type
                top += (type === "separator" ? root.separatorHeight
                    : type === "header" ? root.headerHeight : root.rowHeight) + column.spacing
            }
            return top
        }
        readonly property real textInset: Math.round((root.compact ? 8 : 10) * root.d)
            + (root.marked ? Math.round((root.compact ? 18 : 20) * root.d) + Math.round((root.compact ? 8 : 10) * root.d) : 0)

        readonly property var stops: {
            const list = []
            ;(root.shown ?? []).forEach((entry, index) => {
                if (entry?.type !== "separator" && entry?.type !== "place" && entry?.type !== "header" && entry?.enabled !== false) list.push({ entry: index, tile: -1 })
                if (entry?.type === "hero" && entry?.secondary) list.push({ entry: index, tile: 0 })
            })
            return list
        }
        property int stop: -1
        // The rows that a digit takes, in order: 1 to 9 choose them from the keyboard.
        readonly property var rowStops: popup.stops.filter(s => s.tile < 0 && root.shown[s.entry]?.type !== "hero")
        function codeOf(entry: int): int {
            const i = popup.rowStops.findIndex(s => s.entry === entry)
            return i >= 0 && i < 9 ? i + 1 : 0
        }
        function isStop(entry: int, tile: int): bool {
            const s = popup.stops[popup.stop]
            return s !== undefined && s.entry === entry && s.tile === tile
        }
        function focusStop(entry: int, tile: int): void {
            popup.stop = popup.stops.findIndex(s => s.entry === entry && s.tile === tile)
        }
        function run(action): void {
            popup.dismiss()
            if (action) action()
        }
        function choose(entry): void {
            if (entry?.keepOpen) {
                if (entry.action) entry.action()
                Qt.callLater(() => { root.shown = root.model })
            } else popup.run(entry?.action)
        }
        function runStop(): void {
            const s = popup.stops[popup.stop]
            if (!s) return
            const entry = root.shown[s.entry]
            if (s.tile >= 0) popup.run(entry.type === "hero" ? entry.secondary?.action : entry.items[s.tile].action)
            else popup.choose(entry)
        }

        function dismiss(): void {
            menu.open = false
            closeFallback.restart()
        }

        Item {
            id: keys
            anchors.fill: parent
            focus: true
            Component.onCompleted: {
                Qt.callLater(() => keys.forceActiveFocus())
                if (root.opensToward === "over" && root.overIndex >= 0) popup.focusStop(root.overIndex, -1)
            }

            Keys.onPressed: event => {
                const count = popup.stops.length
                if (event.key === Qt.Key_Escape) popup.dismiss()
                else if (count > 0 && (event.key === Qt.Key_Down || event.key === Qt.Key_Tab || event.key === Qt.Key_Right))
                    popup.stop = (popup.stop + 1) % count
                else if (count > 0 && (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab || event.key === Qt.Key_Left))
                    popup.stop = (popup.stop - 1 + count) % count
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) popup.runStop()
                else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9 && popup.rowStops[event.key - Qt.Key_1]) {
                    popup.focusStop(popup.rowStops[event.key - Qt.Key_1].entry, -1)
                    popup.runStop()
                } else return
                event.accepted = true
            }
        }

        IrisMorphSurface {
            motionSurface: "menus"
            id: menu
            compositorBlurred: true
            blurWhileReceding: false
            ownField: true
            overlay: true
            chassisKey: root.leaseKey
            fieldBacked: menu.chassisLeases
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; z: -1 }
            open: popup.placed
            readonly property real seed: Math.round(28 * root.d)
            origin: ({ x: popup.toward === "left" ? menu.x + menu.width - menu.seed
                    : popup.toward === "right" ? menu.x
                    : popup.toward.length > 0 ? Math.max(menu.x, Math.min(menu.x + menu.width - menu.seed, popup.target.x + popup.target.width / 2 - menu.seed / 2))
                    : popup.flipX ? menu.x + menu.width - menu.seed : menu.x,
                y: popup.toward === "up" ? menu.y + menu.height - menu.seed
                    : popup.toward === "down" ? menu.y
                    : popup.toward.length > 0 ? Math.max(menu.y, Math.min(menu.y + menu.height - menu.seed, popup.target.y + popup.target.height / 2 - menu.seed / 2))
                    : popup.flipY ? menu.y + menu.height - menu.seed : menu.y,
                width: menu.seed, height: menu.seed, radius: menu.seed / 2 })
            contentReady: column.implicitHeight > 0
            readonly property real baseRadius: IrisStyle.surfaceRadius("menus", root.compact ? IrisStyle.radiusTile : IrisStyle.radiusCard)
            radius: menu.baseRadius
            readonly property var cornerRadii: IrisFrame.cornersOf({ radius: menu.radius, corners: menu.corners })
            // Near a frame corner or the fillet it opens from, the corner that faces that curve nests in it by the air
            // between them; the other three keep the menu's own.
            corners: popup.placement
                ? IrisFrame.nestRadius({ x: menu.x, y: menu.y, width: menu.width, height: menu.height }, menu.baseRadius,
                    popup.target, IrisStyle.fuse, popup.width, popup.height, popup.besides)
                : null
            light: IrisStyle.surfaceLight("menus", IrisStyle.wallpaperLight)
            lightFrom: popup.toward === "up" ? "bottom" : popup.toward === "left" ? "right" : popup.toward === "right" ? "left" : "top"
            x: popup.placement ? Math.round(popup.placement.x)
                : popup.toward === "over" ? popup.clampX(popup.target.x + root.overTextX - root.pad - popup.textInset)
                : popup.toward === "left" ? popup.clampX(popup.target.x - menu.width - popup.gap)
                : popup.toward === "right" ? popup.clampX(popup.target.x + popup.target.width + popup.gap)
                : popup.toward.length > 0 ? popup.clampX(popup.target.x + popup.target.width / 2 - menu.width / 2)
                : popup.clampX(popup.flipX ? popup.target.x - menu.width : popup.target.x)
            y: popup.placement ? Math.round(popup.placement.y)
                : popup.toward === "over" ? popup.clampY(popup.target.y + popup.target.height / 2 - popup.overTop - root.rowHeight / 2)
                : popup.toward === "up" ? popup.clampY(popup.target.y - menu.height - popup.gap)
                : popup.toward === "down" ? popup.clampY(popup.target.y + popup.target.height + popup.gap)
                : popup.toward.length > 0 ? popup.clampY(popup.target.y + popup.target.height / 2 - menu.height / 2)
                : popup.clampY(popup.flipY ? popup.target.y - menu.height : popup.target.y)
            // Long labels (a file name, a tray item) elide inside the cap instead of stretching the menu.
            // Over a pop-up button it is at least as wide as the button, so the button never shows past it.
            width: Math.round(Math.min((root.compact ? 300 : 320) * root.d,
                Math.max((root.compact ? 176 : 204) * root.d, column.implicitWidth + 2 * root.pad,
                    // The ask, not popup.toward: that one reads this width back through the placement, and only the ask says "over".
                    root.opensToward === "over" ? popup.target.width - root.overTextX + root.pad + popup.textInset : 0)))
            height: Math.round(column.implicitHeight + 2 * root.pad)
            onClosed: if (!menu.open) root.active = false

            ColumnLayout {
                id: column
                x: root.pad
                y: root.pad
                width: menu.width - 2 * root.pad
                spacing: Math.round((root.compact ? 1 : 2) * root.d)

                Repeater {
                    model: root.shown
                    delegate: Loader {
                        id: row
                        required property var modelData
                        required property int index
                        // The first row's upper corners and the last row's lower ones sit a pad inside the menu's own:
                        // concentric with them, so a nested corner's plate nests too.
                        function nestedAt(which: string, floor: real): real {
                            const edge = which[0] === "t" ? row.index === 0 : row.index === root.shown.length - 1
                            return IrisStyle.concentric(edge ? menu.cornerRadii[which] : menu.radius, root.pad, floor)
                        }
                        Layout.fillWidth: true
                        sourceComponent: row.modelData?.type === "separator" ? separatorComponent
                            : row.modelData?.type === "header" ? headerComponent
                            : row.modelData?.type === "hero" ? (root.album ? heroRowComponent : heroComponent)
                            : row.modelData?.type === "place" ? placeComponent : itemComponent

                        Component {
                            id: placeComponent
                            Item {
                                implicitHeight: picker.height + Math.round(10 * root.d)
                                IrisPlacePicker {
                                    id: picker
                                    anchors.centerIn: parent
                                    place: String(row.modelData?.place ?? "")
                                    fx: Number(row.modelData?.fx ?? 0.5)
                                    fy: Number(row.modelData?.fy ?? 0.5)
                                    hasIsland: row.modelData?.hasIsland === true
                                    label: String(row.modelData?.label ?? "")
                                    onPlaced: zone => popup.run(() => row.modelData.action(zone))
                                    onPlacedFree: (x, y) => popup.run(() => row.modelData.freeAction(x, y))
                                }
                            }
                        }

                        Component {
                            id: headerComponent
                            RowLayout {
                                implicitHeight: root.headerHeight
                                spacing: Math.round(9 * root.d)
                                Item { implicitWidth: Math.round(4 * root.d) }
                                IconImage {
                                    visible: String(row.modelData?.image ?? "").length > 0
                                    implicitSize: Math.round((root.compact ? 20 : 24) * root.d)
                                    source: String(row.modelData?.image ?? "")
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    IrisText {
                                        Layout.fillWidth: true
                                        text: String(row.modelData?.text ?? "")
                                        font.pixelSize: root.textSize
                                        font.weight: IrisStyle.weight(Font.DemiBold)
                                        elide: Text.ElideRight
                                    }
                                    IrisText {
                                        Layout.fillWidth: true
                                        visible: text.length > 0
                                        text: String(row.modelData?.detail ?? "")
                                        color: IrisStyle.muted
                                        font.pixelSize: root.compact ? IrisStyle.typeFootnote : IrisStyle.typeMeta
                                        elide: Text.ElideRight
                                    }
                                }
                                Item { implicitWidth: Math.round(4 * root.d) }
                            }
                        }

                        Component {
                            id: separatorComponent
                            Item {
                                implicitHeight: root.separatorHeight
                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: Math.round(12 * root.d)
                                    width: parent.width - Math.round(24 * root.d)
                                    height: 1
                                    color: root.album ? IrisStyle.hairline : IrisStyle.hairlineStrong
                                }
                            }
                        }

                        // Album says the wallpaper on one line: the picture small, its name, and the way to the next one.
                        Component {
                            id: heroRowComponent
                            MouseArea {
                                id: heroRow
                                readonly property bool lit: popup.isStop(row.index, -1)
                                readonly property var secondary: row.modelData?.secondary ?? null
                                readonly property real aspect: (popup.screen?.height ?? 1080) / Math.max(1, popup.screen?.width ?? 1920)
                                implicitWidth: heroThumb.x + heroThumb.width + heroName.implicitWidth + heroNext.width + Math.round(16 * root.d)
                                implicitHeight: Math.round((root.compact ? 36 : 40) * root.d)
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                Accessible.role: Accessible.Button
                                Accessible.name: row.modelData?.text ?? ""
                                onContainsMouseChanged: if (containsMouse) popup.focusStop(row.index, -1)
                                onClicked: popup.choose(row.modelData)
                                Rectangle {
                                    anchors.fill: parent
                                    radius: IrisStyle.concentric(menu.radius, root.pad, IrisStyle.radiusChip)
                                    topLeftRadius: row.nestedAt("tl", IrisStyle.radiusChip)
                                    topRightRadius: row.nestedAt("tr", IrisStyle.radiusChip)
                                    bottomLeftRadius: row.nestedAt("bl", IrisStyle.radiusChip)
                                    bottomRightRadius: row.nestedAt("br", IrisStyle.radiusChip)
                                    color: heroRow.lit ? IrisStyle.tintFill(IrisStyle.accent) : ColorUtils.applyAlpha(IrisStyle.accent, 0)
                                    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(90); easing.type: IrisStyle.feedbackEasing } }
                                }
                                ClippingRectangle {
                                    id: heroThumb
                                    x: Math.round(6 * root.d)
                                    anchors.verticalCenter: parent.verticalCenter
                                    height: heroRow.height - Math.round(12 * root.d)
                                    width: Math.round(height * Math.min(2, 1 / Math.max(0.42, heroRow.aspect)))
                                    radius: IrisStyle.radiusMicro
                                    color: IrisStyle.fillQuiet
                                    IrisWallpaperView {
                                        anchors.fill: parent
                                        glyphBackdrop: false
                                        screen: popup.screen
                                        path: String(row.modelData?.image ?? "")
                                        live: false
                                        decodeSize: root.heroDecodeSize(popup.screen, heroRow.QsWindow.window?.devicePixelRatio ?? 1)
                                    }
                                }
                                IrisText {
                                    id: heroName
                                    anchors.left: heroThumb.right
                                    anchors.leftMargin: Math.round(8 * root.d)
                                    anchors.right: heroNext.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: row.modelData?.text ?? ""
                                    font.pixelSize: root.textSize
                                    font.weight: IrisStyle.weight(Font.Medium)
                                    elide: Text.ElideRight
                                }
                                MouseArea {
                                    id: heroNext
                                    readonly property bool lit: popup.isStop(row.index, 0)
                                    visible: heroRow.secondary !== null
                                    anchors.right: parent.right
                                    anchors.rightMargin: Math.round(4 * root.d)
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: visible ? Math.round(28 * root.d) : 0
                                    height: Math.round(28 * root.d)
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onContainsMouseChanged: popup.focusStop(row.index, containsMouse ? 0 : -1)
                                    onClicked: popup.run(heroRow.secondary?.action)
                                    Accessible.role: Accessible.Button
                                    Accessible.name: heroRow.secondary?.text ?? ""
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: width / 2
                                        color: heroNext.pressed ? IrisStyle.fillHover : heroNext.lit ? IrisStyle.fill : ColorUtils.applyAlpha(IrisStyle.fill, 0)
                                        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(90); easing.type: IrisStyle.feedbackEasing } }
                                    }
                                    MaterialSymbol {
                                        anchors.centerIn: parent
                                        text: heroRow.secondary?.iconName ?? ""
                                        iconSize: root.glyphSize
                                        color: heroNext.lit ? IrisStyle.text : IrisStyle.subtext
                                    }
                                }
                            }
                        }

                        Component {
                            id: heroComponent
                            MouseArea {
                                id: hero
                                readonly property bool lit: popup.isStop(row.index, -1)
                                readonly property string image: String(row.modelData?.image ?? "")
                                readonly property var secondary: row.modelData?.secondary ?? null
                                // Shaped like the screen it shows, so the wallpaper reads as the desktop in miniature.
                                readonly property real aspect: popup.screen ? popup.screen.height / Math.max(1, popup.screen.width) : 9 / 16
                                implicitWidth: Math.round((root.compact ? 212 : 232) * root.d)
                                implicitHeight: Math.round(width * Math.max(0.42, Math.min(0.75, hero.aspect)))
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                Accessible.role: Accessible.Button
                                Accessible.name: row.modelData?.text ?? ""
                                onContainsMouseChanged: if (containsMouse) popup.focusStop(row.index, -1)
                                onClicked: popup.choose(row.modelData)
                                ClippingRectangle {
                                    anchors.fill: parent
                                    radius: IrisStyle.concentric(menu.radius, root.pad, IrisStyle.radiusMicro)
                                    topLeftRadius: row.nestedAt("tl", IrisStyle.radiusMicro)
                                    topRightRadius: row.nestedAt("tr", IrisStyle.radiusMicro)
                                    bottomLeftRadius: row.nestedAt("bl", IrisStyle.radiusMicro)
                                    bottomRightRadius: row.nestedAt("br", IrisStyle.radiusMicro)
                                    color: IrisStyle.fillQuiet
                                    scale: hero.pressed ? IrisStyle.pressScale(0.98) : 1
                                    Behavior on scale { NumberAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }
                                    IrisWallpaperView {
                                        id: heroWallpaper
                                        // As the screen shows it, its band from the upper third (the Island's hero does the same).
                                        readonly property real screenAspect: (popup.screen?.height ?? 1080) / Math.max(1, popup.screen?.width ?? 1920)
                                        width: parent.width
                                        height: Math.max(parent.height, Math.round(parent.width * heroWallpaper.screenAspect))
                                        y: -Math.round((heroWallpaper.height - parent.height) * 0.3)
                                        screen: popup.screen
                                        path: hero.image
                                        // A still: the menu is a glance, and a live wallpaper would decode video for it.
                                        live: false
                                        decodeSize: root.heroDecodeSize(popup.screen, hero.QsWindow.window?.devicePixelRatio ?? 1)
                                    }
                                    Rectangle {
                                        visible: !IrisStyle.plateSelection
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.bottom: parent.bottom
                                        height: Math.round(parent.height * 0.55)
                                        gradient: Gradient {
                                            GradientStop { position: 0; color: ColorUtils.applyAlpha(IrisStyle.mediaScrim, 0) }
                                            GradientStop { position: 1; color: hero.lit ? IrisStyle.sceneVeil : IrisStyle.sceneVeilStrong }
                                        }
                                    }
                                    // A plate Design labels the picture with a die-cut tag laid on it instead of a scrim.
                                    RowLayout {
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.bottom: parent.bottom
                                        anchors.margins: Math.round(10 * root.d)
                                        spacing: Math.round(6 * root.d)
                                        ColumnLayout {
                                            id: heroWords
                                            Layout.fillWidth: !IrisStyle.plateSelection
                                            Layout.leftMargin: IrisStyle.plateSelection ? Math.round(4 * root.d) : 0
                                            spacing: 0
                                            IrisText {
                                                Layout.fillWidth: !IrisStyle.plateSelection
                                                text: row.modelData?.text ?? ""
                                                color: IrisStyle.onScene
                                                font.pixelSize: root.textSize
                                                font.weight: IrisStyle.weight(Font.DemiBold)
                                                elide: Text.ElideRight
                                            }
                                            IrisText {
                                                Layout.fillWidth: !IrisStyle.plateSelection
                                                visible: text.length > 0
                                                text: String(row.modelData?.detail ?? "")
                                                color: IrisStyle.onSceneSecondary
                                                font.pixelSize: IrisStyle.typeFootnote
                                                font.family: IrisStyle.plateSelection ? IrisStyle.fontMono : IrisStyle.fontMain
                                                font.capitalization: IrisStyle.plateSelection ? Font.AllUppercase : Font.MixedCase
                                                elide: Text.ElideRight
                                            }
                                        }
                                        Item { visible: IrisStyle.plateSelection; Layout.fillWidth: true }
                                        MaterialSymbol {
                                            visible: !hero.secondary
                                            text: row.modelData?.iconName ?? "chevron_right"
                                            iconSize: root.glyphSize
                                            color: IrisStyle.onScene
                                        }
                                        // A second action on the image itself, a round glass button (next wallpaper).
                                        Rectangle {
                                            id: heroButton
                                            visible: hero.secondary !== null
                                            readonly property bool lit: popup.isStop(row.index, 0) || heroButtonHover.hovered
                                            Layout.preferredWidth: Math.round(28 * root.d)
                                            Layout.preferredHeight: Layout.preferredWidth
                                            radius: width / 2
                                            color: heroButton.lit ? IrisStyle.onSceneFill : IrisStyle.sceneVeil
                                            scale: heroButtonTap.pressed ? IrisStyle.pressScale(0.9) : 1
                                            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }
                                            Behavior on scale { NumberAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }
                                            MaterialSymbol {
                                                anchors.centerIn: parent
                                                text: hero.secondary?.iconName ?? ""
                                                iconSize: Math.round(root.glyphSize * 0.95)
                                                color: IrisStyle.onScene
                                            }
                                            HoverHandler { id: heroButtonHover; cursorShape: Qt.PointingHandCursor }
                                            // Its own MouseArea takes the press first, so the hero behind never sees it.
                                            MouseArea {
                                                id: heroButtonTap
                                                anchors.fill: parent
                                                onClicked: popup.run(hero.secondary?.action)
                                            }
                                            Accessible.role: Accessible.Button
                                            Accessible.name: hero.secondary?.text ?? ""
                                        }
                                    }
                                }
                            }
                        }

                        Component {
                            id: itemComponent
                            MouseArea {
                                id: menuItem
                                readonly property bool usable: row.modelData?.enabled !== false
                                readonly property bool lit: menuItem.usable && popup.isStop(row.index, -1)
                                readonly property bool danger: row.modelData?.danger === true
                                readonly property bool tinted: String(row.modelData?.tint ?? "").length > 0
                                readonly property color tint: menuItem.tinted ? IrisStyle.identityColor(row.modelData.tint) : IrisStyle.accent
                                implicitWidth: rowSkin.item?.implicitWidth ?? itemRow.implicitWidth + Math.round(24 * root.d)
                                implicitHeight: root.rowHeight
                                enabled: menuItem.usable
                                opacity: menuItem.usable || menuItem.skinned ? 1 : 0.4
                                // What a Design's row reads (IrisDesign part `menuRow`); it draws the row, this keeps the input.
                                readonly property bool skinned: rowSkin.active
                                readonly property var option: row.modelData
                                readonly property bool marked: root.marked
                                readonly property bool compact: root.compact
                                readonly property int code: popup.codeOf(row.index)
                                IrisSkin { id: rowSkin; part: "menuRow"; host: menuItem }
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                Accessible.role: Accessible.MenuItem
                                Accessible.name: row.modelData?.text ?? ""
                                onContainsMouseChanged: if (containsMouse) popup.focusStop(row.index, -1)
                                onClicked: popup.choose(row.modelData)
                                // A plate-selection Design (AIRISU) lights the row as the solid plate of the accent; its
                                // ink turns over with it.
                                readonly property bool plate: IrisStyle.plateSelection && menuItem.lit && !menuItem.danger
                                Rectangle {
                                    visible: !menuItem.skinned
                                    anchors.fill: parent
                                    radius: IrisStyle.concentric(menu.radius, root.pad, IrisStyle.radiusChip)
                                    topLeftRadius: row.nestedAt("tl", IrisStyle.radiusChip)
                                    topRightRadius: row.nestedAt("tr", IrisStyle.radiusChip)
                                    bottomLeftRadius: row.nestedAt("bl", IrisStyle.radiusChip)
                                    bottomRightRadius: row.nestedAt("br", IrisStyle.radiusChip)
                                    color: menuItem.plate ? IrisStyle.selectionFill : menuItem.danger
                                        ? (menuItem.lit ? IrisStyle.tintFill(IrisStyle.danger) : ColorUtils.applyAlpha(IrisStyle.danger, 0))
                                        : (menuItem.lit ? IrisStyle.tintFill(IrisStyle.accent) : ColorUtils.applyAlpha(IrisStyle.accent, 0))
                                    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(90); easing.type: IrisStyle.feedbackEasing } }
                                }
                                RowLayout {
                                    id: itemRow
                                    opacity: menuItem.skinned ? 0 : 1
                                    anchors.fill: parent
                                    anchors.leftMargin: Math.round((root.compact ? 8 : 10) * root.d)
                                    anchors.rightMargin: Math.round((root.compact ? 10 : 12) * root.d)
                                    spacing: Math.round((root.compact ? 8 : 10) * root.d)
                                    Item {
                                        visible: root.marked
                                        Layout.preferredWidth: Math.round((root.compact ? 18 : 20) * root.d)
                                        Layout.preferredHeight: Layout.preferredWidth
                                        Rectangle {
                                            anchors.centerIn: parent
                                            visible: menuItem.tinted && !IrisStyle.plainMarks
                                            width: parent.width
                                            height: width
                                            radius: IrisStyle.iconRadius(width)
                                            gradient: Gradient {
                                                GradientStop { position: 0; color: IrisStyle.tileTop(menuItem.tint) }
                                                GradientStop { position: 1; color: menuItem.tint }
                                            }
                                        }
                                        MaterialSymbol {
                                            anchors.centerIn: parent
                                            visible: String(row.modelData?.image ?? "").length === 0
                                            text: row.modelData?.iconName ?? ""
                                            readonly property bool squircled: menuItem.tinted && !IrisStyle.plainMarks
                                            fill: squircled ? 1 : 0
                                            iconSize: squircled ? Math.round(root.glyphSize * 0.82) : root.glyphSize
                                            color: menuItem.plate ? IrisStyle.selectionInk : squircled ? IrisStyle.onTint
                                                : menuItem.danger ? IrisStyle.danger : menuItem.lit ? IrisStyle.text : IrisStyle.subtext
                                        }
                                        IconImage {
                                            anchors.centerIn: parent
                                            visible: String(row.modelData?.image ?? "").length > 0
                                            implicitSize: Math.round((root.compact ? 14 : 16) * root.d)
                                            source: String(row.modelData?.image ?? "")
                                        }
                                    }
                                    IrisText {
                                        Layout.fillWidth: true
                                        text: row.modelData?.text ?? ""
                                        color: menuItem.danger ? IrisStyle.danger : menuItem.plate ? IrisStyle.selectionLabel : IrisStyle.text
                                        // A choice of typeface reads in its own face.
                                        font.family: String(row.modelData?.family ?? "").length > 0 ? row.modelData.family : IrisStyle.fontMain
                                        font.pixelSize: root.textSize
                                        font.weight: IrisStyle.weight(Font.Medium)
                                        elide: Text.ElideRight
                                    }
                                    IrisText {
                                        visible: text.length > 0
                                        text: String(row.modelData?.detail ?? "")
                                        color: menuItem.plate ? IrisStyle.selectionDetail : IrisStyle.muted
                                        font.pixelSize: IrisStyle.monoCaptions ? IrisStyle.typeFootnote : IrisStyle.typeMeta
                                        font.weight: IrisStyle.weight(Font.DemiBold)
                                        font.capitalization: IrisStyle.monoCaptions ? Font.AllUppercase : Font.MixedCase
                                        font.family: IrisStyle.monoCaptions ? IrisStyle.fontMono : IrisStyle.fontNumbers
                                        font.features: ({ "tnum": 1 })
                                    }
                                    MaterialSymbol {
                                        visible: row.modelData?.checked === true || row.modelData?.submenu === true
                                        text: row.modelData?.submenu === true ? "chevron_right" : "check"
                                        iconSize: root.glyphSize
                                        color: row.modelData?.submenu === true ? IrisStyle.subtext : IrisStyle.accent
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
