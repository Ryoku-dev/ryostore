pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common
import inir.services.deferred
import shell.services as Ryoku

// The community catalogue every family's Hub page sees, in upstream's Hub API, served by RyoStore. Upstream ran
// `inir hub` over the inir-hub index; under Ryoku the catalogue is RyoStore's (`ryostore catalog`: every source the
// person enabled, offline from its snapshot), and installs, updates and removals are RyoStore transactions
// (`ryostore install|remove <category> <id>`), never downloads into the shell's folder. Sources are RyoStore's
// (`ryostore sources list|add|remove`). Using an item goes where Ryoku wears it: a shell through
// `ryoku-shell shells apply`, a colour scheme through `ryoku-shell theme`, the rest on their Ryoku Settings page
// (`ryostore settings <category> [id]`). Nothing here touches the network on its own: a page asks with refresh().
//
// Upstream's votes, reactions and install counts were published to the hub's relays. That sends what the person
// did to a third party (the telemetry exclusion), so a vote or a reaction is kept on this computer only, counted
// with nobody else's, and sharing stays off.
Singleton {
    id: root

    property var items: []
    // RyoStore's rows and the maker's own community widgets (scripts/shima/makerhub.py), shown together.
    property var _store: []
    property var _maker: []
    property bool _makerAgreed: false
    property var _makerWarned: ({})
    readonly property string makerWarning: Translation.tr("Made by others, not checked by Ryoku. It runs with your rights. Press again to accept.")
    property var sources: []
    property bool loaded: false
    readonly property bool loading: catalogProcess.running
    // RyoStore is part of Ryoku; this is only true when its command could not run at all.
    property bool cliMissing: false
    property string error: ""
    property real checkedAt: 0
    // Offline the pages keep the last list they had and say so; back online they read it again.
    readonly property bool online: Network.online
    // id -> "install" | "update" | "remove" while queued or running; id -> message after a failure.
    property var busy: ({})
    property var failures: ({})
    property var _queue: []
    property var _current: null
    readonly property int updates: root.items.filter(item => item.update && item.compatible).length

    signal changed(string kind, string id)

    // RyoStore decides what a new version may do before it installs it, so the pages have no permission review.
    function reviewOf(item: var): var { return null }
    function reviewText(item: var): string { return "" }
    function approveUpdate(item: var): void {}
    readonly property int readyUpdates: root.updates
    // RyoStore publishes no install counts; the pages leave the figure out at zero.
    function installCount(item: var): int { return 0 }
    function authorLinks(item: var): var {
        const page = String(item?.page ?? "")
        return page.length > 0 ? Array.from(item?.authors ?? []).map(author => ({ text: String(author), url: page, icon: "person" })) : []
    }
    function supportLinks(item: var): var {
        const repo = root._repo(item)
        return repo.length === 0 ? [] : [
            { text: Translation.tr("Item issues"), icon: "list_alt", url: `${repo}/issues` },
            { text: Translation.tr("Report a bug"), icon: "bug_report", url: root.reportUrl(item) }
        ]
    }
    // An item someone asked to see; the Hub page that is showing takes it and clears it.
    property string requestedId: ""
    // A shelf someone asked to open on (a family's "More in the Hub" for its Designs), taken the same way.
    property string requestedKind: ""
    // A shelf RyoStore has nothing on (Designs and iRiS themes live in Shima itself) opens the whole catalogue.
    function takeKind(): string {
        const kind = root.requestedKind
        root.requestedKind = ""
        return root.items.some(item => item.kind === kind) ? kind : ""
    }
    // A separate Settings window must navigate before its Hub page takes the item.
    signal navigationRequested()
    function navigateToItem(id: string): void {
        root.requestedId = ""
        root.navigationRequested()
        root.requestedId = id
        root.ensureLoaded()
    }
    function takeRequest(): string {
        const id = root.requestedId
        root.requestedId = ""
        return id
    }

    // RyoStore's categories as the page's kinds. Upstream's kind ids stay where they mean the same thing (a
    // subshell is a family, a colour scheme a theme, a plugin a widget, a dock/launcher/OSD/notification/sidebar a
    // component); the rest keep RyoStore's own category id.
    readonly property var kinds: [
        { id: "family", label: "Shells", one: "Shell", icon: "dashboard" },
        { id: "widget", label: "Plugins", one: "Plugin", icon: "widgets" },
        { id: "theme", label: "Colour themes", one: "Colour theme", icon: "palette" },
        { id: "component", label: "Components", one: "Component", icon: "extension" },
        { id: "lockscreens", label: "Lockscreens", one: "Lockscreen", icon: "lock" },
        { id: "fastfetch", label: "Fastfetch", one: "Fastfetch style", icon: "terminal" },
        { id: "fastfetch-emblems", label: "Fastfetch emblems", one: "Emblem", icon: "image" },
        { id: "vesktop-themes", label: "Vesktop themes", one: "Vesktop theme", icon: "forum" },
        { id: "iris-theme", label: "Shima themes", one: "Shima theme", icon: "style" },
        { id: "design", label: "Designs", one: "Design", icon: "brush" }
    ]
    readonly property var _kindOf: ({
        subshells: "family", plugins: "widget", colorschemes: "theme",
        docks: "component", launchers: "component", osds: "component", notifications: "component", sidebars: "component"
    })
    readonly property var permissionText: ({
        process: "Runs commands on your computer",
        network: "Talks to the internet",
        files: "Reads or writes files outside its own folder",
        inject: "Injects scripts into the site it opens"
    })
    readonly property var sorts: [
        { id: "popular", label: "Popular", icon: "local_fire_department" },
        { id: "rating", label: "Top rated", icon: "thumb_up" },
        { id: "name", label: "A to Z", icon: "sort_by_alpha" }
    ]
    readonly property string family: "iris"
    // The sources the person added (RyoStore's official ones are always on and never listed here).
    readonly property var extraSources: root.sources.filter(source => !source.official).map(source => source.source)

    function kindLabel(kind: string): string {
        return root.kinds.find(entry => entry.id === kind)?.label ?? kind
    }
    function kindName(kind: string): string {
        return root.kinds.find(entry => entry.id === kind)?.one ?? kind
    }
    function featuredFor(family: string): var {
        const usable = root.items.filter(item => root.fits(item, family) && item.compatible !== false)
        if (usable.length === 0)
            return null
        const picked = usable.filter(item => item.featured === true)
        return (picked.length > 0 ? picked : usable)[0]
    }
    function reachTitle(item: var): string {
        if (item?.orphan) return Translation.tr("Not in the catalogue")
        if (root._isMaker(item)) return Translation.tr("Made by others")
        return Array.from(item?.permissions ?? []).length > 0 ? Translation.tr("What it can do") : Translation.tr("Reviewed for RyoStore")
    }
    function reachText(item: var): string {
        if (root._isMaker(item))
            return Translation.tr("Not checked by Ryoku: it runs with your rights. It comes from the maker's widget hub, at one fixed commit, only when you install it.")
        return item?.official ? Translation.tr("Ryoku reviewed it before it reached RyoStore, and RyoStore installs it in its own folder.")
            : Translation.tr("It comes from %1. RyoStore installs it in its own folder; add only sources you trust.").arg(String(item?.sourceName ?? item?.source ?? ""))
    }
    function find(id: string): var {
        return root.items.find(item => item.id === id) ?? null
    }
    function fits(item: var, family: string): bool {
        const families = Array.from(item?.families ?? [])
        return families.length === 0 || families.includes(family)
    }
    function matches(item: var, kind: string, query: string, installedOnly: bool): bool {
        if (kind.length > 0 && item.kind !== kind)
            return false
        if (installedOnly && !root.owned(item))
            return false
        const terms = String(query ?? "").toLowerCase().split(/\s+/).filter(term => term.length > 0)
        if (terms.length === 0)
            return true
        const text = [item.name, item.summary, item.id].concat(Array.from(item.tags ?? []), Array.from(item.authors ?? []))
            .join(" ").toLowerCase()
        return terms.every(term => text.includes(term))
    }
    // The one state a card shows, upstream's set: "installing" | "updating" | "removing", then "failed", "active" or
    // "present" (a shell installed here), "incompatible", "update", "installed", "blocked" (downloads paused) or "get".
    function stateOf(item: var): string {
        if (!item)
            return "get"
        const running = root.busy[item.id]
        if (running !== undefined)
            return running === "remove" ? "removing" : running === "update" ? "updating" : "installing"
        if (root.failures[item.id] !== undefined)
            return "failed"
        if (item.kind === "family" && item.installed)
            return item.update && item.compatible ? "update" : item.active ? "active" : "present"
        if (item.installed)
            return item.update && item.compatible ? "update" : "installed"
        if (item.blocked)
            return "blocked"
        if (!item.compatible)
            return "incompatible"
        return "get"
    }
    function owned(item: var): bool {
        return Boolean(item?.installed)
    }
    function useFamily(id: string): void {
        Quickshell.execDetached(["ryoku-shell", "shells", "apply", String(id)])
    }
    function whereOf(item: var, family: string): string {
        if (item?.kind === "family")
            return item.active ? Translation.tr("The shell you're using")
                : item.installed ? Translation.tr("Ready to use") : Translation.tr("A whole shell")
        return root.fits(item, family) ? root.whereText(item, family) : Translation.tr("For %1").arg(root.familyNames(item))
    }
    function familyNames(item: var): string {
        if (root._isMaker(item)) return "Shima"
        const families = Array.from(item?.families ?? [])
        return families.length > 0 ? families.join(" · ") : Translation.tr("Every Ryoku shell")
    }
    // Where it shows once installed: the place Ryoku wears that category.
    function whereText(item: var, family: string): string {
        switch (String(item?.category ?? "")) {
        case "maker-widgets": return Translation.tr("Turn it on and it sits on your desktop")
        case "colorschemes": return Translation.tr("Colours Ryoku and your apps")
        case "plugins": return Translation.tr("Turn it on in Ryoku Settings › Add-ons")
        case "docks": return Translation.tr("Pick it in Edit desktop › Dock")
        case "launchers": return Translation.tr("Pick it in Ryoku Settings › App launcher")
        case "osds":
        case "notifications": return Translation.tr("Pick it in Ryoku Settings › Notifications & pop-ups")
        case "sidebars": return Translation.tr("Pick it in Ryoku Settings › Quick settings")
        case "lockscreens": return Translation.tr("Pick it in Ryoku Settings › Lock screen")
        case "fastfetch": return Translation.tr("Apply it in Ryoku Settings › Terminal")
        case "fastfetch-emblems": return Translation.tr("A logo for the terminal readout")
        case "vesktop-themes": return Translation.tr("Turn it on in Vesktop › Themes")
        }
        return ""
    }

    // Votes and reactions: the person's own, kept in hub.social.items, never published (see the header).
    readonly property var quickReactions: ["❤️", "🔥", "✨", "😂", "🤯", "👏"]
    readonly property int maxReactions: 12
    readonly property var _pickerFirst: root.quickReactions.concat(["🎉", "💯"])
    readonly property bool sharing: false
    function setSharing(on: bool): void {
        // Telemetry exclusion: RyoStore keeps no shared counts, so there is nothing to publish.
    }
    function mine(id: string): var {
        void Config.revision
        return Config.options?.hub?.social?.items?.[id] ?? ({})
    }
    function voteCount(item: var, vote: string): int {
        return root.mine(item?.id).vote === vote ? 1 : 0
    }
    function votes(item: var): int {
        return root.voteCount(item, "up") + root.voteCount(item, "down")
    }
    function liked(item: var): real {
        const n = root.votes(item)
        return n > 0 ? root.voteCount(item, "up") / n : -1
    }
    function reactionCount(item: var, emoji: string): int {
        return Array.from(root.mine(item?.id).reactions ?? []).includes(emoji) ? 1 : 0
    }
    function reactionsOf(item: var): var {
        return Array.from(root.mine(item?.id).reactions ?? []).map(emoji => ({ emoji: emoji, count: 1, mine: true }))
    }
    function canReact(id: string): bool {
        return Array.from(root.mine(id).reactions ?? []).length < root.maxReactions
    }
    function emojiSearch(query: string): var {
        const q = String(query ?? "").trim()
        const all = Emojis.list
        const glyph = entry => String(entry).split(" ")[0]
        const words = q.toLowerCase().split(/\s+/).filter(w => w.length > 0)
        const named = all.filter(entry => {
            const name = String(entry).toLowerCase()
            return words.every(w => name.indexOf(" " + w) >= 0)
        })
        const found = q.length === 0 ? all.slice(0, 160) : (named.length > 0 ? named : Emojis.fuzzyQuery(q)).slice(0, 160)
        const list = (q.length === 0 ? root._pickerFirst : []).concat(found.map(glyph))
        return list.filter((e, i) => e.length > 0 && list.indexOf(e) === i)
    }
    function vote(id: string, vote: string): void {
        const act = Object.assign({}, root.mine(id))
        act.vote = act.vote === vote ? undefined : vote
        root._setAct(id, act)
    }
    function react(id: string, emoji: string): void {
        const act = Object.assign({}, root.mine(id))
        const had = Array.from(act.reactions ?? [])
        if (!had.includes(emoji) && had.length >= root.maxReactions)
            return
        act.reactions = had.includes(emoji) ? had.filter(r => r !== emoji) : had.concat([emoji])
        root._setAct(id, act)
    }
    function _setAct(id: string, act: var): void {
        const items = Object.assign({}, Config.options?.hub?.social?.items ?? {})
        if (!act.vote && (act.reactions ?? []).length === 0)
            delete items[id]
        else
            items[id] = { vote: act.vote, reactions: act.reactions }
        Config.setNestedValue("hub.social.items", items)
    }

    function countText(n: real): string {
        n = Number(n ?? 0)
        const brief = (v, unit) => (v < 10 ? v.toFixed(1).replace(/\.0$/, "") : Math.round(v)) + unit
        return n >= 1e6 ? brief(n / 1e6, "M") : n >= 1e3 ? brief(n / 1e3, "k") : String(Math.round(n))
    }
    function _repo(item: var): string {
        return String(item?.page ?? "").match(/^https:\/\/github\.com\/[^/]+\/[^/]+/)?.[0] ?? ""
    }
    function reportUrl(item: var): string {
        const repo = root._repo(item)
        return repo ? `${repo}/issues/new?title=${encodeURIComponent(item.id + " " + item.version)}` : ""
    }
    function sizeText(bytes: real): string {
        return bytes >= 1048576 ? `${(bytes / 1048576).toFixed(1)} MB` : `${Math.max(1, Math.round(bytes / 1024))} KB`
    }
    function sorted(items: var, sort: string): var {
        const by = {
            rating: (a, b) => root.liked(b) - root.liked(a),
            name: (a, b) => String(a.name ?? "").localeCompare(String(b.name ?? ""))
        }[sort] ?? ((a, b) => (b.official ? 1 : 0) - (a.official ? 1 : 0))
        return Array.from(items ?? []).slice().sort((a, b) => by(a, b) || String(a.name ?? "").localeCompare(String(b.name ?? "")))
    }
    function changesOf(item: var): var {
        return []
    }
    function changesTitle(item: var): string {
        return Translation.tr("What's new")
    }

    // A RyoStore item in the page's shape. `installed` holds the installed version, as upstream's did.
    function _item(row: var): var {
        const category = String(row.category ?? "")
        const installedVersion = String(row.installedVersion ?? (row.installed ? row.version ?? "" : ""))
        const installed = row.installed === true || installedVersion.length > 0
        const art = String(row.art ?? "") || String(Array.from(row.screenshots ?? [])[0] ?? "")
        return {
            id: String(row.id), category: category, kind: root._kindOf[category] ?? category,
            name: String(row.name ?? row.id), summary: String(row.summary ?? row.description ?? ""),
            description: String(row.description ?? ""), tags: Array.from(row.tags ?? []),
            authors: row.author ? [String(row.author)] : [], license: String(row.license ?? ""),
            version: String(row.version ?? ""), installed: installed ? (installedVersion || String(row.version ?? "") || "installed") : "",
            update: row.updateAvailable === true, compatible: row.unavailable !== true,
            unavailableReason: String(row.unavailableReason ?? ""), blocked: row.downloadPaused === true && !installed,
            active: row.active === true, enabled: row.enabled === true, official: row.official === true,
            featured: row.metadata?.featured === true, previewUrl: art, page: String(row.upstream ?? ""),
            source: String(row.source ?? ""), sourceName: String(row.sourceName ?? ""),
            families: category === "subshells" ? [String(row.id)] : []
        }
    }

    function _isMaker(item: var): bool {
        return item?.source === "inir-hub"
    }
    function _makerName(id: string): string {
        return id.substring("inir-hub-".length)
    }
    function _makerItem(row: var, repo: string, commit: string): var {
        const installed = String(row.installed ?? "")
        return {
            id: "inir-hub-" + row.id, category: "maker-widgets", kind: "widget", name: String(row.name),
            summary: String(row.summary), description: String(row.description), tags: Array.from(row.tags ?? []),
            authors: Array.from(row.authors ?? []), license: String(row.license), version: String(row.version),
            installed: installed, update: installed.length > 0 && installed !== row.version, compatible: true,
            unavailableReason: "", blocked: false, active: false, enabled: false, official: false, featured: false,
            previewUrl: row.preview ? `https://raw.githubusercontent.com/${repo}/${commit}/widgets/${row.id}/${row.preview}` : "",
            page: `https://github.com/${repo}/tree/${commit}/widgets/${row.id}`, source: "inir-hub",
            sourceName: "The maker's hub", families: []
        }
    }
    function _merge(): void {
        root.items = root._store.concat(root._maker)
    }

    // Read the catalogue: RyoStore's snapshot, or every source again now.
    function refresh(fetchNow: bool): void {
        if (catalogProcess.running)
            return
        catalogProcess.command = fetchNow && root.online ? ["ryostore", "catalog", "--refresh"] : ["ryostore", "catalog"]
        catalogProcess.running = true
        if (!makerProcess.running) makerProcess.running = true
        if (!sourcesProcess.running) sourcesProcess.running = true
    }
    function refreshCached(): void {
        if (catalogProcess.running) {
            root._refreshSoon.restart()
            return
        }
        root.refresh(false)
    }
    function ensureLoaded(): void {
        if (!root.loaded && !catalogProcess.running)
            root.refresh(false)
    }

    function install(id: string): void {
        // The maker's widgets are strangers' code: the first install says so and waits for a second press.
        if (root._isMaker(root.find(id)) && !root._makerAgreed && !root._makerWarned[id]) {
            root._makerWarned = Object.assign({}, root._makerWarned, { [id]: true })
            root.failures = Object.assign({}, root.failures, { [id]: root.makerWarning })
            return
        }
        root._enqueue("install", id)
    }
    function update(id: string): void { root._enqueue("update", id) }
    function remove(id: string): void { root._enqueue("remove", id) }
    function updateAll(): void {
        for (const item of root.items)
            if (item.update && item.compatible)
                root._enqueue("update", item.id)
    }

    function addSource(url: string): void {
        const clean = String(url ?? "").trim()
        if (clean.length === 0 || root.extraSources.includes(clean))
            return
        root._sourceJob(["ryostore", "sources", "add", clean])
    }
    function removeSource(url: string): void {
        const source = root.sources.find(entry => entry.source === url && !entry.official)
        if (source)
            root._sourceJob(["ryostore", "sources", "remove", source.id])
    }
    function _sourceJob(command: var): void {
        if (sourceEdit.running) return
        sourceEdit.command = command
        sourceEdit.running = true
    }

    // Using a plugin is turning it on where Ryoku keeps add-ons; a plugin that is on is in use.
    function useWidget(id: string, family: string): void {
        const item = root.find(id)
        if (root._isMaker(item)) {
            Config.setNestedValue(`background.widgets.custom.${root._makerName(id)}.enable`, true)
            return
        }
        if (item)
            Quickshell.execDetached(["ryostore", "settings", item.category, item.id])
    }
    function useTheme(id: string): void {
        const item = root.find(id)
        if (item)
            Quickshell.execDetached(["ryoku-shell", "theme", item.name])
    }
    function widgetInUse(id: string, family: string): bool {
        const item = root.find(id)
        if (root._isMaker(item))
            return Config.getNestedValue(`background.widgets.custom.${root._makerName(id)}.enable`, false) === true
        return Boolean(item?.enabled)
    }

    function _enqueue(verb: string, id: string): void {
        if (root.busy[id] !== undefined || !root.find(id))
            return
        const busy = Object.assign({}, root.busy)
        busy[id] = verb
        root.busy = busy
        const failures = Object.assign({}, root.failures)
        delete failures[id]
        root.failures = failures
        root._queue = root._queue.concat([{ verb: verb, id: id }])
        root._next()
    }
    function _next(): void {
        if (actionProcess.running || root._queue.length === 0)
            return
        root._current = root._queue[0]
        root._queue = root._queue.slice(1)
        const item = root.find(root._current.id)
        // An update is RyoStore installing the newer version over the old one.
        const verb = root._current.verb === "remove" ? "remove" : "install"
        actionProcess.command = root._isMaker(item)
            ? [Directories.inir, "cli", "maker-hub", verb, root._makerName(item.id)].concat(verb === "install" && root._makerWarned[item.id] ? ["--agreed"] : [])
            : ["ryostore", verb, String(item?.category ?? ""), root._current.id]
        actionProcess.running = true
    }
    function _finish(job: var, ok: bool, message: string): void {
        const busy = Object.assign({}, root.busy)
        delete busy[job.id]
        root.busy = busy
        if (!ok) {
            const failures = Object.assign({}, root.failures)
            failures[job.id] = message.length > 0 ? message : Translation.tr("RyoStore did not finish")
            root.failures = failures
        } else {
            const item = root.find(job.id)
            if (root._isMaker(item))
                CustomWidgets.refresh()
            root.changed(String(item?.kind ?? ""), String(job.id))
        }
        root.refreshCached()
        root._next()
    }

    // Plugins under Ryoku keep their options on their own Ryoku Settings page, not in a script the Hub runs.
    readonly property var choices: ({})
    function choicesTitle(item: var): string { return "" }
    function readChoices(id: string): void {}
    function toggleChoice(id: string, choice: string): void {
        const item = root.find(id)
        if (item)
            Quickshell.execDetached(["ryostore", "settings", item.category, item.id])
    }

    property Timer _refreshSoon: Timer {
        interval: 400
        onTriggered: root.refresh(false)
    }

    Process {
        id: catalogProcess
        stdout: StdioCollector {
            id: catalogOut
            onStreamFinished: {
                let reply = null
                try { reply = JSON.parse(catalogOut.text) } catch (e) { reply = null }
                root.checkedAt = Date.now()
                root.loaded = true
                if (!reply || !Array.isArray(reply.items)) {
                    root.error = Translation.tr("RyoStore did not answer")
                    return
                }
                root.cliMissing = false
                root._store = reply.items.map(row => root._item(row))
                root._merge()
                root.error = reply.offline === true ? Translation.tr("RyoStore is offline") : ""
            }
        }
        onExited: code => {
            if (code === 127 || code === -1) {
                root.cliMissing = true
                root.loaded = true
            }
        }
    }
    Process {
        id: makerProcess
        command: [Directories.inir, "cli", "maker-hub", "list"]
        stdout: StdioCollector {
            id: makerOut
            onStreamFinished: {
                let reply = null
                try { reply = JSON.parse(makerOut.text) } catch (e) { return }
                root._makerAgreed = reply.agreed === true
                root._maker = Array.from(reply.widgets ?? []).map(row => root._makerItem(row, reply.repo, reply.commit))
                root._merge()
            }
        }
    }
    Process {
        id: sourcesProcess
        command: ["ryostore", "sources", "list", "--json"]
        stdout: StdioCollector {
            id: sourcesOut
            onStreamFinished: {
                let reply = null
                try { reply = JSON.parse(sourcesOut.text) } catch (e) { reply = null }
                root.sources = Array.from(reply?.sources ?? []).filter(source => source.enabled !== false).map(source => ({
                    id: String(source.id ?? ""), name: String(source.name ?? ""), source: String(source.url ?? ""),
                    official: source.official === true,
                    count: root.items.filter(item => item.source === source.id).length,
                    error: String(source.status ?? "ok") === "ok" ? "" : String(source.note ?? source.status ?? "")
                }))
            }
        }
    }
    Process {
        id: sourceEdit
        stderr: StdioCollector { id: sourceEditErr }
        onExited: code => {
            if (code !== 0)
                root.error = sourceEditErr.text.trim()
            root._refreshSoon.restart()
        }
    }
    Process {
        id: actionProcess
        stderr: StdioCollector { id: actionErr }
        onExited: code => {
            const job = root._current
            root._current = null
            if (job)
                root._finish(job, code === 0, actionErr.text.trim())
        }
    }

    Connections {
        target: Network
        function onOnlineChanged(): void {
            if (Network.online && root.loaded)
                root.refresh(false)
        }
    }

    /// RyoStore as the running shell's Hub page sees it: these queue the same RyoStore transactions the page does.
    IpcHandler {
        target: "shimaHub"
        /// Read every source again now
        function refresh(): string {
            root.refresh(true)
            return "fetching"
        }
        /// Queue an install
        function install(id: string): string {
            root.install(id)
            return `queued ${id}`
        }
        /// Queue a removal
        function remove(id: string): string {
            root.remove(id)
            return `queued ${id}`
        }
        /// Queue an update; `all` (or nothing) updates everything that has one
        function update(id: string): string {
            if (id.length === 0 || id === "all")
                root.updateAll()
            else
                root.update(id)
            return "queued"
        }
        /// Put an installed item to use: a shell applied, a colour scheme worn, the rest opened where Ryoku picks it
        function use(id: string): string {
            const item = root.find(id)
            if (!item || !item.installed)
                return `not installed: ${id}`
            if (item.kind === "family") root.useFamily(id)
            else if (item.kind === "theme") root.useTheme(id)
            else Quickshell.execDetached(["ryostore", "settings", item.category, item.id])
            return `${id} in use`
        }
        /// Open that item's page in the Hub page that shows next (or is showing)
        function openItem(id: string): string {
            root.requestedId = id
            root.ensureLoaded()
            return id
        }
        /// JSON: loaded, item count, installed ids, updates, what is running, failures, last error
        function status(): string {
            return JSON.stringify({ loaded: root.loaded, items: root.items.length,
                installed: root.items.filter(item => item.installed).map(item => item.id),
                updates: root.updates, busy: root.busy, failures: root.failures, error: root.error })
        }
        /// Something was installed outside the shell: read the catalogue again
        function changed(kind: string): string {
            for (const entry of root.kinds)
                if (kind.length === 0 || kind === "all" || entry.id === kind)
                    root.changed(entry.id, "")
            root.refreshCached()
            return kind.length === 0 ? "all" : kind
        }
    }
}
