pragma Singleton
import QtQuick
import Quickshell
import inir.modules.common
import "Contour.js" as Contour

// One owner for Material's framed mode. The content windows report their live
// geometry; the frame paints it once and owns every exclusive zone.
QtObject {
    id: root

    readonly property bool supported: (Config.options?.material?.bar?.appearanceStyle ?? "classic") === "m3"
    readonly property bool active: supported && (Config.options?.material?.framed ?? false)
    readonly property var options: Config.options?.material?.frame ?? ({})
    readonly property real band: Math.round(Math.max(2, Math.min(40, Number(options.width ?? 8))) * Appearance.fontSizeScale)
    readonly property real curve: Math.round(Math.max(0, Math.min(64, Number(options.radius ?? 24))) * Appearance.fontSizeScale)
    readonly property real join: Math.round(Math.max(0, Math.min(64, Number(options.joinRadius ?? 28))) * Appearance.fontSizeScale)
    // The corners of the bodies on the frame; -1 follows the frame's own.
    readonly property real body: Number(options.bodyRadius ?? -1) < 0 ? root.curve
        : Math.round(Math.min(64, Number(options.bodyRadius)) * Appearance.fontSizeScale)
    readonly property real smoothing: Math.max(0, Math.min(100, Number(options.smoothing ?? 100)))
    readonly property bool groupedBar: options.groupedBar ?? true
    readonly property bool reserveSpace: options.reserveSpace ?? true
    readonly property real notchRadius: Math.round(Math.max(0, Math.min(64, Number(Config.options?.material?.dock?.notchRadius ?? 24))) * Appearance.fontSizeScale)
    readonly property real notchJoin: Math.round(Math.max(0, Math.min(64, Number(Config.options?.material?.dock?.notchJoin ?? 28))) * Appearance.fontSizeScale)
    // How far the notch's joins run along the screen's edge past its body.
    function notchFlare(bump: real): real {
        return Math.ceil(Contour.flare(bump, root.notchJoin, root.notchRadius, root.smoothing))
    }
    readonly property color fill: Appearance.colors.colLayer0
    readonly property bool barVertical: Config.options?.material?.bar?.vertical ?? false
    readonly property string barEdge: barVertical ? (Config.options?.material?.bar?.bottom ? "right" : "left")
        : (Config.options?.material?.bar?.bottom ? "bottom" : "top")
    readonly property string dockEdge: {
        const requested = Config.options?.material?.dock?.position ?? "bottom"
        // A conflicting saved placement must not put two interactive surfaces
        // on top of each other. Keep the requested placement for non-framed mode.
        return root.active && requested === root.barEdge
            && (Config.options?.enabledPanels ?? []).includes(root.barVertical ? "iiVerticalBar" : "iiBar")
            ? ({ top: "bottom", bottom: "top", left: "right", right: "left" })[requested] : requested
    }
    readonly property string dockStyle: root.active ? "m3" : (Config.options?.material?.dock?.style ?? "panel")
    readonly property var edgeMotions: ["slide", "reveal", "swing"]
    readonly property string sidebarMotion: {
        const requested = Config.options?.material?.sidebar?.animationType ?? "slide"
        return root.active && !root.edgeMotions.includes(requested) ? "slide" : requested
    }

    // How far from a framed or notched dock's end its first plate stands, clear of the body's curve.
    function endInset(bump: real, plateInset: real, plateRadius: real): real {
        return root.active ? Contour.contentInset(bump, root.join, root.body, root.smoothing, plateInset, plateRadius)
            : Contour.contentInset(bump, root.notchJoin, root.notchRadius, root.smoothing, plateInset, plateRadius)
    }

    property var frames: ({})
    property var bars: ({})
    property var docks: ({})
    property var sidebars: ({})

    function register(kind: string, output: string, panel: var): void {
        if (!output.length) return
        const next = Object.assign({}, root[kind])
        next[output] = panel
        root[kind] = next
    }

    function unregister(kind: string, output: string, panel: var): void {
        if (root[kind][output] !== panel) return
        const next = Object.assign({}, root[kind])
        delete next[output]
        root[kind] = next
    }

    function readyOn(output: string): bool {
        return !root.active || (root.frames[output]?.backingWindowVisible ?? false)
    }
}
