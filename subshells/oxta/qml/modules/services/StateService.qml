pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Ryoku adapter for Ambxst's StateService: the same get/set/save/load API and
 * signals, kept in the item's own state file instead of the ambxst daemon's
 * states.json. Only 0xta reads or writes it.
 */
Singleton {
    id: root

    property string stateFile: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku/oxta-states.json"
    property var state: ({})
    property bool initialized: false

    signal stateLoaded()

    // Reactive copy of the hidden systray icons, as upstream.
    property var systrayHidden: []

    onInitializedChanged: {
        if (!initialized)
            return;
        const stored = get("systrayHidden", null);
        systrayHidden = Array.isArray(stored) ? stored : [];
    }

    onSystrayHiddenChanged: {
        if (initialized)
            set("systrayHidden", systrayHidden);
    }

    function get(key, defaultValue) {
        if (key === undefined || key === null) return defaultValue;
        if (root.state[key] !== undefined) {
            return root.state[key];
        }
        return defaultValue;
    }

    function set(key, value) {
        if (!root.initialized) {
            console.warn("StateService: Attempted to set state before initialization");
            return;
        }
        const next = Object.assign({}, root.state);
        next[key] = value;
        root.state = next;
        saveLater.restart();
    }

    function save() {
        if (!root.initialized) return;
        file.setText(JSON.stringify(root.state, null, 2));
    }

    function load() {
        file.reload();
    }

    function clear() {
        root.state = {};
        save();
    }

    // Coalesce bursts of set() into one atomic write.
    Timer {
        id: saveLater
        interval: 200
        onTriggered: root.save()
    }

    FileView {
        id: file
        path: root.stateFile
        atomicWrites: true
        printErrors: false
        onLoaded: {
            try {
                const parsed = JSON.parse(text() || "{}");
                root.state = parsed && typeof parsed === "object" ? parsed : {};
            } catch (e) {
                console.warn("StateService: invalid " + root.stateFile + ": " + e);
                root.state = {};
            }
            root.markLoaded();
        }
        onLoadFailed: {
            root.state = {};
            root.markLoaded();
        }
    }

    function markLoaded() {
        if (!root.initialized) {
            root.initialized = true;
            root.stateLoaded();
        }
    }
}
