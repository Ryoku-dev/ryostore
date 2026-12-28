pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import inir.modules.common

// What the running compositor can be told, by function, in the reference's vocabulary (`comp`, `key`), and the one
// place that tells it. It never writes a compositor file. Ryoku keeps the window manager's settings in its desktop
// store and turns them into the compositor's config itself:
//   reads   `ryoku-hub desktop get` / `defaults` (the store, and which leaves the running provider models),
//           `ryoku-hub outputs` (screens, modes), `ryoku-hub desktop cursors`; read when Settings asks, again after a
//           write or an output change, never polled.
//   writes  `ryoku-hub desktop save` (the Hub's own store writer: it persists and applies live) and
//           `ryoku-hub outputs apply` (the Displays page's writer, with Keep or go back).
// writable(comp, key) says whether a row changes something here. A row the reference shows on niri that Ryoku has no
// writer for stays shown and opens its Ryoku Settings page instead (settingsPage); what the running compositor cannot
// do at all is not shown (has).
Singleton {
    id: root

    // ---- the compositor in use ----
    // Display only (section titles): behaviour asks Wm.caps and the modelled leaves below, never the name.
    readonly property string compositorName: Wm.provider.length > 0 ? Wm.provider.charAt(0).toUpperCase() + Wm.provider.slice(1) : ""
    // Rows written for niri's own vocabulary (Game mode's "stop window animations", the config notice).
    readonly property bool niri: Wm.provider === "niri"
    readonly property bool umbriel: false
    readonly property bool available: Wm.ready
    // In a native overview the compositor hands a Top surface the keys (niri); elsewhere there is none.
    readonly property bool overviewTopTakesKeys: Wm.caps.nativeOverview === true

    property int revision: 0
    // A section a save went through for: a family mirroring one reads it back.
    signal written(string section)
    property string error: ""
    // The file the error is about, to open it from Settings: Ryoku's desktop store.
    property string errorFile: ""
    readonly property string storeFile: `${Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")}/ryoku/desktop.json`
    // Settings always reaches the compositor here: there is no include line to add.
    readonly property bool linked: true

    // ---- the desktop store ----
    property var store: ({})
    property var defaults: ({})
    property bool storeRead: false
    property bool defaultsRead: false
    // Values set here and not yet saved (path -> value), shown at once.
    property var dirty: ({})
    property var sections: ({})
    property bool asked: false
    property bool settingsAsked: false

    function _get(obj: var, path: string): var {
        let at = obj
        for (const part of path.split(".")) {
            if (at === undefined || at === null || typeof at !== "object" || !(part in at)) return undefined
            at = at[part]
        }
        return at
    }
    function _set(obj: var, path: string, value: var): void {
        const parts = path.split(".")
        let at = obj
        for (let i = 0; i < parts.length - 1; i++) {
            if (typeof at[parts[i]] !== "object" || at[parts[i]] === null) at[parts[i]] = {}
            at = at[parts[i]]
        }
        at[parts[parts.length - 1]] = value
    }
    // The running provider has this leaf: a value written there reaches the compositor.
    function modelled(path: string): bool {
        root.revision
        return root.defaultsRead && root._get(root.defaults, path) !== undefined
    }
    function desk(path: string): var {
        root.revision
        return path in root.dirty ? root.dirty[path] : root._get(root.store, path)
    }

    // A corner (Orbit's) or the model's outputs asked: read once, lazily.
    function ask(): void {
        root.asked = true
        if (!root.storeRead && !getReader.running) getReader.running = true
        if (!root.defaultsRead && !defaultsReader.running) defaultsReader.running = true
    }
    property bool outputsAsked: false
    function askOutputs(): void {
        root.outputsAsked = true
        if (!outputsReader.running) outputsReader.running = true
    }
    // Settings opened: everything it shows.
    function ensure(): void {
        root.settingsAsked = true
        root.ask()
        root.askOutputs()
        if (root.cursorThemes.length === 0 && !cursorReader.running) cursorReader.running = true
    }
    function reload(parts: var): void {
        for (const part of parts) {
            if (part === "outputs") root.askOutputs()
            else if (!getReader.running) getReader.running = true
        }
    }
    Connections {
        target: Wm
        function onOutputsChanged(): void { if (root.outputsAsked) outputsSettle.restart() }
        function onProviderChanged(): void {
            root.defaultsRead = false
            if (root.asked) root.ask()
        }
    }
    Timer { id: outputsSettle; interval: 400; onTriggered: root.askOutputs() }

    // ---- the vocabulary: the reference's comp:key -> Ryoku ----
    // `path`  the desktop-store leaf; the row is writable where the running provider models it (and `cap` holds).
    // `read`/`write` turn the store's value into the row's and back; `write` returns { path: value } to save.
    // `page`  the Ryoku Settings page that owns it (opened when nothing here can write it).
    // `only`  the reference offers it only on a compositor beyond niri: hidden unless Ryoku writes it.
    readonly property var vocabulary: ({
        "layout:mode": { path: "desktop.appearance.layout", cap: "tiledLayout", page: "window-behaviour", only: true,
            write: next => ["dwindle", "master", "scrolling"].includes(String(next)) ? { "desktop.appearance.layout": String(next) } : null },
        "layout:gaps": { path: "desktop.appearance.gapsIn", page: "window-behaviour" },
        "layout:center-focused-column": { path: "wm.niri.centerFocusedColumn", page: "window-behaviour" },
        "layout:always-center-single-column": { path: "wm.niri.alwaysCenterSingleColumn", page: "window-behaviour" },
        "layout:default-column-display": { path: "wm.niri.defaultColumnDisplay", page: "window-behaviour" },
        "layout:empty-workspace-above-first": { path: "wm.niri.emptyWorkspaceAboveFirst", page: "window-behaviour" },
        "layout:new-width": { path: "wm.niri.defaultColumnWidth", page: "window-behaviour", only: true },
        "layout:struts.top": { path: "wm.niri.struts.top", page: "window-behaviour", only: true },
        "layout:struts.bottom": { path: "wm.niri.struts.bottom", page: "window-behaviour", only: true },
        "layout:struts.left": { path: "wm.niri.struts.left", page: "window-behaviour", only: true },
        "layout:struts.right": { path: "wm.niri.struts.right", page: "window-behaviour", only: true },
        "layout:master.position": { page: "window-behaviour", only: true },
        "layout:master.share": { page: "window-behaviour", only: true },
        "layout:master.new-is-master": { page: "window-behaviour", only: true },
        "layout:dwindle.toward-pointer": { page: "window-behaviour", only: true },
        "layout:dwindle.keep-split": { page: "window-behaviour", only: true },
        "layout:stacking.drop-zones": { page: "window-behaviour", only: true },
        "layout:maximize": { page: "window-behaviour", only: true },
        // niri draws a border, a focus ring, or both (wm.niri.frame); elsewhere a border is its width.
        "layout:border.enabled": { path: "desktop.appearance.borderSize", page: "window-style",
            read: (value, self) => self.modelled("wm.niri.frame") ? ["border", "both"].includes(String(self.desk("wm.niri.frame"))) : Number(value) > 0,
            write: (next, self) => self.modelled("wm.niri.frame")
                ? { "wm.niri.frame": self.frameOf(Boolean(next), ["focusRing", "both"].includes(String(self.desk("wm.niri.frame")))) }
                : { "desktop.appearance.borderSize": next ? Math.max(1, Number(self.factoryOf("desktop.appearance.borderSize")) || 2) : 0 } },
        "layout:border.width": { path: "desktop.appearance.borderSize", page: "window-style" },
        "layout:border.active-color": { path: "desktop.appearance.activeBorder", page: "window-style",
            read: (value, self) => self.desk("desktop.appearance.borderFollowsPalette") === true ? "" : String(value ?? ""),
            write: next => String(next).length === 0 ? { "desktop.appearance.borderFollowsPalette": true }
                : { "desktop.appearance.borderFollowsPalette": false, "desktop.appearance.activeBorder": String(next) } },
        "layout:border.inactive-color": { path: "desktop.appearance.inactiveBorder", page: "window-style",
            read: (value, self) => self.desk("desktop.appearance.borderFollowsPalette") === true ? "" : String(value ?? ""),
            write: next => String(next).length === 0 ? { "desktop.appearance.borderFollowsPalette": true }
                : { "desktop.appearance.borderFollowsPalette": false, "desktop.appearance.inactiveBorder": String(next) } },
        "layout:outer-border.width": { page: "window-style", only: true },
        "layout:focus-ring.enabled": { path: "wm.niri.frame", page: "window-style",
            read: value => ["focusRing", "both"].includes(String(value)),
            write: (next, self) => ({ "wm.niri.frame": self.frameOf(["border", "both"].includes(String(self.desk("wm.niri.frame"))), Boolean(next)) }) },
        "layout:focus-ring.width": { page: "window-style" },
        "layout:focus-ring.active-color": { page: "window-style" },
        "layout:shadow.enabled": { path: "desktop.appearance.shadowEnabled", page: "window-style" },
        "layout:shadow.softness": { path: "desktop.appearance.shadowRange", page: "window-style" },
        "layout:shadow.spread": { path: "desktop.appearance.shadowSpread", page: "window-style" },
        "layout:shadow.offset-x": { path: "desktop.appearance.shadowOffsetX", page: "window-style", only: true },
        "layout:shadow.offset-y": { path: "desktop.appearance.shadowOffsetY", page: "window-style", only: true },
        "layout:drag-opacity": { page: "window-style", only: true },
        "layout:overview.zoom": { path: "wm.niri.overviewZoom", page: "window-behaviour" },
        "window-rules:corner-radius": { path: "desktop.appearance.rounding", page: "window-style" },
        "window-rules:clip-to-geometry": { page: "window-style" },
        "window-rules:active-opacity": { path: "desktop.appearance.activeOpacity", page: "window-style" },
        "window-rules:inactive-opacity": { path: "desktop.appearance.inactiveOpacity", page: "window-style" },
        "window-rules:blur": { path: "desktop.appearance.blurEnabled", page: "window-style" },
        "window-rules:xray": { path: "desktop.appearance.blurXray", page: "window-style" },
        "window-rules:border-behind": { page: "window-style" },
        "tabs:hide-when-single": { path: "wm.niri.tabIndicatorHideSingle", page: "window-behaviour", only: true },
        "tabs:position": { page: "window-behaviour", only: true },
        "tabs:style": { page: "window-behaviour", only: true },
        "tabs:height": { page: "window-behaviour", only: true },
        "tabs:new-tab": { page: "window-behaviour", only: true },
        "tabs:scroll-switches": { page: "window-behaviour", only: true },
        "tabs:middle-click-closes": { page: "window-behaviour", only: true },
        "titlebar:mode": { page: "window-style", only: true },
        "titlebar:buttons-side": { page: "window-style", only: true },
        "titlebar:height": { page: "window-style", only: true },
        "glass:enabled": { path: "desktop.appearance.blurEnabled", page: "window-style", only: true },
        "glass:radius": { path: "desktop.appearance.blurSize", page: "window-style", only: true },
        "glass:passes": { path: "desktop.appearance.blurPasses", page: "window-style", only: true },
        "glass:noise": { path: "desktop.appearance.blurNoise", page: "window-style", only: true },
        "glass:saturation": { path: "desktop.appearance.blurVibrancy", page: "window-style", only: true },
        "glass:brightness": { path: "desktop.appearance.blurBrightness", page: "window-style", only: true },
        "glass:contrast": { path: "desktop.appearance.blurContrast", page: "window-style", only: true },
        "glass:overview": { page: "window-style", only: true },
        // The shell's own glass asks the compositor to blur: the same switches as Window style's blur.
        "blur:enabled": { path: "desktop.appearance.blurEnabled", page: "window-style" },
        "blur:strength": { path: "desktop.appearance.blurSize", page: "window-style",
            read: value => Number(value) <= 5 ? "light" : Number(value) >= 11 ? "strong" : "balanced",
            write: next => ({ "desktop.appearance.blurSize": ({ light: 4, balanced: 8, strong: 14 })[String(next)] ?? 8 }) },
        "blur:saturation": { path: "desktop.appearance.blurVibrancy", page: "window-style",
            read: value => 1 + 1.5 * Number(value ?? 0),
            write: next => ({ "desktop.appearance.blurVibrancy": Math.max(0, Math.min(1, (Number(next) - 1) / 1.5)) }) },
        "blur:noise": { path: "desktop.appearance.blurNoise", page: "window-style" },
        "animations:enabled": { path: "desktop.appearance.animations", page: "animations" },
        "animations:slowdown": { path: "wm.niri.animationSlowdown", page: "animations" },
        "animations:duration": { page: "animations", only: true },
        "animations:open": { page: "animations", only: true },
        "animations:close": { page: "animations", only: true },
        "animations:move": { page: "animations", only: true },
        "animations:workspaces": { page: "animations", only: true },
        "overview:wallpaper": { page: "window-behaviour", only: true },
        "effects:border": { page: "window-style", only: true },
        "effects:window": { page: "window-style", only: true },
        "effects:screen": { page: "window-style", only: true },
        "effects:cursor": { page: "mouse-touchpad", only: true },
        "corners:top-left": { page: "window-behaviour", only: true },
        "corners:top-right": { page: "window-behaviour", only: true },
        "corners:bottom-left": { page: "window-behaviour", only: true },
        "corners:bottom-right": { page: "window-behaviour", only: true },
        "corners:delay": { page: "window-behaviour", only: true },
        "input:workspace-auto-back-and-forth": { path: "wm.niri.workspaceAutoBackAndForth", page: "window-behaviour" },
        "input:keyboard.layout": { path: "desktop.input.kbLayout", page: "keyboard" },
        "input:keyboard.variant": { path: "desktop.input.kbVariant", page: "keyboard" },
        "input:keyboard.options": { path: "desktop.input.kbOptions", page: "keyboard" },
        "input:keyboard.track-layout": { page: "keyboard" },
        "input:keyboard.repeat-delay": { path: "desktop.input.repeatDelay", page: "keyboard" },
        "input:keyboard.repeat-rate": { path: "desktop.input.repeatRate", page: "keyboard" },
        "input:keyboard.numlock": { path: "desktop.input.numlockByDefault", page: "keyboard" },
        "input:mod-key": { path: "wm.niri.modKey", page: "shortcuts" },
        "input:mouse.accel-speed": { path: "desktop.input.sensitivity", page: "mouse-touchpad" },
        "input:mouse.accel-profile": { path: "desktop.input.accelProfile", page: "mouse-touchpad" },
        "input:mouse.natural-scroll": { path: "desktop.input.mouseNaturalScroll", page: "mouse-touchpad" },
        "input:mouse.left-handed": { path: "desktop.input.leftHanded", page: "mouse-touchpad" },
        "input:mouse.middle-emulation": { path: "desktop.input.middleEmulation", page: "mouse-touchpad" },
        "input:middle-click-paste": { path: "desktop.input.middleClickPaste", page: "mouse-touchpad", only: true },
        "input:touchpad.tap": { path: "desktop.input.tapToClick", page: "mouse-touchpad" },
        "input:touchpad.natural-scroll": { path: "desktop.input.naturalScroll", page: "mouse-touchpad" },
        // Unset follows the mouse's speed.
        "input:touchpad.accel-speed": { path: "desktop.input.touchSensitivity", page: "mouse-touchpad",
            read: (value, self) => value === null || value === undefined ? Number(self.desk("desktop.input.sensitivity") ?? 0) : Number(value) },
        "input:touchpad.dwt": { path: "desktop.input.disableWhileTyping", page: "mouse-touchpad" },
        "input:touchpad.click-method": { path: "desktop.input.clickfinger", page: "mouse-touchpad",
            read: value => value === true ? "clickfinger" : "button-areas",
            write: next => ({ "desktop.input.clickfinger": String(next) === "clickfinger" }) },
        "input:touchpad.disabled-on-external-mouse": { page: "mouse-touchpad" },
        "input:cursor.xcursor-theme": { path: "desktop.cursor.theme", page: "mouse-touchpad" },
        "input:cursor.xcursor-size": { path: "desktop.cursor.size", page: "mouse-touchpad" },
        "input:cursor.hide-when-typing": { path: "desktop.cursor.hideOnKeyPress", page: "mouse-touchpad" },
        // The row speaks milliseconds, the store seconds.
        "input:cursor.hide-after": { path: "desktop.cursor.inactiveTimeout", page: "mouse-touchpad", only: true,
            read: value => Number(value ?? 0) * 1000,
            write: next => ({ "desktop.cursor.inactiveTimeout": Math.round(Number(next) / 1000) }) },
        // 1 follows the pointer, 0 is click to focus; the finer modes some compositors keep read as click.
        "input:focus-follows-mouse": { path: "desktop.input.followMouse", page: "window-behaviour",
            read: value => Number(value) === 1,
            write: next => ({ "desktop.input.followMouse": next ? 1 : 0 }) },
        "input:warp-mouse-to-focus": { path: "wm.niri.warpMouseToFocus", page: "mouse-touchpad",
            read: value => String(value ?? "off") !== "off",
            write: next => ({ "wm.niri.warpMouseToFocus": next ? "separate" : "off" }) },
        "input:focus.hover-raises": { page: "window-behaviour", only: true },
        "input:focus-on-activate": { page: "window-behaviour", only: true },
        // Shown at login is niri's hotkey overlay, which Ryoku keeps as "skip it".
        "input:cheatsheet": { path: "wm.niri.hotkeyOverlaySkip", page: "shortcuts", only: true,
            read: value => value !== true,
            write: next => ({ "wm.niri.hotkeyOverlaySkip": !next }) },
        "input:tablet.output": { page: "mouse-touchpad", only: true },
        "input:tablet.follows-focus": { page: "mouse-touchpad", only: true },
        "input:tablet.left-handed": { page: "mouse-touchpad", only: true },
        "input:touch.output": { page: "mouse-touchpad", only: true },
        "apps:x11-native": { page: "window-behaviour", only: true },
        "apps:gpu-sync": { page: "graphics", only: true },
        "windows:dialogs-attached": { page: "window-behaviour", only: true },
        "windows:restored-maximize": { page: "window-behaviour", only: true },
        "power:lid-screen-off": { page: "power", only: true }
    })
    function frameOf(border: bool, ring: bool): string {
        return border && ring ? "both" : ring ? "focusRing" : "border"
    }
    function entryOf(section: string, key: string): var {
        return root.vocabulary[section + ":" + key] ?? null
    }
    // Something here changes it on the compositor in use.
    function writable(section: string, key: string): bool {
        if (section === "display") return root.displayHas(key, false)
        const entry = root.entryOf(section, key)
        if (!entry?.path || !root.modelled(entry.path)) return false
        return !entry.cap || Wm.caps[entry.cap] === true
    }
    // The Ryoku Settings page that owns it, for a row nothing here can write.
    function settingsPage(section: string, key: string): string {
        if (section === "display") return "displays"
        return root.entryOf(section, key)?.page ?? ""
    }
    function openSettings(section: string, key: string): void {
        const page = root.settingsPage(section, key)
        Spawn.run(page.length > 0 ? ["ryoku-shell", "hub", "open", page] : ["ryoku-shell", "hub", "open"])
    }
    // Can the compositor in use do this? A row asks before it is shown.
    function has(section: string, key: string): bool {
        root.revision
        if (!root.available) return false
        if (section === "display") return root.displayHas(key, false)
        const entry = root.entryOf(section, key)
        if (!entry) return false
        if (root.writable(section, key)) return true
        // A niri row with no Ryoku writer: shown, and it opens the page that owns it.
        return !entry.only && root.niri && root.storeRead && String(entry.page ?? "").length > 0
    }

    // ---- values ----
    function _readEntry(entry: var, raw: var, spec: var): var {
        if (raw === undefined) return spec.fallback
        return entry.read ? entry.read(raw, root) : raw
    }
    function value(spec: var): var {
        root.revision
        if (spec.comp === "display") return root.displayValue(spec.key)
        const entry = root.entryOf(spec.comp, spec.key)
        if (!entry?.path || !root.writable(spec.comp, spec.key)) return spec.fallback
        return root._readEntry(entry, root.desk(entry.path), spec)
    }
    function factoryOf(path: string): var { return root._get(root.defaults, path) }
    // What a row reads with nothing set: the running provider's own default.
    function factory(spec: var): var {
        root.revision
        if (spec.comp === "display") return undefined
        const entry = root.entryOf(spec.comp, spec.key)
        if (!entry?.path || !root.writable(spec.comp, spec.key)) return undefined
        const raw = root.factoryOf(entry.path)
        return raw === undefined ? undefined : (entry.read ? entry.read(raw, root) : raw)
    }
    function limits(spec: var): var { return null }
    function set(spec: var, next: var): void {
        if (spec.comp === "display") { root.applyDisplay(spec.key, next); return }
        const entry = root.entryOf(spec.comp, spec.key)
        if (!root.writable(spec.comp, spec.key)) {
            // No writer on this compositor: the row opens what owns it in Ryoku Settings.
            root.openSettings(spec.comp, spec.key)
            return
        }
        const updates = entry.write ? entry.write(next, root) : ({ [entry.path]: next })
        if (!updates) { root.openSettings(spec.comp, spec.key); return }
        root.patch(updates, spec.comp)
    }
    // Write leaves of the store (path -> value) and save them with the Hub's writer.
    function patch(updates: var, section: string): void {
        const dirty = Object.assign({}, root.dirty)
        for (const path of Object.keys(updates)) dirty[path] = updates[path]
        root.dirty = dirty
        const sections = Object.assign({}, root.sections)
        sections[section] = true
        root.sections = sections
        root.revision++
        if (!root.storeRead) { root.ask(); return }
        saveDelay.restart()
    }
    function _save(): void {
        if (saver.running || !root.storeRead || Object.keys(root.dirty).length === 0) return
        const draft = JSON.parse(JSON.stringify(root.store))
        for (const path of Object.keys(root.dirty)) root._set(draft, path, root.dirty[path])
        saver.sent = root.dirty
        saver.sentSections = Object.keys(root.sections)
        saver.draft = draft
        root.sections = ({})
        saver.command = ["ryoku-hub", "desktop", "save", JSON.stringify(draft)]
        saver.running = true
    }
    Timer { id: saveDelay; interval: 600; onTriggered: root._save() }
    Process {
        id: saver
        property var sent: ({})
        property var sentSections: []
        property var draft: ({})
        stderr: StdioCollector { id: saveErr }
        onExited: (code) => {
            const dirty = {}
            for (const path of Object.keys(root.dirty)) if (root.dirty[path] !== saver.sent[path]) dirty[path] = root.dirty[path]
            root.dirty = dirty
            if (code === 0) {
                root.store = saver.draft
                root.error = ""
                root.errorFile = ""
                for (const section of saver.sentSections) root.written(section)
            } else {
                const lines = saveErr.text.split("\n").map(line => line.trim().replace(/^ryoku-hub:\s*/, "")).filter(line => line.length > 0)
                root.error = Translation.tr("The window manager did not take this change: %1").arg(lines.pop() ?? Translation.tr("no reason given"))
                root.errorFile = root.storeFile
                if (!getReader.running) getReader.running = true
            }
            root.revision++
            if (Object.keys(root.dirty).length > 0) saveDelay.restart()
        }
    }
    Process {
        id: getReader
        command: ["ryoku-hub", "desktop", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const value = JSON.parse(text)
                    if (value && typeof value === "object") {
                        root.store = value
                        root.storeRead = true
                        root.revision++
                        if (Object.keys(root.dirty).length > 0) saveDelay.restart()
                    }
                } catch (e) {
                    root.error = Translation.tr("Ryoku's window manager settings could not be read.")
                }
            }
        }
    }
    Process {
        id: defaultsReader
        command: ["ryoku-hub", "desktop", "defaults"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.defaults = JSON.parse(text) ?? {}
                    root.defaultsRead = true
                    root.revision++
                } catch (e) {}
            }
        }
    }

    // ---- what the compositor offers ----
    property var cursorThemes: []
    Process {
        id: cursorReader
        command: ["ryoku-hub", "desktop", "cursors"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.cursorThemes = Array.from(JSON.parse(text) ?? []).map(String) } catch (e) {}
            }
        }
    }
    // Ryoku shows the touchpad rows where the window manager has touchpad settings; there is no hardware probe.
    readonly property bool hasTouchpad: root.modelled("desktop.input.tapToClick")
    readonly property bool hasTrackpoint: false
    readonly property bool hasTablet: false
    readonly property bool hasTouch: false
    readonly property bool hasNvidia: false
    function hardware(kind: string): bool {
        return kind === "lid" ? root.builtin !== null : kind === "tablet" ? root.hasTablet : kind === "touch" ? root.hasTouch : kind === "nvidia" ? root.hasNvidia : true
    }

    // The blur the shell's glass asks for, as Window style's blur sets it.
    readonly property var blur: {
        root.revision
        return {
            available: root.modelled("desktop.appearance.blurEnabled"),
            enabled: root.desk("desktop.appearance.blurEnabled") === true,
            strength: root.value({ comp: "blur", key: "strength", fallback: "balanced" }),
            noise: Number(root.value({ comp: "blur", key: "noise", fallback: 0.02 })),
            saturation: Number(root.value({ comp: "blur", key: "saturation", fallback: 1.5 })),
            elsewhere: []
        }
    }

    // ---- what upstream's pages read beyond this ----
    // Jay is not a Ryoku compositor, and no file of niri's or Umbriel's is read or written here.
    readonly property bool jayActive: false
    readonly property string jayCompatibility: ""
    readonly property var shipped: ({})
    readonly property var own: ({})
    // What `layout:mode` can write; `has` hides the row where the provider models no layout.
    readonly property var layoutModes: ["dwindle", "master", "scrolling"]
    // Per-app rules would mean writing a compositor file: with none, the pages and search hide the section.
    readonly property var appRules: null
    function openJayControlCenter(): void {}
    function readUmbriel(): void {}
    // Keys are Ryoku Settings' to keep: the Shortcuts page opens and nothing is claimed as written.
    function bind(combo: string, action: var): bool {
        Spawn.run(["ryoku-shell", "hub", "open", "shortcuts"])
        return false
    }
    function lookup(section: string, path: string, from: var): var {
        let at = from[section] ?? {}
        for (const part of path.split(".")) {
            if (at === undefined || at === null) return undefined
            at = at[part]
        }
        return at
    }
    readonly property int watchEvery: 2500
    function watchDisplays(): void { root.askOutputs() }
    function displayFacts(out: var): var {
        root.revision
        if (!out || out.enabled === false) return []
        const fact = (key, label, value) => ({ key: key, label: label, value: value, state: "", status: "", note: "" })
        const facts = [
            fact("resolution", Translation.tr("Resolution"), root.resolutionLabel(out)),
            fact("rate", Translation.tr("Refresh rate"), root.rateLabel(out.current_rate)),
            fact("scale", Translation.tr("Scale"), `${Math.round(Number(out.scale) * 100)} %`)
        ]
        if (out.vrr_supported) facts.push(fact("vrr", Translation.tr("Variable refresh"), out.vrr_enabled ? Translation.tr("On") : Translation.tr("Off")))
        if (out.hdr_supported) facts.push(fact("hdr", Translation.tr("HDR"), out.hdr_active ? Translation.tr("On") : Translation.tr("Off")))
        return facts
    }

    // ---- choices ----
    // What a hot corner can do, in the shell's words (the reference's list; its corners are not Ryoku's to set).
    readonly property var cornerActions: [
        { label: "Nothing", value: "", glyph: "block" },
        { label: "Overview", value: "overview-toggle", also: ["overview-open"], glyph: "overview_key" }
    ]
    function choicesFor(spec: var): var {
        root.revision
        const id = spec.comp + ":" + spec.key
        if (id.startsWith("corners:") && spec.key !== "delay") return root.cornerActions
        if (id === "input:tablet.output" || id === "input:touch.output")
            return [{ label: "Every screen", value: "", glyph: "select_all" }].concat(root.displayChoices("screen"))
        return []
    }
    // A corner the compositor itself acts on, in the shell's names: niri's overview corner (top-left) while Ryoku's
    // `wm.niri.hotCorners` is on. A shell piece aiming at a corner leaves it free.
    function cornerTaken(outputName: string, corner: string): bool {
        if (!root.asked) Qt.callLater(root.ask)
        root.revision
        return corner === "topLeft" && root.modelled("wm.niri.hotCorners") && root.desk("wm.niri.hotCorners") === true
    }
    // Settings' own file is always the one the compositor reads: nothing to link; the row opens the owner.
    function link(): void { Spawn.run(["ryoku-shell", "hub", "open", "window-manager"]) }

    // ---- displays (ryoku-hub outputs) ----
    property var outputs: []
    property string selectedOutput: ""
    readonly property var output: root.outputs.find(entry => entry.name === root.selectedOutput) ?? root.outputs.find(entry => entry.enabled !== false) ?? root.outputs[0] ?? null
    readonly property var activeOutputs: root.outputs.filter(entry => entry.enabled !== false)
    readonly property var builtin: root.outputs.find(entry => /^(eDP|LVDS|DSI)/.test(String(entry.name))) ?? null
    // A display change waits for Keep; unanswered it goes back.
    property var pending: null
    property int secondsLeft: 0
    readonly property int revertAfter: 15

    readonly property var _transforms: ["normal", "90", "180", "270", "flipped", "flipped-90", "flipped-180", "flipped-270"]
    function _parseMode(mode: string): var {
        const found = /^(\d+)x(\d+)@([\d.]+)/.exec(String(mode ?? ""))
        return found ? { width: Number(found[1]), height: Number(found[2]), rate: Number(found[3]), rateText: found[3] } : null
    }
    // One output of the Displays page, in the shape the faces read; `layout` keeps it as `outputs apply` takes it.
    function fromRyoku(row: var): var {
        const mode = root._parseMode(row.mode) ?? { width: row.width, height: row.height, rate: row.refresh, rateText: Number(row.refresh ?? 0).toFixed(3) }
        const resolutions = []
        for (const text of row.modes ?? []) {
            const m = root._parseMode(text)
            if (!m) continue
            let res = resolutions.find(entry => entry.width === m.width && entry.height === m.height)
            if (!res) resolutions.push(res = { width: m.width, height: m.height, rates: [], preferred: false })
            if (!res.rates.some(rate => rate.rate_string === m.rateText)) res.rates.push({ rate: m.rate, rate_string: m.rateText, preferred: false })
        }
        const widthMm = Number(row.physicalWidth ?? 0)
        return {
            name: row.name, make: row.make ?? "", model: row.model ?? "", serial: "", description: "", configName: row.name,
            enabled: row.disabled !== true, powered: true,
            physical_size: [widthMm, mode.width > 0 ? Math.round(widthMm * mode.height / mode.width) : 0],
            current_resolution: `${mode.width}x${mode.height}`, current_rate: mode.rate, current_rate_string: mode.rateText,
            scale: Number(row.scale ?? 1), transform: root._transforms[Number(row.transform ?? 0)] ?? "normal",
            position: { x: Number(row.x ?? 0), y: Number(row.y ?? 0) },
            vrr_supported: Wm.caps.outputVrr === true, vrr_enabled: row.vrr === true, vrr_mode: row.vrr === true ? "on" : "off",
            resolutions: resolutions,
            hdr_supported: Wm.caps.outputHdr === true, hdr_mode: row.colorMode === "hdr" ? "on" : row.colorMode === "wide" ? "wide" : "off",
            hdr_active: row.colorMode === "hdr",
            main: false,
            layout: { name: row.name, enabled: row.disabled !== true, mode: row.mode ?? "", scale: Number(row.scale ?? 1),
                x: Number(row.x ?? 0), y: Number(row.y ?? 0), transform: Number(row.transform ?? 0), vrr: row.vrr === true,
                mirror: row.mirror ?? "", colorMode: row.colorMode ?? "", sdrBrightness: Number(row.sdrBrightness ?? 0) }
        }
    }
    // The main screen as Ryoku names it: the one at the origin, else the top-left-most one on.
    function withMain(list: var): var {
        const on = list.filter(out => out.enabled)
        const main = on.find(out => out.position.x === 0 && out.position.y === 0)
            ?? on.slice().sort((a, b) => a.position.x - b.position.x || a.position.y - b.position.y)[0]
        return list.map(out => Object.assign({}, out, { main: !!main && out.name === main.name }))
    }
    Process {
        id: outputsReader
        command: ["ryoku-hub", "outputs"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.outputs = root.withMain(Array.from(JSON.parse(text) ?? []).map(row => root.fromRyoku(row)))
                    root.revision++
                } catch (e) {}
            }
        }
    }

    // `anyScreen` asks what the compositor can do at all, whether or not the chosen screen is on. What Ryoku's
    // display writer does not carry (tearing, scanout, workspaces per screen, bit depth, ...) is not offered: the
    // reference offers those only under a compositor beyond niri too.
    function displayHas(key: string, anyScreen: bool): bool {
        root.revision
        const out = root.output
        if (!out || !root.available) return false
        if (key === "arrange") return root.outputs.length > 1
        if (!anyScreen && out.enabled === false && key !== "on" && key !== "screen") return false
        if (["screen", "resolution", "rate", "scale", "transform"].includes(key)) return true
        if (key === "vrr") return out.vrr_supported === true
        if (key === "hdr") return out.hdr_supported === true
        if (key === "on") return root.outputs.length > 1 && (out.enabled === false || root.activeOutputs.length > 1)
        if (key === "main" || key === "place") return root.activeOutputs.length > 1
        return false
    }
    function modeOf(output: var): string {
        return output ? `${output.current_resolution}@${output.current_rate_string}` : ""
    }
    // "60.000" and "74.973" read as "60 Hz" and "74.97 Hz": two decimals at most.
    function rateLabel(rate: var): string {
        const hz = Number(rate)
        return hz > 0 ? `${Math.round(hz * 100) / 100} Hz` : ""
    }
    function resolutionLabel(output: var): string {
        return String(output?.current_resolution ?? "").replace("x", " × ")
    }
    // The name on the box: "LG Electronics" sells as LG. The connector stands in when the EDID names nothing.
    function screenName(output: var): string {
        const make = String(output?.make ?? "").replace(/\s+(Electronics|Electronic|Electric Company|Display|Displays|Technology|Corporation|Corp\.?|Co\.?,? Ltd\.?|Inc\.?)$/i, "").trim()
        return `${make} ${String(output?.model ?? "").trim()}`.trim() || String(output?.name ?? "")
    }
    function inchesOf(output: var): real {
        const size = output?.physical_size ?? [0, 0]
        const mm = Math.hypot(Number(size?.[0] ?? 0), Number(size?.[1] ?? 0))
        return mm > 0 ? mm / 25.4 : 0
    }
    function aspectOf(output: var): real {
        const rect = root.logicalRect(output)
        return rect.width > 0 && rect.height > 0 ? rect.width / rect.height : 16 / 9
    }
    function transformOf(out: var): string {
        return String(out?.transform ?? "normal").toLowerCase().replace(/^flipped(\d)/, "flipped-$1")
    }
    function displayValue(key: string): var {
        root.revision
        const out = root.output
        if (key === "screen") return out?.name ?? ""
        if (!out) return ""
        if (key === "resolution") return out.current_resolution
        if (key === "rate") return out.current_rate_string
        if (key === "scale") return Number(out.scale)
        if (key === "transform") return root.transformOf(out)
        if (key === "vrr") return out.vrr_mode
        if (key === "place") return root.placeOf(out, root.neighbour(out))
        if (key === "on") return out.enabled !== false
        if (key === "hdr") return out.hdr_mode
        if (key === "main") return out.main === true
        return ""
    }
    function neighbour(out: var): var {
        return root.activeOutputs.find(entry => entry.name !== out?.name) ?? null
    }
    function logicalRect(out: var): var {
        const size = String(out?.current_resolution ?? "0x0").split("x").map(Number)
        const turned = ["90", "270", "flipped-90", "flipped-270"].includes(root.transformOf(out))
        const scale = Number(out?.scale ?? 1) || 1
        return { x: Number(out?.position?.x ?? 0), y: Number(out?.position?.y ?? 0),
            width: Math.round((turned ? size[1] : size[0]) / scale), height: Math.round((turned ? size[0] : size[1]) / scale) }
    }
    function placeOf(out: var, other: var): string {
        if (!out || !other) return ""
        const a = root.logicalRect(out), b = root.logicalRect(other)
        if (a.x >= b.x + b.width) return "right"
        if (a.x + a.width <= b.x) return "left"
        if (a.y >= b.y + b.height) return "below"
        return "above"
    }
    function displayChoices(key: string): var {
        root.revision
        const out = root.output
        if (key === "screen") return root.outputs.map(entry => ({ label: `${entry.make ?? ""} ${entry.model ?? ""}`.trim() || entry.name, value: entry.name }))
        if (!out) return []
        if (key === "resolution") return (out.resolutions ?? []).map(entry => ({ label: `${entry.width} × ${entry.height}`, value: `${entry.width}x${entry.height}` }))
        if (key === "rate") {
            const res = (out.resolutions ?? []).find(entry => `${entry.width}x${entry.height}` === out.current_resolution)
            return (res?.rates ?? []).slice().sort((a, b) => b.rate - a.rate).map(entry => ({ label: root.rateLabel(entry.rate), value: entry.rate_string }))
        }
        if (key === "scale") {
            const base = [1, 1.25, 1.5, 1.75, 2]
            if (!base.includes(Number(out.scale))) base.push(Number(out.scale))
            return base.sort((a, b) => a - b).map(scale => ({ label: `${Math.round(scale * 100)} %`, value: scale }))
        }
        if (key === "transform") {
            const turns = [{ label: "Normal", value: "normal" }, { label: "90°", value: "90" }, { label: "180°", value: "180" }, { label: "270°", value: "270" }]
            const current = root.transformOf(out)
            if (current.startsWith("flipped")) turns.push({ label: "Mirrored" + (current === "flipped" ? "" : " " + current.slice(8) + "°"), value: current })
            return turns
        }
        // Ryoku's adaptive sync is on or off.
        if (key === "vrr") return [{ label: "Off", value: "off" }, { label: "Always", value: "on" }]
        if (key === "place") return [{ label: "Left", value: "left", glyph: "west" }, { label: "Right", value: "right", glyph: "east" }, { label: "Above", value: "above", glyph: "north" }, { label: "Below", value: "below", glyph: "south" }]
        // Ryoku's colour pipeline: standard, wide gamut, HDR.
        if (key === "hdr") return [{ label: "Off", value: "off" }, { label: "Wide colour", value: "wide" }, { label: "HDR", value: "on" }]
        return []
    }
    function _layoutWith(name: string, change: var): var {
        return root.outputs.map(out => out.name === name ? Object.assign({}, out.layout, change) : out.layout)
    }
    function _apply(layout: var): void {
        applier.command = ["ryoku-hub", "outputs", "apply", JSON.stringify(layout)]
        applier.running = true
    }
    function applyDisplay(key: string, next: var): void {
        if (key === "screen") { root.selectedOutput = String(next); root.revision++; return }
        if (key === "place") { root.place(String(next)); return }
        const out = root.output
        if (!out || root.pending || applier.running) return
        if (!root.displayHas(key, true)) { root.openSettings("display", key); return }
        const wanted = String(next)
        let change = null
        if (key === "resolution") {
            const res = (out.resolutions ?? []).find(entry => `${entry.width}x${entry.height}` === wanted)
            const best = (res?.rates ?? []).slice().sort((a, b) => b.rate - a.rate)[0]
            if (!best) return
            change = { mode: `${wanted}@${best.rate_string}` }
        } else if (key === "rate") change = { mode: `${out.current_resolution}@${wanted}` }
        else if (key === "scale") change = { scale: Number(next) }
        else if (key === "transform") change = { transform: Math.max(0, root._transforms.indexOf(wanted)) }
        else if (key === "vrr") change = { vrr: wanted !== "off" }
        else if (key === "hdr") change = { colorMode: wanted === "on" ? "hdr" : wanted === "wide" ? "wide" : "srgb" }
        else if (key === "on") {
            const on = next === true || next === "true"
            if (!on && root.activeOutputs.length < 2) return
            change = { enabled: on }
        } else if (key === "main") {
            if (!(next === true || next === "true") || out.main) return
            // The main screen sits at the origin: every screen moves with it, as Ryoku's Displays page does.
            const dx = out.position.x, dy = out.position.y
            Config.setNestedValue("display.primaryMonitor", out.name)
            root._apply(root.outputs.map(entry => Object.assign({}, entry.layout, { x: entry.position.x - dx, y: entry.position.y - dy })))
            return
        }
        if (!change) return
        const before = root.outputs.map(entry => entry.layout)
        const after = root._layoutWith(out.name, change)
        if (JSON.stringify(before) === JSON.stringify(after)) return
        // What can leave a person without a picture waits for Keep; the rest is simply set.
        if (["resolution", "rate", "scale", "transform", "on", "hdr"].includes(key)) {
            root.pending = { output: out.name, key: key, value: wanted, previous: String(root.displayValue(key)), before: before }
            root.secondsLeft = root.revertAfter
            countdown.restart()
        }
        root._apply(after)
    }
    function place(side: string): void {
        const out = root.output, other = root.neighbour(out)
        if (!out || !other || side === root.placeOf(out, other)) return
        const a = root.logicalRect(out), b = root.logicalRect(other)
        const at = side === "right" ? { x: b.x + b.width, y: b.y } : side === "left" ? { x: b.x - a.width, y: b.y }
            : side === "below" ? { x: b.x, y: b.y + b.height } : { x: b.x, y: b.y - a.height }
        const layout = {}
        for (const entry of root.activeOutputs) {
            const rect = root.logicalRect(entry)
            layout[entry.name] = entry.name === out.name ? at : { x: rect.x, y: rect.y }
        }
        root.arrange(layout)
    }
    // Where a dragged screen comes to rest: against the nearest edge of another, never over one, corners and centres
    // caught when close. `rects` are logical { name, x, y, width, height }; returns every screen's place, the
    // top-left one at 0,0, ready for arrange().
    function settle(rects: var, name: string, x: real, y: real): var {
        const moved = rects.find(rect => rect.name === name)
        const others = rects.filter(rect => rect.name !== name)
        if (!moved) return {}
        let best = null
        const catchAt = Math.max(moved.width, moved.height) * 0.12
        const near = (at, marks) => {
            let pick = at, gap = catchAt
            for (const mark of marks) if (Math.abs(mark - at) <= gap) { pick = mark; gap = Math.abs(mark - at) }
            return pick
        }
        const clamp = (at, low, high) => Math.max(low, Math.min(high, at))
        for (const other of others) {
            const alongY = near(clamp(y, other.y - moved.height + 1, other.y + other.height - 1), [other.y, other.y + other.height - moved.height, other.y + (other.height - moved.height) / 2])
            const alongX = near(clamp(x, other.x - moved.width + 1, other.x + other.width - 1), [other.x, other.x + other.width - moved.width, other.x + (other.width - moved.width) / 2])
            const tries = [{ x: other.x + other.width, y: alongY }, { x: other.x - moved.width, y: alongY }, { x: alongX, y: other.y + other.height }, { x: alongX, y: other.y - moved.height }]
            for (const at of tries) {
                const over = others.some(rect => at.x < rect.x + rect.width && at.x + moved.width > rect.x && at.y < rect.y + rect.height && at.y + moved.height > rect.y)
                const far = Math.hypot(at.x - x, at.y - y)
                if (!over && (!best || far < best.far)) best = { x: Math.round(at.x), y: Math.round(at.y), far: far }
            }
        }
        const placed = rects.map(rect => rect.name === name && best ? Object.assign({}, rect, { x: best.x, y: best.y }) : rect)
        const left = Math.min(...placed.map(rect => rect.x)), top = Math.min(...placed.map(rect => rect.y))
        const layout = {}
        for (const rect of placed) layout[rect.name] = { x: rect.x - left, y: rect.y - top }
        return layout
    }
    // Saves where every screen sits ({ name: { x, y } }, logical pixels) through Ryoku's display writer.
    function arrange(layout: var): void {
        if (Object.keys(layout).length === 0 || applier.running) return
        root.outputs = root.withMain(root.outputs.map(out => layout[out.name]
            ? Object.assign({}, out, { position: layout[out.name], layout: Object.assign({}, out.layout, { x: Math.round(layout[out.name].x), y: Math.round(layout[out.name].y) }) })
            : out))
        root.revision++
        root._apply(root.outputs.map(out => out.layout))
    }
    function keepDisplay(): void {
        if (!root.pending) return
        countdown.stop()
        root.pending = null
    }
    function revertDisplay(): void {
        const change = root.pending
        if (!change) return
        countdown.stop()
        root.pending = null
        root._apply(change.before)
    }
    Timer {
        id: countdown
        interval: 1000
        repeat: true
        onTriggered: {
            root.secondsLeft--
            if (root.secondsLeft <= 0) root.revertDisplay()
        }
    }
    Process {
        id: applier
        stderr: StdioCollector { id: applyErr }
        onExited: (code) => {
            if (code !== 0) {
                const lines = applyErr.text.split("\n").map(line => line.trim().replace(/^ryoku-hub:\s*/, "")).filter(line => line.length > 0)
                root.error = Translation.tr("Your displays did not take the change: %1").arg(lines.pop() ?? Translation.tr("no reason given"))
                root.errorFile = ""
                countdown.stop()
                root.pending = null
            }
            outputsSettle.restart()
        }
    }
}
