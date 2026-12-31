import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.waffle.state
import inir.modules.waffle.looks

Scope {
    id: root

    Connections {
        target: WaffleState
        function onWidgetsOpenChanged() {
            if (WaffleState.widgetsOpen) {
                panelLoader.active = true
                if (!(Config.options?.waffles?.behavior?.allowMultiplePanels ?? false)) {
                    GlobalStates.searchOpen = false
                    WaffleState.actionCenterOpen = false
                    WaffleState.notificationCenterOpen = false
                }
            }
        }
    }

    // Click-outside-to-close overlay
    LazyLoader {
        active: WaffleState.widgetsOpen
        component: PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.namespace: "quickshell:wWidgetsBg"
            WlrLayershell.layer: WlrLayer.Top
            color: "transparent"
            MouseArea {
                anchors.fill: parent
                onClicked: WaffleState.widgetsOpen = false
            }
        }
    }

    Loader {
        id: panelLoader
        active: WaffleState.widgetsOpen
        sourceComponent: PanelWindow {
            id: panelWindow
            exclusiveZone: 0
            WlrLayershell.namespace: "quickshell:wWidgets"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: PolkitService.active || GlobalStates.filePickerOpen ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
            color: "transparent"
        BackgroundEffect.blurRegion: CompositorService.blurRegions && Lattice.blurs ? content.blurRegion : null

            anchors {
                bottom: Config.options?.waffles?.bar?.bottom ?? false
                top: !(Config.options?.waffles?.bar?.bottom ?? false)
                left: !(Config.options?.waffles?.bar?.leftAlignApps ?? false)
                right: Config.options?.waffles?.bar?.leftAlignApps ?? false
            }

            implicitWidth: content.implicitWidth
            implicitHeight: content.implicitHeight

            Connections {
                target: WaffleState
                function onWidgetsOpenChanged() {
                    if (!WaffleState.widgetsOpen) content.close()
                }
            }

            WidgetsContent {
                id: content
                anchors.fill: parent

                onClosed: {
                    WaffleState.widgetsOpen = false
                    panelLoader.active = false
                }
            }
        }
    }

}
