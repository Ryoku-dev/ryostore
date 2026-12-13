pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common

// The compositor's blur as the shell reads it. Ryoku owns the compositor's blur settings: they come from Ryoku's desktop
// store through CompositorConfig (the item's seam), never from parsing or writing the compositor's config here.
Singleton {
    id: root

    readonly property var state: CompositorConfig.blur ?? ({})
    readonly property bool available: root.state.available === true
    readonly property bool enabled: root.state.enabled ?? true
    readonly property string strength: String(root.state.strength ?? "balanced")
    readonly property real noise: Number(root.state.noise ?? 0.02)
    readonly property real saturation: Number(root.state.saturation ?? 1.5)
    readonly property var elsewhere: root.state.elsewhere ?? []
    // Ryoku's window-manager seam decides whether compositor blur exists at all; the desktop store refines it.
    readonly property bool usable: CompositorService.compositorBlur && root.available && root.enabled
    // Whether the compositor blurs behind the shell at all: only where Ryoku's seam says it can and the shell asks for it.
    // (Upstream's Umbriel branch wrote a layer rule into Umbriel's generated config; Ryoku has no Umbriel provider and
    // its providers apply their own layer blur.)
    readonly property bool active: CompositorService.compositorBlur && Appearance.compositorBlurActive

    function reload(): void {
        CompositorConfig.reload(["blur"])
    }
    Component.onCompleted: CompositorConfig.ensure()
}
