pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: upstream keeps these options in its own JSON and generates
// KDL fragments it asks the user to include in config.kdl. Here the option
// tree keeps upstream's shape for the Niri page, but every value is read from
// and written to Ryoku's desktop store (through HyprlandConfig, which holds
// the one store document): refresh() reads it when the page opens, an edit
// writes the matching leaf. Window blur has no niri leaf in Ryoku (niri's
// forced blur is not modelled), so a blur control opens Ryoku's window style
// page. Nothing is written outside Ryoku's store.

import QtQuick
import Quickshell
import "."

Singleton {
    id: root

    // true while store values are copied in, so the change handlers stay quiet
    property bool syncing: false
    // the frame width to bring back when a frame is turned on at width 0
    property int lastFrameWidth: 2

    function refresh() {
        HyprlandConfig.refresh();
    }

    function put(pairs) {
        if (root.syncing || HyprlandConfig.syncing)
            return;
        HyprlandConfig.storeSetMany(pairs);
    }

    function put1(path, value) {
        const pairs = {};
        pairs[path] = value;
        root.put(pairs);
    }

    function blurPage() {
        if (!root.syncing)
            HyprlandConfig.openHub("window-style");
    }

    // niri draws a border, a focus ring or both at Ryoku's one frame width;
    // both off is a zero width
    function putFrame() {
        if (root.syncing || HyprlandConfig.syncing)
            return;
        const d = root.options.decoration;
        const border = d.border.enable, ring = d.focusRing.enable;
        if (!border && !ring) {
            root.put({
                "desktop.appearance.borderSize": 0
            });
        } else {
            const width = HyprlandConfig.storeGet("desktop.appearance.borderSize", 0);
            root.put({
                "wm.niri.frame": border && ring ? "both" : border ? "border" : "focusRing",
                "desktop.appearance.borderSize": width > 0 ? width : root.lastFrameWidth
            });
        }
        root.pull();
    }

    function putFrameWidth(width) {
        if (root.syncing || HyprlandConfig.syncing)
            return;
        if (width > 0)
            root.lastFrameWidth = width;
        root.put1("desktop.appearance.borderSize", width);
        root.pull();
    }

    function pull() {
        if (!HyprlandConfig.loaded)
            return;
        const g = (path, fallback) => HyprlandConfig.storeGet(path, fallback);
        const o = root.options;
        root.syncing = true;
        o.layout.gaps = g("desktop.appearance.gapsOut", o.layout.gaps);
        o.layout.centerFocusedColumn = g("wm.niri.centerFocusedColumn", o.layout.centerFocusedColumn);
        o.layout.defaultColumnWidth = g("wm.niri.defaultColumnWidth", o.layout.defaultColumnWidth);
        o.decoration.rounding = g("desktop.appearance.rounding", o.decoration.rounding);
        const frame = String(g("wm.niri.frame", "border")).trim();
        const width = g("desktop.appearance.borderSize", 0);
        if (width > 0)
            root.lastFrameWidth = width;
        o.decoration.border.enable = frame !== "focusRing" && width > 0;
        o.decoration.focusRing.enable = (frame === "focusRing" || frame === "both") && width > 0;
        o.decoration.border.width = width;
        o.decoration.focusRing.width = width;
        o.decoration.shadow.enable = g("desktop.appearance.shadowEnabled", o.decoration.shadow.enable);
        o.decoration.shadow.softness = g("desktop.appearance.shadowRange", o.decoration.shadow.softness);
        o.decoration.shadow.spread = g("desktop.appearance.shadowSpread", o.decoration.shadow.spread);
        o.input.kbLayout = g("desktop.input.kbLayout", o.input.kbLayout);
        o.input.numlock = g("desktop.input.numlockByDefault", o.input.numlock);
        o.input.repeatDelay = g("desktop.input.repeatDelay", o.input.repeatDelay);
        o.input.repeatRate = g("desktop.input.repeatRate", o.input.repeatRate);
        o.input.focusFollowsMouse = g("desktop.input.followMouse", 0) === 1;
        o.input.touchpad.tap = g("desktop.input.tapToClick", o.input.touchpad.tap);
        o.input.touchpad.naturalScroll = g("desktop.input.naturalScroll", o.input.touchpad.naturalScroll);
        o.input.touchpad.disableWhileTyping = g("desktop.input.disableWhileTyping", o.input.touchpad.disableWhileTyping);
        o.input.touchpad.scrollFactor = g("desktop.input.touchScrollFactor", o.input.touchpad.scrollFactor);
        // the touchpad speed falls back to the mouse's until it has its own
        o.input.touchpad.accelSpeed = g("desktop.input.touchSensitivity", g("desktop.input.sensitivity", o.input.touchpad.accelSpeed));
        o.input.mouse.naturalScroll = g("desktop.input.mouseNaturalScroll", o.input.mouse.naturalScroll);
        o.input.mouse.accelSpeed = g("desktop.input.sensitivity", o.input.mouse.accelSpeed);
        o.animations.enable = g("desktop.appearance.animations", o.animations.enable);
        o.animations.slowdown = g("wm.niri.animationSlowdown", o.animations.slowdown);
        o.cursor.theme = g("desktop.cursor.theme", o.cursor.theme);
        o.cursor.size = g("desktop.cursor.size", o.cursor.size);
        o.cursor.hideWhenTyping = g("desktop.cursor.hideOnKeyPress", o.cursor.hideWhenTyping);
        root.syncing = false;
    }

    Connections {
        target: HyprlandConfig
        // a read, and an edit made elsewhere (the cursor theme row goes
        // through SystemTheming), both show on the page
        function onDocChanged() {
            root.pull();
        }
    }

    readonly property QtObject options: QtObject {
        property QtObject layout: QtObject {
            property int gaps: 3
            property string centerFocusedColumn: "on-overflow"
            property real defaultColumnWidth: 0.5
            onGapsChanged: root.put1("desktop.appearance.gapsOut", gaps)
            onCenterFocusedColumnChanged: root.put1("wm.niri.centerFocusedColumn", centerFocusedColumn)
            onDefaultColumnWidthChanged: root.put1("wm.niri.defaultColumnWidth", defaultColumnWidth)
        }

        property QtObject decoration: QtObject {
            property int rounding: 12
            onRoundingChanged: root.put1("desktop.appearance.rounding", rounding)
            property QtObject border: QtObject {
                property bool enable: true
                property int width: 1
                onEnableChanged: root.putFrame()
                onWidthChanged: root.putFrameWidth(width)
            }
            property QtObject focusRing: QtObject {
                property bool enable: true
                property int width: 2
                onEnableChanged: root.putFrame()
                onWidthChanged: root.putFrameWidth(width)
            }
            property QtObject shadow: QtObject {
                property bool enable: false
                property int softness: 30
                property int spread: 5
                onEnableChanged: root.put1("desktop.appearance.shadowEnabled", enable)
                onSoftnessChanged: root.put1("desktop.appearance.shadowRange", softness)
                onSpreadChanged: root.put1("desktop.appearance.shadowSpread", spread)
            }
            property QtObject blur: QtObject {
                property bool enable: true
                property int passes: 3
                property real offset: 3.0
                property real noise: 0.02
                property real saturation: 1.2
                onEnableChanged: root.blurPage()
                onPassesChanged: root.blurPage()
                onOffsetChanged: root.blurPage()
                onNoiseChanged: root.blurPage()
                onSaturationChanged: root.blurPage()
            }
        }

        property QtObject input: QtObject {
            property string kbLayout: "us"
            property bool numlock: false
            property int repeatDelay: 600
            property int repeatRate: 25
            property bool focusFollowsMouse: false
            onKbLayoutChanged: root.put1("desktop.input.kbLayout", kbLayout)
            onNumlockChanged: root.put1("desktop.input.numlockByDefault", numlock)
            onRepeatDelayChanged: root.put1("desktop.input.repeatDelay", repeatDelay)
            onRepeatRateChanged: root.put1("desktop.input.repeatRate", repeatRate)
            onFocusFollowsMouseChanged: root.put1("desktop.input.followMouse", focusFollowsMouse ? 1 : 0)
            property QtObject touchpad: QtObject {
                property bool tap: true
                property bool naturalScroll: true
                property bool disableWhileTyping: false
                property real scrollFactor: 1.0
                property real accelSpeed: 0.0
                onTapChanged: root.put1("desktop.input.tapToClick", tap)
                onNaturalScrollChanged: root.put1("desktop.input.naturalScroll", naturalScroll)
                onDisableWhileTypingChanged: root.put1("desktop.input.disableWhileTyping", disableWhileTyping)
                onScrollFactorChanged: root.put1("desktop.input.touchScrollFactor", scrollFactor)
                onAccelSpeedChanged: root.put1("desktop.input.touchSensitivity", accelSpeed)
            }
            property QtObject mouse: QtObject {
                property bool naturalScroll: false
                property real accelSpeed: 0.0
                onNaturalScrollChanged: root.put1("desktop.input.mouseNaturalScroll", naturalScroll)
                onAccelSpeedChanged: root.put1("desktop.input.sensitivity", accelSpeed)
            }
        }

        property QtObject animations: QtObject {
            property bool enable: true
            property real slowdown: 1.0
            onEnableChanged: root.put1("desktop.appearance.animations", enable)
            onSlowdownChanged: root.put1("wm.niri.animationSlowdown", slowdown)
        }

        property QtObject cursor: QtObject {
            property string theme: ""
            property int size: 24
            property bool hideWhenTyping: false
            onThemeChanged: root.put1("desktop.cursor.theme", theme)
            onSizeChanged: root.put1("desktop.cursor.size", size)
            onHideWhenTypingChanged: root.put1("desktop.cursor.hideOnKeyPress", hideWhenTyping)
        }

        // Ryoku keeps sign-in apps and shortcuts in its own Settings pages;
        // nothing reads these
        property list<var> autostart: []
        property list<var> bindOverrides: []
    }

    readonly property bool ready: HyprlandConfig.loaded
    property int readWriteDelay: 150

    readonly property string qssettingsDir: ""
    readonly property string settingsPath: ""
    readonly property string shellKdlPath: ""
    readonly property string outputsKdlPath: ""
    readonly property string autostartKdlPath: ""
    readonly property string bindsKdlPath: ""
    readonly property string includeLines: ""
    readonly property string generatedHeader: ""

    // Ryoku generates niri's config from its store; outputs go through
    // `ryoku-hub outputs apply` (models/niri/MonitorConfigOption)
    function generateShellKdl() {
    }

    function generateAutostartKdl() {
    }

    function generateBindsKdl() {
    }

    function generateOutputsKdl(monitors) {
    }

    function kdlEscape(str) {
        return String(str).replace(/\\/g, "\\\\").replace(/"/g, '\\"');
    }
}
