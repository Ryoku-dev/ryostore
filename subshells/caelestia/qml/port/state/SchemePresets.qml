import QtQuick
import shell.services as Ryoku

// Upstream's `caelestia scheme list|get|set` over the item's presets (one per upstream
// scheme file). Applying one sets its colours and light or dark across the desktop.
QtObject {
    readonly property var schemes: {
        const provides = Ryoku.Shells.item("caelestia")?.provides ?? {};
        const palettes = {};
        for (const row of Array.from(provides.colorscheme ?? []))
            palettes[row.id] = row.data?.dark ?? row.data?.light ?? {};
        const hex = value => String(value ?? "").replace(/^#/, "");
        return Array.from(provides.preset ?? []).filter(row => typeof row.data?.system?.colorscheme === "string").map(row => {
            const [name, ...flavour] = String(row.name ?? row.id).split(" ");
            const roles = palettes[row.data.system.colorscheme] ?? {};
            return {
                id: String(row.id),
                name,
                flavour: flavour.join(" ") || (row.data.system.mode === "light" ? "Light" : "Dark"),
                colours: {
                    surface: hex(roles.mSurface),
                    primary: hex(roles.mPrimary),
                    outline: hex(roles.mOutline)
                }
            };
        });
    }
    readonly property string current: {
        const applied = Ryoku.Shells.index?.lookApplied;
        const scheme = applied?.item === "caelestia" ? schemes.find(s => s.id === applied.preset) : null;
        return scheme ? `${scheme.name} ${scheme.flavour}` : "";
    }
}
