pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku adapter for Ambxst's Brightness (upstream: "From caelestia-dots/shell
// with modifications", GPLv3; credited in NOTICE). Upstream ran brightnessctl
// and ddcutil from QML. Here the laptop panel is Ryoku's backlight topic
// (Devices.backlightPct / setBacklight) and external screens are the DDC
// buses Ryoku Devices detects, matched to outputs by connector name. The OSD
// signal follows Ryoku's OsdFeed, which the media keys and brightness verb drive.
Singleton {
    id: root

    signal brightnessChanged(real value, var screen)

    readonly property var ddcMonitors: Ryoku.Devices.ddcMonitors
    readonly property list<BrightnessMonitor> monitors: Quickshell.screens.map(screen => monitorComp.createObject(root, {
            screen
        }))

    property bool syncBrightness: StateService.get("syncBrightness", false)

    onSyncBrightnessChanged: {
        if (StateService.initialized)
            StateService.set("syncBrightness", syncBrightness);
    }

    Connections {
        target: StateService
        function onStateLoaded() {
            root.syncBrightness = StateService.get("syncBrightness", false);
        }
    }

    Connections {
        target: Ryoku.OsdFeed
        function onBrightnessSeqChanged() {
            root.brightnessChanged(Ryoku.OsdFeed.brightness, null);
        }
    }

    function isInternalScreen(screen: ShellScreen): bool {
        if (!screen || !screen.name)
            return false;
        const lower = screen.name.toLowerCase();
        return lower.includes("edp") || lower.includes("lvds") || lower.includes("dsi");
    }

    function getMonitorForScreen(screen: ShellScreen): var {
        return monitors.find(m => m.screen === screen);
    }

    function step(monitor, delta) {
        if (monitor && monitor.ready)
            monitor.setBrightness(monitor.brightness + delta);
    }

    function increaseBrightness(): void {
        const focused = AxctlService.focusedMonitor;
        root.step(focused ? monitors.find(m => focused.name === m.screen.name) : null, 0.05);
    }

    function decreaseBrightness(): void {
        const focused = AxctlService.focusedMonitor;
        root.step(focused ? monitors.find(m => focused.name === m.screen.name) : null, -0.05);
    }

    function increaseAll(): void {
        for (let i = 0; i < monitors.length; i++)
            root.step(monitors[i], 0.05);
    }

    function decreaseAll(): void {
        for (let i = 0; i < monitors.length; i++)
            root.step(monitors[i], -0.05);
    }

    component BrightnessMonitor: QtObject {
        id: monitor

        required property ShellScreen screen
        readonly property bool isInternal: root.isInternalScreen(screen)
        readonly property var ddcEntry: monitor.isInternal ? null
            : (Ryoku.Devices.ddcMonitors || []).find(entry => entry.label === monitor.screen.name) ?? null
        readonly property bool isDdc: !!monitor.ddcEntry
        readonly property string busNum: monitor.isDdc ? String(monitor.ddcEntry.bus) : ""
        readonly property bool ready: monitor.isDdc
            ? Ryoku.Devices.ddcLevels[monitor.busNum] !== undefined
            : (monitor.isInternal || Ryoku.Devices.ddcMonitors.length === 0) && Ryoku.Devices.backlightAvailable
        readonly property real brightness: monitor.isDdc
            ? (Ryoku.Devices.ddcLevels[monitor.busNum] ?? 0) / 100
            : Math.max(0, Ryoku.Devices.backlightPct) / 100

        function setBrightness(value: real): void {
            const pct = Math.round(Math.max(0.01, Math.min(1, value)) * 100);
            if (monitor.isDdc)
                Ryoku.Devices.setBrightness(monitor.busNum, pct);
            else if (Ryoku.Devices.backlightAvailable)
                Ryoku.Devices.setBacklight(pct);
        }
    }

    Component {
        id: monitorComp

        BrightnessMonitor {}
    }
}
