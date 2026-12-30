pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku: HakuSpace's accents (config/UiCatalog.js accentPresets) are its themes,
// the store presets hakuspace-<accent> and hakuspace-<accent>-light. The Theme
// tab and the action layer's accent page apply them to the whole desktop through
// Ryoku, which keeps "Restore my previous look"; Pick Color and an accent typed by
// hand that is none of them open Ryoku's Style page. The accent in use is the one
// Ryoku applied last (the shells index's lookApplied), never read off colours.
Singleton {
    id: root

    // Upstream's two accent lists (dark, light), then the accents it dropped.
    readonly property var accentThemes: ({
        "#ffffff": "white-ink", "#bfc9d1": "silver", "#7fa2e0": "slate-blue", "#6ec6c1": "teal",
        "#8fd19e": "mint", "#b5c99a": "sage", "#f2c14e": "amber", "#ff9e80": "peach",
        "#f27474": "coral-red", "#f48fb1": "rose", "#d6a2e8": "lavender", "#a694f5": "indigo",
        "#18181b": "ink-black", "#4b5563": "graphite", "#2556a6": "cobalt", "#0f766e": "deep-teal",
        "#257a4b": "forest", "#4d6b2a": "olive", "#b4690e": "ochre", "#c2412d": "terracotta",
        "#b8293d": "crimson", "#be2b62": "berry-rose", "#7e3af2": "plum", "#4338ca": "royal-indigo" })

    readonly property string activePreset: {
        const applied = Ryoku.Shells.index ? Ryoku.Shells.index.lookApplied : null;
        return applied && applied.item === "hakuspace" ? String(applied.preset || "") : "";
    }
    readonly property string activeAccent: root.activePreset.replace(/^hakuspace-/, "").replace(/-light$/, "")

    // Ryoku's Style page: Pick Color, and an accent that is none of the themes
    function openPicker() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"]);
    }

    function presetFor(hex, light) {
        const accent = root.accentThemes[String(hex || "").toLowerCase()];
        return accent ? "hakuspace-" + accent + (light ? "-light" : "") : "";
    }

    function isActive(item) {
        return !!item && !item.isPicker && root.accentThemes[String(item.hex || "").toLowerCase()] === root.activeAccent;
    }

    // Detached, so the apply outlives the menu page that asked for it and a shell
    // reload it causes.
    function applyAccent(hex) {
        const preset = root.presetFor(hex, Theme.isLight);
        if (preset)
            Quickshell.execDetached(["ryoku-shell", "shells", "apply", "hakuspace", preset]);
        else
            root.openPicker();
    }

    // The Dark / Light switch: the accent in use (Slate Blue, upstream's default,
    // when Ryoku applied none) in the mode asked for.
    function applyMode(mode) {
        const accent = Object.values(root.accentThemes).indexOf(root.activeAccent) >= 0 ? root.activeAccent : "slate-blue";
        Quickshell.execDetached(["ryoku-shell", "shells", "apply", "hakuspace", "hakuspace-" + accent + (mode === "light" ? "-light" : "")]);
    }
}
