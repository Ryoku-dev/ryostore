pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.services
import inir.modules.common
import inir.host

Singleton {
    id: root

    property bool available: true
    property bool enabled: true
    property string strength: "balanced"
    property real noise: 0.02
    property real saturation: 1.5
    property var elsewhere: []
    readonly property bool usable: root.available && root.enabled
    // Whether the compositor blurs behind the shell at all: Niri 26.04+ and Hyprland through the background-effect regions
    // each surface publishes, Umbriel through the layer rule written below (it has no background-effect protocol).
    readonly property bool active: CompositorService.isUmbriel
        ? Appearance.effectsEnabled && (Config.options?.performance?.compositorBlur ?? true) && root.umbrielRules
        : Appearance.compositorBlurActive
    // The theme module writes Umbriel's blur rules only into a config that is iNiR's (15-umbriel.sh). Under any other
    // (a first login, a person's own), nothing blurs behind the shell: compositor glass would leave a thin veil over a
    // sharp desktop, so iRiS stays solid instead.
    property bool umbrielRules: false
    FileView {
        id: umbrielConfig
        path: CompositorService.isUmbriel ? Directories.configPath + "/umbriel/config.toml" : ""
        watchChanges: true
        onFileChanged: umbrielConfig.reload()
        onLoaded: root.umbrielRules = /^# iNiR — Umbriel configuration/m.test(umbrielConfig.text())
        onLoadFailed: root.umbrielRules = false
    }

    readonly property bool worn: Plugins.active === "iris"
    onWornChanged: if (root.worn) root.reload()
    function reload(): void {
        if (CompositorService.niriNative && !reader.running) reader.running = true
    }
    Component.onCompleted: root.reload()

    // Umbriel blurs layer surfaces by its own layer rules: the theme module writes the one compositor glass asks for
    // into the generated file Umbriel includes, so picking the mode is all it takes.
    readonly property string glassMode: String(Config.options?.iris?.appearance?.glass?.mode ?? "off")
    onGlassModeChanged: if (CompositorService.isUmbriel && Config.ready && !umbrielRules.running) umbrielRules.running = true
    Process {
        id: umbrielRules
        command: [Directories.accelPath, "app-target-native", Directories.colorsPath, "umbriel"]
    }

    Process {
        id: reader
        command: [Host.shellPath("scripts/lib/accel-run"), "niri-config", "get-blur"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const state = JSON.parse(text)
                    if (state.error) return
                    root.available = state.available
                    root.enabled = state.enabled
                    root.strength = state.strength
                    root.noise = state.noise
                    root.saturation = state.saturation
                    root.elsewhere = state.elsewhere ?? []
                } catch (e) {}
            }
        }
    }
}
