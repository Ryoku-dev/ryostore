import QtQuick
import Quickshell
import shell.services as Ryoku

// Upstream's scheme.json, made from Ryoku's colours: read text() on every loaded().
// Upstream draws cards by fill alone, so where Ryoku's palette gives a container the
// same tone as the surface, the container takes Material's step away from it instead.
Scope {
    id: root

    readonly property string json: {
        const t = Ryoku.Theme;
        const roles = ["surface", "surfaceVariant", "surfaceContainerLowest", "surfaceContainerLow", "surfaceContainer", "surfaceContainerHigh", "surfaceContainerHighest", "inverseSurface", "inverseOnSurface", "surfaceTint", "primary", "primaryContainer", "secondary", "secondaryContainer", "tertiary", "tertiaryContainer", "error", "errorContainer", "outline", "outlineVariant", "onSurface", "onSurfaceVariant", "onPrimary", "onPrimaryContainer", "onSecondary", "onSecondaryContainer", "onTertiary", "onTertiaryContainer", "onError", "onErrorContainer", "shadow", "scrim"];
        const colours = {};
        roles.forEach(r => colours[r] = t[r]);
        const light = t.surface.hslLightness > 0.5;
        const tone = amount => Ryoku.Theme.blend(Qt.alpha(colours.onSurface, amount), t.surface);

        const steps = {
            surfaceContainerLow: 0.03,
            surfaceContainer: 0.05,
            surfaceContainerHigh: 0.09,
            surfaceContainerHighest: 0.13
        };
        for (const [role, amount] of Object.entries(steps))
            if (Math.abs(colours[role].hslLightness - t.surface.hslLightness) < amount * 0.8)
                colours[role] = tone(amount);
        if (t.contrastRatio(colours.secondaryContainer, colours.surfaceContainer) < 1.15)
            colours.secondaryContainer = tone(0.18);
        // Upstream writes the primary container on the secondary colour and back.
        if (t.contrastRatio(colours.primaryContainer, colours.secondary) < 3) {
            colours.primaryContainer = t.blend(Qt.alpha(colours.primary, 0.3), t.surface);
            colours.onPrimaryContainer = t.inkOn(colours.primaryContainer, colours.primary, 4.5);
        }
        colours.onSurfaceVariant = t.inkOn(colours.surfaceContainerHigh, colours.onSurfaceVariant, 4.5);
        colours.onSecondaryContainer = t.inkOn(colours.secondaryContainer, colours.onSecondaryContainer, 4.5);
        colours.outline = t.inkOn(colours.surfaceContainer, colours.outline, 3);

        colours.background = colours.surface;
        colours.onBackground = colours.onSurface;
        colours.surfaceDim = light ? colours.surfaceContainerHighest : colours.surface;
        colours.surfaceBright = light ? colours.surface : colours.surfaceContainerHighest;
        colours.success = t.role("success", light ? "#4f6354" : "#b5ccba");
        for (const name of ["primary", "secondary", "tertiary"]) {
            colours[`${name}Fixed`] = colours[`${name}Container`];
            colours[`${name}FixedDim`] = colours[name];
        }
        for (const name in colours)
            colours[name] = String(Qt.alpha(colours[name], 1)).slice(1);
        return JSON.stringify({
            name: "ryoku",
            flavour: "default",
            mode: light ? "light" : "dark",
            colours
        });
    }

    signal loaded

    function text(): string {
        return json;
    }

    onJsonChanged: loaded()
    Component.onCompleted: loaded()
}
