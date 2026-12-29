pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.state

// The desktop's right-click menu.
Item {
    id: root
    property Item anchorItem: null
    property string screenName: ""
    property string wallpaperPath: ""
    property bool open: false
    property bool held: false
    property point at: Qt.point(0, 0)
    readonly property int gridSize: Config.getNestedValue("background.widgets.editGrid.size", 32)
    readonly property bool gridSnap: Config.getNestedValue("background.widgets.editGrid.snap", true)
    readonly property var entries: GlobalStates.widgetEditMode ? [
        { text: Translation.tr("Snap to grid"), on: root.gridSnap, run: () => Config.setNestedValue("background.widgets.editGrid.snap", !root.gridSnap) },
        { text: Translation.tr("Grid size"), sub: [16, 32, 48, 64].map(size => ({ text: size + " px", on: size === root.gridSize, run: () => Config.setNestedValue("background.widgets.editGrid.size", size) })) },
        { line: true },
        { text: Translation.tr("Done"), run: () => GlobalStates.setWidgetEditMode(false) }
    ] : [
        { text: Translation.tr("Board"), run: () => AnsiState.open("board") },
        { text: Translation.tr("Run"), run: () => AnsiState.open("launcher") },
        { line: true },
        { text: Translation.tr("Change wallpaper"), run: () => { GlobalStates.wallpaperSelectorOpen = true } },
        { text: Translation.tr("Look"), sub: AnsiState.presets.map(preset => ({ text: Translation.tr(preset.label), on: AnsiState.preset === preset.id, run: () => AnsiState.wearPreset(preset.id) }))
            .concat(AnsiState.saved.map(look => ({ text: String(look.name ?? ""), raw: true, run: () => AnsiState.wearSaved(look) }))) },
        { text: Translation.tr("Edit widgets"), run: () => GlobalStates.setWidgetEditMode(true) },
        { line: true },
        { text: Translation.tr("Settings"), run: () => GlobalStates.openSettingsPage(0) }
    ]
    function requestOpen(): void {
        root.at = root.anchorItem ? root.anchorItem.mapToItem(null, 0, 0) : Qt.point(0, 0)
        root.held = true
        root.open = true
    }
    LazyLoader {
        active: root.held
        component: TWindow {
            id: window
            open: root.open
            screen: Quickshell.screens.find(screen => screen.name === root.screenName) ?? Quickshell.screens[0]
            namespace: "ansi-menu"
            shown: reveal.shown
            blurs: reveal.blurs ? [reveal.region] : []
            onDismissed: root.open = false
            TReveal {
                id: reveal
                open: root.open
                width: menu.implicitWidth
                height: menu.implicitHeight
                x: Math.round(Tui.clamp(root.at.x, Tui.cw, window.width - width - Tui.cw))
                y: Math.round(root.at.y + height + Tui.ch <= window.height ? root.at.y : Math.max(Tui.ch, root.at.y - height))
                onGone: root.held = false
                TMenu {
                    id: menu
                    width: implicitWidth
                    height: implicitHeight
                    title: Translation.tr("Desktop")
                    entries: root.entries
                    onFinished: root.open = false
                    Component.onCompleted: { forceActiveFocus(); reset() }
                }
            }
        }
    }
}
