pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtQml
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../../config"

// Ryoku adapter for Ambxst's PresetsService, the model behind the bar's magic
// wand (PresetsTab). Upstream scanned assets/presets and ~/.config/ambxst/presets
// and loaded one by copying its JSON files over the config with sh.
//
// The official presets are the item's ported ones, as Ryoku's shells index lists
// them (derived from upstream's assets/presets), each with its author from that
// upstream folder's info.json. Loading one runs `ryoku-shell shells apply oxta
// <id>`, the same apply as Hub's: the parts and settings, then windows, fonts and
// light or dark, keeping the user's own look for "Restore my previous look".
//
// The user's own presets work as upstream's: save, update, rename and delete, each
// holding the config domains the user picked (upstream's per-domain JSON files,
// less system, ai, prefix and weather). They live in 0xta's state file instead of
// ~/.config/ambxst/presets, and loading one writes its values back through Config,
// which stores them in shell.json under oxta.* like any change in Settings.
Singleton {
    id: root

    readonly property string itemId: "oxta"

    // upstream's preset folders; they keep the Ambxst name the port shows as 0xta
    readonly property string presetsDir: decodeURIComponent(Qt.resolvedUrl("../../../data/source/presets").toString().replace("file://", ""))

    // Upstream never copies these into a preset.
    readonly property var excludedDomains: ["system", "ai", "prefix", "weather"]

    // the item's presets in Ryoku's shells index: { id, name, data, ... }
    readonly property var rows: {
        const record = Ryoku.Shells.item(root.itemId);
        const provided = record && record.provides && Array.isArray(record.provides.preset) ? record.provides.preset : [];
        return provided.filter(row => row && typeof row.id === "string" && row.id !== "" && typeof row.name === "string" && row.name !== "");
    }

    // author and authorUrl of each preset (info.json), by preset name
    property var infos: ({})

    // the user's presets: [{ name, configFiles: ["bar.js", ...], data: { bar: {...} } }]
    readonly property var userPresets: {
        const stored = StateService.get("userPresets", []);
        return Array.isArray(stored) ? stored.filter(p => p && typeof p.name === "string" && p.name !== "") : [];
    }

    // Available presets, in upstream's shape
    readonly property var presets: {
        const list = root.rows.map(row => {
            const info = root.infos[row.name] || {};
            return {
                id: row.id,
                name: row.name,
                path: root.sourceDir(row.name),
                isOfficial: true,
                configFiles: ["bar.js", "dock.js", "compositor.js", "lockscreen.js", "notch.js", "overview.js", "performance.js", "theme.js", "workspaces.js"],
                author: typeof info.author === "string" && info.author !== "" ? info.author : "Unknown",
                authorUrl: typeof info.authorUrl === "string" ? info.authorUrl : ""
            };
        }).concat(root.userPresets.map(preset => ({
                id: "",
                name: preset.name,
                path: "",
                isOfficial: false,
                configFiles: Array.isArray(preset.configFiles) ? preset.configFiles : [],
                author: "User",
                authorUrl: ""
            })));
        // Sort: Official first (alphabetical), then Custom (alphabetical)
        list.sort((a, b) => {
            if (a.isOfficial && !b.isOfficial) return -1;
            if (!a.isOfficial && b.isOfficial) return 1;
            return a.name.localeCompare(b.name);
        });
        return list;
    }
    onPresetsChanged: root.presetsUpdated()

    // A user preset loaded last, or else the official one Ryoku applied last while
    // it keeps the user's own look.
    readonly property string activePreset: {
        const user = StateService.get("activeUserPreset", "");
        if (typeof user === "string" && user !== "" && root.userPresets.some(p => p.name === user))
            return user;
        const applied = Ryoku.Shells.index ? Ryoku.Shells.index.lookApplied : null;
        if (!applied || applied.item !== root.itemId)
            return "";
        const preset = root.presets.find(p => p.isOfficial && p.id === applied.preset);
        return preset ? preset.name : "";
    }

    // Current preset being applied
    property string currentPreset: ""

    // Signal when presets change
    signal presetsUpdated()

    // "0xta Default" is upstream's "Ambxst Default"
    function sourceDir(name) {
        return root.presetsDir + "/" + name.replace(/^0xta /, "Ambxst ");
    }

    function isOfficialName(name) {
        return root.presets.some(p => p.name === name && p.isOfficial);
    }

    function notify(summary, body, critical) {
        const message = {summary: summary, body: body, appName: "Presets"};
        if (critical)
            message.urgency = "critical";
        Notifications.notifyInternal(message);
    }

    // The config domains a preset may carry, from upstream's file names.
    function domainsOf(configFiles) {
        const out = [];
        for (const file of configFiles || []) {
            const domain = String(file).replace(/\.js(on)?$/, "");
            if (root.excludedDomains.includes(domain) || out.includes(domain))
                continue;
            if (Config.defaults[domain] === undefined)
                continue;
            out.push(domain);
        }
        return out;
    }

    function snapshotObject(target, defaults) {
        const out = {};
        for (const key in defaults) {
            const fallback = defaults[key];
            const value = target[key];
            if (fallback !== null && typeof fallback === "object" && !Array.isArray(fallback) && Object.keys(fallback).length)
                out[key] = root.snapshotObject(value, fallback);
            else
                out[key] = value !== null && typeof value === "object" ? JSON.parse(JSON.stringify(value)) : value;
        }
        return out;
    }

    function snapshot(configFiles) {
        const data = {};
        for (const domain of root.domainsOf(configFiles))
            data[domain] = root.snapshotObject(Config[domain], Config.defaultsFor(domain));
        return data;
    }

    function applyObject(target, values, defaults) {
        for (const key in defaults) {
            if (values[key] === undefined)
                continue;
            const fallback = defaults[key];
            if (fallback !== null && typeof fallback === "object" && !Array.isArray(fallback) && Object.keys(fallback).length) {
                if (values[key] && typeof values[key] === "object")
                    root.applyObject(target[key], values[key], fallback);
                continue;
            }
            if (!Config.same(target[key], values[key]))
                target[key] = values[key];
        }
    }

    function storeUserPresets(list) {
        StateService.set("userPresets", list);
    }

    // Load a preset by name
    function loadPreset(presetName: string) {
        if (presetName === "") {
            console.warn("Cannot load empty preset name")
            return
        }
        if (applyProcess.running) {
            console.warn("A preset is still being applied:", root.currentPreset)
            return
        }

        const preset = presets.find(p => p.name === presetName)
        if (!preset) {
            console.warn("Preset not found in list:", presetName)
            return
        }

        console.log("Loading preset:", presetName)
        currentPreset = presetName
        if (!preset.isOfficial) {
            const stored = root.userPresets.find(p => p.name === presetName);
            const data = stored && stored.data ? stored.data : {};
            for (const domain of root.domainsOf(Object.keys(data)))
                root.applyObject(Config[domain], data[domain], Config.defaultsFor(domain));
            StateService.set("activeUserPreset", presetName);
            root.notify("Preset Loaded", `Preset "${presetName}" loaded successfully.`, false);
            currentPreset = "";
            return;
        }
        applyProcess.command = ["ryoku-shell", "shells", "apply", root.itemId, preset.id]
        applyProcess.running = true
    }

    // Save current config as preset
    function savePreset(presetName: string, configFiles: var) {
        if (presetName === "") {
            console.warn("Cannot save preset with empty name")
            return
        }
        if (isOfficialName(presetName)) {
            console.warn("Cannot create preset with official name:", presetName)
            root.notify("Error", `Cannot use reserved official name "${presetName}".`, true);
            return
        }
        const domains = root.domainsOf(configFiles);
        if (domains.length === 0) {
            console.warn("No config files selected for preset")
            return
        }

        console.log("Saving preset:", presetName, "with files:", configFiles)
        const list = root.userPresets.filter(p => p.name !== presetName);
        list.push({
            name: presetName,
            configFiles: domains.map(d => d + ".js"),
            data: root.snapshot(domains.map(d => d + ".js"))
        });
        root.storeUserPresets(list);
        StateService.set("activeUserPreset", presetName);
        root.notify("Preset Saved", `Preset "${presetName}" saved successfully.`, false);
    }

    // Rename a preset
    function renamePreset(oldName: string, newName: string) {
        if (oldName === "" || newName === "" || oldName === newName) {
            console.warn("Invalid rename parameters")
            return
        }
        const preset = presets.find(p => p.name === oldName)
        if (preset && preset.isOfficial) {
            console.warn("Cannot rename official preset")
            return
        }
        if (isOfficialName(newName)) {
            console.warn("Cannot rename to official name")
            root.notify("Error", `Cannot rename to reserved official name "${newName}".`, true);
            return
        }
        if (root.userPresets.some(p => p.name === newName)) {
            root.notify("Error", `A preset named "${newName}" already exists.`, true);
            return
        }

        console.log("Renaming preset:", oldName, "to:", newName)
        root.storeUserPresets(root.userPresets.map(p => p.name === oldName ? Object.assign({}, p, {name: newName}) : p));
        if (StateService.get("activeUserPreset", "") === oldName)
            StateService.set("activeUserPreset", newName);
        root.notify("Preset Renamed", `Preset renamed to "${newName}".`, false);
    }

    // Update a preset with current config files
    function updatePreset(presetName: string, configFiles: var) {
        if (presetName === "" || configFiles.length === 0) {
            console.warn("Invalid update parameters")
            return
        }
        const preset = presets.find(p => p.name === presetName)
        if (preset && preset.isOfficial) {
            console.log("Updating official preset - creating custom copy")
            savePreset(presetName + " (Custom)", configFiles)
            return
        }

        console.log("Updating preset:", presetName, "with files:", configFiles)
        const domains = root.domainsOf(configFiles);
        root.storeUserPresets(root.userPresets.map(p => p.name === presetName ? {
                name: presetName,
                configFiles: domains.map(d => d + ".js"),
                data: root.snapshot(domains.map(d => d + ".js"))
            } : p));
        root.notify("Preset Updated", `Preset "${presetName}" updated successfully.`, false);
    }

    // Delete a preset
    function deletePreset(presetName: string) {
        if (presetName === "") {
            console.warn("Cannot delete preset with empty name")
            return
        }
        const preset = presets.find(p => p.name === presetName)
        if (preset && preset.isOfficial) {
            console.warn("Cannot delete official preset")
            return
        }

        console.log("Deleting preset:", presetName)
        root.storeUserPresets(root.userPresets.filter(p => p.name !== presetName));
        if (StateService.get("activeUserPreset", "") === presetName)
            StateService.set("activeUserPreset", "");
        root.notify("Preset Deleted", `Preset "${presetName}" deleted.`, false);
    }

    // Load process
    Process {
        id: applyProcess
        running: false

        stderr: StdioCollector {
            id: applyErrors
        }

        onExited: function(exitCode) {
            if (exitCode === 0) {
                StateService.set("activeUserPreset", "");
                console.log("Preset loaded successfully:", root.currentPreset)
                root.notify("Preset Loaded", `Preset "${root.currentPreset}" loaded successfully.`, false)
            } else {
                const reason = applyErrors.text.trim()
                console.warn("Failed to load preset:", root.currentPreset, reason)
                root.notify("Error", `Failed to load preset "${root.currentPreset}".` + (reason !== "" ? "\n" + reason : ""), true)
            }
            root.currentPreset = ""
        }
    }

    // Preset metadata (upstream read every info.json with grep)
    Instantiator {
        model: root.rows.map(row => row.name)
        delegate: FileView {
            required property string modelData
            path: root.sourceDir(modelData) + "/info.json"
            printErrors: false
            onLoaded: {
                try {
                    const next = Object.assign({}, root.infos);
                    next[modelData] = JSON.parse(text());
                    root.infos = next;
                } catch (e) {
                    console.warn("Failed to parse metadata for preset:", modelData, e);
                }
            }
        }
    }

    // PresetsTab calls this when it opens; the index is read by Ryoku.Shells and
    // the user's presets by StateService.
    function initialize() {
    }
}
