pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "../../"
import shell.services as Ryoku

Item {
    id: controller

    property bool isVisible: false
    property string kind: "volume"
    property int briVal: Brightness.value
    property string stateVal: "off"
    property string layoutName: ""
    property var pluginSpec: null
    property var screen: null
    property bool isHovered: false
    property bool isFullscreen: false

    readonly property bool barActive: Runtime.barActive

    readonly property PwNode activeSink: Audio.effectiveSink
    readonly property real sysVolume: Audio.sinkVolumePercent
    readonly property bool sysMuted: Audio.sinkMuted

    readonly property PwNode activeSource: Audio.effectiveSource
    readonly property real sysMicVolume: Audio.sourceVolumePercent
    readonly property bool sysMicMuted: Audio.sourceMuted

    readonly property bool wifiRadioEnabled: Connectivity.wifiEnabled
    readonly property bool btRadioEnabled: Connectivity.bluetoothEnabled
    readonly property bool sysAirplane: Connectivity.airplaneMode

    readonly property int sysBrightness: Brightness.value
    readonly property bool brightnessInitialized: Brightness.initialized
    readonly property string brightnessBackend: Brightness.backend

    property real lastVolume: -1
    property bool lastMuted: false
    property real lastMicVolume: -1
    property bool lastMicMuted: false
    property bool lastAirplane: false
    property int lastCapsLock: -1
    property int lastNumLock: -1
    property int lastBrightness: -1
    property bool kbInitialized: false
    property bool wantsKeyboardLayout: false
    property bool kbLayoutInitialized: false
    property bool kbLayoutSettling: false
    property string lastKeyboardLayout: ""
    property bool isInitialized: false

    function readWantsKeyboardLayout() {
        let osd = (Config.rawSettings && Config.rawSettings.osd) ? Config.rawSettings.osd : null;
        if (!osd && typeof Config.getSetting === "function") {
            osd = Config.getSetting("osd", null);
        }
        return Boolean(osd) && osd.showKeyboardLayout === true;
    }

    function syncKeyboardLayoutSetting() {
        let enabled = readWantsKeyboardLayout();
        if (enabled === controller.wantsKeyboardLayout) return;
        if (enabled) {
            let wasInactive = !KeyboardLayout.active;
            controller.kbLayoutInitialized = false;
            controller.lastKeyboardLayout = "";
            controller.wantsKeyboardLayout = true;
            if (Compositor.keyboardLayoutReady) {
                controller.lastKeyboardLayout = Compositor.keyboardLayoutFull || Compositor.keyboardLayout;
                controller.kbLayoutInitialized = true;
            }
        } else {
            kbLayoutSettleTimer.stop();
            controller.kbLayoutSettling = false;
            controller.kbLayoutInitialized = false;
            controller.lastKeyboardLayout = "";
            controller.wantsKeyboardLayout = false;
        }
    }

    function handleKeyboardLayoutUpdate() {
        if (!controller.wantsKeyboardLayout || !Compositor.keyboardLayoutReady) return;
        let current = Compositor.keyboardLayoutFull || Compositor.keyboardLayout;
        if (!current) return;
        if (!controller.kbLayoutInitialized || !controller.isInitialized || controller.kbLayoutSettling) {
            controller.lastKeyboardLayout = current;
            controller.kbLayoutInitialized = true;
            return;
        }
        if (current !== controller.lastKeyboardLayout) {
            controller.lastKeyboardLayout = current;
            controller.show("layout", Compositor.keyboardLayout);
        }
    }

    Timer {
        id: kbLayoutSettleTimer
        interval: 250
        repeat: false
        onTriggered: {
            controller.kbLayoutSettling = false;
            if (controller.wantsKeyboardLayout && Compositor.keyboardLayoutReady) {
                controller.lastKeyboardLayout = Compositor.keyboardLayoutFull || Compositor.keyboardLayout;
                controller.kbLayoutInitialized = true;
            }
        }
    }

    Connections {
        target: Config
        function onSettingsLoaded() { controller.syncKeyboardLayoutSetting(); }
        function onRawSettingsChanged() { controller.syncKeyboardLayoutSetting(); }
    }

    Connections {
        target: Compositor
        enabled: controller.wantsKeyboardLayout
        function onKeyboardLayoutFullChanged() { controller.handleKeyboardLayoutUpdate(); }
        function onKeyboardLayoutReadyChanged() { controller.handleKeyboardLayoutUpdate(); }
    }

    Component.onCompleted: {
        controller.syncKeyboardLayoutSetting();
    }

    Timer {
        id: hideTimer
        interval: 1800
        repeat: false
        onTriggered: {
            if (!controller.isHovered) {
                controller.isVisible = false;
            }
        }
    }

    Timer {
        id: initTimer
        interval: 800
        running: true
        repeat: false
        onTriggered: {
            controller.lastVolume = controller.sysVolume;
            controller.lastMuted = controller.sysMuted;
            controller.lastMicVolume = controller.sysMicVolume;
            controller.lastMicMuted = controller.sysMicMuted;
            controller.lastAirplane = controller.sysAirplane;
            controller.lastBrightness = controller.sysBrightness;
            if (controller.wantsKeyboardLayout && Compositor.keyboardLayoutReady) {
                controller.lastKeyboardLayout = Compositor.keyboardLayoutFull || Compositor.keyboardLayout;
                controller.kbLayoutInitialized = true;
            }
            controller.isInitialized = true;
        }
    }

    onSysVolumeChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastVolume !== controller.sysVolume) {
            controller.lastVolume = controller.sysVolume;
            controller.show("volume");
        }
    }

    onSysMutedChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastMuted !== controller.sysMuted) {
            controller.lastMuted = controller.sysMuted;
            controller.show("volume");
        }
    }

    onSysMicVolumeChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastMicVolume !== controller.sysMicVolume) {
            controller.lastMicVolume = controller.sysMicVolume;
            controller.show("mic");
        }
    }

    onSysMicMutedChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastMicMuted !== controller.sysMicMuted) {
            controller.lastMicMuted = controller.sysMicMuted;
            controller.show("mic");
        }
    }

    onSysAirplaneChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastAirplane !== controller.sysAirplane) {
            controller.lastAirplane = controller.sysAirplane;
            controller.show("airplane", controller.sysAirplane ? "on" : "off");
        }
    }

    onBrightnessInitializedChanged: {
        if (controller.brightnessInitialized) {
            controller.lastBrightness = controller.sysBrightness;
            controller.briVal = controller.sysBrightness;
        }
    }

    onSysBrightnessChanged: {
        controller.briVal = controller.sysBrightness;
        if (!controller.isInitialized || !controller.brightnessInitialized) {
            controller.lastBrightness = controller.sysBrightness;
            return;
        }
        if (controller.lastBrightness !== controller.sysBrightness) {
            controller.lastBrightness = controller.sysBrightness;
            controller.show("brightness");
        }
    }

    // Upstream reads lock keys from serpantinum-core; Ryoku keeps the sysfs/evdev
    // watcher, running only while the bar is up.
    Process {
        id: kbWatcher
        running: controller.barActive
        command: ["bash", Caching.watchersPath + "/kb_locks.sh", "watch"]
        stdout: SplitParser {
            onRead: data => {
                let line = data.trim();
                if (!line) return;

                let parts = line.split(/\s+/);
                if (parts.length >= 2) {
                    let k = parts[0];
                    let stateStr = parts[1];
                    let stateNum = (stateStr === "1" || stateStr === "on") ? 1 : 0;
                    if (k === "capslock") {
                        controller.lastCapsLock = stateNum;
                        controller.show("capslock", stateNum === 1 ? "on" : "off");
                    } else if (k === "numlock") {
                        controller.lastNumLock = stateNum;
                        controller.show("numlock", stateNum === 1 ? "on" : "off");
                    }
                }
            }
        }
    }

    Process {
        id: kbFetcher
        running: controller.barActive
        command: ["bash", Caching.watchersPath + "/kb_locks.sh", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                let out = this.text.trim().split(/\s+/);
                if (out.length >= 2) {
                    let caps = parseInt(out[0]);
                    let num = parseInt(out[1]);
                    if (!isNaN(caps)) controller.lastCapsLock = caps;
                    if (!isNaN(num)) controller.lastNumLock = num;
                    controller.kbInitialized = true;
                }
            }
        }
    }

    function show(k, v, scr) {
        controller.kind = k || "volume";
        if (controller.kind === "brightness" && v !== undefined) {
            controller.briVal = parseInt(v) || 0;
        } else if (controller.kind === "layout") {
            controller.stateVal = (v !== undefined && v !== "") ? v.toString() : Compositor.keyboardLayout;
            controller.layoutName = Compositor.keyboardLayoutFull;
        } else if (v !== undefined) {
            controller.stateVal = v.toString();
        }
        if (scr !== undefined && scr !== null) {
            controller.screen = scr;
        }
        controller.isVisible = true;
        hideTimer.restart();
    }

    function showPlugin(spec) {
        controller.pluginSpec = spec;
        controller.show("plugin");
    }

    function display(k, v, scr) {
        show(k, v, scr);
    }

    IpcHandler {
        target: "python-osd"

        function show(kind: string): void {
            controller.show(kind);
        }

        function display(kind: string): void {
            controller.show(kind);
        }
    }

    function hide() {
        hideTimer.stop();
        controller.isVisible = false;
    }

    function requestHide() {
        if (!controller.isHovered) {
            hideTimer.restart();
        }
    }

    function cancelHide() {
        hideTimer.stop();
    }

    function restartTimer() {
        if (controller.isVisible) {
            hideTimer.restart();
        }
    }

    function toggle(k, v, scr) {
        if (controller.isVisible && controller.kind === k) {
            hide();
        } else {
            show(k, v, scr);
        }
    }
}
