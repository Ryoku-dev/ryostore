pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.services
import inir
import inir.modules.shared.background
import inir.modules.ii.dock
import inir.modules.ii.frame
import inir.modules.common

Item {
    id: root

    readonly property bool barVertical: Config.options?.material?.bar?.vertical ?? false
    readonly property bool barPill: (Config.options?.material?.bar?.appearanceStyle ?? "classic") === "pill"
    readonly property bool barM3: (Config.options?.material?.bar?.appearanceStyle ?? "classic") === "m3"
    readonly property bool barStock: !root.barPill && !root.barM3

    // Umbriel uses layer rules, not ext-background-effect. Refresh the same
    // generated file as the colour pipeline, with the current settings snapshot.
    readonly property string glassPolicy: {
        const p = Config.options?.performance ?? {}
        const m = Config.options?.material ?? {}
        const look = m.settingsUi?.overlayAppearance ?? {}
        return JSON.stringify({
            enabled: p.compositorBlur !== false && p.lowPower !== true,
            style: Appearance.globalStyle,
            backend: p.blurBackend ?? "auto",
            areas: { bar: p.blurAreas?.bar ?? "inherit", dock: p.blurAreas?.dock ?? "inherit",
                panels: p.blurAreas?.panels ?? "inherit", islands: p.blurAreas?.islands ?? "inherit" },
            barArea: !MaterialFrame.active && m.bar?.appearanceStyle === "islands" ? "islands" : "bar",
            dockArea: !MaterialFrame.active && m.dock?.style === "island" ? "islands" : "dock",
            scrim: (look.scrimDim ?? 35) / 200,
            backdrop: (look.backdropBlur ?? 0) > 0
        })
    }
    readonly property bool syncGlassRules: Config.ready && CompositorService.isUmbriel
    onSyncGlassRulesChanged: if (syncGlassRules) glassRuleDelay.restart()
    onGlassPolicyChanged: if (syncGlassRules) glassRuleDelay.restart()
    Component.onCompleted: if (syncGlassRules) glassRuleDelay.restart()
    Timer {
        id: glassRuleDelay
        interval: 250
        onTriggered: {
            if (root.syncGlassRules && !glassRuleWriter.running) {
                glassRuleWriter.lastPolicy = root.glassPolicy
                glassRuleWriter.running = true
            }
        }
    }
    Process {
        id: glassRuleWriter
        property string lastPolicy: ""
        command: [Directories.accelPath, "app-target-native", Directories.colorsPath, "umbriel", lastPolicy]
        onExited: code => {
            if (code === 0) Appearance.refreshNativeGlassRules()
            if (root.syncGlassRules && lastPolicy !== root.glassPolicy) glassRuleDelay.restart()
        }
    }

    component CriticalPanelLoader: LazyLoader {
        required property string identifier
        property bool extraCondition: true
        active: Config.ready
            && (Config.options?.enabledPanels ?? []).includes(identifier)
            && extraCondition
    }

    MaterialVerbs {}
    CriticalPanelLoader { identifier: "iiBackground"; component: Background { family: "ii" } }
    CriticalPanelLoader { identifier: "iiBar"; extraCondition: !root.barVertical && root.barStock; source: "../bar/Bar.qml" }
    CriticalPanelLoader { identifier: "iiBar"; extraCondition: !root.barVertical && root.barPill; source: "../pill/PillBar.qml" }
    LazyLoader { active: Config.ready && MaterialFrame.active; component: MaterialFrameSurface {} }
    CriticalPanelLoader { identifier: "iiBar"; extraCondition: !root.barVertical && root.barM3 && !MaterialFrame.active; source: "../barM3/M3Bar.qml" }
    CriticalPanelLoader { identifier: "iiBar"; extraCondition: !root.barVertical && MaterialFrame.active; source: "../barM3/M3Bar.qml" }
    CriticalPanelLoader { identifier: "iiVerticalBar"; extraCondition: root.barVertical && root.barM3 && !MaterialFrame.active; source: "../barM3/M3Bar.qml" }
    CriticalPanelLoader { identifier: "iiVerticalBar"; extraCondition: root.barVertical && MaterialFrame.active; source: "../barM3/M3Bar.qml" }
    CriticalPanelLoader { identifier: "iiVerticalBar"; extraCondition: root.barVertical && !root.barM3; source: "../verticalBar/VerticalBar.qml" }
    CriticalPanelLoader { identifier: "iiDock"; extraCondition: !MaterialFrame.active && (Config.options?.material?.dock?.enable ?? true); component: Dock {} }
    CriticalPanelLoader { identifier: "iiDock"; extraCondition: MaterialFrame.active && (Config.options?.material?.dock?.enable ?? true); component: Dock {} }
}
