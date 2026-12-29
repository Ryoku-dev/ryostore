pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// A moving wallpaper SparkFrost draws itself (Settings → Appearance): a GIF
// or an animated WebP (a still picture works too) behind every window, one
// per screen, decoded at the screen's height. It moves only while you can
// see it: it stands still in game mode, while a window is full screen on
// that screen, and with animations off. Off, nothing of it exists and your
// wallpaper tool keeps the desktop.
Scope {
    id: root

    readonly property bool on: Settings.o.wallMotion && Settings.o.wallMotionPath !== ""

    Variants {
        model: root.on ? Quickshell.screens : []

        PanelWindow {
            id: win

            required property ShellScreen modelData
            readonly property bool covered: Compositor.hasFullscreen(win.modelData?.name ?? "")

            screen: win.modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "black"
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "sparkfrost-wallpaper"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            // Clicks go to the desktop, never to the picture.
            mask: Region {}

            Art {
                anchors.fill: parent
                source: "file://" + encodeURI(Settings.o.wallMotionPath)
                fillMode: Settings.o.wallMotionFit === "contain" ? Image.PreserveAspectFit : Image.PreserveAspectCrop
                loadHeight: win.modelData?.height ?? 1080
                play: !ShellState.quiet && !win.covered
            }
        }
    }
}
