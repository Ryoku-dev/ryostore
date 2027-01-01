pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.background.edit
import inir.modules.shared.background.widgets
import inir.modules.ansi.style
import inir.modules.ansi.bar
import inir.modules.ansi.settings
import "../settings/Options.js" as Options

// The desktop being arranged: it steps back into a pane, and beside it stand the widgets to put on it, whole looks to
// wear, every option of how things are drawn, what stands at the edges, and the desktops kept. All of it shows on the
// desktop as it is changed; Done keeps it, Cancel takes it all back.
Scope {
    id: scope

    // What Undo and Cancel take back besides the widgets: everything the pages here change.
    Component.onCompleted: DesktopEditHistory.familyPaths = ["ansi.preset", "ansi.saved"]
        .concat(Options.allRows().filter(row => row.key && !row.base).map(row => "ansi." + row.key),
            ["top", "bottom"].reduce((all, edge) => all.concat(["enable", "start", "center", "end"].map(key => "ansi.bar." + edge + "." + key)), []))
    Component.onDestruction: DesktopEditHistory.familyPaths = []

    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: desk

            required property var modelData
            screen: modelData
            readonly property string output: desk.screen?.name ?? ""
            readonly property bool present: GlobalStates.widgetEditMode
            property real p: 0
            property bool entered: false
            // The focused screen has the keys until the desk closes.
            readonly property bool keyed: desk.present && (GlobalStates.focusedScreen?.name ?? desk.output) === desk.output

            visible: desk.p > 0.001 || desk.present
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:ansi-edit"
            WlrLayershell.keyboardFocus: desk.keyed && !PolkitService.active && !GlobalStates.filePickerOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            component Hit: Item {
                property rect at: Qt.rect(0, 0, 0, 0)
                x: at.x
                y: at.y
                width: at.width
                height: at.height
            }
            mask: Region {
                item: panel
                Region { regions: hands.regions }
                Region { item: stripHit }
                Region { item: keysHit }
                Region { item: rightHit }
                Region { item: bottomHit }
            }
            Hit { id: stripHit; at: wallpapers.hitRect }
            Hit { id: keysHit; at: chosen.item?.keysRect ?? Qt.rect(0, 0, 0, 0) }
            Hit { id: rightHit; at: chosen.item?.rightGripRect ?? Qt.rect(0, 0, 0, 0) }
            Hit { id: bottomHit; at: chosen.item?.bottomGripRect ?? Qt.rect(0, 0, 0, 0) }

            // ── The desktop steps back ──────────────────────────────────
            Behavior on p { NumberAnimation { duration: Tui.ms(380); easing.type: Easing.OutCubic } }
            Timer { id: enterLater; interval: 0; onTriggered: desk.entered = true }
            // Held until the desktop has made the card's parts, so everything starts together.
            Binding { target: desk; property: "p"; value: desk.entered && desk.present && DesktopEditStage.prepared(desk.output) ? 1 : 0 }
            Component.onCompleted: {
                enterLater.start()
                DesktopEditStage.setHost(desk.output, true)
                if (desk.present) desk.enter()
            }
            onPresentChanged: if (desk.present) desk.enter()
            function enter(): void {
                DesktopEditStage.look = (Tui.dark ? "dark" : "light") + "-ansi"
                Quickshell.execDetached(["mkdir", "-p", DesktopEditStage.pictureDir])
                DesktopArrange.setBodies(desk.output, "bar", desk.lines)
                panelKeys.restart()
            }
            // The status lines, for the widgets to keep clear of and line up with.
            readonly property var lines: ["top", "bottom"].filter(edge => AnsiBars.stands(edge, desk.output)).map(edge => ({
                id: edge, name: edge === "top" ? Translation.tr("Top line") : Translation.tr("Bottom line"),
                x: 0, y: edge === "top" ? 0 : (desk.screen?.height ?? 0) - AnsiBars.space, w: desk.screen?.width ?? 0, h: AnsiBars.space, radius: 0 }))
            onLinesChanged: if (desk.present) DesktopArrange.setBodies(desk.output, "bar", desk.lines)

            readonly property int air: Tui.cw
            readonly property int aside: panel.width + desk.air * 2
            readonly property int over: wallpapers.visible ? wallpapers.reserveTop : desk.air
            readonly property var stage: [Tui.clamp(desk.p, 0, 1), desk.over, desk.air, desk.aside]
            onStageChanged: {
                DesktopEditStage.setAside(desk.output, 0, desk.stage[0] > 0.001 ? desk.stage[3] : 0)
                DesktopEditStage.setStage(desk.output, desk.stage[0], desk.stage[1], desk.stage[2])
            }
            onKeyedChanged: if (desk.keyed) DesktopEditStage.park(desk.output)
            readonly property bool home: !desk.present && desk.p < 0.04
            onHomeChanged: if (desk.home) DesktopEditStage.unpark()
            Component.onDestruction: {
                DesktopArrange.setBodies(desk.output, "bar", [])
                DesktopEditStage.setStage(desk.output, 0, 0, 0)
                DesktopEditStage.setAside(desk.output, 0, 0)
                DesktopEditStage.setHost(desk.output, false)
                if (!desk.present) DesktopEditStage.unpark()
            }

            // ── Pages of the pane ───────────────────────────────────────
            property string page: "widgets"
            property string part: ""        // of the edges, the one asked for
            readonly property var pages: [{ value: "widgets", label: Translation.tr("Widgets") }, { value: "looks", label: Translation.tr("Looks") },
                { value: "style", label: Translation.tr("Style") }, { value: "edges", label: Translation.tr("Edges") }, { value: "presets", label: Translation.tr("Kept") }]
            readonly property bool shelved: desk.page === "widgets" || desk.page === "presets"
            function goTo(page: string): void {
                if (sheet.open) sheet.widget.closeQuickControls()
                if (page !== "widgets" && shelf.searching) shelf.escapeSearch()
                if (page !== "widgets") GlobalStates.clearDesktopWidgetSelection()
                desk.page = page
                if (desk.shelved) shelf.goTo(page)
            }
            function askEdge(part: string): void {
                desk.goTo("edges")
                desk.part = part
                Qt.callLater(() => body.item?.showSection?.(({ notifications: 3, osd: 4 })[part] ?? 0))
            }

            // ── Keys ────────────────────────────────────────────────────
            readonly property Item focusItem: panel.Window.activeFocusItem
            readonly property bool typing: shelf.searching || desk.focusItem !== null && desk.focusItem.cursorPosition !== undefined
            readonly property bool nudging: desk.keyed && !desk.typing && !host.menuOpen && GlobalStates.selectedDesktopWidget.length > 0
            function search(): void { desk.goTo("widgets"); Qt.callLater(shelf.openSearch) }
            Timer { id: panelKeys; interval: 60; onTriggered: tabs.forceActiveFocus() }
            Shortcut { sequence: "Ctrl+F"; enabled: desk.keyed; onActivated: desk.search() }
            Shortcut { sequence: "/"; enabled: desk.keyed && !desk.typing && !host.menuOpen; onActivated: desk.search() }
            Shortcut {
                sequence: "Escape"
                enabled: desk.keyed
                onActivated: {
                    if (host.menuOpen) host.closeMenu()
                    else if (shelf.searching) { shelf.escapeSearch(); if (!shelf.searching) tabs.forceActiveFocus() }
                    else if (desk.typing) tabs.forceActiveFocus()
                    else if (sheet.open) sheet.widget.closeQuickControls()
                    else if (GlobalStates.selectedDesktopWidget.length > 0) GlobalStates.clearDesktopWidgetSelection()
                    else if (desk.page !== "widgets") desk.goTo("widgets")
                    else DesktopEditHistory.requestClose()
                }
            }
            Shortcut { sequences: [StandardKey.Undo]; enabled: desk.keyed && !desk.typing; onActivated: DesktopEditHistory.undo() }
            Shortcut { sequences: [StandardKey.Redo, "Ctrl+Y"]; enabled: desk.keyed && !desk.typing; onActivated: DesktopEditHistory.redo() }
            Shortcut { sequence: "Ctrl+Return"; enabled: desk.keyed; onActivated: DesktopEditHistory.finish() }
            Shortcut {
                sequences: [StandardKey.Delete, "Backspace"]
                enabled: desk.nudging
                onActivated: {
                    const widget = chosen.widget
                    if (!widget || widget.locked) return
                    GlobalStates.clearDesktopWidgetSelection()
                    widget.takeAway()
                }
            }
            // One picked in the gallery: the arrows are for moving it now, not for the search it was found with.
            Connections {
                target: GlobalStates
                enabled: desk.keyed && desk.typing
                function onSelectedDesktopWidgetChanged(): void { if (GlobalStates.selectedDesktopWidget.length > 0) panelKeys.restart() }
            }
            // The next widget on this screen.
            function pickNext(by: int): void {
                const on = shelf.entries.map(entry => entry.key).filter(key => shelf.enabledOf(key))
                if (on.length === 0) return
                const at = on.indexOf(GlobalStates.selectedDesktopWidget.split("::").pop())
                GlobalStates.selectDesktopWidget(desk.output + "::" + on[at < 0 ? 0 : (at + by + on.length) % on.length])
            }
            Shortcut { sequence: "Ctrl+Tab"; enabled: desk.keyed; onActivated: desk.pickNext(1) }
            Shortcut { sequences: ["Ctrl+Shift+Tab", "Ctrl+Shift+Backtab"]; enabled: desk.keyed; onActivated: desk.pickNext(-1) }
            component Nudge: Shortcut {
                property int dx: 0
                property int dy: 0
                enabled: desk.nudging
                onActivated: GlobalStates.desktopWidgetNudge(dx, dy)
            }
            Nudge { sequence: "Left"; dx: -1 }
            Nudge { sequence: "Right"; dx: 1 }
            Nudge { sequence: "Up"; dy: -1 }
            Nudge { sequence: "Down"; dy: 1 }
            Nudge { sequence: "Shift+Left"; dx: -10 }
            Nudge { sequence: "Shift+Right"; dx: 10 }
            Nudge { sequence: "Shift+Up"; dy: -10 }
            Nudge { sequence: "Shift+Down"; dy: 10 }

            // ── The wallpapers, over the card ───────────────────────────
            EditWallpaperStrip {
                id: wallpapers
                anchors.fill: parent
                screenData: desk.screen
                panelReserve: desk.aside
                presentation: desk.p
                density: Tui.ch / 19
                thumbCorner: 0
                mark: TText {
                    say: ({ photo_library: "ls ..", play_arrow: ">", visibility: "?", check: "x", chevron_left: "<", chevron_right: ">" })[parent?.symbol] ?? ""
                    color: parent?.ink ?? Tui.fg
                }
                pressScaleFor: value => 1
                durationFor: value => Tui.ms(value)
                palette: ({ discRadius: 0, accent: Tui.accent, inkOnAccent: Tui.inkOnAccent, onMedia: Tui.fg, onMediaFill: Tui.line, onMediaTertiary: Tui.soft, veil: Tui.bg, veilStrong: Tui.bg })
            }

            // ── What the widgets wear, over the card at true size ───────
            readonly property var card: DesktopEditStage.cardFor(desk.output, desk.width, desk.height)
            component Outfit: Loader {
                id: outfit
                property var entry: null
                readonly property Item widget: outfit.entry?.output === desk.output ? outfit.entry.widget : null
                active: outfit.widget !== null && desk.present
                x: desk.card.x + (outfit.widget?.x ?? 0) * desk.card.s
                y: desk.card.y + (outfit.widget?.y ?? 0) * desk.card.s
                width: (outfit.widget?.width ?? 0) * desk.card.s
                height: (outfit.widget?.height ?? 0) * desk.card.s
                sourceComponent: WidgetOutfit {
                    overlay: true
                    widget: outfit.widget
                    width: outfit.width
                    height: outfit.height
                    room: Qt.rect(0, desk.over, Math.max(0, desk.width - desk.aside), Math.max(0, desk.height - desk.over - desk.air))
                }
            }
            EdgeHands {
                id: hands
                anchors.fill: parent
                output: desk.output
                card: desk.card
                open: desk.page === "edges"
                part: desk.part
                visible: desk.present
                onAsked: part => desk.askEdge(part)
            }
            Outfit { entry: DesktopEditStage.pointed?.widget !== DesktopEditStage.chosen?.widget ? DesktopEditStage.pointed : null }
            Outfit { id: chosen; entry: DesktopEditStage.chosen }

            // ── The pane beside it ──────────────────────────────────────
            TReveal {
                id: panel
                open: desk.present && desk.p > 0
                readonly property int cells: Math.round(Tui.clamp(Tui.cols(desk.width) * 0.26, 44, 56))
                width: Math.min(panel.cells * Tui.cw, Tui.snapW(desk.width * 0.6))
                height: Tui.snapH(desk.height - desk.air * 2)
                x: desk.width - desk.air - width
                y: desk.air
                MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
                TFrame {
                    id: frame
                    anchors.fill: parent
                    ground: true
                    groundColor: Qt.alpha(Tui.bg, Math.max(0.94, Tui.opacity))
                    focused: true
                    padX: 0
                    title: sheet.open ? sheet.name : Translation.tr("Arrange the desktop")
                    status: desk.output

                    TSegmented {
                        id: tabs
                        visible: !sheet.open
                        x: Tui.cw
                        width: parent.width - Tui.cw * 2
                        wraps: true
                        options: desk.pages
                        current: desk.page
                        accessibleName: Translation.tr("Pages")
                        onPicked: value => desk.goTo(value)
                        Keys.onDownPressed: nextItemInFocusChain()?.forceActiveFocus()
                    }
                    TButton { visible: sheet.open; x: Tui.cw; label: "< " + Translation.tr("Back"); plain: true; name: Translation.tr("Back"); onClicked: sheet.widget.closeQuickControls() }

                    Item {
                        id: room
                        y: (tabs.visible ? tabs.height : Tui.ch) + Math.round(Tui.ch / 2)
                        width: parent.width
                        height: Tui.snapH(foot.y - Tui.ch / 2 - y)
                        clip: true
                        WidgetShelf {
                            id: shelf
                            anchors.fill: parent
                            anchors.leftMargin: -4
                            anchors.rightMargin: -4
                            anchors.topMargin: -pad
                            visible: desk.shelved && !sheet.open
                            enabled: desk.present && visible
                            outputName: desk.output
                            ghostLayer: ghosts
                            face: dressing
                            pages: [{ value: "widgets", label: "" }, { value: "presets", label: "" }]
                            entries: dressing.entries
                            Component.onCompleted: dressing.shelf = shelf
                        }
                        Loader {
                            id: body
                            anchors.fill: parent
                            active: !desk.shelved && !sheet.open && desk.present
                            sourceComponent: desk.page === "looks" ? looks : options
                        }
                        Component { id: looks; LooksView { host: host } }
                        Component { id: options; OptionsPage {
                            host: host
                            topic: desk.page
                            sections: desk.page === "style" ? Options.find("appearance").sections
                                : ["bar", "dock", "switcher", "alerts", "dress"].reduce((all, id) => all.concat(Options.find(id).sections), [])
                        } }
                        WidgetSheet { id: sheet; anchors.fill: parent; output: desk.output; host: host }
                    }

                    // ── Its foot: what is going on, and the way out ─────
                    Rectangle { x: Tui.cw; y: foot.y - Math.round(Tui.ch / 2); width: parent.width - Tui.cw * 2; height: 1; color: Tui.line }
                    Column {
                        id: foot
                        x: Tui.cw
                        width: parent.width - Tui.cw * 2
                        anchors.bottom: parent.bottom
                        TText {
                            width: parent.width
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            height: Tui.ch * 2
                            readonly property var page: sheet.open ? sheet : body.item
                            readonly property string help: page?.option?.note || page?.help || ""
                            say: DesktopEditHistory.notice.length > 0 ? DesktopEditHistory.notice : DesktopEditHistory.exitPending ? Translation.tr("Not kept yet: Done keeps it, Escape again leaves it")
                                : help.length > 0 ? help : desk.page === "widgets" && !sheet.open ? Translation.tr("Drag one onto the desktop, or press it") : ""
                            color: DesktopEditHistory.notice.length > 0 ? Tui.accent : DesktopEditHistory.exitPending ? Tui.yellow : Tui.dim
                        }
                        Item {
                            width: parent.width
                            height: ways.width + tools.width <= width ? Tui.ch : Tui.ch * 2
                            Row {
                                id: ways
                                TButton { label: Translation.tr("Done"); on: true; onClicked: DesktopEditHistory.finish() }
                                TButton { label: Translation.tr("Cancel"); onClicked: DesktopEditHistory.cancel() }
                            }
                            Row {
                                id: tools
                                y: parent.height - Tui.ch
                                x: parent.width - width
                                TButton { plain: true; raw: true; label: "<-"; name: Translation.tr("Undo"); enabled: DesktopEditHistory.canUndo; onClicked: DesktopEditHistory.undo() }
                                TButton { plain: true; raw: true; label: "->"; name: Translation.tr("Redo"); enabled: DesktopEditHistory.canRedo; onClicked: DesktopEditHistory.redo() }
                                TCheck {
                                    focusable: true
                                    held: Config.options?.background?.widgets?.editGrid?.snap ?? true
                                    words: Translation.tr("Grid")
                                    onClicked: Config.setNestedValue("background.widgets.editGrid.snap", !held)
                                }
                            }
                        }
                    }
                }
                OptionsHost {
                    id: host
                    anchors.fill: parent
                    onMenuClosed: sheet.open ? sheet.forceActiveFocus() : body.item?.forceActiveFocus()
                    onCloseAsked: DesktopEditHistory.finish()
                }
            }
            ShelfFace { id: dressing }
            Item { id: ghosts; anchors.fill: parent; z: 50 }
        }
    }
}
