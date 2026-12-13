pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Ryoku's capture settings (frame rate, quality, container, encoder, size cap
 * and folder), which Ryoku's Recorder records with. Ryoku's daemon is their one
 * writer (`ryoku-shell record settings`); Imi's recording toolbar and its
 * Screenshots & Recording page read them when they open and change them through
 * that verb, so a change here is the same change Ryoku Settings › Screen capture
 * makes.
 *
 * Imi's own words map onto Ryoku's values: quality low / balanced / high is
 * Ryoku's medium / high / very_high, and the GPU switch is the encoder.
 */
Singleton {
    id: root

    property bool loaded: false
    property var values: ({})

    readonly property int fps: Number(root.values.fps ?? 60)
    readonly property string container: String(root.values.container ?? "mp4")
    readonly property bool useGpu: (root.values.encoder ?? "gpu") === "gpu"
    readonly property string maxResolution: String(root.values.maxResolution ?? "native")
    readonly property string directory: String(root.values.directory ?? "") || (Quickshell.env("HOME") + "/Videos")
    readonly property string quality: root.qualityFromRyoku(String(root.values.quality ?? "very_high"))

    readonly property var containers: ["mp4", "mkv", "webm"]
    readonly property var resolutions: ["native", "2160p", "1440p", "1080p"]

    function qualityFromRyoku(q) {
        if (q === "medium")
            return "low";
        if (q === "high")
            return "balanced";
        return "high";
    }

    function qualityToRyoku(q) {
        if (q === "low")
            return "medium";
        if (q === "balanced")
            return "high";
        return "very_high";
    }

    // Read once, when a surface that shows them opens.
    function refresh() {
        if (!readProc.running)
            readProc.running = true;
    }

    function set(key, value) {
        const next = Object.assign({}, root.values);
        next[key] = value;
        root.values = next;
        Quickshell.execDetached(["ryoku-shell", "record", "settings", String(key), String(value)]);
    }

    function setFps(v) { root.set("fps", Math.round(Number(v))); }
    function setContainer(v) { root.set("container", String(v)); }
    function setQuality(v) { root.set("quality", root.qualityToRyoku(String(v))); }
    function setUseGpu(on) { root.set("encoder", on ? "gpu" : "cpu"); }
    function setMaxResolution(v) { root.set("maxResolution", String(v)); }
    function setDirectory(path) { root.set("directory", String(path)); }

    Process {
        id: readProc
        command: ["ryoku-shell", "record", "settings"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text);
                    if (parsed && typeof parsed === "object") {
                        root.values = parsed;
                        root.loaded = true;
                    }
                } catch (e) {
                    // The daemon is down or answered an error: keep the last values.
                }
            }
        }
    }
}
