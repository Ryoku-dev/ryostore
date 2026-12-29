pragma Singleton

import QtQuick
import Quickshell

// The colours of the Terminal star and of the workspace in front, by look:
//   auto    gold, or the metal of the colours picked or of the wallpaper
//   gold    the game's Terminal star: a white-hot core, gold arms, amber tips
//   ice     white to pale cyan to glacier blue
//   silver  white and cool grey, like moonlight
//   accent  the theme's colour (the wallpaper's, when the theme follows it)
//   aurora  hues that drift slowly between teal, violet and rose
// Each look gives: core (the middle of the star), mid, deep, edge (the
// tips), ring (rings and dots) and glow (the halo), all as colours (not
// strings, so Theme.alpha can take them).
Singleton {
    id: root

    function c(hex) {
        return Qt.darker(hex, 1.0);
    }

    // Gold, ice and silver are what they say in any colours.
    readonly property var looks: ["auto", "gold", "ice", "silver", "accent", "aurora"]

    function of(look) {
        switch (look) {
        case "ice":
            return {
                core: root.c("#FFFFFF"),
                mid: root.c("#D4F4FF"),
                deep: root.c("#8CCBF0"),
                edge: root.c("#4E95CC"),
                ring: root.c("#A8D9F2"),
                glow: root.c("#8CD2FF")
            };
        case "silver":
            return {
                core: root.c("#FFFFFF"),
                mid: root.c("#EEF1F6"),
                deep: root.c("#BFC7D4"),
                edge: root.c("#8C96AA"),
                ring: root.c("#CDD3DE"),
                glow: root.c("#DCE6FF")
            };
        case "accent":
            {
                const a = Theme.accent;
                return {
                    core: root.c("#FFFFFF"),
                    mid: Qt.lighter(a, 1.45),
                    deep: Qt.lighter(a, 1.08),
                    edge: Qt.darker(a, 1.2),
                    ring: Qt.lighter(a, 1.2),
                    glow: root.c(a)
                };
            }
        case "aurora":
            return root.aurora(0);
        case "gold":
            return {
                core: root.c("#FFFBEA"),
                mid: root.c("#FFE08F"),
                deep: root.c("#F2B845"),
                edge: root.c("#C98A22"),
                ring: root.c("#E9D08F"),
                glow: root.c("#FFCF5C")
            };
        default:
            return {
                core: Theme.asMetal("#FFFBEA"),
                mid: Theme.asMetal("#FFE08F"),
                deep: Theme.asMetal("#F2B845"),
                edge: Theme.asMetal("#C98A22"),
                ring: Theme.asMetal("#E9D08F"),
                glow: Theme.asMetal("#FFCF5C")
            };
        }
    }

    // The aurora at time t (seconds): one turn of the hues in 24 s.
    function aurora(t) {
        const h = (0.47 + t / 24) % 1;            // starts on teal
        const h2 = (h + 0.16) % 1;
        return {
            core: root.c("#FFFFFF"),
            mid: Qt.hsla(h, 0.85, 0.82, 1),
            deep: Qt.hsla((h + 0.08) % 1, 0.8, 0.68, 1),
            edge: Qt.hsla(h2, 0.75, 0.55, 1),
            ring: Qt.hsla(h, 0.6, 0.78, 1),
            glow: Qt.hsla(h2, 0.9, 0.62, 1)
        };
    }
}
