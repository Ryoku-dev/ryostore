.pragma library

// Ryoku: Ambxst's action catalogue for custom binds, narrowed to what Ryoku's
// desktop store can carry. A custom bind is a desktop.keybinds entry
// { keys, action, value }, and every compositor provider honours exactly four
// actions there: exec (value = command), close, fullscreen and togglefloating.
// Upstream's catalogue entries that run a command keep their command through
// exec; the rest are left out (see the item's integration notes):
// - ambxst.* opened Ambxst's own surfaces: those are Ryoku's shortcuts, listed
//   and rebound from the catalogue rows in BindsPanel instead;
// - window focus/move/drag/resize, maximize, fake fullscreen, workspace,
//   special workspace, scrolling and monocle dispatchers have no store action;
// - the "locked" (l) and "repeat" (e) bind flags have no store field, so the
//   locked-only variants (play/pause, stop, lock, display on/off) are gone and
//   volume steps fire once per press;
// - brightness wrote to Ambxst's IPC pipe, the calculator was a placeholder
//   notification and display on/off ran axctl: nothing on Ryoku answers them;
// - the free-form legacy dispatcher has no store action.

function clone(obj) {
    return JSON.parse(JSON.stringify(obj || {}));
}

var ACTION_CATALOG = [
    { id: "window.close", label: "Close Window", category: "Window", dispatcher: "killactive", argument: "", store: "close" },
    { id: "window.toggle-float", label: "Toggle Floating", category: "Window", dispatcher: "togglefloating", argument: "", store: "togglefloating" },
    { id: "window.fullscreen", label: "Toggle Fullscreen", category: "Window", dispatcher: "fullscreen", argument: "", store: "fullscreen" },

    { id: "media.play-pause", label: "Play/Pause", category: "Media", dispatcher: "exec", argument: "playerctl play-pause", store: "exec" },
    { id: "media.prev", label: "Previous Track", category: "Media", dispatcher: "exec", argument: "playerctl previous", store: "exec" },
    { id: "media.next", label: "Next Track", category: "Media", dispatcher: "exec", argument: "playerctl next", store: "exec" },

    { id: "audio.volume-up", label: "Volume Up", category: "Audio", dispatcher: "exec", argument: "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 10%+", store: "exec" },
    { id: "audio.volume-down", label: "Volume Down", category: "Audio", dispatcher: "exec", argument: "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 10%-", store: "exec" },
    { id: "audio.mute-toggle", label: "Mute Audio", category: "Audio", dispatcher: "exec", argument: "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", store: "exec" },

    { id: "system.lock", label: "Lock Session", category: "System", dispatcher: "exec", argument: "loginctl lock-session", store: "exec" },

    { id: "command.run", label: "Run Command", category: "Custom", dispatcher: "exec", store: "exec", args: [{ key: "command", label: "Command", placeholder: "command to run", defaultValue: "" }], argumentBuilder: function (args) {
        return String(args.command || "").trim();
    } }
];

var ACTION_INDEX = {};
for (var i = 0; i < ACTION_CATALOG.length; i++) {
    ACTION_INDEX[ACTION_CATALOG[i].id] = ACTION_CATALOG[i];
}

function getActionById(id) {
    return ACTION_INDEX[id] || null;
}

function getActionOptions() {
    return ACTION_CATALOG.filter(a => !a.hidden).map(a => ({
        id: a.id,
        label: a.label,
        category: a.category
    }));
}

function getActionFields(actionId) {
    const action = getActionById(actionId);
    if (!action || !action.args) return [];
    return action.args.map(field => ({
        key: field.key,
        label: field.label,
        placeholder: field.placeholder || "",
        defaultValue: field.defaultValue !== undefined ? field.defaultValue : ""
    }));
}

function defaultArgs(actionId) {
    const fields = getActionFields(actionId);
    let args = {};
    for (var i = 0; i < fields.length; i++) {
        args[fields[i].key] = fields[i].defaultValue;
    }
    return args;
}

function resolveAction(action) {
    if (!action) return null;
    if (action.dispatcher) {
        return {
            dispatcher: action.dispatcher || "",
            argument: action.argument || "",
            flags: action.flags || ""
        };
    }
    const entry = getActionById(action.id);
    if (!entry) return null;

    let argument = entry.argument || "";
    if (entry.argumentBuilder) {
        argument = entry.argumentBuilder(action.args || {});
    }

    return {
        dispatcher: entry.dispatcher || "",
        argument: argument || "",
        flags: entry.flags || ""
    };
}

function describeAction(action) {
    if (!action) return "";
    const entry = getActionById(action.id);
    if (!entry) return "";
    const fields = getActionFields(action.id);
    if (fields.length === 0) {
        return entry.label;
    }
    const args = action.args || {};
    const details = fields.map(f => args[f.key]).filter(v => v !== undefined && v !== "").join(" ");
    return details ? entry.label + " · " + details : entry.label;
}

function ensureAction(action) {
    if (!action) return null;
    if (action.id && getActionById(action.id)) {
        const fixed = clone(action);
        if (!fixed.args) {
            fixed.args = defaultArgs(fixed.id);
        }
        return fixed;
    }
    if (action.dispatcher) {
        return actionFromLegacy(action.dispatcher, action.argument || "", action.flags || "");
    }
    return { id: "command.run", args: defaultArgs("command.run") };
}

function actionFromLegacy(dispatcher, argument, flags) {
    const arg = String(argument || "").trim();
    if (dispatcher === "killactive") return { id: "window.close", args: {} };
    if (dispatcher === "togglefloating") return { id: "window.toggle-float", args: {} };
    if (dispatcher === "fullscreen") return { id: "window.fullscreen", args: {} };
    for (var i = 0; i < ACTION_CATALOG.length; i++) {
        const entry = ACTION_CATALOG[i];
        if (entry.dispatcher === "exec" && entry.argument && entry.argument === arg) {
            return { id: entry.id, args: {} };
        }
    }
    return { id: "command.run", args: { command: arg } };
}

// Ryoku: a catalogue action as the desktop store's { action, value } pair, or
// null when it has no command to run.
function toStoreEntry(action) {
    const resolved = resolveAction(action);
    const entry = action ? getActionById(action.id) : null;
    if (!resolved || !entry || !entry.store) return null;
    if (entry.store === "exec") {
        return resolved.argument ? { action: "exec", value: resolved.argument } : null;
    }
    return { action: entry.store, value: "" };
}

// Ryoku: a desktop store entry's { action, value } as a catalogue action; null
// for an action no provider runs from a shortcut.
function fromStoreEntry(entry) {
    const kind = (entry && entry.action) || "exec";
    if (kind === "exec") return actionFromLegacy("exec", entry.value || "", "");
    if (kind === "close") return { id: "window.close", args: {} };
    if (kind === "fullscreen") return { id: "window.fullscreen", args: {} };
    if (kind === "togglefloating") return { id: "window.toggle-float", args: {} };
    return null;
}
