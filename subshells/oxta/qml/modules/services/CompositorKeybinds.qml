import QtQuick
import Quickshell.Io
import Ryoku.Ui.Singletons as RyokuUi
import "../../config/KeybindActions.js" as KeybindActions

// Ryoku: adapter for Ambxst's CompositorKeybinds. Upstream batched its own
// bind table into Hyprland through axctl. On Ryoku every shortcut lives in the
// desktop store and each compositor provider renders it, so this object,
// created by BindsPanel and alive only while the panel is shown:
//   - reads Ryoku's shortcut catalogue (`ryoku-hub keybinds`) and the store
//     (`ryoku-hub desktop get`) once when the panel opens, or on Reload;
//   - moves a catalogue shortcut with `ryoku-hub desktop set-rebind <default>
//     <chord>` (an empty chord puts the default back);
//   - writes custom binds as desktop.keybinds entries { keys, action, value }
//     through `ryoku-hub desktop save`, re-reading the store first so changes
//     made elsewhere are kept.
// A custom bind switched off is parked in shell.json (oxta.binds.parked) since
// the store has no off switch for one; switching it on moves it back.
QtObject {
    id: root

    property bool active: false
    readonly property bool loaded: root._catalogueLoaded && root._storeLoaded
    property bool _catalogueLoaded: false
    property bool _storeLoaded: false

    // [{ name, binds: [catalogue rows] }], custom.* rows left out.
    property var categories: []
    // Upstream-shaped custom binds: { name, keys: [{ modifiers, key }],
    // actions: [{ id, args, layouts }], enabled, release, group }.
    property var custom: []
    // Store entries whose action no provider runs from a shortcut: kept as they are.
    property var _foreign: []
    property var _pendingCustom: null

    readonly property string parkedKey: "oxta.binds.parked"
    readonly property var modifierOrder: ["SUPER", "CTRL", "ALT", "SHIFT"]

    // ---- chords ------------------------------------------------------------
    function parseChord(chord) {
        const mods = [];
        let key = "";
        const parts = String(chord || "").split("+");
        for (let i = 0; i < parts.length; i++) {
            const tok = parts[i].trim();
            if (tok === "")
                continue;
            let up = tok.toUpperCase();
            if (up === "CONTROL")
                up = "CTRL";
            if (root.modifierOrder.indexOf(up) !== -1) {
                if (mods.indexOf(up) === -1)
                    mods.push(up);
            } else {
                key = tok;
            }
        }
        return {
            "modifiers": mods,
            "key": key
        };
    }

    function chordOf(keyObj) {
        const mods = (keyObj.modifiers || []).slice().sort((a, b) => root.modifierOrder.indexOf(a) - root.modifierOrder.indexOf(b));
        const key = String(keyObj.key || "").trim();
        return mods.concat([key]).join(" + ");
    }

    // ---- custom binds ------------------------------------------------------
    function bindsFromEntries(entries) {
        const binds = [];
        const foreign = [];
        for (let i = 0; i < entries.length; i++) {
            const e = entries[i] || {};
            const action = KeybindActions.fromStoreEntry(e);
            if (!action) {
                foreign.push(e);
                continue;
            }
            const last = binds.length > 0 ? binds[binds.length - 1] : null;
            if (last && e.group && last.group === e.group && last._action === (e.action || "exec") && last._value === (e.value || "")) {
                last.keys.push(root.parseChord(e.keys));
                continue;
            }
            binds.push({
                "name": e.name || "",
                "keys": [root.parseChord(e.keys)],
                "actions": [Object.assign({
                        "layouts": []
                    }, action)],
                "enabled": true,
                "release": e.release === true,
                "group": e.group || "",
                "_action": e.action || "exec",
                "_value": e.value || ""
            });
        }
        return {
            "binds": binds,
            "foreign": foreign
        };
    }

    function entriesFromBind(bind) {
        const out = [];
        const pair = KeybindActions.toStoreEntry((bind.actions || [])[0]);
        if (!pair)
            return out;
        const keys = (bind.keys || []).filter(k => String(k.key || "").trim() !== "");
        const group = keys.length > 1 ? (bind.group || ("oxta-" + Date.now().toString(36) + Math.floor(Math.random() * 1e6).toString(36))) : "";
        for (let k = 0; k < keys.length; k++) {
            const e = {
                "keys": root.chordOf(keys[k]),
                "action": pair.action,
                "value": pair.value
            };
            if (bind.release)
                e.release = true;
            if (bind.name)
                e.name = bind.name;
            if (group)
                e.group = group;
            out.push(e);
        }
        return out;
    }

    function plainBind(bind) {
        return {
            "name": bind.name || "",
            "keys": JSON.parse(JSON.stringify(bind.keys || [])),
            "actions": JSON.parse(JSON.stringify(bind.actions || [])),
            "enabled": bind.enabled !== false,
            "release": bind.release === true,
            "group": bind.group || ""
        };
    }

    function readParked() {
        const parked = RyokuUi.ShellSettings.get(root.parkedKey, []);
        if (!Array.isArray(parked))
            return [];
        return parked.map(b => Object.assign(root.plainBind(b), {
                "enabled": false
            }));
    }

    // Replace the whole custom list (upstream assigned adapter.custom the same
    // way): enabled binds go to desktop.keybinds, the rest are parked.
    function setCustom(list) {
        const plain = list.map(b => root.plainBind(b));
        root.custom = plain;
        const parked = plain.filter(b => !b.enabled);
        RyokuUi.ShellSettings.patch(root.parkedKey, parked.length > 0 ? parked : []);
        root._pendingCustom = plain.filter(b => b.enabled);
        if (!refreshProcess.running && !saveProcess.running)
            refreshProcess.running = true;
    }

    function writeStore(store) {
        const doc = (store && typeof store === "object") ? store : {};
        if (!doc.desktop || typeof doc.desktop !== "object")
            doc.desktop = {};
        const binds = root._pendingCustom || [];
        root._pendingCustom = null;
        let entries = [];
        for (let i = 0; i < binds.length; i++)
            entries = entries.concat(root.entriesFromBind(binds[i]));
        // Entries of an action this panel cannot show were read from the store
        // just now: keep them.
        const fresh = root.bindsFromEntries(Array.isArray(doc.desktop.keybinds) ? doc.desktop.keybinds : []);
        doc.desktop.keybinds = entries.concat(fresh.foreign);
        saveProcess.command = ["ryoku-hub", "desktop", "save", JSON.stringify(doc)];
        saveProcess.running = true;
    }

    // ---- catalogue shortcuts ----------------------------------------------
    function rebind(defaultChord, chosenChord) {
        rebindProcess.command = ["ryoku-hub", "desktop", "set-rebind", defaultChord, chosenChord || ""];
        rebindProcess.running = true;
    }

    function reload() {
        if (!catalogueProcess.running)
            catalogueProcess.running = true;
        if (!readProcess.running)
            readProcess.running = true;
    }

    property Process catalogueProcess: Process {
        command: ["ryoku-hub", "keybinds"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text);
                    root.categories = (parsed.categories || []).map(c => ({
                                "name": c.name || "",
                                "binds": (c.binds || []).filter(b => !String(b.id || "").startsWith("custom."))
                            })).filter(c => c.binds.length > 0);
                } catch (e) {
                    console.warn("CompositorKeybinds: unreadable shortcut catalogue:", e);
                }
                root._catalogueLoaded = true;
            }
        }
    }

    property Process readProcess: Process {
        command: ["ryoku-hub", "desktop", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const store = JSON.parse(text);
                    const desktop = store.desktop || {};
                    const read = root.bindsFromEntries(Array.isArray(desktop.keybinds) ? desktop.keybinds : []);
                    root._foreign = read.foreign;
                    root.custom = read.binds.map(b => root.plainBind(b)).concat(root.readParked());
                } catch (e) {
                    console.warn("CompositorKeybinds: unreadable desktop store:", e);
                }
                root._storeLoaded = true;
            }
        }
    }

    property Process refreshProcess: Process {
        command: ["ryoku-hub", "desktop", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                let store = null;
                try {
                    store = JSON.parse(text);
                } catch (e) {
                    console.warn("CompositorKeybinds: unreadable desktop store, not saving:", e);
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
                    console.warn("CompositorKeybinds: ryoku-hub desktop save:", text.trim());
            }
        }
        onExited: {
            if (root._pendingCustom !== null)
                refreshProcess.running = true;
            else if (!catalogueProcess.running)
                catalogueProcess.running = true;
        }
    }

    property Process rebindProcess: Process {
        command: []
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "")
                    console.warn("CompositorKeybinds: ryoku-hub desktop set-rebind:", text.trim());
            }
        }
        onExited: {
            if (!catalogueProcess.running)
                catalogueProcess.running = true;
        }
    }

    onActiveChanged: {
        if (root.active && !root.loaded)
            root.reload();
    }

    Component.onCompleted: {
        if (root.active && !root.loaded)
            root.reload();
    }
}
