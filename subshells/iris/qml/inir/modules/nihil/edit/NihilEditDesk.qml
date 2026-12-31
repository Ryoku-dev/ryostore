pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.background.edit
import inir.modules.shared.background.widgets
import inir.modules.nihil.style

Scope {
    id: scope

    // Where NiHiL's bar, dock and popups sit is part of the arranging: Undo and Cancel take it back with the widgets.
    Component.onCompleted: DesktopEditHistory.familyPaths = ["nihil.panel.position", "nihil.panel.style", "nihil.panel.visibility",
        "nihil.modules.dock", "nihil.dock.position", "nihil.dock.visibility", "nihil.modules.notifications", "nihil.notifications.position",
        "nihil.modules.osd", "nihil.osd.position", "nihil.panel.thickness", "nihil.dock.iconSize", "nihil.dock.style"]
    Component.onDestruction: DesktopEditHistory.familyPaths = []

    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: desk

            required property var modelData
            screen: modelData
            readonly property string outputName: desk.screen?.name ?? ""
            readonly property bool present: GlobalStates.widgetEditMode
            property real p: 0
            readonly property bool shown: desk.p > 0.001

            visible: desk.shown || desk.present
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:nihil-edit"
            // The focused edit output owns the shortcuts until the editor closes, not just during its entrance.
            WlrLayershell.keyboardFocus: !PolkitService.active && !GlobalStates.filePickerOpen && desk.holdsKeyboard
                ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            anchors { top: true; bottom: true; left: true; right: true }

            BackgroundEffect.blurRegion: CompositorService.blurRegions && NihilStyle.nativeBlurAvailable && desk.shown ? glassZone : null
            Region {
                id: glassZone
                regions: [editor.region]
            }
            mask: Region {
                item: editor
                Region { item: wallpaperHit }
                Region { item: keysHit }
                Region { item: rightGripHit }
                Region { item: bottomGripHit }
                Region { item: barKey }
                Region { item: dockKey }
                Region { item: notesGhost }
                Region { item: osdGhost }
                Region { item: carryHit }
            }
            component Hit: Item {
                property rect at: Qt.rect(0, 0, 0, 0)
                x: at.x
                y: at.y
                width: at.width
                height: at.height
            }
            Hit { id: keysHit; at: chosen.item?.keysRect ?? Qt.rect(0, 0, 0, 0) }
            Hit { id: rightGripHit; at: chosen.item?.rightGripRect ?? Qt.rect(0, 0, 0, 0) }
            Hit { id: bottomGripHit; at: chosen.item?.bottomGripRect ?? Qt.rect(0, 0, 0, 0) }

            Behavior on p { NumberAnimation { duration: NihilStyle.durationLong; easing.type: Easing.OutCubic } }
            property bool entered: false
            Timer { id: enterTimer; interval: 0; onTriggered: desk.entered = true }
            Component.onCompleted: {
                enterTimer.start()
                DesktopEditStage.setHost(desk.outputName, true)
                if (desk.present)
                    desk.enter()
            }
            // Held until the desktop has made the card's parts, so the zoom, the pill and the shelf start together.
            Binding { target: desk; property: "p"; value: desk.entered && desk.present && DesktopEditStage.prepared(desk.outputName) ? 1 : 0 }
            onPresentChanged: {
                if (desk.present) desk.enter()
                else desk.edgesOpen = false
            }
            function enter(): void {
                DesktopEditStage.look = (NihilStyle.dark ? "dark" : "light") + "-nihil"
                Quickshell.execDetached(["mkdir", "-p", DesktopEditStage.pictureDir])
                DesktopArrange.setBodies(desk.outputName, "bar", desk.barBodies)
            }
            // NiHiL's bar is a band along its edge, margin included; widgets keep clear of it. It follows the bar when
            // its edge changes here, by Undo or by Cancel.
            readonly property var barBodies: {
                const sw = desk.screen?.width ?? 0
                const sh = desk.screen?.height ?? 0
                const shows = (Config.options?.nihil?.panel?.visibility ?? "always") !== "hidden"
                const t = NihilStyle.barSpace
                const band = ({ top: [0, 0, sw, t], bottom: [0, sh - t, sw, t], left: [0, 0, t, sh], right: [sw - t, 0, t, sh] })[NihilStyle.barEdge]
                return shows && sw > 0 && band
                    ? [{ id: "bar", name: Translation.tr("Bar"), x: band[0], y: band[1], w: band[2], h: band[3], radius: 0 }] : []
            }
            onBarBodiesChanged: if (desk.present) DesktopArrange.setBodies(desk.outputName, "bar", desk.barBodies)

            readonly property real margin: NihilStyle.screenMargin
            readonly property real panelReserve: editor.width + 2 * desk.margin
            readonly property var stageNow: [desk.outputName, Math.max(0, Math.min(1, desk.p)),
                wallpapers.visible ? wallpapers.reserveTop : desk.margin, desk.margin, desk.panelReserve]
            onStageNowChanged: {
                DesktopEditStage.setAside(desk.outputName, 0, desk.p > 0.001 ? desk.panelReserve : 0)
                DesktopEditStage.setStage(desk.stageNow[0], desk.stageNow[1], desk.stageNow[2], desk.stageNow[3])
            }
            readonly property bool parks: desk.present && (GlobalStates.focusedScreen?.name ?? desk.outputName) === desk.outputName
            onParksChanged: if (desk.parks) DesktopEditStage.park(desk.outputName)
            readonly property bool settledHome: !desk.present && desk.p < 0.04
            onSettledHomeChanged: if (desk.settledHome) DesktopEditStage.unpark()
            Component.onDestruction: {
                DesktopArrange.setBodies(desk.outputName, "bar", [])
                DesktopEditStage.setStage(desk.outputName, 0, 0, 0)
                DesktopEditStage.setAside(desk.outputName, 0, 0)
                DesktopEditStage.setHost(desk.outputName, false)
                if (!desk.present)
                    DesktopEditStage.unpark()
            }

            // ── Keys: Escape steps back (search, choice, the mode), Ctrl+Z/Y, Ctrl+F, the arrows nudge ──
            readonly property bool holdsKeyboard: desk.present && (GlobalStates.focusedScreen?.name ?? desk.outputName) === desk.outputName
            readonly property bool selecting: GlobalStates.selectedDesktopWidget.length > 0
            readonly property Item focusItem: editor.Window.activeFocusItem
            readonly property bool typing: shelf.searching || (desk.focusItem !== null && desk.focusItem.cursorPosition !== undefined)
            function showLibrary(): void {
                desk.edgesOpen = false
                if (sheet.open) sheet.widget.closeQuickControls()
            }
            Shortcut {
                sequence: "Ctrl+F"
                enabled: desk.holdsKeyboard
                onActivated: {
                    desk.showLibrary()
                    shelf.goTo("widgets")
                    searchLater.restart()
                }
            }
            Timer { id: searchLater; interval: 0; onTriggered: shelf.openSearch() }
            Shortcut {
                sequence: "Escape"
                enabled: desk.holdsKeyboard
                onActivated: {
                    if (shelf.searching) shelf.escapeSearch()
                    else if (desk.edgesOpen) desk.edgesOpen = false
                    else if (sheet.open) sheet.widget.closeQuickControls()
                    else if (desk.selecting) GlobalStates.clearDesktopWidgetSelection()
                    else DesktopEditHistory.requestClose()
                }
            }
            Shortcut { sequences: [StandardKey.Undo]; enabled: desk.holdsKeyboard && !desk.typing; onActivated: DesktopEditHistory.undo() }
            Shortcut { sequences: [StandardKey.Redo, "Ctrl+Y"]; enabled: desk.holdsKeyboard && !desk.typing; onActivated: DesktopEditHistory.redo() }
            readonly property bool nudging: desk.holdsKeyboard && desk.selecting && !desk.typing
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
            Shortcut { sequence: "Left"; enabled: desk.nudging; onActivated: GlobalStates.desktopWidgetNudge(-1, 0) }
            Shortcut { sequence: "Right"; enabled: desk.nudging; onActivated: GlobalStates.desktopWidgetNudge(1, 0) }
            Shortcut { sequence: "Up"; enabled: desk.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, -1) }
            Shortcut { sequence: "Down"; enabled: desk.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, 1) }
            Shortcut { sequence: "Shift+Left"; enabled: desk.nudging; onActivated: GlobalStates.desktopWidgetNudge(-10, 0) }
            Shortcut { sequence: "Shift+Right"; enabled: desk.nudging; onActivated: GlobalStates.desktopWidgetNudge(10, 0) }
            Shortcut { sequence: "Shift+Up"; enabled: desk.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, -10) }
            Shortcut { sequence: "Shift+Down"; enabled: desk.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, 10) }

            EditWallpaperStrip {
                id: wallpapers
                anchors.fill: parent
                screenData: desk.screen
                panelReserve: desk.panelReserve
                presentation: desk.p
                density: NihilStyle.scale
                thumbCorner: NihilStyle.radiusSmall
                durationFor: value => NihilStyle.ms(value)
                palette: ({
                    accent: NihilStyle.accent,
                    inkOnAccent: NihilStyle.accentText,
                    onMedia: NihilStyle.text,
                    onMediaFill: NihilStyle.fillHover,
                    onMediaTertiary: NihilStyle.textSecondary,
                    veil: NihilStyle.menuBackground,
                    veilStrong: NihilStyle.surface
                })
            }
            Hit { id: wallpaperHit; at: wallpapers.hitRect }

            NGlass {
                id: editor
                readonly property bool gridOn: Config.options?.background?.widgets?.editGrid?.snap ?? true
                readonly property real inset: NihilStyle.s(16)
                width: Math.min(NihilStyle.s(420), Math.max(NihilStyle.s(300), Math.round(desk.width * 0.25)), Math.round(desk.width * 0.58))
                height: Math.max(0, desk.height - 2 * desk.margin)
                x: Math.round(desk.width - desk.margin - width + (width + desk.margin) * (1 - desk.p))
                y: desk.margin
                radius: NihilStyle.radiusPanel
                opacity: Math.min(1, desk.p * 1.4)
                visible: desk.shown
                tint: NihilStyle.menuBackground
                blurred: desk.p >= 0.98

                MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
                Column {
                    id: header
                    x: editor.inset
                    y: editor.inset
                    width: editor.width - 2 * editor.inset
                    spacing: NihilStyle.s(10)

                    Item {
                        width: parent.width
                        height: NihilStyle.s(46)
                        NLogo { id: logo; anchors.verticalCenter: parent.verticalCenter; size: NihilStyle.s(26) }
                        Column {
                            anchors.left: logo.right
                            anchors.leftMargin: NihilStyle.s(12)
                            anchors.right: historyKeys.left
                            anchors.rightMargin: NihilStyle.s(6)
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: NihilStyle.s(3)
                            NDisplay {
                                width: parent.width
                                text: Translation.tr("Edit desktop")
                                size: NihilStyle.s(21)
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            NText {
                                width: parent.width
                                text: desk.outputName
                                color: NihilStyle.textSecondary
                                font.pixelSize: NihilStyle.textCaption
                                elide: Text.ElideRight
                            }
                        }
                        Row {
                            id: historyKeys
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            NButton {
                                icon: "undo"
                                tone: "transparent"
                                enabled: DesktopEditHistory.canUndo
                                opacity: enabled ? 1 : 0.35
                                Accessible.name: Translation.tr("Undo")
                                onClicked: DesktopEditHistory.undo()
                            }
                            NButton {
                                icon: "redo"
                                tone: "transparent"
                                enabled: DesktopEditHistory.canRedo
                                opacity: enabled ? 1 : 0.35
                                Accessible.name: Translation.tr("Redo")
                                onClicked: DesktopEditHistory.redo()
                            }
                        }
                    }
                    NSegmented {
                        visible: !sheet.open
                        width: parent.width
                        options: shelfFace.pages.concat([{ value: "edges", label: Translation.tr("Edges") }])
                        current: desk.edgesOpen ? "edges" : shelf.page
                        onPicked: value => {
                            if (value === "edges") desk.showEdges("bar", true)
                            else { desk.showLibrary(); shelf.goTo(value) }
                        }
                    }
                }
                Item {
                    id: panelContent
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: header.bottom
                    anchors.bottom: footer.top
                    anchors.topMargin: NihilStyle.s(8)
                    anchors.bottomMargin: NihilStyle.s(8)
                    clip: true

                    WidgetShelf {
                        id: shelf
                        anchors.fill: parent
                        visible: !desk.edgesOpen && !sheet.open
                        outputName: desk.outputName
                        ghostLayer: ghostLayer
                        enabled: desk.present && visible
                        face: shelfFace
                        pages: shelfFace.pages
                        Component.onCompleted: shelfFace.shelf = shelf
                        entries: {
                            const list = DesktopWidgetRegistry.entriesFor(Plugins.active).map(entry => entry.key).map(key => shelfFace.prepare({
                                key: key, glyph: DesktopWidgetRegistry.glyph(key), name: shelfFace.nameOf(key), english: shelfFace.nameOf(key),
                                tint: DesktopWidgetRegistry.tint(key), category: DesktopWidgetRegistry.categoryOf(key),
                                words: [key, DesktopWidgetRegistry.keywordsOf(key), shelf.categoryNames[DesktopWidgetRegistry.categoryOf(key)] ?? "",
                                    DesktopWidgetRegistry.categoryOf(key)].join(" ") }))
                            for (const custom of (CustomWidgets.ready ? CustomWidgets.widgets : []))
                                list.push(shelfFace.prepare({ key: "custom." + custom.id, glyph: custom.icon || "widgets", name: custom.name,
                                    english: custom.name, tint: DesktopWidgetRegistry.customTint, words: DesktopWidgetRegistry.customWords(custom),
                                    category: DesktopWidgetRegistry.customCategory(custom) }))
                            return list
                        }
                    }
                    NihilWidgetSheet {
                        id: sheet
                        anchors.fill: parent
                        outputName: desk.outputName
                        visible: open && !desk.edgesOpen
                    }
                    Loader {
                        anchors.fill: parent
                        active: desk.edgesOpen
                        sourceComponent: NihilEdgeSheet {
                            open: desk.edgesOpen
                            focusPart: desk.edgeFocus
                            aspect: desk.height / Math.max(1, desk.width)
                            onCloseAsked: desk.showLibrary()
                        }
                    }
                }
                Column {
                    id: footer
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: editor.inset
                    spacing: NihilStyle.s(9)
                    Rectangle { width: parent.width; height: 1; color: NihilStyle.border }
                    NText {
                        visible: (!sheet.open && !desk.edgesOpen && shelf.page === "widgets")
                            || DesktopEditHistory.exitPending || DesktopEditHistory.notice.length > 0
                        width: parent.width
                        text: DesktopEditHistory.exitPending ? Translation.tr("Unsaved · Done saves")
                            : DesktopEditHistory.notice.length > 0 ? DesktopEditHistory.notice : Translation.tr("Drag to place · click to use")
                        color: DesktopEditHistory.notice.length > 0 ? NihilStyle.accent : NihilStyle.textSecondary
                        font.pixelSize: NihilStyle.textCaption
                        elide: Text.ElideRight
                    }
                    Row {
                        visible: !sheet.open
                        width: parent.width
                        spacing: NihilStyle.s(4)
                        NButton {
                            icon: "grid"
                            tone: "transparent"
                            highlighted: editor.gridOn
                            Accessible.name: editor.gridOn ? Translation.tr("Snap to grid: on") : Translation.tr("Snap to grid: off")
                            onClicked: Config.setNestedValue("background.widgets.editGrid.snap", !editor.gridOn)
                        }
                        NButton {
                            icon: "tune"
                            tone: "transparent"
                            visible: chosen.widget !== null
                            Accessible.name: Translation.tr("Widget settings")
                            onClicked: {
                                desk.edgesOpen = false
                                chosen.widget?.openQuickControls("widget")
                            }
                        }
                    }
                    Row {
                        width: parent.width
                        spacing: NihilStyle.s(8)
                        NButton {
                            width: Math.floor((parent.width - parent.spacing) * 0.42)
                            label: Translation.tr("Cancel")
                            enabled: DesktopEditHistory.changed || DesktopEditHistory.wallpaperDraft.length > 0
                            opacity: enabled ? 1 : 0.35
                            onClicked: DesktopEditHistory.cancel()
                        }
                        NButton {
                            width: parent.width - parent.spacing - parent.children[0].width
                            icon: "check"
                            label: Translation.tr("Done")
                            highlighted: true
                            onClicked: DesktopEditHistory.finish()
                        }
                    }
                }
            }

            // ── The chosen widget's keys and the name of the one under the pointer, over the card at true size ──
            readonly property var card: DesktopEditStage.cardFor(desk.outputName, desk.width, desk.height)
            component Outfit: Loader {
                id: outfit
                property var entry: null
                readonly property Item widget: outfit.entry?.output === desk.outputName ? outfit.entry.widget : null
                // Only while arranging: letting a widget go on the way out made the hovered one's outfit as the desk left.
                active: outfit.widget !== null && GlobalStates.widgetEditMode
                x: desk.card.x + (outfit.widget?.x ?? 0) * desk.card.s
                y: desk.card.y + (outfit.widget?.y ?? 0) * desk.card.s
                width: (outfit.widget?.width ?? 0) * desk.card.s
                height: (outfit.widget?.height ?? 0) * desk.card.s
                sourceComponent: NihilWidgetOutfit {
                    overlay: true
                    widget: outfit.widget
                    width: outfit.width
                    height: outfit.height
                    room: Qt.rect(0, wallpapers.visible ? wallpapers.reserveTop : desk.margin, Math.max(0, desk.width - desk.panelReserve), Math.max(0, desk.height - (wallpapers.visible ? wallpapers.reserveTop : desk.margin) - desk.margin))
                }
            }
            Outfit {
                entry: DesktopEditStage.pointed?.widget !== DesktopEditStage.chosen?.widget ? DesktopEditStage.pointed : null
            }
            Outfit {
                id: chosen
                entry: DesktopEditStage.chosen
            }

            property bool edgesOpen: false
            property string edgeFocus: ""
            function showEdges(part: string, open: bool): void {
                desk.edgeFocus = part
                desk.edgesOpen = open
                if (open) {
                    if (shelf.searching) shelf.escapeSearch()
                    GlobalStates.clearDesktopWidgetSelection()
                }
            }
            Connections {
                target: sheet
                function onOpenChanged(): void { if (sheet.open) desk.edgesOpen = false }
            }

            // A rect in desktop px, where it shows on the card.
            function onCard(x: real, y: real, w: real, h: real): rect {
                return Qt.rect(desk.card.x + x * desk.card.s, desk.card.y + y * desk.card.s, w * desk.card.s, h * desk.card.s)
            }
            readonly property var bodies: DesktopArrange.bodiesOf(desk.outputName)
            // The bar and the dock on the card open their part of the sheet.
            component CardKey: MouseArea {
                id: cardKey
                required property string part
                required property string glyph
                property point from: Qt.point(0, 0)
                property bool moved: false
                readonly property var body: desk.bodies.find(entry => entry.id === "@" + cardKey.part) ?? null
                // The card alone: read here, the desk's `present` would run enter(), which writes the bodies this reads.
                readonly property rect at: cardKey.body
                    ? desk.onCard(cardKey.body.x, cardKey.body.y, cardKey.body.w, cardKey.body.h) : Qt.rect(0, 0, 0, 0)
                x: cardKey.at.x
                y: cardKey.at.y
                width: cardKey.at.width
                height: cardKey.at.height
                visible: desk.present && cardKey.at.width > 0
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: cardKey.body?.name ?? ""
                preventStealing: true
                onPressed: mouse => { cardKey.from = Qt.point(mouse.x, mouse.y); cardKey.moved = false }
                onPositionChanged: mouse => {
                    if (!cardKey.pressed || (!cardKey.moved && Math.hypot(mouse.x - cardKey.from.x, mouse.y - cardKey.from.y) < NihilStyle.s(6)))
                        return
                    cardKey.moved = true
                    desk.carryTo(cardKey.part, cardKey.glyph, cardKey.body?.name ?? "", Qt.point(cardKey.x + mouse.x, cardKey.y + mouse.y))
                }
                onReleased: if (cardKey.moved) desk.carryDrop()
                onCanceled: desk.carryEnd()
                onClicked: if (!cardKey.moved) desk.showEdges(cardKey.part, true)
                // A grip on the side away from the edge: drawn out or in, the bar grows thicker or thinner, the dock's
                // icons larger or smaller. What it comes to shows while held; it is written on release.
                MouseArea {
                    id: grip
                    readonly property string edge: cardKey.part === "bar" ? NihilStyle.barEdge : (desk.nihilOptions.dock?.position ?? "bottom")
                    readonly property bool across: grip.edge === "left" || grip.edge === "right"
                    z: 1
                    width: grip.across ? NihilStyle.s(14) : Math.min(NihilStyle.s(72), parent.width)
                    height: grip.across ? Math.min(NihilStyle.s(72), parent.height) : NihilStyle.s(14)
                    x: grip.edge === "left" ? parent.width - width : grip.edge === "right" ? 0 : (parent.width - width) / 2
                    y: grip.edge === "top" ? parent.height - height : grip.edge === "bottom" ? 0 : (parent.height - height) / 2
                    visible: desk.carry.length === 0
                    hoverEnabled: true
                    preventStealing: true
                    cursorShape: grip.across ? Qt.SizeHorCursor : Qt.SizeVerCursor
                    Accessible.role: Accessible.Grip
                    Accessible.name: cardKey.part === "bar" ? Translation.tr("Thickness") : Translation.tr("Icon size")
                    onPositionChanged: mouse => {
                        if (grip.pressed)
                            desk.sizeTo(cardKey.part, cardKey.x + grip.x + mouse.x, cardKey.y + grip.y + mouse.y)
                    }
                    onReleased: desk.sizeDrop()
                    onCanceled: desk.sizeEnd()
                    Rectangle {
                        anchors.centerIn: parent
                        width: grip.across ? NihilStyle.s(4) : NihilStyle.s(36)
                        height: grip.across ? NihilStyle.s(36) : NihilStyle.s(4)
                        radius: NihilStyle.s(2)
                        color: NihilStyle.accent
                        opacity: grip.pressed || grip.containsMouse ? 1 : cardKey.containsMouse ? 0.6 : 0
                        Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: (cardKey.body?.radius ?? 0) * desk.card.s
                    color: Qt.alpha(NihilStyle.accent, desk.carry === cardKey.part ? 0.08 : cardKey.containsMouse ? 0.12 : 0)
                    border.width: 1.5
                    border.color: NihilStyle.accent
                    opacity: cardKey.containsMouse || (desk.edgesOpen && desk.edgeFocus === cardKey.part) ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
                }
            }
            CardKey { id: barKey; part: "bar"; glyph: "bar" }
            CardKey { id: dockKey; part: "dock"; glyph: "pin" }

            // While the sheet is open, where each popup comes up, on the card. The same places as the stage's (its
            // gap beside the bar), so what is picked is what shows.
            readonly property var nihilOptions: Config.options?.nihil ?? ({})
            function popupAt(position: string, w: real, h: real): rect {
                const gap = NihilStyle.s(10)
                const room = (desk.nihilOptions.panel?.visibility ?? "always") !== "hidden" ? NihilStyle.barSpace : 0
                const edge = NihilStyle.barEdge
                const sw = desk.width, sh = desk.height
                // Clear of the dock where it rests, as the stage does.
                const dock = (desk.nihilOptions.dock?.visibility ?? "desktop") === "hover" ? null
                    : desk.bodies.find(body => body.id === "@dock") ?? null
                const dockEdge = desk.nihilOptions.dock?.position ?? "bottom"
                const left = Math.max(gap + (edge === "left" ? room : 0), dock && dockEdge === "left" ? dock.x + dock.w + gap : 0)
                const right = Math.min(sw - gap - w - (edge === "right" ? room : 0), dock && dockEdge === "right" ? dock.x - gap - w : sw)
                const top = gap + (edge === "top" ? room : 0)
                const bottom = Math.min(sh - gap - h - (edge === "bottom" ? room : 0),
                    dock && dockEdge !== "left" && dockEdge !== "right" ? dock.y - gap - h : sh)
                const x = position.endsWith("Left") ? left : position.endsWith("Right") ? right : (left + right) / 2
                const y = position.startsWith("top") ? top : position.startsWith("bottom") ? bottom : (top + bottom) / 2
                return desk.onCard(x, y, w, h)
            }
            component Ghost: MouseArea {
                id: ghost
                required property string part
                required property string glyph
                required property string name
                property bool on: true
                property rect at: Qt.rect(0, 0, 0, 0)
                property point from: Qt.point(0, 0)
                property bool moved: false
                readonly property real shown: desk.edgesOpen && ghost.on ? (desk.carry === ghost.part ? 0.4 : 1) : 0
                x: ghost.at.x
                y: ghost.at.y
                // Gone, it takes no room in the window's input.
                width: plate.opacity > 0.01 ? ghost.at.width : 0
                height: plate.opacity > 0.01 ? ghost.at.height : 0
                visible: plate.opacity > 0.01
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: ghost.name
                preventStealing: true
                onPressed: mouse => { ghost.from = Qt.point(mouse.x, mouse.y); ghost.moved = false }
                onPositionChanged: mouse => {
                    if (!ghost.pressed || (!ghost.moved && Math.hypot(mouse.x - ghost.from.x, mouse.y - ghost.from.y) < NihilStyle.s(6)))
                        return
                    ghost.moved = true
                    desk.carryTo(ghost.part, ghost.glyph, ghost.name, Qt.point(ghost.x + mouse.x, ghost.y + mouse.y))
                }
                onReleased: if (ghost.moved) desk.carryDrop()
                onCanceled: desk.carryEnd()
                onClicked: if (!ghost.moved) desk.showEdges(ghost.part, true)
                Behavior on x { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                Behavior on y { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                Rectangle {
                    id: plate
                    anchors.fill: parent
                    radius: Math.min(NihilStyle.r(26) * desk.card.s, height / 2)
                    color: Qt.alpha(NihilStyle.menuBackground, 0.72)
                    border.width: ghost.containsMouse || desk.edgeFocus === ghost.part ? 1.5 : 1
                    border.color: ghost.containsMouse || desk.edgeFocus === ghost.part ? NihilStyle.accent : NihilStyle.outline
                    opacity: ghost.shown
                    Behavior on opacity { NumberAnimation { duration: NihilStyle.durationMedium } }
                    Row {
                        anchors.centerIn: parent
                        spacing: NihilStyle.s(6)
                        width: Math.min(implicitWidth, parent.width - NihilStyle.s(16))
                        NIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: ghost.glyph
                            size: NihilStyle.s(14)
                            color: NihilStyle.textSecondary
                        }
                        NText {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(implicitWidth, plate.width - NihilStyle.s(36))
                            text: ghost.name
                            elide: Text.ElideRight
                            color: NihilStyle.textSecondary
                            font.pixelSize: NihilStyle.textCaption
                            font.weight: Font.Medium
                        }
                    }
                }
            }
            Ghost {
                id: notesGhost
                part: "notifications"
                glyph: "bell"
                name: Translation.tr("Notifications")
                on: desk.nihilOptions.modules?.notifications ?? true
                at: desk.popupAt(desk.nihilOptions.notifications?.position ?? "top", NihilStyle.s(432), NihilStyle.s(92))
            }
            Ghost {
                id: osdGhost
                readonly property string position: desk.nihilOptions.osd?.position ?? "bottom"
                part: "osd"
                glyph: "volume_up"
                name: Translation.tr("Volume and brightness popup")
                on: (desk.nihilOptions.modules?.osd ?? true) && osdGhost.position !== "off"
                at: desk.popupAt(osdGhost.position === "off" ? "bottom" : osdGhost.position, NihilStyle.s(420), NihilStyle.s(72))
            }

            // ── A part carried by hand: the bar, the dock and the popups land on the nearest place they can take, shown
            // while they are carried; Undo and Cancel take it back like any other change ──
            property string carry: ""
            property string carryGlyph: ""
            property string carryName: ""
            property point hand: Qt.point(0, 0)
            readonly property var landing: desk.carry.length > 0 ? desk.placeFor(desk.carry, desk.hand.x, desk.hand.y) : null
            readonly property var carryPaths: ({ bar: "nihil.panel.position", dock: "nihil.dock.position",
                                                 notifications: "nihil.notifications.position", osd: "nihil.osd.position" })
            function carryTo(part: string, glyph: string, name: string, at: point): void {
                desk.carryGlyph = glyph
                desk.carryName = name
                desk.hand = at
                desk.carry = part
            }
            function carryDrop(): void {
                const place = desk.landing
                if (place && String(Config.getNestedValue(desk.carryPaths[desk.carry], "")) !== place.value)
                    Config.setNestedValue(desk.carryPaths[desk.carry], place.value)
                desk.carryEnd()
            }
            function carryEnd(): void { desk.carry = "" }
            // ── The bar's thickness and the dock's icon size, drawn by their grip ──
            property string sizing: ""
            property int sizeValue: 0
            property rect sizeRect: Qt.rect(0, 0, 0, 0)
            readonly property var sizePaths: ({ bar: "nihil.panel.thickness", dock: "nihil.dock.iconSize" })
            function sizeTo(part: string, px: real, py: real): void {
                const c = desk.card, sw = desk.width, sh = desk.height, unit = NihilStyle.s(1)
                const dx = (px - c.x) / c.s, dy = (py - c.y) / c.s
                const away = edge => edge === "top" ? dy : edge === "bottom" ? sh - dy : edge === "left" ? dx : sw - dx
                if (part === "bar") {
                    const edge = NihilStyle.barEdge
                    const value = Math.round(NihilStyle.clamp((away(edge) - NihilStyle.barMargin) / unit, 40, 72))
                    const t = NihilStyle.barMargin + value * unit
                    const band = ({ top: [0, 0, sw, t], bottom: [0, sh - t, sw, t], left: [0, 0, t, sh], right: [sw - t, 0, t, sh] })[edge]
                    desk.sizeRect = desk.onCard(band[0], band[1], band[2], band[3])
                    desk.sizeValue = value
                } else {
                    const body = desk.bodies.find(entry => entry.id === "@dock")
                    if (!body)
                        return
                    const edge = desk.nihilOptions.dock?.position ?? "bottom"
                    const thick = Math.min(body.w, body.h), length = Math.max(body.w, body.h)
                    const gap = edge === "left" ? body.x : edge === "right" ? sw - body.x - body.w : sh - body.y - body.h
                    const now = Number(desk.nihilOptions.dock?.iconSize ?? 36)
                    const value = Math.round(NihilStyle.clamp(now * (away(edge) - gap) / Math.max(1, thick), 16, 96))
                    const t = thick * value / now, l = desk.nihilOptions.dock?.style === "panel" ? length : length * value / now
                    desk.sizeRect = edge === "left" ? desk.onCard(gap, (sh - l) / 2, t, l)
                        : edge === "right" ? desk.onCard(sw - gap - t, (sh - l) / 2, t, l)
                        : desk.onCard((sw - l) / 2, sh - gap - t, l, t)
                    desk.sizeValue = value
                }
                desk.sizing = part
            }
            function sizeDrop(): void {
                if (desk.sizing.length > 0 && Number(Config.getNestedValue(desk.sizePaths[desk.sizing], 0)) !== desk.sizeValue)
                    Config.setNestedValue(desk.sizePaths[desk.sizing], desk.sizeValue)
                desk.sizeEnd()
            }
            function sizeEnd(): void { desk.sizing = "" }
            // The edge of the bar: a band as thick as the bar's room.
            function barBand(edge: string): rect {
                const t = NihilStyle.barSpace, sw = desk.width, sh = desk.height
                const band = ({ top: [0, 0, sw, t], bottom: [0, sh - t, sw, t], left: [0, 0, t, sh], right: [sw - t, 0, t, sh] })[edge]
                return desk.onCard(band[0], band[1], band[2], band[3])
            }
            // The dock as it is now, turned and centred on the edge asked for, as far from it as it is now.
            function dockBand(edge: string): rect {
                const body = desk.bodies.find(entry => entry.id === "@dock")
                if (!body)
                    return Qt.rect(0, 0, 0, 0)
                const sw = desk.width, sh = desk.height
                const length = Math.max(body.w, body.h), thick = Math.min(body.w, body.h)
                const now = desk.nihilOptions.dock?.position ?? "bottom"
                // The dock sits past the bar when they share an edge and the bar always shows (as NihilDock does).
                const past = side => side === NihilStyle.barEdge && (desk.nihilOptions.modules?.panel ?? true)
                    && (desk.nihilOptions.panel?.visibility ?? "always") === "always" ? NihilStyle.barSpace : 0
                const gap = Math.max(0, (now === "left" ? body.x : now === "right" ? sw - body.x - body.w : sh - body.y - body.h) - past(now)) + past(edge)
                if (edge === "left") return desk.onCard(gap, (sh - length) / 2, thick, length)
                if (edge === "right") return desk.onCard(sw - gap - thick, (sh - length) / 2, thick, length)
                return desk.onCard((sw - length) / 2, sh - gap - thick, length, thick)
            }
            // Where a part carried to (px, py) on the card lands: the bar and the dock on the nearest edge they can take,
            // a popup in the corner, side or (the OSD) centre of the part of the card the hand is over.
            function placeFor(part: string, px: real, py: real): var {
                const c = desk.onCard(0, 0, desk.width, desk.height)
                const u = NihilStyle.clamp((px - c.x) / Math.max(1, c.width), 0, 1)
                const v = NihilStyle.clamp((py - c.y) / Math.max(1, c.height), 0, 1)
                if (part === "bar" || part === "dock") {
                    const away = { top: v * c.height, bottom: (1 - v) * c.height, left: u * c.width, right: (1 - u) * c.width }
                    const edges = part === "bar" ? ["top", "bottom", "left", "right"] : ["bottom", "left", "right"]
                    const edge = edges.reduce((best, next) => away[next] < away[best] ? next : best, edges[0])
                    return { value: edge, at: part === "bar" ? desk.barBand(edge) : desk.dockBand(edge) }
                }
                const column = u < 1 / 3 ? "Left" : u > 2 / 3 ? "Right" : ""
                const value = part === "osd" && column === "" && v > 0.3 && v < 0.7 ? "center" : (v < 0.5 ? "top" : "bottom") + column
                return part === "osd" ? { value: value, at: desk.popupAt(value, NihilStyle.s(420), NihilStyle.s(72)) }
                    : { value: value, at: desk.popupAt(value, NihilStyle.s(432), NihilStyle.s(92)) }
            }
            // While carrying, the whole window takes the pointer, so the hand is never dropped on the way.
            Item {
                id: carryHit
                width: desk.carry.length > 0 || desk.sizing.length > 0 ? desk.width : 0
                height: desk.carry.length > 0 || desk.sizing.length > 0 ? desk.height : 0
            }
            // Where it lands, lit; it moves to the next place as the hand crosses into it.
            Rectangle {
                id: landingMark
                readonly property bool sizing: desk.sizing.length > 0
                readonly property rect at: landingMark.sizing ? desk.sizeRect : desk.landing?.at ?? Qt.rect(0, 0, 0, 0)
                z: 49
                x: landingMark.at.x
                y: landingMark.at.y
                width: landingMark.at.width
                height: landingMark.at.height
                radius: Math.min(NihilStyle.r(22) * desk.card.s, Math.min(width, height) / 2)
                color: Qt.alpha(NihilStyle.accent, 0.18)
                border.width: NihilStyle.s(2)
                border.color: NihilStyle.accent
                opacity: desk.carry.length > 0 || landingMark.sizing ? 1 : 0
                visible: opacity > 0.01
                // The size it comes to, while a grip is held.
                Rectangle {
                    anchors.centerIn: parent
                    visible: landingMark.sizing
                    width: sizeText.implicitWidth + NihilStyle.s(20)
                    height: NihilStyle.s(28)
                    radius: height / 2
                    color: NihilStyle.accent
                    NText {
                        id: sizeText
                        anchors.centerIn: parent
                        text: desk.sizeValue + " px"
                        figures: true
                        font.pixelSize: NihilStyle.textSmall
                        font.weight: Font.DemiBold
                        color: NihilStyle.accentText
                    }
                }
                Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
                Behavior on x { enabled: landingMark.visible && !landingMark.sizing; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                Behavior on y { enabled: landingMark.visible && !landingMark.sizing; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                Behavior on width { enabled: landingMark.visible && !landingMark.sizing; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
                Behavior on height { enabled: landingMark.visible && !landingMark.sizing; NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            }
            // What is in hand, under the pointer.
            Rectangle {
                z: 51
                x: desk.hand.x - width / 2
                y: desk.hand.y - height / 2
                visible: desk.carry.length > 0
                width: handRow.implicitWidth + NihilStyle.s(28)
                height: NihilStyle.s(38)
                radius: height / 2
                color: NihilStyle.accent

                Row {
                    id: handRow
                    anchors.centerIn: parent
                    spacing: NihilStyle.s(8)
                    NIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: desk.carryGlyph
                        size: NihilStyle.s(16)
                        color: NihilStyle.accentText
                    }
                    NText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: desk.carryName
                        font.pixelSize: NihilStyle.textSmall
                        font.weight: Font.DemiBold
                        color: NihilStyle.accentText
                    }
                }
            }

            Item { id: ghostLayer; anchors.fill: parent; z: 50 }

            NihilShelfFace { id: shelfFace }
        }
    }
}
