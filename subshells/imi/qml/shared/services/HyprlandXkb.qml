pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons as RyokuUi

/**
 * The active keyboard layout for indicators and switchers, on every compositor.
 *
 * Ryoku's window-manager facade reports the configured layouts and the active one
 * by their XKB descriptions ("English (US)", "Portuguese (Brazil)"), on Hyprland
 * and niri alike. The codes the indicators draw ("us", "br") and the variants come
 * from the XKB rules catalogue, read once whenever the layout list changes.
 *
 * Switching goes through the facade too: it can step to the next layout, so a
 * jump to a given layout is that many steps.
 */
Singleton {
    id: root

    readonly property var layoutNames: RyokuUi.Wm.keyboardLayouts ?? []
    readonly property string currentLayoutName: RyokuUi.Wm.keyboardLayout ?? ""
    readonly property int activeLayoutIndex: root.layoutNames.indexOf(root.currentLayoutName)
    readonly property bool canSwitch: RyokuUi.Wm.caps.keyboardLayoutSwitch === true

    // description -> { code, variant }, from base.lst
    property var _catalogue: ({})
    readonly property var _entries: root.layoutNames.map(name => root._catalogue[name] ?? root._guess(name))
    readonly property list<string> layoutCodes: root._entries.map(e => e.code)
    readonly property list<string> layoutVariants: root._entries.map(e => e.variant)
    readonly property string activeLayoutCode: root.activeLayoutIndex >= 0 ? (root.layoutCodes[root.activeLayoutIndex] ?? "") : ""
    readonly property string currentLayoutCode: root.activeLayoutCode
    // The facade does not name the keyboard device; the popup hides its device row.
    readonly property string mainKeyboardName: ""
    // "code|variant" -> description, the shape the switchers read.
    readonly property var layoutDescriptions: {
        const out = {};
        for (let i = 0; i < root.layoutNames.length; i++)
            out[(root.layoutCodes[i] ?? "") + "|" + (root.layoutVariants[i] ?? "")] = root.layoutNames[i];
        return out;
    }

    function descriptionFor(index) {
        return root.layoutNames[index] ?? "";
    }

    // The descriptions arrive with the layouts; kept for the switchers that ask.
    function requestLayoutDescriptions() {
        if (root.layoutNames.length > 0 && Object.keys(root._catalogue).length === 0)
            catalogue.reload();
    }

    function next() {
        RyokuUi.Wm.cycleKeyboardLayout();
    }

    function switchTo(index) {
        const n = root.layoutNames.length;
        if (!root.canSwitch || n < 2 || index < 0 || index >= n)
            return;
        const from = root.activeLayoutIndex < 0 ? 0 : root.activeLayoutIndex;
        const steps = (index - from + n) % n;
        for (let i = 0; i < steps; i++)
            RyokuUi.Wm.cycleKeyboardLayout();
    }

    // A description the catalogue lacks (a custom keymap): its first word, lowercased.
    function _guess(name) {
        const word = String(name ?? "").split(/[\s(,]/)[0] ?? "";
        return { code: word.slice(0, 2).toLowerCase(), variant: "" };
    }

    onLayoutNamesChanged: root.requestLayoutDescriptions()

    // Layout lines are "  br  Portuguese (Brazil)", variant lines
    // "  intl  us: English (US, intl., with dead keys)".
    FileView {
        id: catalogue
        path: "/usr/share/X11/xkb/rules/base.lst"
        preload: false
        blockLoading: false
        printErrors: false
        onLoaded: {
            const found = {};
            let section = "";
            for (const line of catalogue.text().split("\n")) {
                if (line.startsWith("!")) {
                    section = line.slice(1).trim();
                    continue;
                }
                if (section === "layout") {
                    const m = line.match(/^\s*(\S+)\s+(.+)$/);
                    if (m)
                        found[m[2].trim()] = { code: m[1], variant: "" };
                } else if (section === "variant") {
                    const m = line.match(/^\s*(\S+)\s+(\S+):\s+(.+)$/);
                    if (m)
                        found[m[3].trim()] = { code: m[2], variant: m[1] };
                }
            }
            root._catalogue = found;
        }
    }
}
