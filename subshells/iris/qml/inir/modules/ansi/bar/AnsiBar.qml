pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.services
import inir.modules.ansi.style
import inir.modules.ansi.state

// The status lines: one along the top, one along the bottom, on every screen Settings lists.
Scope {
    id: root
    Variants {
        model: AnsiBars.enabledEdges.reduce((all, edge) => all.concat(Quickshell.screens.filter(screen => AnsiBars.on(edge, screen.name)).map(screen => ({ edge, screen }))), [])
        LazyLoader {
            id: slot
            required property var modelData
            active: true
            component: PanelWindow {
                id: window
                readonly property string edge: slot.modelData.edge
                screen: slot.modelData.screen
                color: "transparent"
                anchors { top: window.edge === "top"; bottom: window.edge === "bottom"; left: true; right: true }
                implicitHeight: AnsiBars.space
                exclusiveZone: AnsiBars.keeps ? AnsiBars.space : 0
                readonly property string output: window.screen?.name ?? ""
                readonly property bool wanted: AnsiBars.keeps || pointer.hovered || menu.open && menu.screen === window.screen || AnsiState.view.length > 0 && AnsiState.output === window.output && AnsiState.edge === window.edge
                    || AnsiBars.visibility === "desktop" && CompositorService.workspaceEmptyOnOutput(window.output)
                property bool here: true
                onWantedChanged: { if (window.wanted) { leave.stop(); window.here = true } else leave.restart() }
                Component.onCompleted: window.here = window.wanted
                Timer { id: leave; interval: 400; onTriggered: window.here = window.wanted }
                // Hidden, three pixels of the edge call it back; over a fullscreen window nothing does.
                readonly property bool blocked: !AnsiBars.keeps && GameMode.hasFullscreenOnOutput(window.output)
                mask: Region { item: window.blocked ? null : window.here ? sheet : rim }
                Item { id: rim; y: window.edge === "top" ? 0 : window.height - height; width: window.width; height: 3 }
                WlrLayershell.namespace: "quickshell:ansi-bar"
                WlrLayershell.layer: WlrLayer.Top
                BackgroundEffect.blurRegion: CompositorService.blurRegions && Tui.nativeBlur && window.here && !window.blocked && sheet.ground !== null ? zone : null
                Region { id: zone; item: sheet.ground }

                HoverHandler { id: pointer }
                BarSheet {
                    id: sheet
                    width: parent.width
                    height: AnsiBars.space
                    property real away: window.here && !window.blocked ? 0 : 1
                    Behavior on away { enabled: !AnsiBars.keeps; NumberAnimation { duration: Tui.ms(180); easing.type: Easing.OutCubic } }
                    visible: sheet.away < 1
                    y: (window.edge === "top" ? -1 : 1) * Math.round(sheet.away * AnsiBars.space)
                    edge: window.edge
                    output: window.screen?.name ?? ""
                    screen: window.screen
                    onMenu: (item, at, icons) => menu.show(item, at, icons, window.screen, window.edge)
                }
            }
        }
    }
    TrayMenu { id: menu }
}
