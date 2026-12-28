import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.ansi.style

// The desktop's wallpaper written in the look's cells, on the grid the panes stand on: whatever the shared desktop draws
// (a picture, its transition, a preview, a video or a GIF) goes through it. At rest it is one kept texture; a video costs
// one capture and one pass for each frame it decodes. What moves in the cells rests while nobody can see the desktop.
Item {
    id: root

    // Background's wallpaper container: hidden from the scene, and drawn here.
    property Item source: null
    property string picture: ""
    property bool live: false
    // The overview's backdrop is the same picture, still.
    property bool desktop: true
    readonly property Item texture: alive.texture
    readonly property string output: root.QsWindow.window?.screen?.name ?? ""
    readonly property bool seen: root.desktop && root.output.length > 0 && !GlobalStates.screenLocked && !GameMode.active
        && !Wallpapers.batteryPauseActive && Wallpapers.videoMotionAllowedOn(root.output) && !CompositorService.activeWorkspaceCovers(root.output)
    // The cells changed: the glass that copies them follows.
    signal shown()

    TPicture {
        id: written
        anchors.fill: parent
        from: root.source
        kind: Tui.wallpaper
        grain: Tui.wallpaperGrain
        answers: false
        onKindChanged: root.shown()
        onGrainChanged: root.shown()
        onColoursChanged: root.shown()
        onGroundChanged: root.shown()
        onInkChanged: root.shown()
    }
    TAlive {
        id: alive
        anchors.fill: parent
        written: written
        live: root.live
        motion: root.desktop ? Tui.wallpaperMotion : "none"
        strength: Tui.wallpaperStrength
        running: root.seen
        looking: root.desktop && Tui.wallpaperLens && hover.hovered && !GlobalStates.screenLocked
        eye: hover.point.position
    }
    // On the window itself: the desktop's own areas over this one keep the pointer to themselves.
    HoverHandler { id: hover; parent: root.Window.contentItem; enabled: root.desktop && Tui.wallpaperLens }
}
