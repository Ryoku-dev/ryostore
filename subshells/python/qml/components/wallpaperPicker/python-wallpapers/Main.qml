// Python is based on Serpantinum by ilyamiro, AGPL-3.0-or-later.
// Ryoku adapter: Serpantinum's wallpaper picker (wallpaper/WallpaperPicker.qml)
// as Ryoku's wallpaperPicker on Super+W (`ryogami wallpaper ui` forwards to
// `ryoku-shell wallpaper-picker`, which calls toggle(mon)). Upstream showed it
// in its panels window at the "wallpaper" layout (full width, 650 tall, centred
// on the left edge; the grid and gallery styles take the whole height between
// the bars) and closed it on a click beside it or Escape; this window does the
// same on the chosen output. The picker lists Ryogami's library and Ryogami
// sets the wallpaper (WallpaperLibrary, the Wallpaper seam); nothing here draws
// one. The window is built on first open and unloaded once it has stayed
// closed a while.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../.."
import "../../../reusables"
import "../../../wallpaper" as Wall

Scope {
    id: root

    property string openMon: ""
    property string drawMon: ""
    property bool exiting: false
    readonly property bool shown: root.openMon !== ""

    function focusedMonitor() {
        const s = Compositor.focusedScreen();
        if (s && s.name) return String(s.name);
        return Quickshell.screens.length > 0 ? String(Quickshell.screens[0].name) : "";
    }

    function screenFor(name) {
        for (const s of Quickshell.screens)
            if (s.name === name) return s;
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null;
    }

    function picker() {
        return loader.item ? loader.item.picker : null;
    }

    function show(mon) {
        const name = (mon && String(mon).length) ? String(mon) : root.focusedMonitor();
        exitSafety.stop();
        root.exiting = false;
        root.drawMon = name;
        root.openMon = name;
        const p = root.picker();
        if (p) root.present(p);
    }

    function hide() {
        if (!root.shown) return;
        root.openMon = "";
        const p = root.picker();
        if (!p || !p.visible) {
            root.finishExit();
            return;
        }
        root.exiting = true;
        exitSafety.restart();
        p.startExit(function() { root.finishExit(); });
    }

    function toggle(mon) {
        if (root.shown) root.hide();
        else root.show(mon);
    }

    function stateDump() {
        const p = root.picker();
        return {
            shown: root.shown,
            monitor: root.openMon,
            style: Wallpaper.pickerStyle,
            filter: p ? p.currentFilter : "",
            wallpapers: p ? p.wallpaperModel.count : 0,
            loaded: loader.active
        };
    }

    // Upstream's panels host: activate(arg), then show it and take focus.
    function present(p) {
        p.activate("");
        p.visible = true;
        p.scheduleFocus();
    }

    function finishExit() {
        exitSafety.stop();
        const p = root.picker();
        if (p && !root.shown) {
            p.stopFocusTimer();
            p.visible = false;
        }
        root.exiting = false;
    }

    // The panels host's exit safety: the window goes even if the picker's exit
    // animation never reports back.
    Timer {
        id: exitSafety
        interval: 450
        onTriggered: root.finishExit()
    }

    Component.onCompleted: Runtime.acquire("wallpaperPicker")
    Component.onDestruction: Qt.callLater(function() { Runtime.release("wallpaperPicker"); })

    IdleLazyLoader {
        id: loader
        wanted: root.shown || root.exiting

        PanelWindow {
            id: masterWindow

            readonly property alias picker: pickerItem

            screen: root.screenFor(root.drawMon)
            visible: root.shown || root.exiting
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.namespace: "ryoku:python-wallpapers"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Shortcut {
                sequence: "Escape"
                enabled: root.shown
                onActivated: root.hide()
            }

            MouseArea {
                anchors.fill: parent
                enabled: root.shown
                onClicked: root.hide()
            }

            Item {
                id: frame
                width: parent.width
                height: Wallpaper.pickerStyle === "classic" ? Math.min(parent.height, Scaler.s(650)) : parent.height
                x: 0
                y: Math.floor((parent.height - height) / 2)

                Wall.WallpaperPicker {
                    id: pickerItem
                    anchors.fill: parent
                    visible: false
                    onDismissRequested: root.hide()
                }
            }

            Component.onCompleted: {
                if (root.shown) root.present(pickerItem);
            }
        }
    }
}
