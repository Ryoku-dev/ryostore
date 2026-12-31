import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import stage as Desk
import "../kit"

// The sheet of paper under everything: the poster on the left keeps its width, the board takes the rest and windows lie on it.
PanelWindow {
    id: win
    required property var modelData
    readonly property string output: modelData?.name ?? ""
    readonly property real wide: !Prefs.poster ? 0 : Math.round(Math.min((modelData?.width ?? 1920) * 0.42, (modelData?.height ?? 1080) * (({ slim: 0.42, normal: 0.50, wide: 0.58 })[Prefs.width] || 0.50)))
    readonly property bool own: Stagehand.barOn(output)
    readonly property real above: own && Prefs.bar !== "auto" ? Look.px(36) : 0
    screen: modelData
    color: "transparent"
    // Ryoku paints the wallpaper on this same layer, and whoever is mapped last lies on top. So the sheet waits for it on a
    // screen that was just plugged in, and comes back up after the desktop was edited.
    property bool up: false
    visible: up
    readonly property bool lifted: Desk.GlobalStates.desktopLifted?.[output] === true
    onLiftedChanged: if (!lifted) { up = false; again.restart() }
    Timer { id: again; interval: 700; onTriggered: win.up = true }
    anchors { left: true; top: true; bottom: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "stoa-stage"
    Reserve { screen: win.modelData; tall: win.wide }
    // clicks beside the fields belong to the desktop under it
    mask: Region { x: 0; y: win.above; width: win.wide; height: win.height - win.above; Region { item: Prefs.board ? field : null } }
    Component.onCompleted: { if (Stagehand.settled) again.start(); else up = true; Stagehand.setStage(output, wide); Ryoku.Sysinfo.setActive(win, true) }
    onWideChanged: Stagehand.setStage(output, wide)
    Component.onDestruction: { Stagehand.setStage(output, 0); Ryoku.Sysinfo.setActive(win, false) }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property var spaces: Stagehand.spacesOn(output)
    readonly property var here: spaces.find(w => w.active) ?? null
    property int number: 1
    property var held: null                  // between two workspaces there can be a moment with none
    readonly property var p: Posters.of(held)
    onHereChanged: if (here && (here.id !== held?.id || here.index !== held?.index)) { number = here.index ?? 1; held = here }

    // two windows side by side cover the board: then only slivers of it would flicker in the gaps
    readonly property bool covered: !!held && Wm.windowsOnWorkspace(held.id).filter(w => !w.floating).length > 1

    Rectangle { visible: Prefs.board; x: win.wide; width: win.width - x; height: win.height; color: Look.ground; Dust { anchors.fill: parent; opacity: 0.2 } }
    Poster { visible: Prefs.poster; y: win.above; width: win.wide; height: win.height - win.above; p: win.p; number: win.number; now: clock.date; onAsked: w => win.ask(w) }
    Loader {
        id: field
        active: Prefs.board
        opacity: win.covered ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: Look.ms(260) } }
        x: win.wide + Look.px(14); y: win.above + Look.px(20); width: win.width - x - Look.px(24); height: win.height - y - Look.px(24)
        sourceComponent: Board { output: win.output; p: win.p; now: clock.date; onAsked: w => win.ask(w) }
    }
    function ask(what) {
        if (what === "calendar") { Stagehand.popoutOn = win.output; Stagehand.popout = Stagehand.popout === "calendar" ? "" : "calendar" }
        else Ryoku.ShellState.requestSurface(what, win.output);
    }
}
