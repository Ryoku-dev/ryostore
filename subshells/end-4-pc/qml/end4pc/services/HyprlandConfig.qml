pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: upstream writes Hyprland options into its own Lua override
// file and restarts hypridle. Here every compositor setting lives in Ryoku's
// desktop store. The store is read with `ryoku-hub desktop get` when a page
// asks for it (refresh/ensureLoaded) and written by read-modify-write of the
// whole document through `ryoku-hub desktop save`, debounced like the Hub.
// NiriConfig and HyprlandOptions read and write through this same document.
// Upstream option keys map to store leaves in keyMap; a key Ryoku has no leaf
// for opens the matching Ryoku Settings page instead. Idle timers go through
// `ryoku-hub cpu set idle`, animation presets through `ryoku-hub desktop
// anim-preset`. Nothing runs until a page or control asks.

import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import "../modules/common"
import "."

Singleton {
    id: root
    signal reloaded()

    readonly property string configuratorScriptPath: ""
    readonly property string borderActiveKey: "general:col:active_border"
    readonly property string borderInactiveKey: "general:col:inactive_border"
    readonly property bool onHyprland: Wm.provider === "hyprland"

    // --- the desktop store document -------------------------------------

    // `ryoku-hub desktop get`: the store over the provider defaults
    property var doc: null
    readonly property bool loaded: root.doc !== null
    property bool loading: false
    // true while a read is copied into the controls, so their change
    // handlers echoing the new values never write back
    property bool syncing: false
    property var pending: ({})
    property var inflight: ({})
    property bool saving: false
    property bool saveAgain: false
    property var defaults: null
    property var resetQueue: []

    function clone(v) {
        return v === undefined ? undefined : JSON.parse(JSON.stringify(v));
    }

    function same(a, b) {
        return JSON.stringify(a) === JSON.stringify(b);
    }

    function pathGet(obj, path) {
        let node = obj;
        for (const part of String(path).split(".")) {
            if (node === null || node === undefined || typeof node !== "object")
                return undefined;
            node = node[part];
        }
        return node;
    }

    function pathSet(obj, path, value) {
        const parts = String(path).split(".");
        let node = obj;
        for (let i = 0; i < parts.length - 1; i++) {
            if (node[parts[i]] === null || typeof node[parts[i]] !== "object")
                node[parts[i]] = {};
            node = node[parts[i]];
        }
        node[parts[parts.length - 1]] = value;
    }

    function storeGet(path, fallback) {
        const v = root.doc ? root.pathGet(root.doc, path) : undefined;
        return v === undefined || v === null ? fallback : v;
    }

    function refresh() {
        root.loading = true;
        getProc.running = false;
        getProc.running = true;
        if (root.onHyprland) {
            presetProc.running = false;
            presetProc.running = true;
            idleProc.running = false;
            idleProc.running = true;
        }
    }

    function ensureLoaded() {
        if (!root.loaded && !root.loading)
            root.refresh();
    }

    // pairs: { "desktop.appearance.rounding": 12, ... }
    function storeSetMany(pairs) {
        if (root.syncing)
            return;
        const p = Object.assign({}, root.pending);
        for (const path in pairs)
            p[path] = root.clone(pairs[path]);
        root.pending = p;
        if (!root.loaded) {
            root.ensureLoaded();
            return;
        }
        const d = root.clone(root.doc);
        let changed = false;
        for (const path in pairs) {
            if (root.same(root.pathGet(d, path), pairs[path]))
                continue;
            root.pathSet(d, path, root.clone(pairs[path]));
            changed = true;
        }
        if (!changed)
            return;
        root.doc = d;
        saveTimer.restart();
    }

    function storeSet(path, value) {
        const pairs = {};
        pairs[path] = value;
        root.storeSetMany(pairs);
    }

    function save() {
        saveTimer.stop();
        if (!root.loaded)
            return;
        if (root.saving) {
            root.saveAgain = true;
            return;
        }
        root.inflight = root.pending;
        root.pending = ({});
        root.saving = true;
        saveProc.command = ["ryoku-hub", "desktop", "save", JSON.stringify(root.doc)];
        saveProc.running = true;
    }

    Timer {
        id: saveTimer
        interval: 900
        onTriggered: root.save()
    }

    Process {
        id: getProc
        command: ["ryoku-hub", "desktop", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(this.text);
                    for (const path in root.inflight)
                        root.pathSet(d, path, root.clone(root.inflight[path]));
                    for (const path in root.pending)
                        root.pathSet(d, path, root.clone(root.pending[path]));
                    root.syncing = true;
                    root.doc = d;
                    root.syncConfig();
                    root.syncing = false;
                    root.reloaded();
                    if (Object.keys(root.pending).length > 0)
                        saveTimer.restart();
                    root.applyResets();
                } catch (e) {
                    root.syncing = false;
                    console.warn("[HyprlandConfig] Could not read Ryoku's desktop settings:", e);
                }
                root.loading = false;
            }
        }
    }

    Process {
        id: saveProc
        stderr: StdioCollector {
            id: saveErr
        }
        onExited: code => {
            root.saving = false;
            if (code !== 0) {
                // the store refused the draft: what is on disk is what lasts
                console.warn("[HyprlandConfig] Ryoku did not take the desktop settings:", saveErr.text.trim());
                root.inflight = ({});
                root.refresh();
                return;
            }
            root.inflight = ({});
            if (root.saveAgain || Object.keys(root.pending).length > 0) {
                root.saveAgain = false;
                root.save();
            }
        }
    }

    // --- upstream option keys -> store leaves ----------------------------

    readonly property var forceSplitNames: ["follow", "left/top", "right/bottom"]

    // path: the store leaf; kind: bool | int | num | str; to/from convert a
    // value with another shape. page: no Ryoku leaf, the control opens that
    // Ryoku Settings page; shipped: the value Ryoku's own modules set.
    readonly property var keyMap: ({
            "decoration:rounding": { path: "desktop.appearance.rounding", kind: "int" },
            "decoration:blur:enabled": { path: "desktop.appearance.blurEnabled", kind: "bool" },
            "decoration:blur:size": { path: "desktop.appearance.blurSize", kind: "int" },
            "decoration:blur:passes": { path: "desktop.appearance.blurPasses", kind: "int" },
            "decoration:blur:noise": { path: "desktop.appearance.blurNoise", kind: "num" },
            "decoration:blur:vibrancy": { path: "desktop.appearance.blurVibrancy", kind: "num" },
            "decoration:active_opacity": { path: "desktop.appearance.activeOpacity", kind: "num" },
            "decoration:inactive_opacity": { path: "desktop.appearance.inactiveOpacity", kind: "num" },
            "decoration:shadow:enabled": { path: "desktop.appearance.shadowEnabled", kind: "bool" },
            "decoration:shadow:range": { path: "desktop.appearance.shadowRange", kind: "int" },
            "decoration:dim_inactive": { path: "desktop.appearance.dimInactive", kind: "bool" },
            "decoration:dim_strength": { path: "desktop.appearance.dimStrength", kind: "num" },
            "general:border_size": { path: "desktop.appearance.borderSize", kind: "int" },
            "general:gaps_in": { path: "desktop.appearance.gapsIn", kind: "int" },
            "general:gaps_out": { path: "desktop.appearance.gapsOut", kind: "int" },
            "general:layout": { path: "desktop.appearance.layout", kind: "str" },
            "general:resize_on_border": { path: "desktop.appearance.resizeOnBorder", kind: "bool" },
            "general:extend_border_grab_area": { path: "desktop.appearance.extendBorderGrab", kind: "int" },
            "animations:enabled": { path: "desktop.appearance.animations", kind: "bool" },
            "input:kb_layout": { path: "desktop.input.kbLayout", kind: "str" },
            "input:kb_variant": { path: "desktop.input.kbVariant", kind: "str" },
            "input:kb_options": { path: "desktop.input.kbOptions", kind: "str" },
            "input:numlock_by_default": { path: "desktop.input.numlockByDefault", kind: "bool" },
            "input:repeat_delay": { path: "desktop.input.repeatDelay", kind: "int" },
            "input:repeat_rate": { path: "desktop.input.repeatRate", kind: "int" },
            "input:follow_mouse": { path: "desktop.input.followMouse", kind: "int" },
            "input:sensitivity": { path: "desktop.input.sensitivity", kind: "num" },
            "input:accel_profile": { path: "desktop.input.accelProfile", kind: "str" },
            // raw input is the flat profile in Ryoku's store
            "input:force_no_accel": { path: "desktop.input.accelProfile", to: v => root.truthy(v) ? "flat" : "", from: v => v === "flat" },
            "input:left_handed": { path: "desktop.input.leftHanded", kind: "bool" },
            "input:touchpad:natural_scroll": { path: "desktop.input.naturalScroll", kind: "bool" },
            "input:touchpad:disable_while_typing": { path: "desktop.input.disableWhileTyping", kind: "bool" },
            "input:touchpad:clickfinger_behavior": { path: "desktop.input.clickfinger", kind: "bool" },
            "input:touchpad:scroll_factor": { path: "desktop.input.touchScrollFactor", kind: "num" },
            "input:touchpad:tap-to-click": { path: "desktop.input.tapToClick", kind: "bool" },
            "input:touchpad:tap-and-drag": { path: "desktop.input.tapAndDrag", kind: "bool" },
            "input:touchpad:middle_button_emulation": { path: "desktop.input.middleEmulation", kind: "bool" },
            "misc:middle_click_paste": { path: "desktop.input.middleClickPaste", kind: "bool" },
            "cursor:inactive_timeout": { path: "desktop.cursor.inactiveTimeout", kind: "int" },
            "cursor:hide_on_key_press": { path: "desktop.cursor.hideOnKeyPress", kind: "bool" },
            // the pointer theme and size, for SystemTheming.applyCursorTheme
            "cursor:theme": { path: "desktop.cursor.theme", kind: "str" },
            "cursor:size": { path: "desktop.cursor.size", kind: "int" },
            "dwindle:preserve_split": { path: "wm.hyprland.dwindle.preserveSplit", kind: "bool" },
            "dwindle:smart_split": { path: "wm.hyprland.dwindle.smartSplit", kind: "bool" },
            "dwindle:force_split": { path: "wm.hyprland.dwindle.forceSplit", to: v => root.forceSplitNames[Number(v)] ?? "follow", from: v => Math.max(0, root.forceSplitNames.indexOf(v)) },
            "dwindle:default_split_ratio": { path: "wm.hyprland.dwindle.defaultSplitRatio", kind: "num" },
            "master:new_status": { path: "wm.hyprland.master.newStatus", kind: "str" },
            "master:mfact": { path: "wm.hyprland.master.mfact", kind: "num" },
            "master:orientation": { path: "wm.hyprland.master.orientation", kind: "str" },
            "misc:focus_on_activate": { page: "window-behaviour", shipped: true },
            "misc:enable_swallow": { page: "window-behaviour" },
            "misc:close_special_on_empty": { page: "window-behaviour" },
            "cursor:warp_on_change_workspace": { page: "window-behaviour" },
            "xwayland:force_zero_scaling": { page: "window-behaviour", shipped: true },
            "binds:workspace_back_and_forth": { page: "window-behaviour" },
            "binds:allow_workspace_cycles": { page: "window-behaviour" },
            "group:auto_group": { page: "window-behaviour" },
            "misc:vrr": { page: "displays" },
            "misc:disable_hyprland_logo": { page: "window-manager", shipped: true },
            "misc:disable_splash_rendering": { page: "window-manager", shipped: true },
            "misc:mouse_move_enables_dpms": { page: "power", shipped: true },
            "misc:key_press_enables_dpms": { page: "power", shipped: true },
            "misc:animate_manual_resizes": { page: "animations", shipped: true },
            "general:allow_tearing": { page: "performance", shipped: true },
            "cursor:no_hardware_cursors": { page: "graphics" },
            "render:direct_scanout": { page: "graphics" }
        })

    function truthy(v) {
        return typeof v === "boolean" ? v : Number(v) !== 0;
    }

    function coerce(kind, v) {
        switch (kind) {
        case "bool":
            return root.truthy(v);
        case "int":
            return Math.round(Number(v));
        case "num":
            return Number(v);
        default:
            return String(v);
        }
    }

    // The option's value as upstream reads it, or undefined when unknown.
    function valueOf(key) {
        const spec = root.keyMap[key];
        if (!spec)
            return undefined;
        if (spec.page)
            return spec.shipped;
        const raw = root.storeGet(spec.path, undefined);
        if (raw === undefined)
            return undefined;
        return spec.from ? spec.from(raw) : raw;
    }

    property string lastHubPage: ""
    function openHub(page) {
        // a spin box sends a burst; one hand-off per burst
        if (hubDebounce.running && root.lastHubPage === page)
            return;
        root.lastHubPage = page;
        hubDebounce.restart();
        Quickshell.execDetached(["ryoku-shell", "hub", "open", page]);
    }

    Timer {
        id: hubDebounce
        interval: 1500
    }

    function set(key: string, value: var) {
        if (root.syncing)
            return;
        if (key === root.borderActiveKey || key === root.borderInactiveKey) {
            const pairs = {
                "desktop.appearance.borderFollowsPalette": false
            };
            pairs[key === root.borderActiveKey ? "desktop.appearance.activeBorder" : "desktop.appearance.inactiveBorder"] = root.hexOf(value);
            root.storeSetMany(pairs);
            return;
        }
        const spec = root.keyMap[key];
        if (!spec) {
            console.warn("[HyprlandConfig] No Ryoku setting for", key);
            return;
        }
        if (spec.page) {
            root.openHub(spec.page);
            return;
        }
        const v = value === "[[EMPTY]]" ? "" : value;
        root.storeSet(spec.path, spec.to ? spec.to(v) : root.coerce(spec.kind, v));
    }

    // Upstream re-asserts its own copy of every option when the page opens.
    // Ryoku's store is the source of truth, so while a read is on its way that
    // copy is stale and dropped; the read fills the controls instead.
    function setMany(entries: var) {
        if (!root.loaded || root.loading || root.syncing)
            return;
        for (const key in entries)
            root.set(key, entries[key]);
    }

    function reset(key: string) {
        root.resetMany([key]);
    }

    function resetMany(keys: list<string>) {
        const q = root.resetQueue.slice();
        for (let i = 0; i < keys.length; i++)
            q.push(keys[i]);
        root.resetQueue = q;
        if (root.defaults === null) {
            defaultsProc.running = true;
            return;
        }
        root.applyResets();
    }

    function applyResets() {
        if (root.defaults === null || !root.loaded || root.resetQueue.length === 0)
            return;
        const pairs = {};
        for (const key of root.resetQueue) {
            if (key === root.borderActiveKey || key === root.borderInactiveKey) {
                pairs["desktop.appearance.borderFollowsPalette"] = true;
                continue;
            }
            const spec = root.keyMap[key];
            if (!spec)
                continue;
            if (spec.page) {
                root.openHub(spec.page);
                continue;
            }
            const d = root.pathGet(root.defaults, spec.path);
            if (d !== undefined)
                pairs[spec.path] = d;
        }
        root.resetQueue = [];
        root.storeSetMany(pairs);
    }

    Process {
        id: defaultsProc
        command: ["ryoku-hub", "desktop", "defaults"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.defaults = JSON.parse(this.text);
                } catch (e) {
                    console.warn("[HyprlandConfig] Could not read Ryoku's desktop defaults:", e);
                    root.resetQueue = [];
                    return;
                }
                if (root.loaded)
                    root.applyResets();
                else
                    root.ensureLoaded();
            }
        }
    }

    // --- the shell's copy of the options (Config.options.hyprland) --------

    // config path under Config.options.hyprland -> upstream key
    readonly property var configMirror: [
        ["decoration.rounding", "decoration:rounding"],
        ["decoration.blur.enabled", "decoration:blur:enabled"],
        ["decoration.blur.size", "decoration:blur:size"],
        ["decoration.blur.passes", "decoration:blur:passes"],
        ["decoration.activeOpacity", "decoration:active_opacity"],
        ["decoration.inactiveOpacity", "decoration:inactive_opacity"],
        ["decoration.shadow.enabled", "decoration:shadow:enabled"],
        ["decoration.shadow.range", "decoration:shadow:range"],
        ["general.borderSize", "general:border_size"],
        ["general.gapsIn", "general:gaps_in"],
        ["general.gapsOut", "general:gaps_out"],
        ["general.layout", "general:layout"],
        ["animations.enable", "animations:enabled"],
        ["input.kbLayout", "input:kb_layout"],
        ["input.numlock", "input:numlock_by_default"],
        ["input.repeatDelay", "input:repeat_delay"],
        ["input.repeatRate", "input:repeat_rate"],
        ["input.followMouse", "input:follow_mouse"],
        ["input.touchpad.naturalScroll", "input:touchpad:natural_scroll"],
        ["input.touchpad.disableWhileTyping", "input:touchpad:disable_while_typing"],
        ["input.touchpad.clickfingerBehavior", "input:touchpad:clickfinger_behavior"],
        ["input.touchpad.scrollFactor", "input:touchpad:scroll_factor"],
        ["misc.focusOnActivate", "misc:focus_on_activate"]
    ]

    function setConfig(path, value) {
        if (value === undefined || !Config.ready)
            return;
        const parts = path.split(".");
        const last = parts.pop();
        let node = Config.options.hyprland;
        for (const part of parts) {
            node = node?.[part];
            if (!node)
                return;
        }
        if (!root.same(node[last], value))
            node[last] = value;
    }

    // Called with syncing set, so the page handlers it wakes never write back.
    function syncConfig() {
        if (!root.onHyprland || !Config.ready)
            return;
        for (const [path, key] of root.configMirror)
            root.setConfig(path, root.valueOf(key));
        const follows = root.storeGet("desktop.appearance.borderFollowsPalette", true);
        root.setConfig("general.borderColor.enable", !follows);
        root.activeOpacitySeen = Config.options.hyprland.general.borderColor.activeOpacity;
        root.inactiveOpacitySeen = Config.options.hyprland.general.borderColor.inactiveOpacity;
    }

    // --- border colours --------------------------------------------------

    // Hyprland wants rgba(RRGGBBAA) without a leading '#'. Only the RGB of the
    // palette color is kept: some Appearance colors carry an alpha that encodes
    // a layer opacity inside the shell, which has nothing to do with a border.
    function toHyprColor(color, opacity) {
        const c = Qt.color(color);
        const hex = v => Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16).padStart(2, "0");
        return `rgba(${hex(c.r)}${hex(c.g)}${hex(c.b)}${hex(opacity)})`;
    }

    // "#rrggbb" from a colour or from Hyprland's rgb()/rgba() form; Ryoku's
    // border leaves are opaque colours
    function hexOf(value) {
        const s = String(value);
        const m = s.match(/^rgba?\(([0-9a-fA-F]{6})/);
        if (m)
            return "#" + m[1].toLowerCase();
        const c = Qt.color(value);
        const hex = v => Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16).padStart(2, "0");
        return `#${hex(c.r)}${hex(c.g)}${hex(c.b)}`;
    }

    function borderColorEntries() {
        const opts = Config.options?.hyprland?.general?.borderColor;
        if (!root.onHyprland || !Config.ready || !opts?.enable)
            return ({});
        let entries = ({});
        entries[root.borderActiveKey] = root.toHyprColor(Appearance.getColorFromName(opts.activeRole), opts.activeOpacity);
        entries[root.borderInactiveKey] = root.toHyprColor(Appearance.getColorFromName(opts.inactiveRole), opts.inactiveOpacity);
        return entries;
    }

    property real activeOpacitySeen: NaN
    property real inactiveOpacitySeen: NaN

    // Custom colours pin Ryoku's fixed border pair to the chosen palette
    // roles. Ryoku's border is opaque: a changed border opacity opens Ryoku's
    // window style page, where the frame is set.
    function applyBorderColors() {
        const opts = Config.options?.hyprland?.general?.borderColor;
        if (!root.onHyprland || !Config.ready || !opts?.enable)
            return;
        const opacityMoved = (!isNaN(root.activeOpacitySeen) && opts.activeOpacity !== root.activeOpacitySeen) || (!isNaN(root.inactiveOpacitySeen) && opts.inactiveOpacity !== root.inactiveOpacitySeen);
        root.activeOpacitySeen = opts.activeOpacity;
        root.inactiveOpacitySeen = opts.inactiveOpacity;
        if (opacityMoved) {
            root.openHub("window-style");
            return;
        }
        root.storeSetMany({
            "desktop.appearance.borderFollowsPalette": false,
            "desktop.appearance.activeBorder": root.hexOf(Appearance.getColorFromName(opts.activeRole)),
            "desktop.appearance.inactiveBorder": root.hexOf(Appearance.getColorFromName(opts.inactiveRole))
        });
    }

    // Custom colours off: the border follows Ryoku's live palette again.
    function resetBorderColors() {
        if (!root.onHyprland)
            return;
        root.storeSet("desktop.appearance.borderFollowsPalette", true);
    }

    // --- animation presets -----------------------------------------------

    // upstream preset -> the nearest of Ryoku's presets (`ryoku-hub desktop
    // anim-preset`): Elastic's overshooting slides, Normal's Material decel,
    // Niri Like's plain slides
    readonly property var presetToRyoku: ({
            "fast": "dusky",
            "normal": "ryoku",
            "niri": "fast"
        })

    function setAnimPreset(preset: string) {
        const name = root.presetToRyoku[preset] ?? preset;
        root.run(["ryoku-hub", "desktop", "anim-preset", name]);
    }

    Process {
        id: presetProc
        command: ["ryoku-hub", "desktop", "anim-preset"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const name = JSON.parse(this.text).preset;
                    let upstream = name;
                    for (const key in root.presetToRyoku)
                        if (root.presetToRyoku[key] === name)
                            upstream = key;
                    root.syncing = true;
                    root.setConfig("animations.animation", upstream);
                    root.syncing = false;
                } catch (e) {
                    root.syncing = false;
                }
            }
        }
    }

    // --- idle timers -----------------------------------------------------

    // Ryoku keeps one set of idle timers for battery and one for mains power,
    // in whole minutes (`ryoku-hub cpu caps`, written by `ryoku-hub cpu set
    // idle`). Upstream has one set: it is written to both, and read from the
    // mains set. Like upstream's hypridle, setting a timer turns the timers on.
    property var idle: null

    readonly property var idleStages: [["lock", "lockSec"], ["screenOff", "screenOffSec"], ["suspend", "suspendSec"]]

    function toMinutes(seconds) {
        return seconds <= 0 ? 0 : Math.max(1, Math.round(seconds / 60));
    }

    property var idleWanted: null

    function setIdle(lock: int, screenOff: int, suspend: int) {
        root.idleWanted = {
            lock: lock,
            screenOff: screenOff,
            suspend: suspend
        };
        if (root.idle === null) {
            idleProc.running = true;
            return;
        }
        root.applyIdle();
    }

    function applyIdle() {
        const want = root.idleWanted;
        if (!want || root.idle === null)
            return;
        root.idleWanted = null;
        const next = root.clone(root.idle);
        for (const set of root.idle.sets) {
            for (const [name, stage] of root.idleStages) {
                const t = next.knobs[`${set}.${stage}`];
                if (!t)
                    continue;
                const minutes = Math.min(root.toMinutes(want[name]), t.max || 100000);
                if (minutes === Number(t.current))
                    continue;
                t.current = minutes;
                root.run(["ryoku-hub", "cpu", "set", "idle", `${set}.${stage}`, String(minutes)]);
            }
        }
        if (!next.enabled) {
            next.enabled = true;
            root.run(["ryoku-hub", "cpu", "set", "idle", "enabled", "on"]);
        }
        if (!next.hasBattery && !next.onDesktops) {
            next.onDesktops = true;
            root.run(["ryoku-hub", "cpu", "set", "idle", "onDesktops", "on"]);
        }
        root.idle = next;
    }

    Process {
        id: idleProc
        command: ["ryoku-hub", "cpu", "caps"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const list = JSON.parse(this.text);
                    const knobs = {};
                    let enabled = false, onDesktops = false;
                    for (const t of list) {
                        if (t.gpu !== "idle")
                            continue;
                        if (t.id === "enabled")
                            enabled = t.value === "on";
                        else if (t.id === "onDesktops")
                            onDesktops = t.value === "on";
                        else
                            knobs[t.id] = {
                                current: Number(t.current || 0),
                                max: Number(t.max || 0)
                            };
                    }
                    const sets = ["ac", "battery"].filter(s => knobs[`${s}.lockSec`] !== undefined);
                    if (sets.length === 0)
                        return;
                    root.idle = {
                        knobs: knobs,
                        sets: sets,
                        enabled: enabled,
                        onDesktops: onDesktops,
                        hasBattery: list.some(t => t.gpu === "battery")
                    };
                    const shown = sets[0];
                    root.syncing = true;
                    for (const [name, stage] of root.idleStages)
                        root.setConfig(`idle.${name}`, knobs[`${shown}.${stage}`].current * 60);
                    root.syncing = false;
                    root.applyIdle();
                } catch (e) {
                    root.syncing = false;
                    console.warn("[HyprlandConfig] Could not read Ryoku's idle timers:", e);
                }
            }
        }
    }

    // --- autostart apps --------------------------------------------------

    // Upstream's autostart script: once per session (and on "Run all now"),
    // each app opens on its workspace, then the first workspace comes back.
    // Workspaces move through the item's WM (Ryoku's Wm seam); the apps are
    // the user's own commands.
    property var autostartSteps: []
    property int autostartReturn: -1

    function runAutostart(force) {
        const a = Config.options?.hyprland?.autostartApps;
        if (!Config.ready || !a?.enable)
            return;
        const apps = (a.apps ?? []).filter(app => String(app?.cmd ?? "").trim() !== "");
        if (apps.length === 0 || autostartTimer.running)
            return;
        root.autostartSteps = apps.map(app => ({
                    cmd: String(app.cmd).trim(),
                    workspace: Math.max(1, Number(app.workspace) || 1),
                    delay: Math.max(Number(app.delay) || 0, 0.4)
                }));
        if (force)
            root.startAutostart();
        else
            sessionLockProc.running = true;
    }

    function startAutostart() {
        root.autostartReturn = WM.activeWorkspace?.idx ?? -1;
        root.autostartStep();
    }

    function autostartStep() {
        const steps = root.autostartSteps.slice();
        if (steps.length === 0) {
            if (root.autostartReturn > 0)
                WM.switchWorkspace(root.autostartReturn);
            return;
        }
        const step = steps.shift();
        root.autostartSteps = steps;
        WM.switchWorkspace(step.workspace);
        Quickshell.execDetached(["sh", "-c", step.cmd]);
        autostartTimer.interval = step.delay * 1000;
        autostartTimer.restart();
    }

    Timer {
        id: autostartTimer
        onTriggered: root.autostartStep()
    }

    // first shell start of this login session only
    Process {
        id: sessionLockProc
        command: ["sh", "-c", "mkdir \"${XDG_RUNTIME_DIR:-/tmp}/end4pc-autostart.lock\" 2>/dev/null"]
        onExited: code => {
            if (code === 0)
                root.startAutostart();
        }
    }

    // --- one-shot Ryoku commands, in order -------------------------------

    property var runQueue: []

    function run(argv) {
        root.runQueue = root.runQueue.concat([argv]);
        if (!runProc.running)
            root.runNext();
    }

    function runNext() {
        if (root.runQueue.length === 0)
            return;
        const q = root.runQueue.slice();
        runProc.command = q.shift();
        root.runQueue = q;
        runProc.running = true;
    }

    Process {
        id: runProc
        stderr: StdioCollector {
            id: runErr
        }
        onExited: code => {
            if (code !== 0)
                console.warn("[HyprlandConfig]", runProc.command.join(" "), "failed:", runErr.text.trim());
            root.runNext();
        }
    }
}
