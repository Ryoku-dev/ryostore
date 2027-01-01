import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import inir.services
import inir.services.deferred
import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.waffle.state
import inir.modules.waffle.looks

Scope {
    id: root

    readonly property bool allowMultiplePanels: Config.options?.waffles?.behavior?.allowMultiplePanels ?? false

    Connections {
        target: GlobalStates
        function onSearchOpenChanged() {
            if (GlobalStates.searchOpen) {
                if (!root.allowMultiplePanels) {
                    WaffleState.actionCenterOpen = false
                    WaffleState.notificationCenterOpen = false
            WaffleState.widgetsOpen = false
                }
                panelLoader.active = true
            }
        }
    }

    // Click-outside-to-close overlay
    LazyLoader {
        active: GlobalStates.searchOpen
        component: PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.namespace: "quickshell:wStartMenuBg"
            WlrLayershell.layer: WlrLayer.Top
            color: "transparent"

            MouseArea {
                anchors.fill: parent
                onClicked: GlobalStates.searchOpen = false
            }
        }
    }

    Loader {
        id: panelLoader
        active: GlobalStates.searchOpen
        sourceComponent: PanelWindow {
            id: panelWindow
            exclusiveZone: 0
            WlrLayershell.namespace: "quickshell:wStartMenu"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: PolkitService.active || GlobalStates.filePickerOpen ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
            color: "transparent"
        BackgroundEffect.blurRegion: CompositorService.blurRegions && Lattice.blurs ? content.blurRegion : null

            // Adaptive minimum size based on preset
            property string preset: Config.options.waffles?.startMenu?.sizePreset ?? "normal"
            property int minW: preset === "mini" ? 200 : preset === "compact" ? 280 : 360
            property int minH: preset === "mini" ? 200 : preset === "compact" ? 280 : 300

            anchors {
                bottom: Config.options?.waffles?.bar?.bottom ?? true
                top: !(Config.options?.waffles?.bar?.bottom ?? true)
                left: Config.options?.waffles?.bar?.leftAlignApps ?? false
            }

            implicitWidth: Math.max(minW, content.implicitWidth)
            implicitHeight: Math.max(minH, content.implicitHeight)

            Connections {
                target: GlobalStates
                function onSearchOpenChanged() {
                    if (!GlobalStates.searchOpen) content.close()
                }
            }

            StartMenuContent {
                id: content
                anchors.fill: parent
                focus: true
                onClosed: {
                    GlobalStates.searchOpen = false
                    panelLoader.active = false
                    LauncherSearch.query = ""
                }
            }
        }
    }

}
