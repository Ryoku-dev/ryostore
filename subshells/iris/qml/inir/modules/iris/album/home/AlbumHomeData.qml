pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.iris.dock
import inir.modules.iris.pieces
import inir.modules.iris.state
import inir.modules.iris.widgets
import inir.modules.shared.background.widgets.recentCards

// What Home lays out, as shelves of one kind of thing: { key, name, detail, picture | file | icon | glyph, on, act(),
// drop(), dropName }. A shelf is drawn as cards ("wide", "square") or as rows ("rows"); what a thing is never changes how
// its card reads. Nothing is read while Home is closed: each shelf keeps what it last held, so a Home opened again is
// already laid out.
Item {
    id: root

    property bool live: false
    signal leave()
    // Leaves first, so what is asked for (a capture, a picker) finds the desktop and not this page.
    property var after: null
    function go(what: var): void { root.after = what; root.leave(); later.restart() }
    Timer { id: later; interval: 260; onTriggered: { const what = root.after; root.after = null; what?.() } }

    readonly property var known: ["apps", "windows", "wallpapers", "day", "files", "tools"]
    readonly property var order: {
        const said = Array.from(Config.options?.iris?.home?.order ?? []).filter(id => root.known.includes(id))
        return said.concat(root.known.filter(id => !said.includes(id)))
    }
    readonly property var hidden: Array.from(Config.options?.iris?.home?.hidden ?? [])
    function shows(id: string): bool { return !root.hidden.includes(id) }
    function toggle(id: string): void {
        Config.setNestedValue("iris.home.hidden", root.shows(id) ? root.hidden.concat([id]) : root.hidden.filter(one => one !== id))
    }
    function move(id: string, step: int): void {
        const next = root.order.slice()
        const at = next.indexOf(id)
        const to = at + step
        if (to < 0 || to >= next.length) return
        next.splice(at, 1)
        next.splice(to, 0, id)
        Config.setNestedValue("iris.home.order", next)
    }
    function shelf(id: string): var {
        return ({ windows: root.windows, wallpapers: root.wallpapers, day: root.day, apps: root.apps, files: root.files, tools: root.tools })[id]
    }

    // ── Open windows ──
    readonly property var open: {
        const out = []
        if (!root.live) return out
        for (const app of IrisDockOrder.running)
            for (const window of (app.toplevels ?? [])) out.push({ app: app, window: window })
        return out
    }
    function nameOf(appId: string): string { return AppSearch.lookupDesktopEntry(appId)?.name ?? appId }
    property var windows: ({ title: Translation.tr("Open now"), shape: "wide", items: [] })
    onWindowsNowChanged: if (root.windowsNow) root.windows = root.windowsNow
    readonly property var windowsNow: !root.live ? null : ({
        title: Translation.tr("Open now"), shape: "wide",
        empty: Translation.tr("No windows are open"),
        items: root.open.map(one => {
            const id = one.window.niriWindowId
            void WindowPreviewService.previewCache
            return {
                key: "w" + IrisDockOrder.windowKey(one.window),
                name: String(one.window.title ?? "") || root.nameOf(one.app.appId),
                detail: root.nameOf(one.app.appId),
                picture: id !== undefined ? WindowPreviewService.getPreviewUrl(id) : "",
                icon: IrisPieces.appIcon(one.app.appId),
                on: one.window.activated ?? false,
                act: () => root.go(() => {
                    if (CompositorService.isNiri && id !== undefined) NiriService.focusWindow(id)
                    else one.window.activate()
                }),
                drop: IrisDockOrder.canClose(one.window) ? () => IrisDockOrder.closeWindow(one.window) : null,
                dropName: Translation.tr("Close")
            }
        })
    })
    onLiveChanged: if (root.live) shots.restart()
    onOpenChanged: if (root.live) shots.restart()
    Timer {
        id: shots
        interval: 60
        onTriggered: {
            const ids = root.open.map(one => one.window.niriWindowId).filter(id => id !== undefined)
            if (ids.length > 0) WindowPreviewService.captureForTaskView(ids, 15000)
        }
    }

    // ── Wallpapers: the last ones worn, then the folder's ──
    readonly property string worn: FileUtils.trimFileProtocol(String(Wallpapers.effectiveWallpaperPath ?? ""))
    // The one put on from here stays where it is, instead of running to the head of the row under the hand.
    property var recent: []
    readonly property var folder: root.live ? Array.from(Wallpapers.wallpapers).map(String) : []
    property var wallpapers: ({ title: Translation.tr("Wallpapers"), shape: "wide", items: [] })
    onWallpapersNowChanged: if (root.wallpapersNow) root.wallpapers = root.wallpapersNow
    readonly property var wallpapersNow: !root.live ? null : ({
        title: Translation.tr("Wallpapers"), shape: "wide",
        more: () => root.go(() => GlobalStates.wallpaperSelectorOpen = true),
        items: root.recent.concat(root.folder.filter(path => !root.recent.includes(path)).slice(0, 24)).map(path => ({
            key: "p" + path,
            name: decodeURIComponent(path.split("/").pop().replace(/\.[^.]+$/, "")),
            detail: path === root.worn ? Translation.tr("On the desktop") : "",
            file: path,
            glyph: "wallpaper",
            on: path === root.worn,
            act: () => Wallpapers.select(path)
        }))
    })

    // ── The day: what is next, and what is left to do ──
    property var day: ({ title: Translation.tr("Your day"), shape: "rows", items: [] })
    onDayNowChanged: if (root.dayNow) root.day = root.dayNow
    readonly property var dayNow: {
        if (!root.live) return null
        const now = DateTime.clock.date
        const items = []
        {
            for (const event of Array.from(IrisFaceData.upcomingEvents(now, 7) ?? []).slice(0, 12)) {
                const at = IrisFaceData.eventDate(event)
                const today = at.toDateString() === now.toDateString()
                const when = IrisFaceData.capitalized(today ? Translation.tr("Today") : Translation.locale.toString(at, "dddd d"))
                items.push({
                    key: "e" + (event.id ?? "") + at.getTime(),
                    name: String(event.title ?? event.summary ?? ""),
                    detail: event.allDay ? when : when + " · " + IrisFaceData.clockText(at),
                    glyph: "event",
                    on: today,
                    act: () => root.go(() => GlobalStates.openSidebarRight(""))
                })
            }
            Todo.list.forEach((task, index) => {
                if (task.done) return
                items.push({
                    key: "t" + index + task.content,
                    name: task.content,
                    detail: Translation.tr("Task"),
                    glyph: "radio_button_unchecked",
                    act: () => Todo.markDone(index)
                })
            })
        }
        return { title: Translation.tr("Your day"), shape: "rows", items: items, empty: Translation.tr("Nothing planned, nothing pending") }
    }

    // ── Apps, all of them: the ones used most this week, then the Dock's, then the rest by name ──
    property var apps: ({ title: Translation.tr("Apps"), shape: "icons", items: [], more: true })
    onAppsNowChanged: if (root.appsNow) root.apps = root.appsNow
    readonly property var appsNow: {
        if (!root.live) return null
        const items = []
        {
            const seen = new Set()
            const running = new Set(IrisDockOrder.running.map(app => AppSearch.lookupDesktopEntry(app.appId)?.id ?? app.appId))
            const add = (entry, icon) => {
                if (!entry || seen.has(entry.id)) return
                seen.add(entry.id)
                items.push({ key: "a" + entry.id, name: AppSearch.cleanAppName(entry.name) || entry.id, icon: icon, on: running.has(entry.id),
                    act: () => root.go(() => AppSearch.launchEntry(entry)) })
            }
            const byId = id => add(AppSearch.lookupDesktopEntry(id), IrisPieces.appIcon(id))
            if (ScreenTime.enabled) ScreenTime.getAppList(7).filter(one => one.seconds > 300).slice(0, 12).forEach(app => byId(app.originalId))
            IrisDockOrder.apps.forEach(app => byId(app.appId))
            Array.from(AppSearch.list).sort((a, b) => String(a.name).localeCompare(String(b.name))).forEach(entry => add(entry, entry.icon))
        }
        return { title: Translation.tr("Apps"), shape: "icons", items: items, more: true }
    }

    // ── What came in: captures and downloads ──
    Loader {
        id: found
        active: root.live && root.shows("files")
        sourceComponent: RecentFiles {}
    }
    function ago(time: real): string {
        const minutes = Math.max(0, Math.round((DateTime.clock.date.getTime() - time) / 60000))
        return minutes < 1 ? Translation.tr("Now") : minutes < 60 ? Translation.tr("%1 min ago").arg(minutes)
            : minutes < 1440 ? Translation.tr("%1 h ago").arg(Math.round(minutes / 60)) : Translation.locale.toString(new Date(time), "d MMM")
    }
    property var files: ({ title: Translation.tr("Captures and downloads"), shape: "square", items: [] })
    onFilesNowChanged: if (root.filesNow) root.files = root.filesNow
    readonly property var filesNow: !root.live || !(found.item?.files?.length > 0) ? null : ({
        title: Translation.tr("Captures and downloads"), shape: "square",
        items: Array.from(found.item?.files ?? []).map(one => ({
            key: "f" + one.path, name: one.name, detail: root.ago(one.time),
            file: one.image ? one.path : "", glyph: one.image ? "image" : "draft",
            act: () => root.go(() => Quickshell.execDetached(["xdg-open", one.path])),
            drop: () => root.go(() => Quickshell.execDetached(["xdg-open", one.path.slice(0, one.path.lastIndexOf("/"))])),
            dropGlyph: "folder_open", dropName: Translation.tr("Open folder")
        }))
    })

    // ── What the shell can do, in sight ──
    // Said as the person would, not as the action's list does: [glyph, name, what for, how].
    function run(id: string): var { return () => GlobalActions.runById(id, "") }
    readonly property var toolList: [
        ["dashboard_customize", Translation.tr("Edit the desktop"), Translation.tr("Widgets, wallpaper and style"), () => GlobalStates.widgetEditMode = true],
        ["wallpaper", Translation.tr("Wallpaper gallery"), Translation.tr("Yours and the web's"), () => GlobalStates.wallpaperSelectorOpen = true],
        ["adjust", "Orbit", Translation.tr("Every window, by workspace"), () => IrisState.orbitOpen = true],
        ["screenshot_region", Translation.tr("Screenshot"), Translation.tr("A region, a window or it all"), root.run("screenshot")],
        ["videocam", Translation.tr("Screen recording"), Translation.tr("Starts now, stops from the Island"), root.run("screen-record")],
        ["colorize", Translation.tr("Pick a colour"), Translation.tr("From anywhere on the screen"), root.run("color-picker")],
        ["content_paste", Translation.tr("Clipboard"), Translation.tr("All you copied"), root.run("open-clipboard")],
        ["music_cast", Translation.tr("Recognize music"), Translation.tr("Which song is this"), root.run("music-recognition")],
        ["tune", Translation.tr("Control Center"), Translation.tr("Network, sound and light"), () => GlobalStates.controlPanelOpen = true],
        ["left_panel_open", Translation.tr("Focus"), Translation.tr("Tasks, notes and timers"), () => GlobalStates.openSidebarLeft("")],
        ["right_panel_open", Translation.tr("Today"), Translation.tr("Calendar and notifications"), () => GlobalStates.openSidebarRight("")],
        ["keyboard", Translation.tr("On-screen keyboard"), Translation.tr("Type with the pointer"), root.run("toggle-osk")],
        ["keyboard_command_key", Translation.tr("Keyboard shortcuts"), Translation.tr("Every key and what it does"), root.run("open-cheatsheet")],
        ["point_scan", Translation.tr("Crosshair"), Translation.tr("A mark at the centre, for games"), root.run("toggle-crosshair")],
        ["settings", Translation.tr("Settings"), Translation.tr("All of Shima, page by page"), () => GlobalStates.settingsOverlayOpen = true],
        ["lock", Translation.tr("Lock"), Translation.tr("Hides the desktop"), root.run("lock-screen")],
        ["power_settings_new", Translation.tr("Power"), Translation.tr("Sleep, restart or shut down"), root.run("open-session")]
    ]
    readonly property var tools: ({
        title: Translation.tr("Tools"), shape: "rows",
        items: root.toolList.map((tool, index) => ({ key: "x" + index, glyph: tool[0], name: tool[1], detail: tool[2], act: () => root.go(tool[3]) }))
    })
}
