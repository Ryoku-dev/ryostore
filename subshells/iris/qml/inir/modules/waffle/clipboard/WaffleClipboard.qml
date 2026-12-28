pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.state

Scope {
    id: root

    Connections {
        target: WaffleState
        function onClipboardOpenChanged() {
            if (WaffleState.clipboardOpen) panelLoader.active = true
        }
    }

    Loader {
        id: panelLoader
        active: WaffleState.clipboardOpen
        sourceComponent: PanelWindow {
            id: panelWindow
            exclusiveZone: 0
            WlrLayershell.namespace: "quickshell:wClipboard"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: PolkitService.active ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
            color: "transparent"

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Connections {
                target: WaffleState
                function onClipboardOpenChanged() {
                    if (!WaffleState.clipboardOpen) content.close()
                }
            }

            // Click-outside detection
            MouseArea {
                anchors.fill: parent
                onClicked: mouse => {
                    const localPos = mapToItem(content, mouse.x, mouse.y)
                    const outside = (localPos.x < 0 || localPos.x > content.width
                            || localPos.y < 0 || localPos.y > content.height)
                    if (outside) {
                        WaffleState.clipboardOpen = false
                    }
                }
            }

            WaffleClipboardContent {
                id: content
                anchors.right: parent.right
                anchors.top: Lattice.barBottom ? undefined : parent.top
                anchors.bottom: Lattice.barBottom ? parent.bottom : undefined
                onClosed: {
                    WaffleState.clipboardOpen = false
                    panelLoader.active = false
                }
            }
        }
    }

    // IPC handler - only active when waffle family is active
    // Shared IPC targets and family-agnostic routers now live in shell.qml,
    // registered once instead of once per family. See the comment there.

}
