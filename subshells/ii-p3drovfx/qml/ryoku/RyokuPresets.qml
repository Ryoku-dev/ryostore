pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services as R
import ".."
import "../modules/common"

// Ryoku adapter: ii's themes are this item's store presets. Upstream copied a
// theme file over colors.json; here each theme (defaults/themes/<stem>.json)
// is a preset Ryoku derived from that same file, listed in Ryoku's shells
// index. Choosing one goes through scripts/presets.sh (`load <name>`), which
// lists them beside the user's own presets, keeps the step for its revert and
// runs `ryoku-shell shells apply ii-p3drovfx <preset>`: its colours and light or
// dark across the desktop. The theme in use is the one Ryoku recorded last.
// Light and dark go through scripts/colors/switchwall.sh, which picks the
// applied theme's preset in the other mode.
Singleton {
    id: root

    readonly property string itemId: "ii-p3drovfx"

    // { id, name, description, mode, colorscheme } for each preset the item brings
    readonly property var presets: {
        const index = R.Shells.index;
        const items = index && Array.isArray(index.items) ? index.items : [];
        const record = items.find(item => item && item.id === root.itemId);
        const rows = record && record.provides && Array.isArray(record.provides.preset) ? record.provides.preset : [];
        return rows.filter(row => row && typeof row.id === "string" && row.id !== "" && typeof row.name === "string")
            .map(row => {
                const system = row.data && row.data.system ? row.data.system : {};
                return {
                    id: row.id,
                    name: row.name,
                    description: row.description ?? "",
                    mode: typeof system.mode === "string" ? system.mode : "",
                    colorscheme: typeof system.colorscheme === "string" ? system.colorscheme : ""
                };
            });
    }
    // The theme presets, without the item's own default
    readonly property var themes: root.presets.filter(p => p.colorscheme !== "")

    // The preset Ryoku applied last, while it keeps the user's own look
    readonly property string appliedId: {
        const applied = R.Shells.index ? R.Shells.index.lookApplied : null;
        return applied && applied.item === root.itemId && typeof applied.preset === "string" ? applied.preset : "";
    }
    readonly property var applied: root.byId(root.appliedId)

    function byId(id) {
        return root.presets.find(p => p.id === id) ?? null;
    }

    function byName(name) {
        return root.presets.find(p => p.name === name) ?? null;
    }

    // ii's theme file stem (angel_light) as the preset name Ryoku derived from it (Angel Light)
    function titleOf(stem) {
        return String(stem).replace(/-/g, "_").split("_").filter(part => part !== "")
            .map(part => part.charAt(0).toUpperCase() + part.slice(1)).join(" ");
    }

    function forTheme(stem) {
        return root.byName(root.titleOf(stem));
    }

    // Whether the preset in use is the one derived from this theme stem
    function appliedTheme(stem) {
        return root.applied !== null && root.applied.name === root.titleOf(stem);
    }

    function apply(id) {
        const preset = root.byId(id);
        if (preset === null)
            return false;
        Quickshell.execDetached([`${Directories.scriptPath}/presets.sh`, "load", preset.name]);
        return true;
    }

    function applyTheme(stem) {
        const preset = root.forTheme(stem);
        return preset !== null && root.apply(preset.id);
    }

    // Ryoku Settings, leaving Edit Mode first: ii's own settings window is not part of the port.
    function openFromEditMode(page) {
        GlobalStates.closeEditMode();
        Quickshell.execDetached(["ryoku-shell", "hub", "open", page]);
    }
}
