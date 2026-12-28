pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir
import inir.services

// Ryoku owns the compositor's keys: this lists what `ryoku-hub keybinds` says is bound here, in the shape
// upstream's service had, and changes nothing. Ryoku Settings > Shortcuts is where a key is changed.
Singleton {
    id: root

    property var keybinds: ({ children: [] })
    property var allBinds: []
    property var enrichedCategories: []
    // Nothing differs from what "shipped": there is no second file to compare with.
    readonly property var shippedBinds: root.allBinds
    property bool loaded: false
    property string errorMessage: ""
    readonly property string configPath: "Ryoku Settings > Shortcuts"
    readonly property string altTabSource: ""
    readonly property bool umbriel: CompositorService.isUmbriel
    readonly property bool tomlBinds: false

    signal bindSaved(string keyCombo)
    signal bindRemoved(string keyCombo)
    signal bindError(string message)

    readonly property var modNames: ({ SUPER: "Super", CTRL: "Ctrl", ALT: "Alt", SHIFT: "Shift" })
    readonly property var keyNames: ({
        bracketleft: "BracketLeft", bracketright: "BracketRight", comma: "Comma", period: "Period", slash: "Slash",
        equal: "Equal", minus: "Minus", grave: "Grave", Prior: "Page_Up", Next: "Page_Down",
        mouse_up: "WheelScrollUp", mouse_down: "WheelScrollDown", "{n}": "1…0", "KP_{n}": "Num 1…0"
    })

    function _take(legend: var): void {
        const all = [], groups = [], tree = []
        for (const category of legend?.categories ?? []) {
            const indices = [], rows = []
            for (const bind of category.binds ?? []) {
                const parts = String(bind.chord ?? "").split("+").map(part => part.trim()).filter(part => part.length > 0)
                if (parts.length === 0 || bind.unhonored) continue
                const key = parts.pop()
                const mods = parts.map(part => root.modNames[part.toUpperCase()] ?? part)
                const shown = root.keyNames[key] ?? key
                indices.push(all.length)
                all.push({ key_combo: mods.map(mod => mod === "Super" ? "Mod" : mod).concat([shown]).join("+"),
                    action: bind.id, action_raw: bind.id, description: bind.label, options: "", commented: false, category: category.name })
                rows.push({ mods: mods, key: shown, comment: bind.label })
            }
            if (rows.length === 0) continue
            groups.push({ name: category.name, binds: indices })
            tree.push({ name: category.name, children: [{ keybinds: rows }] })
        }
        root.allBinds = all
        root.enrichedCategories = groups
        root.keybinds = { children: tree }
        root.loaded = true
    }

    // The keys of one Ryoku action, for a face that names a few of them; none bound, none named.
    function keysOf(id: string): var {
        const bind = root.allBinds.find(one => one.action === id)
        return bind ? bind.key_combo.replace("Mod", "Super").replace("Comma", ",").replace("Period", ".").split("+") : []
    }

    function reload(): void {
        reader.running = true
    }

    function _refuse(): bool {
        root.bindError(Translation.tr("Change shortcuts in %1").arg(root.configPath))
        return false
    }
    function setBind(keyCombo: string, action: string, options: string): bool { return root._refuse() }
    function applyBinds(steps: var): void { root._refuse() }
    function removeBind(keyCombo: string): void { root._refuse() }
    function removeBindQuietly(keyCombo: string): void {}
    function refreshAltTab(): void {}
    function setAltTabSource(source: string): void {}

    Process {
        id: reader
        command: ["ryoku-hub", "keybinds"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root._take(JSON.parse(this.text))
                } catch (e) {
                    root.errorMessage = String(e)
                    console.warn("[NiriKeybinds] Could not read Ryoku's keys:", e)
                }
            }
        }
    }

    // A key changed in Ryoku's own Settings shows the next time a list is opened.
    Connections {
        target: GlobalStates
        function onCheatsheetOpenChanged(): void { if (GlobalStates.cheatsheetOpen) root.reload() }
        function onSettingsOverlayOpenChanged(): void { if (GlobalStates.settingsOverlayOpen) root.reload() }
        function onSettingsWindowOpenChanged(): void { if (GlobalStates.settingsWindowOpen) root.reload() }
    }

    Component.onCompleted: root.reload()
}
