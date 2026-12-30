pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../"

// Serpantinum's brightness service, answered by Ryoku's Devices service
// instead of the serpantinum-core binary. The daemon watches and writes the
// panel backlight (backlight topic, backlight.set); without a backlight the
// first external monitor answers over DDC through Devices' one-at-a-time
// ddcutil queue. DDC is probed only once something asks (refresh or set),
// because walking i2c stalls the session.
Item {
    id: root

    property int value: 0
    property bool initialized: false
    readonly property string backend: Ryoku.Devices.backlightAvailable ? "backlight" : (root._ddcBus !== "" ? "ddc" : "")
    readonly property bool isDdc: backend === "ddc"
    readonly property bool isBacklight: backend === "backlight"
    readonly property bool available: backend !== ""

    property int _pendingPercent: -1
    property bool _probing: false

    readonly property string _ddcBus: (Ryoku.Devices.ddcMonitors && Ryoku.Devices.ddcMonitors.length > 0)
        ? String(Ryoku.Devices.ddcMonitors[0].bus) : ""
    readonly property int _feedValue: {
        if (Ryoku.Devices.backlightAvailable) return Ryoku.Devices.backlightPct;
        if (root._ddcBus !== "" && Ryoku.Devices.ddcLevels[root._ddcBus] !== undefined)
            return Number(Ryoku.Devices.ddcLevels[root._ddcBus]);
        return -1;
    }

    function _adopt() {
        if (root._feedValue < 0 || root._pendingPercent >= 0) return;
        root.value = root._feedValue;
        if (!root.initialized) root.initialized = true;
    }

    on_FeedValueChanged: _adopt()
    Component.onCompleted: _adopt()

    // The monitor set arrives after the probe; read the level as soon as a
    // bus is known.
    on_DdcBusChanged: {
        if (root._probing && root._ddcBus !== "" && !Ryoku.Devices.backlightAvailable)
            Ryoku.Devices.readBrightness(root._ddcBus);
    }

    function _write(pct) {
        if (Ryoku.Devices.backlightAvailable) {
            Ryoku.Devices.setBacklight(pct);
        } else if (root._ddcBus !== "") {
            Ryoku.Devices.setBrightness(root._ddcBus, pct);
        } else {
            root.refresh();
        }
    }

    function _commitPending() {
        if (root._pendingPercent < 0) return;
        let pct = root._pendingPercent;
        root._pendingPercent = -1;
        root._write(pct);
    }

    function set(percent) {
        let pct = Math.max(0, Math.min(100, Math.round(Number(percent) || 0)));
        root.value = pct;
        root._pendingPercent = pct;
        if (!throttleTimer.running) throttleTimer.start();
    }

    function flush() {
        if (root._pendingPercent >= 0) {
            throttleTimer.stop();
            root._commitPending();
        }
    }

    function toggle() {
        throttleTimer.stop();
        root._pendingPercent = -1;
        // The daemon floors the panel at 1% so it never blacks out.
        let floor = Ryoku.Devices.backlightAvailable ? 1 : 0;
        let target = root.value > floor ? floor : 100;
        root.value = target;
        root._write(target);
    }

    function refresh() {
        if (Ryoku.Devices.backlightAvailable) return;
        if (!root._probing) {
            root._probing = true;
            Ryoku.Devices.startProbes(root);
        }
        if (root._ddcBus !== "") Ryoku.Devices.readBrightness(root._ddcBus);
    }

    Timer {
        id: throttleTimer
        interval: 120
        repeat: false
        onTriggered: root._commitPending()
    }

    Component.onDestruction: {
        if (root._probing) Ryoku.Devices.stopProbes(root);
    }
}
