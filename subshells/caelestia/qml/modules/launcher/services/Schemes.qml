pragma Singleton

import ".."
import QtQuick
import Quickshell
import Quickshell.Io
import "../../../config"
import "../../../utils"
import shell.services as Ryoku

Searcher {
    id: root

    // Ryoku: the schemes are the item's store presets (caelestia-<scheme>, derived from
    // caelestia's own scheme files), as Ryoku's shells index lists them, each with its
    // colour scheme's roles. Choosing one runs `ryoku-shell shells apply caelestia <preset>`:
    // the scheme's colours and light or dark across the desktop, keeping the person's own
    // look for Restore my previous look. The current scheme is the one Ryoku applied last.
    readonly property var presetSchemes: {
        const record = Ryoku.Shells.item("caelestia");
        const provides = record && record.provides ? record.provides : ({});
        const palettes = ({});
        for (const row of Array.from(provides.colorscheme ?? [])) {
            const data = row && row.data ? row.data : null;
            if (data && typeof row.id === "string")
                palettes[row.id] = data.dark ?? data.light ?? ({});
        }
        const hex = value => String(value ?? "").replace(/^#/, "");
        return Array.from(provides.preset ?? []).filter(row => typeof row?.data?.system?.colorscheme === "string").map(row => {
            const words = String(row.name ?? row.id).split(" ");
            const roles = palettes[row.data.system.colorscheme] ?? ({});
            return {
                id: String(row.id),
                name: words[0],
                flavour: words.length > 1 ? words.slice(1).join(" ") : (row.data.system.mode === "light" ? "Light" : "Dark"),
                colours: { surface: hex(roles.mSurface), primary: hex(roles.mPrimary), outline: hex(roles.mOutline) }
            };
        });
    }
    readonly property string currentScheme: {
        const applied = Ryoku.Shells.index ? Ryoku.Shells.index.lookApplied : null;
        const scheme = applied && applied.item === "caelestia" ? root.presetSchemes.find(entry => entry.id === applied.preset) : null;
        return scheme ? `${scheme.name} ${scheme.flavour}` : "";
    }
    property string currentVariant

    function transformSearch(search: string): string {
        return search.slice(`${GlobalConfig.launcher.actionPrefix}scheme `.length);
    }

    function selector(item: var): string {
        return `${item.name} ${item.flavour}`;
    }

    // The list follows Ryoku's shells index as it changes.
    function reload(): void {
    }

    list: schemes.instances
    useFuzzy: GlobalConfig.launcher.useFuzzy.schemes
    keys: ["name", "flavour"]
    weights: [0.9, 0.1]

    Variants {
        id: schemes

        model: root.presetSchemes

        Scheme {}
    }

    component Scheme: QtObject {
        required property var modelData
        readonly property string id: modelData.id
        readonly property string name: modelData.name
        readonly property string flavour: modelData.flavour
        readonly property var colours: modelData.colours

        function onClicked(list: AppList): void {
            list.screenState.launcher = false;
            Quickshell.execDetached(["ryoku-shell", "shells", "apply", "caelestia", id]);
        }
    }
}
