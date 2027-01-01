pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.shared.background.edit
import inir.modules.shared.background.widgets

// Arranging the desktop under Material, one window per screen: the panel slides in from the side and the wallpapers from
// the top, while the desktop recedes into a card beside them (DesktopEditStage) and the windows of the workspace wait on
// an empty one. The window only takes input on the panel and the wallpapers; the picture in hand is drawn across all of it.
Scope {
    id: scope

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
            WlrLayershell.namespace: "quickshell:ii-edit-desk"
            WlrLayershell.keyboardFocus: !PolkitService.active && !GlobalStates.filePickerOpen && desk.holdsKeyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            anchors { top: true; bottom: true; left: true; right: true }
            property Region glassBlurRegion: Region {
                item: panel.glassy && Appearance.compositorBlurActive && desk.shown ? panel : null
                radius: panel.radius
                Region { item: Appearance.compositorBlurActive && sheet.glassy && sheet.bodyItem.visible ? sheet.bodyItem : null; radius: sheet.bodyItem.radius }
            }
            // ext-background-effect regions only where the compositor takes them (Niri); Umbriel blurs by layer rules.
            BackgroundEffect.blurRegion: CompositorService.blurRegions ? glassBlurRegion : null
            mask: Region {
                item: panel
                Region { item: wallpaperHit }
                Region { item: sheet.open ? sheet.bodyItem : null; radius: sheet.bodyItem.radius }
                Region { item: keysHit }
                Region { item: rightGripHit }
                Region { item: bottomGripHit }
            }
            component Hit: Item {
                property rect at: Qt.rect(0, 0, 0, 0)
                x: at.x
                y: at.y
                width: at.width
                height: at.height
            }
            Hit {
                id: wallpaperHit
                at: wallpapers.hitRect
            }
            Hit { id: keysHit; at: chosen.item?.keysRect ?? Qt.rect(0, 0, 0, 0) }
            Hit { id: rightGripHit; at: chosen.item?.rightGripRect ?? Qt.rect(0, 0, 0, 0) }
            Hit { id: bottomGripHit; at: chosen.item?.bottomGripRect ?? Qt.rect(0, 0, 0, 0) }

            Behavior on p { NumberAnimation { duration: Appearance.animation.elementMove.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMove.bezierCurve } }
            property bool entered: false
            Timer { id: enterTimer; interval: 0; onTriggered: desk.entered = true }
            Component.onCompleted: {
                enterTimer.start()
                DesktopEditStage.setHost(desk.outputName, true)
                // Loaded by the mode itself: it was already on, no change comes.
                if (desk.present) desk.prepare()
            }
            // Held until the desktop has made the card's parts, so the zoom, the panel and the wallpapers start together.
            Binding { target: desk; property: "p"; value: desk.entered && desk.present && DesktopEditStage.prepared(desk.outputName) ? 1 : 0 }
            onPresentChanged: if (desk.present) desk.prepare()
            function prepare(): void {
                DesktopEditStage.look = (Appearance.m3colors.darkmode ? "dark" : "light") + "-material"
                Quickshell.execDetached(["mkdir", "-p", DesktopEditStage.pictureDir])
                // The bar is away while arranging: where it rests comes from its edge and thickness.
                const insets = ShellLayoutController.desktopInsets(desk.outputName)
                const t = insets.barThickness ?? 0
                const sw = desk.screen?.width ?? 0
                const sh = desk.screen?.height ?? 0
                const band = ({ top: [0, 0, sw, t], bottom: [0, sh - t, sw, t], left: [0, 0, t, sh], right: [sw - t, 0, t, sh] })[insets.barEdge ?? ""]
                DesktopArrange.setBodies(desk.outputName, "bar", band && t > 1
                    ? [{ id: "bar", name: Translation.tr("Bar"), x: band[0], y: band[1], w: band[2], h: band[3], radius: 0 }] : [])
            }

            // ── The card beside the panel; windows step aside ──
            readonly property real margin: 14
            readonly property real panelReserve: panel.width + 2 * desk.margin
            readonly property var stageNow: [desk.outputName, Math.max(0, Math.min(1, desk.p)), wallpapers.visible ? wallpapers.reserveTop : 0, desk.margin]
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
                DesktopEditStage.setAside(desk.outputName, 0, 0)
                DesktopEditStage.setStage(desk.outputName, 0, 0, 0)
                DesktopEditStage.setHost(desk.outputName, false)
                if (!desk.present) DesktopEditStage.unpark()
            }

            // ── Keys ──
            readonly property bool holdsKeyboard: desk.present && (GlobalStates.focusedScreen?.name ?? desk.outputName) === desk.outputName
            readonly property WidgetShelf shelf: panel.shelf
            // Typing in a field (a search, a preset's name, a widget's text): the arrows, Delete and Undo are the field's.
            readonly property Item focusItem: panel.Window.activeFocusItem
            readonly property bool typing: desk.shelf.searching || (desk.focusItem !== null && desk.focusItem.cursorPosition !== undefined)
            readonly property bool selecting: GlobalStates.selectedDesktopWidget.length > 0
            Shortcut { sequence: "Ctrl+F"; enabled: desk.holdsKeyboard && !sheet.docked && !desk.shelf.searching; onActivated: desk.shelf.openSearch() }
            Shortcut {
                sequence: "Escape"
                enabled: desk.holdsKeyboard
                onActivated: {
                    if (panel.confirmingClear) panel.confirmingClear = false
                    else if (sheet.open) sheet.close()
                    else if (desk.shelf.searching) desk.shelf.escapeSearch()
                    else if (desk.selecting) GlobalStates.clearDesktopWidgetSelection()
                    else DesktopEditHistory.requestClose()
                }
            }
            Shortcut {
                sequences: [StandardKey.Delete, "Backspace"]
                enabled: desk.nudging
                onActivated: {
                    const widget = DesktopEditStage.chosen?.widget
                    if (!widget || widget.locked) return
                    GlobalStates.clearDesktopWidgetSelection()
                    widget.takeAway()
                }
            }
            Shortcut { sequences: [StandardKey.Undo]; enabled: desk.holdsKeyboard && !desk.typing; onActivated: DesktopEditHistory.undo() }
            Shortcut { sequences: [StandardKey.Redo, "Ctrl+Y"]; enabled: desk.holdsKeyboard && !desk.typing; onActivated: DesktopEditHistory.redo() }
            readonly property bool nudging: desk.holdsKeyboard && desk.selecting && !desk.typing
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
                palette: ({
                    accent: Appearance.colors.colPrimary,
                    inkOnAccent: Appearance.colors.colOnPrimary,
                    onMedia: Appearance.colors.colOnLayer2,
                    onMediaFill: Appearance.colors.colOutlineVariant,
                    onMediaTertiary: Appearance.colors.colOutline,
                    veil: Appearance.colors.colLayer2,
                    veilStrong: Appearance.colors.colLayer2Hover
                })
            }

            // ── The panel ──
            MaterialEditPanel {
                id: panel
                outputName: desk.outputName
                ghostLayer: ghostLayer
                present: desk.present
                inspectorDocked: sheet.docked
                visible: desk.shown
                width: Math.round(Math.max(372, Math.min(404, desk.width * 0.21)))
                height: Math.max(panel.shelf.fullHeight, desk.height - 2 * desk.margin)
                x: desk.width - desk.margin - panel.width + Math.round((panel.width + desk.margin + 12) * (1 - desk.p))
                y: desk.margin
                opacity: Math.min(1, desk.p * 1.4)
                StyledRectangularShadow { target: panel; z: -1 }
            }
            // ── The chosen widget's toolbar and the name of the one under the pointer, over the card at true size ──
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
                sourceComponent: MaterialWidgetOutfit {
                    overlay: true
                    widget: outfit.widget
                    width: outfit.width
                    height: outfit.height
                    room: Qt.rect(0, 0, desk.width - desk.panelReserve, desk.height)
                    toolbarTopReserve: wallpapers.visible ? wallpapers.reserveTop : 0
                }
            }
            Outfit {
                entry: DesktopEditStage.pointed?.widget !== DesktopEditStage.chosen?.widget ? DesktopEditStage.pointed : null
            }
            Outfit {
                id: chosen
                entry: DesktopEditStage.chosen
            }

            MaterialWidgetSheet {
                id: sheet
                anchors.fill: parent
                outputName: desk.outputName
                card: desk.card
                toolbar: chosen.item?.keysRect ?? Qt.rect(0, 0, 0, 0)
                fallbackRoom: Qt.rect(panel.x + 1, panel.y + 1, panel.width - 2, Math.max(0, panel.height - 60))
                room: Qt.rect(desk.margin, Math.max(desk.margin, wallpapers.visible ? wallpapers.reserveTop : 0),
                    Math.max(0, panel.x - 2 * desk.margin),
                    Math.max(0, desk.height - desk.margin - Math.max(desk.margin, wallpapers.visible ? wallpapers.reserveTop : 0)))
            }

            Item { id: ghostLayer; anchors.fill: parent; z: 50 }
        }
    }
}
