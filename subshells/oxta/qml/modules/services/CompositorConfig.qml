import QtQuick
import Quickshell.Io
import "../../config"

// Ryoku: adapter for Ambxst's CompositorConfig. Upstream pushed every
// Config.compositor change live to Hyprland (`hl.config` over its daemon) and
// rewrote axctl.toml. Ryoku never writes compositor config files: the window
// manager is driven from Ryoku's desktop store, which every compositor provider
// renders. So this object, created by CompositorPanel and alive only while the
// panel is shown:
//   - on open reads the store once (`ryoku-hub desktop defaults` for the fields
//     the running compositor honours, then `ryoku-hub desktop get`) and loads the
//     honoured values into Config.compositor without echoing them back;
//   - on a user edit (debounced, never while Config is syncing) re-reads the
//     store, merges only the edited fields into desktop.appearance /
//     desktop.input and saves it with `ryoku-hub desktop save`, which applies live.
// Nothing runs while the panel is closed and nothing polls.
QtObject {
    id: root

    // The panel sets this while it is shown; the first time it turns on the
    // store is read.
    property bool active: false
    readonly property bool loaded: root._loaded
    property bool _loaded: false

    // desktop.appearance / desktop.input leaves the running compositor reads,
    // from the provider's defaults, and the provider's name ("niri", "hyprland").
    property var honouredAppearance: ({})
    property var honouredInput: ({})
    property string provider: ""
    // niri takes a #RRGGBBAA shadow colour; Hyprland's renderer wraps the store's
    // shadow colour in rgb(), so there the colour carries no alpha.
    readonly property bool shadowAlpha: root.provider === "niri"

    property var _dirty: ({})
    property bool _saveQueued: false

    // Config.compositor key -> store leaves it writes.
    readonly property var fieldsByKey: ({
            "gapsIn": ["appearance.gapsIn"],
            "gapsOut": ["appearance.gapsOut"],
            "borderSize": ["appearance.borderSize"],
            "syncBorderWidth": ["appearance.borderSize"],
            "rounding": ["appearance.rounding"],
            "syncRoundness": ["appearance.rounding"],
            "activeBorderColor": ["appearance.activeBorder", "appearance.inactiveBorder", "appearance.borderFollowsPalette"],
            "inactiveBorderColor": ["appearance.activeBorder", "appearance.inactiveBorder", "appearance.borderFollowsPalette"],
            "syncBorderColor": ["appearance.activeBorder", "appearance.inactiveBorder", "appearance.borderFollowsPalette"],
            "shadowEnabled": ["appearance.shadowEnabled"],
            "shadowRange": ["appearance.shadowRange"],
            "shadowOffset": ["appearance.shadowOffsetX", "appearance.shadowOffsetY"],
            "shadowRenderPower": ["appearance.shadowPower"],
            "shadowSharp": ["appearance.shadowSharp"],
            "shadowScale": ["appearance.shadowScale"],
            "shadowColor": ["appearance.shadowColor"],
            "syncShadowColor": ["appearance.shadowColor"],
            "shadowOpacity": ["appearance.shadowColor"],
            "syncShadowOpacity": ["appearance.shadowColor"],
            "blurEnabled": ["appearance.blurEnabled"],
            "blurSize": ["appearance.blurSize"],
            "blurPasses": ["appearance.blurPasses"],
            "blurXray": ["appearance.blurXray"],
            "blurNewOptimizations": ["appearance.blurNewOptimizations"],
            "blurIgnoreOpacity": ["appearance.blurIgnoreOpacity"],
            "blurNoise": ["appearance.blurNoise"],
            "blurContrast": ["appearance.blurContrast"],
            "blurBrightness": ["appearance.blurBrightness"],
            "blurVibrancy": ["appearance.blurVibrancy"],
            "blurVibrancyDarkness": ["appearance.blurVibrancyDarkness"],
            "blurSpecial": ["appearance.blurSpecial"],
            "blurPopups": ["appearance.blurPopups"],
            "keyboardLayouts": ["input.kbLayout"],
            "keyboardVariants": ["input.kbVariant"]
        })

    // Whether the running compositor reads a store leaf ("appearance.gapsIn").
    function honours(field) {
        const at = field.indexOf(".");
        const section = field.substring(0, at);
        const leaf = field.substring(at + 1);
        if (section === "appearance")
            return root.honouredAppearance[leaf] === true;
        if (section === "input")
            return root.honouredInput[leaf] === true;
        return false;
    }

    // Whether any store leaf behind a Config.compositor key is honoured: a panel
    // row is shown only then, so no row edits a value the compositor ignores.
    function honoursKey(key) {
        const fields = root.fieldsByKey[key] || [];
        for (let i = 0; i < fields.length; i++) {
            if (root.honours(fields[i]))
                return true;
        }
        return false;
    }

    // ---- colours -----------------------------------------------------------
    function colorOf(name) {
        const resolved = Config.resolveColor(name);
        return (typeof resolved === "string") ? Qt.color(resolved) : resolved;
    }

    function byte(v) {
        return Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16).padStart(2, "0");
    }

    function hexOf(name, alpha) {
        const c = root.colorOf(name);
        const rgb = "#" + root.byte(c.r) + root.byte(c.g) + root.byte(c.b);
        return alpha === undefined ? rgb : rgb + root.byte(c.a * alpha);
    }

    // Upstream's derived values (Config.compositorRounding & co.), computed here
    // because the sync toggles pick the theme's value over the compositor's.
    function effectiveRounding() {
        const c = Config.compositor;
        return Math.round(c.syncRoundness ? Config.roundness : c.rounding);
    }

    function effectiveBorderSize() {
        const c = Config.compositor;
        return Math.round(c.syncBorderWidth ? (Config.theme.srBg.border[1] || 0) : c.borderSize);
    }

    function activeBorderRole() {
        const c = Config.compositor;
        if (c.syncBorderColor)
            return Config.theme.srBg.border[0] || "primary";
        return (c.activeBorderColor && c.activeBorderColor.length > 0) ? c.activeBorderColor[0] : "primary";
    }

    function inactiveBorderRole() {
        const c = Config.compositor;
        return (c.inactiveBorderColor && c.inactiveBorderColor.length > 0) ? c.inactiveBorderColor[0] : "surface";
    }

    function shadowColorValue() {
        const c = Config.compositor;
        const role = c.syncShadowColor ? Config.theme.shadowColor : c.shadowColor;
        if (!root.shadowAlpha)
            return root.hexOf(role);
        const opacity = c.syncShadowOpacity ? Config.theme.shadowOpacity : c.shadowOpacity;
        return root.hexOf(role, opacity);
    }

    // The value Config.compositor asks for at one store leaf.
    function valueFor(field) {
        const c = Config.compositor;
        switch (field) {
        case "appearance.gapsIn":
            return Math.round(c.gapsIn);
        case "appearance.gapsOut":
            return Math.round(c.gapsOut);
        case "appearance.borderSize":
            return root.effectiveBorderSize();
        case "appearance.rounding":
            return root.effectiveRounding();
        case "appearance.activeBorder":
            return root.hexOf(root.activeBorderRole());
        case "appearance.inactiveBorder":
            return root.hexOf(root.inactiveBorderRole());
        case "appearance.borderFollowsPalette":
            // The live palette's border is primary over surface: hand it to the
            // provider so the border recolours with the wallpaper.
            return root.activeBorderRole() === "primary" && root.inactiveBorderRole() === "surface";
        case "appearance.shadowEnabled":
            return c.shadowEnabled;
        case "appearance.shadowRange":
            return Math.round(c.shadowRange);
        case "appearance.shadowOffsetX":
            return parseInt(String(c.shadowOffset || "0 0").split(" ")[0]) || 0;
        case "appearance.shadowOffsetY":
            return parseInt(String(c.shadowOffset || "0 0").split(" ")[1]) || 0;
        case "appearance.shadowPower":
            return Math.round(c.shadowRenderPower);
        case "appearance.shadowSharp":
            return c.shadowSharp;
        case "appearance.shadowScale":
            return c.shadowScale;
        case "appearance.shadowColor":
            return root.shadowColorValue();
        case "appearance.blurEnabled":
            return c.blurEnabled;
        case "appearance.blurSize":
            return Math.round(c.blurSize);
        case "appearance.blurPasses":
            return Math.round(c.blurPasses);
        case "appearance.blurXray":
            return c.blurXray;
        case "appearance.blurNewOptimizations":
            return c.blurNewOptimizations;
        case "appearance.blurIgnoreOpacity":
            return c.blurIgnoreOpacity;
        case "appearance.blurNoise":
            return c.blurNoise;
        case "appearance.blurContrast":
            return c.blurContrast;
        case "appearance.blurBrightness":
            return c.blurBrightness;
        case "appearance.blurVibrancy":
            return c.blurVibrancy;
        case "appearance.blurVibrancyDarkness":
            return c.blurVibrancyDarkness;
        case "appearance.blurSpecial":
            return c.blurSpecial;
        case "appearance.blurPopups":
            return c.blurPopups;
        case "input.kbLayout":
            return c.keyboardLayouts;
        case "input.kbVariant":
            return c.keyboardVariants;
        }
        return undefined;
    }

    // ---- reading -----------------------------------------------------------
    function isHex(value) {
        return typeof value === "string" && /^#?[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/.test(value.trim());
    }

    function rgbOnly(value) {
        const h = value.trim().replace("#", "");
        return "#" + h.substring(0, 6);
    }

    // Load one honoured store value into a Config.compositor key, when it has
    // the key's type.
    function take(key, sectionName, section, leaf) {
        if (!section || section[leaf] === undefined || section[leaf] === null)
            return false;
        if (!root.honours(sectionName + "." + leaf))
            return false;
        const value = section[leaf];
        if (typeof value !== typeof Config.compositor[key])
            return false;
        Config.compositor[key] = value;
        return true;
    }

    function loadStore(store) {
        const desktop = (store && store.desktop) || {};
        const a = desktop.appearance || {};
        const input = desktop.input || {};
        const c = Config.compositor;
        const loadedKeys = [];
        const note = (key, ok) => {
            if (ok)
                loadedKeys.push(key);
        };

        Config.syncing = true;
        try {
            note("gapsIn", root.take("gapsIn", "appearance", a, "gapsIn"));
            note("gapsOut", root.take("gapsOut", "appearance", a, "gapsOut"));
            if (!c.syncBorderWidth)
                note("borderSize", root.take("borderSize", "appearance", a, "borderSize"));
            if (!c.syncRoundness)
                note("rounding", root.take("rounding", "appearance", a, "rounding"));
            note("shadowEnabled", root.take("shadowEnabled", "appearance", a, "shadowEnabled"));
            note("shadowRange", root.take("shadowRange", "appearance", a, "shadowRange"));
            note("shadowRenderPower", root.take("shadowRenderPower", "appearance", a, "shadowPower"));
            note("shadowSharp", root.take("shadowSharp", "appearance", a, "shadowSharp"));
            note("shadowScale", root.take("shadowScale", "appearance", a, "shadowScale"));
            note("blurEnabled", root.take("blurEnabled", "appearance", a, "blurEnabled"));
            note("blurSize", root.take("blurSize", "appearance", a, "blurSize"));
            note("blurPasses", root.take("blurPasses", "appearance", a, "blurPasses"));
            note("blurXray", root.take("blurXray", "appearance", a, "blurXray"));
            note("blurNewOptimizations", root.take("blurNewOptimizations", "appearance", a, "blurNewOptimizations"));
            note("blurIgnoreOpacity", root.take("blurIgnoreOpacity", "appearance", a, "blurIgnoreOpacity"));
            note("blurNoise", root.take("blurNoise", "appearance", a, "blurNoise"));
            note("blurContrast", root.take("blurContrast", "appearance", a, "blurContrast"));
            note("blurBrightness", root.take("blurBrightness", "appearance", a, "blurBrightness"));
            note("blurVibrancy", root.take("blurVibrancy", "appearance", a, "blurVibrancy"));
            note("blurVibrancyDarkness", root.take("blurVibrancyDarkness", "appearance", a, "blurVibrancyDarkness"));
            note("blurSpecial", root.take("blurSpecial", "appearance", a, "blurSpecial"));
            note("blurPopups", root.take("blurPopups", "appearance", a, "blurPopups"));

            if (root.honours("appearance.shadowOffsetX") && (a.shadowOffsetX !== undefined || a.shadowOffsetY !== undefined)) {
                c.shadowOffset = (a.shadowOffsetX || 0) + " " + (a.shadowOffsetY || 0);
                loadedKeys.push("shadowOffset");
            }

            if (root.honours("appearance.activeBorder")) {
                if (a.borderFollowsPalette === true) {
                    if (!c.syncBorderColor) {
                        c.activeBorderColor = ["primary"];
                        loadedKeys.push("activeBorderColor");
                    }
                    c.inactiveBorderColor = ["surface"];
                    loadedKeys.push("inactiveBorderColor");
                } else {
                    if (!c.syncBorderColor && root.isHex(a.activeBorder)) {
                        c.activeBorderColor = [root.rgbOnly(a.activeBorder)];
                        loadedKeys.push("activeBorderColor");
                    }
                    if (root.isHex(a.inactiveBorder)) {
                        c.inactiveBorderColor = [root.rgbOnly(a.inactiveBorder)];
                        loadedKeys.push("inactiveBorderColor");
                    }
                }
            }

            if (root.honours("appearance.shadowColor") && root.isHex(a.shadowColor)) {
                const h = a.shadowColor.trim().replace("#", "");
                if (!c.syncShadowColor) {
                    c.shadowColor = "#" + h.substring(0, 6);
                    loadedKeys.push("shadowColor");
                }
                if (root.shadowAlpha && !c.syncShadowOpacity && h.length === 8) {
                    c.shadowOpacity = Math.round(parseInt(h.substring(6, 8), 16) / 255 * 100) / 100;
                    loadedKeys.push("shadowOpacity");
                }
            }

            note("keyboardLayouts", root.take("keyboardLayouts", "input", input, "kbLayout"));
            note("keyboardVariants", root.take("keyboardVariants", "input", input, "kbVariant"));
        } finally {
            Config.syncing = false;
        }

        // Mirror what was read into shell.json, so Config re-reading shell.json
        // later never brings back an older value. Not an echo: the store is not
        // written.
        for (let i = 0; i < loadedKeys.length; i++)
            Config.write("compositor." + loadedKeys[i], c[loadedKeys[i]]);
        root._loaded = true;
    }

    // ---- writing -----------------------------------------------------------
    // A user edit of one Config.compositor key.
    function touch(key) {
        if (!root._loaded || Config.syncing || !root.honoursKey(key))
            return;
        const next = Object.assign({}, root._dirty);
        const fields = root.fieldsByKey[key] || [];
        for (let i = 0; i < fields.length; i++) {
            if (root.honours(fields[i]))
                next[fields[i]] = true;
        }
        root._dirty = next;
        saveTimer.restart();
    }

    function startSave() {
        if (Object.keys(root._dirty).length === 0)
            return;
        if (refreshProcess.running || saveProcess.running) {
            root._saveQueued = true;
            return;
        }
        refreshProcess.running = true;
    }

    function writeStore(store) {
        const doc = (store && typeof store === "object") ? store : {};
        if (!doc.desktop || typeof doc.desktop !== "object")
            doc.desktop = {};
        const fields = Object.keys(root._dirty);
        root._dirty = {};
        for (let i = 0; i < fields.length; i++) {
            const at = fields[i].indexOf(".");
            const section = fields[i].substring(0, at);
            const leaf = fields[i].substring(at + 1);
            if (!doc.desktop[section] || typeof doc.desktop[section] !== "object")
                doc.desktop[section] = {};
            doc.desktop[section][leaf] = root.valueFor(fields[i]);
        }
        saveProcess.command = ["ryoku-hub", "desktop", "save", JSON.stringify(doc)];
        saveProcess.running = true;
    }

    property Timer saveTimer: Timer {
        interval: 300
        repeat: false
        onTriggered: root.startSave()
    }

    property Process defaultsProcess: Process {
        command: ["ryoku-hub", "desktop", "defaults"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text);
                    const desktop = parsed.desktop || {};
                    const pick = section => {
                        const out = {};
                        for (const k in (section || {}))
                            out[k] = true;
                        return out;
                    };
                    root.honouredAppearance = pick(desktop.appearance);
                    root.honouredInput = pick(desktop.input);
                    root.provider = Object.keys(parsed.wm || {})[0] || "";
                } catch (e) {
                    console.warn("CompositorConfig: unreadable desktop defaults:", e);
                }
                readProcess.running = true;
            }
        }
    }

    property Process readProcess: Process {
        command: ["ryoku-hub", "desktop", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.loadStore(JSON.parse(text));
                } catch (e) {
                    console.warn("CompositorConfig: unreadable desktop store:", e);
                }
            }
        }
    }

    // Re-read right before a save, so a change another window made in between is
    // kept: only the edited leaves are replaced.
    property Process refreshProcess: Process {
        command: ["ryoku-hub", "desktop", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                let store = null;
                try {
                    store = JSON.parse(text);
                } catch (e) {
                    console.warn("CompositorConfig: unreadable desktop store, not saving:", e);
                    return;
                }
                root.writeStore(store);
            }
        }
    }

    property Process saveProcess: Process {
        command: []
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "")
                    console.warn("CompositorConfig: ryoku-hub desktop save:", text.trim());
            }
        }
        onExited: {
            if (root._saveQueued) {
                root._saveQueued = false;
                root.startSave();
            }
        }
    }

    onActiveChanged: {
        if (root.active && !root._loaded && !defaultsProcess.running && !readProcess.running)
            defaultsProcess.running = true;
    }

    Component.onCompleted: {
        if (root.active && !root._loaded)
            defaultsProcess.running = true;
    }

    // Edits reach the store through these; values Config re-reads from
    // shell.json arrive with Config.syncing set and are skipped in touch().
    property Connections editConnections: Connections {
        target: Config.compositor
        function onGapsInChanged() { root.touch("gapsIn"); }
        function onGapsOutChanged() { root.touch("gapsOut"); }
        function onBorderSizeChanged() { root.touch("borderSize"); }
        function onSyncBorderWidthChanged() { root.touch("syncBorderWidth"); }
        function onRoundingChanged() { root.touch("rounding"); }
        function onSyncRoundnessChanged() { root.touch("syncRoundness"); }
        function onActiveBorderColorChanged() { root.touch("activeBorderColor"); }
        function onInactiveBorderColorChanged() { root.touch("inactiveBorderColor"); }
        function onSyncBorderColorChanged() { root.touch("syncBorderColor"); }
        function onShadowEnabledChanged() { root.touch("shadowEnabled"); }
        function onShadowRangeChanged() { root.touch("shadowRange"); }
        function onShadowOffsetChanged() { root.touch("shadowOffset"); }
        function onShadowRenderPowerChanged() { root.touch("shadowRenderPower"); }
        function onShadowSharpChanged() { root.touch("shadowSharp"); }
        function onShadowScaleChanged() { root.touch("shadowScale"); }
        function onShadowColorChanged() { root.touch("shadowColor"); }
        function onSyncShadowColorChanged() { root.touch("syncShadowColor"); }
        function onShadowOpacityChanged() { root.touch("shadowOpacity"); }
        function onSyncShadowOpacityChanged() { root.touch("syncShadowOpacity"); }
        function onBlurEnabledChanged() { root.touch("blurEnabled"); }
        function onBlurSizeChanged() { root.touch("blurSize"); }
        function onBlurPassesChanged() { root.touch("blurPasses"); }
        function onBlurXrayChanged() { root.touch("blurXray"); }
        function onBlurNewOptimizationsChanged() { root.touch("blurNewOptimizations"); }
        function onBlurIgnoreOpacityChanged() { root.touch("blurIgnoreOpacity"); }
        function onBlurNoiseChanged() { root.touch("blurNoise"); }
        function onBlurContrastChanged() { root.touch("blurContrast"); }
        function onBlurBrightnessChanged() { root.touch("blurBrightness"); }
        function onBlurVibrancyChanged() { root.touch("blurVibrancy"); }
        function onBlurVibrancyDarknessChanged() { root.touch("blurVibrancyDarkness"); }
        function onBlurSpecialChanged() { root.touch("blurSpecial"); }
        function onBlurPopupsChanged() { root.touch("blurPopups"); }
        function onKeyboardLayoutsChanged() { root.touch("keyboardLayouts"); }
        function onKeyboardVariantsChanged() { root.touch("keyboardVariants"); }
    }

    // Upstream re-applied when the theme values a sync toggle follows changed.
    property Connections themeConnections: Connections {
        target: Config.theme
        function onShadowColorChanged() {
            if (Config.compositor.syncShadowColor)
                root.touch("syncShadowColor");
        }
        function onShadowOpacityChanged() {
            if (Config.compositor.syncShadowOpacity)
                root.touch("syncShadowOpacity");
        }
    }

    property Connections roundnessConnections: Connections {
        target: Config
        function onRoundnessChanged() {
            if (Config.compositor.syncRoundness)
                root.touch("syncRoundness");
        }
    }

    property Connections srBgConnections: Connections {
        target: Config.theme.srBg
        function onBorderChanged() {
            if (Config.compositor.syncBorderWidth)
                root.touch("syncBorderWidth");
            if (Config.compositor.syncBorderColor)
                root.touch("syncBorderColor");
        }
    }
}
