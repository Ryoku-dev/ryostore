pragma Singleton

import QtQuick
import Quickshell
import shell.services as Host

// The host theme daemon already applies the palette to shell.services Theme,
// so there is nothing to load here. Imi's themes are its store presets, one
// per theme file in assets/themes, as Ryoku's shells index lists them:
// choosing one runs `ryoku-shell shells apply imi <preset>`, which changes the
// colours and light or dark across the desktop and keeps the user's own look
// for "Restore my previous look". Light or dark follows the applied theme into
// its preset in that mode; with no imi theme applied (or one without that
// mode) it is Ryoku's palette mode. Ryoku or wallpaper colours and the scheme
// variant stay Ryoku's, in Settings › Appearance › Style.
Singleton {
    id: root

    readonly property string itemId: "imi"
    readonly property var record: Host.Shells.item(root.itemId)

    // { id, name, mode, colorscheme } for each theme preset of the item
    readonly property var themes: {
        const rows = root.record && root.record.provides && Array.isArray(root.record.provides.preset) ? root.record.provides.preset : [];
        const out = [];
        for (const row of rows) {
            const system = row && row.data && row.data.system ? row.data.system : null;
            if (!system || typeof system.colorscheme !== "string" || typeof row.id !== "string" || typeof row.name !== "string")
                continue;
            out.push({ id: row.id, name: row.name, mode: system.mode === "light" ? "light" : "dark", colorscheme: system.colorscheme });
        }
        return out;
    }

    // Each colour scheme's roles in its one mode, by id, for the theme swatches
    readonly property var palettes: {
        const rows = root.record && root.record.provides && Array.isArray(root.record.provides.colorscheme) ? root.record.provides.colorscheme : [];
        const out = {};
        for (const row of rows) {
            const data = row && row.data ? row.data : null;
            const roles = data ? (data.dark ?? data.light ?? null) : null;
            if (roles && typeof row.id === "string")
                out[row.id] = roles;
        }
        return out;
    }

    // The theme Ryoku applied last, while it keeps the user's own look
    readonly property string appliedId: {
        const applied = Host.Shells.index ? Host.Shells.index.lookApplied : null;
        return applied && applied.item === root.itemId && typeof applied.preset === "string" ? applied.preset : "";
    }
    readonly property var applied: root.themes.find(t => t.id === root.appliedId) ?? null
    readonly property bool restorable: Host.Shells.index ? Host.Shells.index.lookRestore === true : false

    function apply(id) {
        if (!root.themes.some(t => t.id === id))
            return;
        Quickshell.execDetached(["ryoku-shell", "shells", "apply", root.itemId, id]);
    }

    // The same theme in the other mode: "Angel" and "Angel Light"
    function sibling(theme, dark) {
        if (theme === null)
            return null;
        if ((theme.mode === "dark") === dark)
            return theme;
        const base = theme.name.replace(/ Light$/, "");
        return root.themes.find(t => t.name === (dark ? base : base + " Light")) ?? null;
    }

    function setDarkMode(dark) {
        const theme = root.sibling(root.applied, dark);
        if (theme !== null) {
            if (theme.id !== root.appliedId)
                root.apply(theme.id);
            return;
        }
        Quickshell.execDetached(["ryoku-hub", "desktop", "matugen", "set", JSON.stringify({ "mode": dark ? "dark" : "light" })]);
    }

    function toggleDarkMode() {
        root.setDarkMode(!(Host.Theme.dark ?? true));
    }

    function restore() {
        Quickshell.execDetached(["ryostore", "internal", "look-restore"]);
    }

    function openStyleSettings() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"]);
    }
}
