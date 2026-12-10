pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

// Yu Bar: the yu-panda top bar, one instance per monitor, loaded by the shell
// when Config.barStyle is "yu-bar". The surface is as tall as the screen so the
// panels can hang under the bar; only what is drawn takes input.
PanelWindow {
    id: win

    property var modelData

    screen: win.modelData ?? null
    visible: !!modelData
    color: "transparent"
    anchors { top: true; left: true; right: true }
    implicitHeight: win.screen ? win.screen.height : 1080
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: desk.reserve
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: desk.wantsKeyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "yu-bar"

    mask: Region {
        Region { item: desk.stripMask }
        Region { item: desk.leftMask }
        Region { item: desk.beforeMask }
        Region { item: desk.centerMask }
        Region { item: desk.mediaMask }
        Region { item: desk.statusMask }
        Region { item: desk.panelMask }
        Region { item: desk.outsideMask }
    }

    Backend {
        id: shellData
        screen: win.modelData || null
    }
    Look { id: barLook }
    Prefs {
        id: barPrefs
        monitor: win.modelData ? win.modelData.name : ""
    }

    Desk {
        id: desk
        anchors.fill: parent
        backend: shellData
        look: barLook
        options: barPrefs.value
    }
}
