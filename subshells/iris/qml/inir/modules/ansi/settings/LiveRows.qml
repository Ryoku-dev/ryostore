import QtQuick
import inir.services
import inir.modules.common

// The rows that are no key of a config but what this computer has now: the apps with a way of their own to open, where the
// sound goes, who notifies, how Niri moves. Each reads itself (`get`) and writes itself (`put`).
QtObject {
    id: root

    required property var host
    function of(name: string): var {
        switch (name) {
        case "rules": return root.rules
        case "moves": return root.moves
        case "width": return root.width
        case "workspaces": return root.workspaces
        case "output": return root.output
        case "input": return root.input
        case "playing": return root.playing
        case "notifying": return root.notifying
        }
        return []
    }
    function row(id: string, type: string, title: string, more: var): var {
        const made = Object.assign({ act: "live:" + id, live: true, type: type, title: title, label: "", note: "", options: [] }, more)
        made.options = made.options.map(option => ({ value: option[0], label: option[1] }))
        return made
    }

    // ── How each app opens ──────────────────────────────────────────────
    property string open: ""        // the app whose rule is unfolded
    function appName(app: string): string { return AppSearch.cleanAppName(AppSearch.lookupDesktopEntry(app)?.name) || app }
    readonly property var ways: [["", Translation.tr("As usual")], ["tiled", Translation.tr("Tiled")], ["floating", Translation.tr("Floating")], ["maximized", Translation.tr("Maximized")], ["fullscreen", Translation.tr("Fullscreen")]]
    function place(workspace: var): string { return typeof workspace === "number" ? Translation.tr("Workspace %1").arg(workspace) : String(workspace ?? "") }
    function told(rule: var): string {
        const words = []
        if (rule.open) words.push(root.ways.find(way => way[0] === rule.open)?.[1] ?? "")
        if (root.place(rule.workspace).length > 0) words.push(root.place(rule.workspace))
        if (rule.screen) words.push(CompositorConfig.screenName(CompositorConfig.outputs.find(out => out.name === rule.screen) ?? { name: rule.screen }))
        if (rule.width > 0) words.push(Math.round(rule.width * 100) + "%")
        if (rule.opacity < 1) words.push(Translation.tr("See-through"))
        if (rule.hidden) words.push(Translation.tr("Hidden from captures"))
        if (rule.attention) words.push(rule.attention === "mark" ? Translation.tr("Only a mark") : Translation.tr("Comes forward"))
        if (rule.grab) words.push(Translation.tr("Keeps the pointer inside"))
        return words.length > 0 ? words.join(", ") : Translation.tr("As usual")
    }
    function addApp(app: string): void {
        CompositorConfig.appRules.put(app, { app: app, title: "", open: "floating", workspace: "", screen: "", opacity: 1, hidden: false, width: 0, extra: {} })
        root.open = app
    }
    // The apps open now, then every other.
    function appMenu(): var {
        const taken = CompositorConfig.appRules.rules.map(rule => rule.app), list = []
        const add = (app, name) => { if (app.length > 0 && !taken.includes(app)) { taken.push(app); list.push({ text: name, raw: true, run: () => root.addApp(app) }) } }
        for (const win of Array.from(NiriService.windows ?? [])) add(String(win?.app_id ?? ""), root.appName(String(win?.app_id ?? "")))
        for (const entry of AppSearch.list) add(String(entry.id).replace(/\.desktop$/, ""), String(entry.name))
        return list
    }
    readonly property var rules: {
        const from = CompositorConfig.appRules
        if (!from || !from.niri && !from.umbriel) return []
        const out = []
        for (const rule of from.rules) {
            const app = rule.app, unfolded = root.open === app
            const set = change => from.put(app, Object.assign({}, from.rule(app), change))
            const field = (key, type, title, more) => out.push(root.row("rule." + app + "." + key, type, title, Object.assign({ deep: true, settles: true, get: () => from.rule(app)?.[key], put: value => set({ [key]: value }) }, more)))
            out.push(root.row("rule." + app, "action", root.appName(app), { proper: true, button: root.told(rule), run: () => root.open = unfolded ? "" : app }))
            if (!unfolded) continue
            field("open", "choice", Translation.tr("Opens"), { options: root.ways })
            if (from.has("workspace")) field("workspace", "choice", Translation.tr("On workspace"), { raw: true, options: [["", Translation.tr("Any")]].concat(Array.from({ length: from.positions }, (_, i) => [i + 1, String(i + 1)]), from.workspaceNames.map(name => [name, name])) })
            if (from.has("screen")) field("screen", "choice", Translation.tr("On screen"), { raw: true, options: [["", Translation.tr("Any")]].concat(CompositorConfig.outputs.map(one => [one.name, CompositorConfig.screenName(one)])) })
            field("width", "level", Translation.tr("Width"), { from: 0.1, to: 1, step: 0.05, unit: "percent", fit: 0, fitLabel: "Automatic" })
            field("opacity", "level", Translation.tr("How solid"), { from: 0.3, to: 1, step: 0.05, unit: "percent" })
            field("hidden", "switch", Translation.tr("Hidden from captures"), { note: "Screenshots, recordings and screen sharing show a blank where its windows are" })
            if (from.has("attention")) field("attention", "choice", Translation.tr("When it asks for attention"), { options: [["", Translation.tr("As usual")], ["focus", Translation.tr("Comes forward")], ["mark", Translation.tr("Only a mark")]], note: "A link opened, a new message. As usual lets Niri decide." })
            if (from.has("grab")) field("grab", "switch", Translation.tr("Keeps the pointer inside"), { note: "While it has the focus, for games that let it slip to the other screen." })
            field("title", "text", Translation.tr("Only windows titled"), { placeholder: Translation.tr("Every window"), note: "Words its title holds, for one kind of window of the app" })
            out.push(root.row("rule." + app + ".gone", "action", "", { deep: true, danger: true, button: "Forget this app", run: () => { root.open = ""; from.put(app, null) } }))
        }
        out.push(root.row("rule", "action", Translation.tr("Another app"), { button: "Add", menu: () => root.appMenu(),
            note: from.error ? Translation.tr("The compositor did not take it: %1").arg(from.error) : from.unread ? "The compositor's file cannot be read, so nothing is written there" : "How and where its windows open, from the next one on" }))
        return out
    }

    // ── How windows move and open ───────────────────────────────────────
    readonly property var moves: {
        if (!CompositorService.niriNative) return []
        if (!NiriAnimationPresets.loaded) { Qt.callLater(NiriAnimationPresets.ensure); return [] }
        return [root.row("moves", "choice", Translation.tr("How they move"), { draw: "moves", raw: true, options: NiriAnimationPresets.presets.map(one => [one.id, Translation.tr(one.name)]), get: () => NiriAnimationPresets.activeId, put: id => NiriAnimationPresets.apply(id),
            fallback: NiriAnimationPresets.defaultId, note: NiriAnimationPresets.error || String(NiriAnimationPresets.activePreset?.description ?? "") })]
    }
    readonly property var width: {
        CompositorConfig.revision
        const spec = { comp: "layout", key: "new-width", fallback: 0.5 }
        if (!CompositorConfig.has("layout", "new-width") || String(CompositorConfig.value({ comp: "layout", key: "mode", fallback: "scrolling" }) || "scrolling") !== "scrolling") return []
        const steps = [0.333, 0.5, 0.667, 1]
        return [root.row("width", "choice", Translation.tr("New windows take"), { draw: "width", options: [[0.333, "A third"], [0.5, "Half"], [0.667, "Two thirds"], [1, "Whole"]], fallback: 0.5,
            get: () => { const now = Number(CompositorConfig.value(spec)) || 0.5; return steps.find(step => Math.abs(step - now) < 0.02) ?? now }, put: value => CompositorConfig.set(spec, value) })]
    }
    readonly property var workspaces: {
        CompositorConfig.revision
        if (CompositorConfig.output?.enabled === false || !CompositorConfig.has("display", "workspaces")) return []
        const kept = CompositorConfig.displayValue("workspaces"), fixed = kept !== "dynamic", key = fixed ? "workspaces" : "min-workspaces"
        return [root.row("workspaces", "choice", Translation.tr("Workspaces"), { options: [["dynamic", "As many as needed"], ["fixed", "Always the same"]], get: () => fixed ? "fixed" : "dynamic", put: value => CompositorConfig.applyDisplay("workspaces", value === "fixed" ? 4 : "dynamic") }),
            root.row("workspaces.count", "level", fixed ? Translation.tr("How many") : Translation.tr("At least"), { from: 1, to: 10, step: 1, settles: true, get: () => Number(CompositorConfig.displayValue(key)) || 1, put: value => CompositorConfig.applyDisplay(key, value) }),
            root.row("workspaces.loop", "switch", Translation.tr("The last leads to the first"), { get: () => CompositorConfig.displayValue("cyclic") === true, put: value => CompositorConfig.applyDisplay("cyclic", value) }),
            root.row("workspaces.axis", "choice", Translation.tr("They stand"), { options: [["vertical", "One over another"], ["horizontal", "Side by side"]], get: () => String(CompositorConfig.displayValue("workspace-axis") || "vertical"), put: value => CompositorConfig.applyDisplay("workspace-axis", value) })]
    }

    // ── Sound ───────────────────────────────────────────────────────────
    function device(id: string, title: string, list: var, now: var, take: var): var {
        return root.row(id, "choice", title, { raw: true, listed: true, options: list.map(node => [String(node.name), Audio.friendlyDeviceName(node)]), get: () => String(now?.name ?? ""), put: name => { const node = list.find(one => String(one.name) === String(name)); if (node) take(node) } })
    }
    readonly property var output: [
        root.device("out", Translation.tr("Sound plays on"), Audio.outputDevices, Audio.defaultSink, node => Audio.setDefaultSink(node)),
        root.row("out.level", "level", Translation.tr("Volume"), { from: 0, to: Audio.ceiling, step: 0.01, unit: "percent", get: () => Audio.value, put: value => Audio.setSinkVolume(value) }),
        root.row("out.muted", "switch", Translation.tr("Muted"), { get: () => Audio.sink?.audio?.muted ?? false, put: () => Audio.toggleMute() })
    ]
    readonly property var input: Audio.inputDevices.length === 0 ? [] : [
        root.device("in", Translation.tr("Microphone"), Audio.inputDevices, Audio.source, node => Audio.setDefaultSource(node)),
        root.row("in.level", "level", Translation.tr("Level"), { from: 0, to: 1, step: 0.01, unit: "percent", get: () => Audio.micVolume, put: value => Audio.setSourceVolume(value) }),
        root.row("in.muted", "switch", Translation.tr("Muted"), { get: () => Audio.micMuted, put: () => Audio.toggleMicMute() })
    ]
    readonly property var playing: Audio.outputAppNodes.filter(node => node?.audio).map(node => root.row("app." + node.id, "level", Audio.appNodeDisplayName(node), { proper: true, from: 0, to: 1, step: 0.01, unit: "percent",
        get: () => node.audio?.volume ?? 0, put: value => { if (node.audio) node.audio.volume = value } }))

    // ── Who notifies ────────────────────────────────────────────────────
    readonly property var never: Array.from(Config.options?.notifications?.blockedApps ?? [])
    readonly property var quiet: Array.from(Config.options?.notifications?.silentApps ?? [])
    function notify(key: string, how: string): void {
        Config.setNestedValue("notifications.blockedApps", root.never.filter(one => one !== key).concat(how === "never" ? [key] : []))
        Config.setNestedValue("notifications.silentApps", root.quiet.filter(one => one !== key).concat(how === "quiet" ? [key] : []))
    }
    readonly property var notifying: {
        const names = {}
        const known = {}
        for (const notif of Notifications.list) {
            const memo = String(notif.desktopEntry ?? "") + "|" + String(notif.appName ?? "")
            if (known[memo]) continue
            known[memo] = true
            const key = Notifications.appKey(notif)
            if (key.length > 0 && !names[key]) { const who = AppSearch.appIdentity([notif.desktopEntry, notif.appName], ""); names[key] = who.entry ? who.name : String(notif.appName || key) }
        }
        for (const key of root.never.concat(root.quiet)) if (!names[key]) names[key] = AppSearch.appIdentity(key, "").name || key
        return Object.keys(names).sort((a, b) => names[a].localeCompare(names[b])).map(key => root.row("notify." + key, "choice", names[key], { proper: true, options: [["shown", "Shown"], ["quiet", "Quietly"], ["never", "Never"]], fallback: "shown",
            get: () => root.never.includes(key) ? "never" : root.quiet.includes(key) ? "quiet" : "shown", put: how => root.notify(key, how) }))
    }
}
