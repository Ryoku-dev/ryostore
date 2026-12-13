pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: the daemon owns the panel backlight (Ryoku.Devices backlight
// topic, `backlight.set`) and Ryoku.Devices owns external DDC monitors. One
// monitor object per screen, shaped like upstream's, reads and writes through
// those. brightnessChanged fires when the daemon reports a new level
// (Ryoku.OsdFeed.brightnessSeq), so a key press shows the OSD too.

import "../modules/common"
import Quickshell
import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku

Singleton {
    id: root
    signal brightnessChanged()

    readonly property list<BrightnessMonitor> monitors: Quickshell.screens.map(screen => monitorComp.createObject(root, {
        screen
    }))

    function getMonitorForScreen(screen: ShellScreen): var {
        return monitors.find(m => m.screen === screen);
    }

    function focusedMonitor() {
        return monitors.find(m => m.screen.name === Wm.focusedOutput) ?? monitors.find(m => m.isBacklight) ?? null;
    }

    function increaseBrightness(): void {
        // if gamma is not yet 100, first increase gamma
        if (Hyprsunset.gamma !== 100) {
            Hyprsunset.setGamma(Hyprsunset.gamma + 5);
            return;
        }

        const monitor = root.focusedMonitor();
        if (monitor)
            monitor.setBrightness(monitor.brightness + 0.05);
    }

    function decreaseBrightness(): void {
        const monitor = root.focusedMonitor();
        if (monitor && monitor.brightness > 0)
            monitor.setBrightness(monitor.brightness - 0.05);
        // if brightness is 0, then decrease gamma
        else {
            Hyprsunset.setGamma(Hyprsunset.gamma - 5);
        }
    }

    // The panel: the internal connector, or the only screen when the daemon
    // reports a backlight.
    function isPanel(screen) {
        const name = screen?.name ?? "";
        if (/^(eDP|LVDS|DSI)/i.test(name))
            return true;
        return Quickshell.screens.length === 1;
    }

    Connections {
        target: Ryoku.OsdFeed
        function onBrightnessSeqChanged() {
            root.brightnessChanged();
        }
    }

    component BrightnessMonitor: QtObject {
        id: monitor

        required property ShellScreen screen
        readonly property bool isBacklight: Ryoku.Devices.backlightAvailable && root.isPanel(monitor.screen)
        readonly property var ddc: Ryoku.Devices.ddcMonitors.find(m => m.label === monitor.screen?.name) ?? null
        readonly property bool isDdc: !monitor.isBacklight && monitor.ddc !== null
        readonly property string busNum: monitor.ddc?.bus ?? ""
        property int rawMaxBrightness: 100
        readonly property real brightness: monitor.isBacklight
            ? Ryoku.Devices.backlightPct / 100
            : monitor.isDdc && Ryoku.Devices.ddcLevels[monitor.busNum] !== undefined
                ? Ryoku.Devices.ddcLevels[monitor.busNum] / 100
                : 1
        property real brightnessMultiplier: 1.0
        readonly property real multipliedBrightness: Math.max(0, Math.min(1, brightness * (Config.options.light.antiFlashbang.enable ? brightnessMultiplier : 1)))
        readonly property bool ready: monitor.isBacklight || monitor.isDdc
        readonly property bool animateChanges: !monitor.isDdc

        // A DDC monitor answers with the level it holds once someone asks.
        onIsDdcChanged: if (monitor.isDdc) Ryoku.Devices.readBrightness(monitor.busNum)

        function initialize() {}

        function setBrightness(value: real): void {
            value = Math.max(0, Math.min(1, value));
            if (monitor.isBacklight)
                Ryoku.Devices.setBacklight(value * 100);
            else if (monitor.isDdc)
                Ryoku.Devices.setBrightness(monitor.busNum, value * 100);
        }

        // Anti-flashbang needs screen captures; Ryoku does not run that, so the
        // multiplier is kept only so callers stay valid.
        function setBrightnessMultiplier(value: real): void {
            monitor.brightnessMultiplier = value;
        }
    }

    Component {
        id: monitorComp

        BrightnessMonitor {}
    }

    function brightnessMultiplierForLightness(x: real): real {
        return (6.600135 + 216.360356 * Math.pow(Math.E, -0.0811129189 * x)) / 100.0;
    }
}
