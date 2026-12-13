pragma ComponentBehavior: Bound
import QtQml
import QtQuick
import Quickshell
import Quickshell.Io
import "../../../../services"
import "../"

// Ryoku adapter: upstream reads `hyprctl monitors`, applies with `hyprctl
// keyword monitor` and persists into hypr/monitors.lua. Here the outputs come
// from Ryoku's outputs seam (`ryoku-hub outputs list`, read when the page
// opens) and every change goes back as a whole layout through `ryoku-hub
// outputs apply`, which the compositor provider applies and keeps. HDR is
// offered when the provider supports it (`ryoku wm caps` outputHdr). Bit
// depth, SDR saturation and the luminance figures have no Ryoku setting: a
// change to one opens Ryoku's Displays page and the row returns to its value.
// The niri model uses this same file.
NestableObject {
    id: root

    property var monitors: []
    property var _pendingChanges: ({})
    // output name -> { shown mode: Ryoku's mode string }
    property var _modeNames: ({})
    property var _shown: []
    property bool hdrCapable: false

    readonly property var unhonoredKeys: ["bitdepth", "sdrSaturation", "minLuminance", "maxLuminance", "maxAvgLuminance", "sdrMinLuminance", "sdrMaxLuminance"]

    Component.onCompleted: {
        capsProc.running = true;
        root.fetch();
    }

    function fetch() {
        fetchProc.running = false;
        fetchProc.running = true;
    }

    // "2560x1600@165.002" -> "2560x1600@165.00Hz", upstream's form
    function shownMode(raw) {
        const m = String(raw).match(/^(\d+)x(\d+)@([\d.]+)/);
        return m ? `${m[1]}x${m[2]}@${parseFloat(m[3]).toFixed(2)}Hz` : String(raw);
    }

    function updateMonitor(index, changes) {
        let m = root.monitors.slice();
        m[index] = Object.assign({}, m[index], changes);
        root.monitors = m;

        let pending = Object.assign({}, root._pendingChanges);
        pending[index] = Object.assign({}, pending[index] || {}, changes);
        root._pendingChanges = pending;
    }

    function _flush(index) {
        if (index === undefined || index === null) {
            applyTimer.restart();
            return;
        }
        const changed = root._pendingChanges[index];
        if (!changed)
            return;
        let pending = Object.assign({}, root._pendingChanges);
        delete pending[index];
        root._pendingChanges = pending;

        const keys = Object.keys(changed);
        const unhonored = keys.filter(k => root.unhonoredKeys.includes(k));
        if (unhonored.length > 0) {
            const before = root._shown.find(s => s.name === root.monitors[index]?.name) ?? {};
            const back = {};
            for (const k of unhonored)
                back[k] = before[k] ?? null;
            let m = root.monitors.slice();
            m[index] = Object.assign({}, m[index], back);
            root.monitors = m;
            HyprlandConfig.openHub("displays");
        }
        if (keys.length > unhonored.length)
            applyTimer.restart();
    }

    function save(index) {
        root._flush(index);
    }

    function applyMonitor(m) {
        applyTimer.restart();
    }

    function applyAndSave(index) {
        root._flush(index);
    }

    function saveHdr(index) {
        root._flush(index);
    }

    function logicalWidth(m) {
        return (m.transform === 1 || m.transform === 3) ? m.height : m.width;
    }

    function logicalHeight(m) {
        return (m.transform === 1 || m.transform === 3) ? m.width : m.height;
    }

    function layout() {
        return root.monitors.map(m => {
            const names = root._modeNames[m.name] ?? {};
            const mode = names[m.currentMode] ?? String(m.currentMode).replace(/Hz$/, "");
            const cm = m.cm === "auto" ? "" : m.cm === "hdredid" ? "hdr" : (m.cm ?? "");
            return {
                name: m.name,
                enabled: !m.disabled,
                mode: mode,
                scale: m.scale,
                x: m.x,
                y: m.y,
                transform: m.transform ?? 0,
                vrr: m.vrr === true,
                mirror: m.mirror ?? "",
                colorMode: cm,
                sdrBrightness: m.sdrBrightness === m.sdrBrightnessShown ? m.sdrBrightnessRaw : m.sdrBrightness
            };
        });
    }

    Timer {
        id: applyTimer
        interval: 500
        onTriggered: {
            if (root.monitors.length === 0)
                return;
            if (applyProc.running) {
                applyTimer.restart();
                return;
            }
            applyProc.command = ["ryoku-hub", "outputs", "apply", JSON.stringify(root.layout())];
            applyProc.running = true;
        }
    }

    Process {
        id: applyProc
        stderr: StdioCollector {
            id: applyErr
        }
        onExited: code => {
            if (code === 0) {
                root._shown = root.monitors.slice();
                return;
            }
            // the compositor kept the old layout: show what is real
            console.warn("[MonitorConfig] Ryoku did not take the display layout:", applyErr.text.trim());
            root.fetch();
        }
    }

    function withCaps(list) {
        return list.map(m => Object.assign({}, m, {
                hdrSupported: root.hdrCapable
            }));
    }

    Process {
        id: fetchProc
        command: ["ryoku-hub", "outputs", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const names = {};
                    const list = JSON.parse(this.text).map(o => {
                        const modes = o.modes ?? [];
                        names[o.name] = {};
                        for (const raw of modes)
                            names[o.name][root.shownMode(raw)] = raw;
                        const current = o.mode ? root.shownMode(o.mode) : `${o.width}x${o.height}@${Number(o.refresh).toFixed(2)}Hz`;
                        if (o.mode)
                            names[o.name][current] = o.mode;
                        const sdr = Number(o.sdrBrightness) > 0 ? Number(o.sdrBrightness) : 1.0;
                        return {
                            name: o.name,
                            description: [o.make, o.model].filter(s => s && s !== "Unknown").join(" "),
                            width: o.width,
                            height: o.height,
                            refreshRate: Number(o.refresh),
                            x: o.x,
                            y: o.y,
                            scale: o.scale,
                            transform: o.transform ?? 0,
                            disabled: o.disabled === true,
                            availableModes: modes.map(raw => root.shownMode(raw)),
                            currentMode: current,
                            mirror: o.mirror ?? "",
                            cm: o.colorMode ? o.colorMode : "auto",
                            sdrBrightness: sdr,
                            sdrBrightnessShown: sdr,
                            sdrBrightnessRaw: Number(o.sdrBrightness) || 0,
                            sdrSaturation: 1.0,
                            sdrMinLuminance: 0,
                            sdrMaxLuminance: 0,
                            vrr: o.vrr === true,
                            bitdepth: null,
                            minLuminance: null,
                            maxLuminance: null,
                            maxAvgLuminance: null,
                            maxBpc: null
                        };
                    });
                    root._modeNames = names;
                    root._pendingChanges = ({});
                    root.monitors = root.withCaps(list);
                    root._shown = root.monitors.slice();
                } catch (e) {
                    console.log("[MonitorConfig] Could not read Ryoku's outputs:", e);
                }
            }
        }
    }

    Process {
        id: capsProc
        command: ["ryoku", "wm", "caps"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.hdrCapable = (JSON.parse(this.text).supports ?? []).includes("outputHdr");
                    root.monitors = root.withCaps(root.monitors);
                    root._shown = root.withCaps(root._shown);
                } catch (e) {
                    root.hdrCapable = false;
                }
            }
        }
    }
}
