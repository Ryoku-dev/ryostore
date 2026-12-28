// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: upstream draws the iRiS dock inside its bar's window, so the dock chosen on its own needs a window
// and a reservation of its own.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir.modules.iris.dock
import shell.services as Ryoku

Scope {
    id: root

    required property var screen
    property bool surfaceVisible: true
    readonly property alias surface: surfaceWindow
    // Under the Shima bar style the frame's reservations already count the dock's band; a second zone would stack.
    property bool frameReserves: false
    readonly property real depth: dock.thickness + Math.round(Number(Ryoku.Dock.cfg("edgeGap", 0)) * dock.d)

    PanelWindow {
        id: surfaceWindow

        screen: root.screen
        visible: root.surfaceVisible
        color: "transparent"
        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "ryoku-dock-shima"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: dock.menuOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        mask: dock.menuOpen ? null : dockRegion

        Region {
            id: dockRegion
            readonly property rect hit: {
                const item = dock.hitItem
                if (!item) return Qt.rect(0, 0, 0, 0)
                void (item.x + item.y + item.width + item.height)
                const start = item.mapToItem(null, 0, 0)
                const end = item.mapToItem(null, item.width, item.height)
                return Qt.rect(Math.min(start.x, end.x), Math.min(start.y, end.y),
                    Math.abs(end.x - start.x), Math.abs(end.y - start.y))
            }
            x: Math.round(hit.x)
            y: Math.round(hit.y)
            width: dock.inputOff ? 0 : Math.round(hit.width)
            height: dock.inputOff ? 0 : Math.round(hit.height)
        }

        IrisDock {
            id: dock
            screen: root.screen
            ownBody: true
        }
    }

    PanelWindow {
        screen: root.screen
        visible: root.surfaceVisible && dock.reserveSpace && !dock.autoHide && !root.frameReserves
        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.namespace: "ryoku-dock-shima-reserve"
        WlrLayershell.layer: WlrLayer.Bottom
        exclusiveZone: visible ? Math.max(0, root.depth) : 0
        mask: Region {}
        implicitHeight: dock.vertical ? 0 : Math.max(0, root.depth)
        implicitWidth: dock.vertical ? Math.max(0, root.depth) : 0
        anchors {
            left: dock.atLeft || !dock.vertical
            right: dock.atRight || !dock.vertical
            top: dock.atTop || dock.vertical
            bottom: dock.atBottom || dock.vertical
        }
    }
}
