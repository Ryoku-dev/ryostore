pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku
import ".."
import "CavaMath.js" as CMath

// Ryoku adapter for upstream services/cava/CavaService.qml, the underbar's
// state. Upstream starts a second quickshell and its own `cava` for the
// spectrum; here the bars are Ryoku's shared AudioBars feed, mirrored so the
// bass sits in the middle as upstream's stereo layout draws it. The screen
// edge geometry below is upstream's.
QtObject {
    id: root

    readonly property bool available: true
    property bool sleeping: true
    readonly property bool enabled: AppState.cavaLayerState
    readonly property string colorMode: AppState.cavaColorMode
    readonly property color underbarColor: colorMode === "surface" ? Theme.surface : Theme.accent
    property bool dynamicPosition: AppState.cavaDynamicPosition
    property bool barHidden: BarTransitionState.active
    readonly property string effectivePosition: (dynamicPosition && BarTransitionState.phase === "hiding")
        ? BarTransitionState.fromEdge
        : AppState.cavaPosition
    property string position: effectivePosition
    property bool top: position !== "bottom"
    readonly property bool isNiri: WM.backendName === "niri"
    readonly property bool effectiveLeftBar: (BarTransitionState.phase === "hiding"
        ? BarTransitionState.fromEdge === "left" : ChromeLayout.leftBarMode)
    readonly property bool effectiveTaskbar: (BarTransitionState.phase === "hiding"
        ? BarTransitionState.fromEdge === "bottom" : ChromeLayout.taskbarMode)
    property bool needsSurface: (isNiri && (
        position === "left" ? effectiveLeftBar :
        position === "right" ? false :
        position === "top" ? !effectiveLeftBar :
        true
    ))
    property real leftInset: ScreenGeometry.leftInset
    property real rightInset: ScreenGeometry.rightInset
    property int edgeInset: (
        position === "top" ? (effectiveLeftBar ? 0 : (effectiveTaskbar || ChromeLayout.statusBarAutoHide ? ScreenGeometry.topBorderThickness : Theme.topBarHeight))
        : position === "bottom" ? (effectiveTaskbar && !ChromeLayout.statusBarAutoHide ? ScreenGeometry.taskbarHeight : ScreenGeometry.borderThickness)
        : position === "left" ? (effectiveLeftBar && !ChromeLayout.statusBarAutoHide ? Math.round(ScreenGeometry.leftBarWidth) : ScreenGeometry.leftInset)
        : 0
    )
    readonly property bool activeBarOnEdge: (
        (position === "top" && !effectiveLeftBar && !effectiveTaskbar)
        || (position === "bottom" && effectiveTaskbar)
        || (position === "left" && effectiveLeftBar)
    )
    readonly property int barEdgeThickness: (
        position === "top" ? Math.round(Theme.topBarHeight)
        : position === "bottom" ? ScreenGeometry.taskbarHeight
        : position === "left" ? Math.round(ScreenGeometry.leftBarWidth)
        : 0
    )
    property int barInset: (activeBarOnEdge && ChromeLayout.statusBarAutoHide ? barEdgeThickness : edgeInset)
    property var barRevealedScreens: (
        activeBarOnEdge && ChromeLayout.statusBarAutoHide
            ? Quickshell.screens.map(s => s.name).filter(name => ScreenGeometry.isStatusBarRevealed(position, name))
            : []
    )
    function isBarRevealedOn(screenName) {
        return !!screenName && barRevealedScreens.indexOf(screenName) >= 0
    }
    readonly property string style: "liquid"
    readonly property real height: AppState.cavaHeight
    readonly property real ceilingHeadroom: Math.max(20, Math.round(height * 0.35))
    readonly property real amplitude: 1.0
    readonly property real motionStrength: 1.0

    property var bars: []
    property var _energies: ({overall: 0.0, bass: 0.0, mid: 0.0, treble: 0.0, peak: 0.0})
    readonly property real overallEnergy: _energies.overall
    readonly property real bassEnergy: _energies.bass
    readonly property real midEnergy: _energies.mid
    readonly property real trebleEnergy: _energies.treble

    onEnabledChanged: {
        Ryoku.AudioBars.setActive("hakuspace-underbar", enabled)
        if (!enabled) { bars = []; sleeping = true }
    }
    Component.onCompleted: if (enabled) Ryoku.AudioBars.setActive("hakuspace-underbar", true)
    Component.onDestruction: Ryoku.AudioBars.setActive("hakuspace-underbar", false)

    property Timer idleTimer: Timer {
        interval: 800
        onTriggered: root.sleeping = true
    }

    property Connections feed: Connections {
        target: root.enabled ? Ryoku.AudioBars : null
        function onLevelsChanged() {
            var source = Array.from(Ryoku.AudioBars.levels || [])
            var frame = source.slice().reverse().concat(source)
            root.bars = CMath.applySpatialSmoothing(CMath.applyTemporalSmoothing(root.bars, frame, 0.45, 0.20, 0.85), 0.55)
            root._energies = CMath.computeEnergies(root.bars)
            if (root._energies.overall > 0.015) { root.idleTimer.stop(); root.sleeping = false }
            else if (!root.sleeping && !root.idleTimer.running) root.idleTimer.start()
        }
    }
}
