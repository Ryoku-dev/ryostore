pragma Singleton

import QtQuick
import Quickshell
import inir
import inir.modules.common
import inir.modules.nihil
import inir.services
import "NihilProfiles.js" as Profiles

// What is open in NiHiL, and the desktop as the overview reads it.
Singleton {
    id: root

    readonly property var nihil: Config.options?.nihil
    readonly property bool worn: Plugins.active === "nihil"
    // The overview is the compositor's own (Niri's and Umbriel's), with NiHiL's parts over and behind it: it moves the
    // live windows, so nothing NiHiL draws stands in for them.
    readonly property bool nativeStage: CompositorService.niriNative || CompositorService.isUmbriel
    onNativeStageChanged: root.readStage()
    // How big the compositor draws a workspace in its overview: NiHiL's parts over it keep to the room left around it.
    // Niri and Umbriel both draw half size when nothing is set.
    readonly property var stageZoomSpec: CompositorSettingRows.rows.find(row => row.comp === "layout" && row.key === "overview.zoom") ?? null
    readonly property real stageZoom: {
        const zoom = Number(root.stageZoomSpec ? CompositorConfig.value(root.stageZoomSpec) : 0.5)
        return zoom > 0 && zoom <= 1 ? zoom : 0.5
    }
    function readStage(): void {
        if (root.nativeStage) CompositorConfig.reload(["layout"])
    }

    property bool overviewOpen: false
    // A key pressed while the overview shows the windows, for the overview on that screen. The sheet holds the keys through
    // the overview and the launcher a letter opens: one surface, so no key is lost while the keys would move to another.
    signal overviewKey(string output, var event)
    // "windows", "apps" or "search".
    property string view: "windows"
    property string query: ""
    // What the search looks through: "all", "windows" or "recent".
    property string searchScope: "all"
    property bool controlOpen: false
    property bool todayOpen: false
    property bool mediaOpen: false
    property bool focusOpen: false
    property bool weatherOpen: false
    property string sidebar: ""
    // Windows pinned as floating thumbnails.
    property var pips: []

    readonly property bool powerOpen: GlobalStates.sessionOpen
    readonly property bool clipboardOpen: GlobalStates.clipboardOpen
    readonly property bool wallpapersOpen: GlobalStates.wallpaperSelectorOpen || GlobalStates.wallpaperLauncherOpen
        || GlobalStates.coverflowSelectorOpen

    // The apps and the search opened from the desktop: a page of the dashboard, with the overview shut. The dock's grid
    // key, the bar and the IPC open them so; only a letter typed over the windows opens them over the overview.
    property bool appsOpen: false
    // The apps and the search are a page of the sheet; the windows are the overview's.
    readonly property bool launcherOpen: (root.overviewOpen || root.appsOpen) && root.view !== "windows"
    // Where the search falls back to once its words are gone, and whether the windows wait under the launcher.
    property string launcherHome: "windows"
    property bool overWindows: false
    // The pointer marks a place only after it moves: one resting where a page opens, or where a grid turns or a list
    // fills under it, leaves the keys' choice alone, and the cursor hides while the keys choose.
    property bool pointerArmed: false
    property point pointerAt: Qt.point(0, 0)
    property bool pointerKnown: false
    function keysChose(): void { root.pointerArmed = false }
    function forgetPointer(): void {
        root.pointerArmed = false
        root.pointerKnown = false
    }
    function pointerMoved(area: Item, x: real, y: real): bool {
        const at = area.mapToItem(null, x, y)
        const moved = root.pointerKnown && (Math.abs(at.x - root.pointerAt.x) > 0.5 || Math.abs(at.y - root.pointerAt.y) > 0.5)
        root.pointerAt = at
        root.pointerKnown = true
        if (moved) root.pointerArmed = true
        return root.pointerArmed
    }
    // The compositor's overview stays on screen: it shows the windows, or waits under a launcher opened from it.
    readonly property bool onStage: root.nativeStage && root.overviewOpen && (root.view === "windows" || root.overWindows)

    // The one page the dashboard carries, or nothing: the dashboard is open while there is one.
    readonly property var pages: ["apps", "control", "today", "media", "focus", "calculator", "clipboard", "wallpapers", "weather"]
    property bool calculatorOpen: false
    readonly property string page: root.launcherOpen ? "apps" : root.controlOpen ? "control" : root.todayOpen ? "today"
        : root.mediaOpen ? "media" : root.focusOpen ? "focus" : root.calculatorOpen ? "calculator" : root.clipboardOpen ? "clipboard"
        : root.wallpapersOpen ? "wallpapers" : root.weatherOpen ? "weather" : ""
    readonly property bool dashboardOpen: root.page.length > 0
    function closePages(except: string): void {
        if (except !== "apps" && root.launcherOpen) root.leaveLauncher()
        if (except !== "control") root.controlOpen = false
        if (except !== "today") root.todayOpen = false
        if (except !== "media") root.mediaOpen = false
        if (except !== "focus") root.focusOpen = false
        if (except !== "calculator") root.calculatorOpen = false
        if (except !== "weather") root.weatherOpen = false
        if (root.sidebar.length && except !== root.sidebar) root.sidebar = ""
        if (except !== "clipboard") GlobalStates.clipboardOpen = false
        if (except !== "wallpapers") {
            GlobalStates.wallpaperSelectorOpen = false
            GlobalStates.wallpaperLauncherOpen = false
            GlobalStates.coverflowSelectorOpen = false
        }
    }
    // The screen whose bar asked for what is open; empty is the screen with the keys.
    property string askedOn: ""
    readonly property bool separatePanels: root.nihil?.dashboard?.presentation === "individual"
    property bool forceDashboard: false
    readonly property bool individual: root.sidebar.length > 0 || (root.separatePanels && !root.forceDashboard)
    property real barAnchor: -1
    property string controlSection: ""

    function availablePage(which: string): bool {
        const enabled = Config.options?.enabledPanels ?? []
        switch (which) {
        case "apps": return enabled.includes("nOverview")
        case "control": return enabled.includes("nControl")
        case "today": return enabled.includes("nToday")
        case "weather": return Weather.enabled
        case "clipboard": return enabled.includes("nClipboard")
        case "wallpapers": return enabled.includes("nWallpapers")
        case "media": return root.nihil?.modules?.media ?? true
        case "focus": return root.nihil?.modules?.focus ?? true
        case "calculator": return root.nihil?.modules?.calculator ?? true
        default: return false
        }
    }

    function openSidebar(which: string, output: string): void {
        if (!root.availablePage(which)) return
        root.askedOn = output
        root.barAnchor = -1
        root.forceDashboard = false
        root.controlSection = ""
        root.sidebar = which
        root.show(which)
    }
    onSidebarChanged: {
        if (!root.worn) return
        if (root.sidebar !== "focus" && GlobalStates.sidebarLeftOpen) GlobalStates.closeSidebarLeft()
        if (root.sidebar !== "today" && GlobalStates.sidebarRightOpen) GlobalStates.closeSidebarRight()
    }
    function fromBar(which: string, output: string, anchor: real, section: string): void {
        root.sidebar = ""
        const unified = which === "dashboard"
        const target = unified ? (root.availablePage(root.lastPage) ? root.lastPage : root.pages.find(page => root.availablePage(page)) ?? "") : which
        if (!root.availablePage(target)) return
        if (root.page === target && root.askedOn === output && (!root.separatePanels || root.forceDashboard === unified)
                && (target !== "control" || root.controlSection === section)) {
            root.dismiss()
            return
        }
        root.askedOn = output
        root.barAnchor = anchor
        root.forceDashboard = unified
        root.controlSection = section
        root.show(target)
    }
    function openVpn(): void {
        if (root.page === "control") root.controlSection = "vpn"
        else root.fromBar("control", GlobalStates.focusedScreen?.name ?? "", -1, "vpn")
    }
    function toggleOn(which: string, output: string): void {
        root.sidebar = ""
        root.askedOn = output
        root.barAnchor = -1
        root.forceDashboard = false
        root.controlSection = ""
        root.toggle(which)
    }
    onPageChanged: {
        if (root.page.length > 0) root.lastPage = root.page
        else if (!root.powerOpen) { root.sidebar = ""; root.askedOn = ""; root.barAnchor = -1; root.forceDashboard = false; root.controlSection = "" }
    }
    // A click beside the sheet, or Escape.
    function dismiss(): void {
        root.closePages("")
        GlobalStates.sessionOpen = false
    }
    onDashboardOpenChanged: if (root.dashboardOpen) GlobalStates.settingsOverlayOpen = false
    Connections {
        target: GlobalStates
        enabled: root.worn
        function onSidebarLeftOpenChanged(): void {
            if (GlobalStates.sidebarLeftOpen) {
                if (root.availablePage("focus")) root.openSidebar("focus", GlobalStates.sidebarLeftPresentationOutput)
                else GlobalStates.closeSidebarLeft()
            } else if (root.sidebar === "focus") root.dismiss()
        }
        function onSidebarRightOpenChanged(): void {
            if (GlobalStates.sidebarRightOpen) {
                if (root.availablePage("today")) root.openSidebar("today", GlobalStates.sidebarRightPresentationOutput)
                else GlobalStates.closeSidebarRight()
            } else if (root.sidebar === "today") root.dismiss()
        }
        function onSidebarLeftPresentationOutputChanged(): void {
            if (GlobalStates.sidebarLeftOpen && root.sidebar === "focus") root.askedOn = GlobalStates.sidebarLeftPresentationOutput
        }
        function onSidebarRightPresentationOutputChanged(): void {
            if (GlobalStates.sidebarRightOpen && root.sidebar === "today") root.askedOn = GlobalStates.sidebarRightPresentationOutput
        }
        function onSettingsOverlayOpenChanged(): void {
            if (GlobalStates.settingsOverlayOpen) root.closeAll()
        }
    }
    onLauncherOpenChanged: if (root.launcherOpen) root.closePages("apps")
    onControlOpenChanged: if (root.controlOpen) root.closePages("control")
    onTodayOpenChanged: {
        if (!root.todayOpen) return
        root.closePages("today")
        // Today lists what arrived: its banners go, and it counts as read.
        Notifications.timeoutAll()
        Notifications.markAllRead()
    }
    // What arrives while Today is open lands in its list, with no banner over it.
    Connections {
        target: Notifications
        enabled: root.worn && root.todayOpen
        function onPopupListChanged(): void {
            if (Notifications.popupList.length > 0) Notifications.timeoutAll()
        }
    }
    onMediaOpenChanged: if (root.mediaOpen) root.closePages("media")
    onFocusOpenChanged: if (root.focusOpen) root.closePages("focus")
    onCalculatorOpenChanged: if (root.calculatorOpen) root.closePages("calculator")
    onWeatherOpenChanged: if (root.weatherOpen) root.closePages("weather")
    onClipboardOpenChanged: if (root.clipboardOpen) root.closePages("clipboard")
    onWallpapersOpenChanged: if (root.wallpapersOpen) root.closePages("wallpapers")
    onPowerOpenChanged: if (root.powerOpen) root.closePages("")

    function leaveLauncher(): void {
        if (!root.overWindows) {
            root.closeOverview()
            return
        }
        root.showWindows()
    }
    function showWindows(): void {
        root.launcherHome = "windows"
        root.overWindows = false
        root.query = ""
        root.searchScope = "all"
        root.view = "windows"
    }
    function openOverview(which: string): void {
        // The app grid always stands alone, and so does the search away from the windows: the overview never opens under
        // them, and the grid asked for over the windows (the dash, a second Super) takes their place.
        if (which === "apps" || (which !== "windows" && !(root.overviewOpen && root.view === "windows"))) {
            // A search already over the windows keeps them under it.
            if (which === "apps" || !root.overWindows) {
                root.appsOpen = true
                root.overWindows = false
                if (root.overviewOpen) root.overviewOpen = false
            }
            root.launcherHome = "apps"
            root.view = which
            root.query = ""
            root.searchScope = "all"
            return
        }
        root.appsOpen = false
        root.overWindows = root.overviewOpen && root.view === "windows" && which !== "windows"
        root.launcherHome = which === "windows" ? "windows" : "apps"
        root.view = which
        root.query = ""
        root.searchScope = "all"
        root.controlOpen = false
        root.todayOpen = false
        root.overviewOpen = true
    }
    function closeOverview(): void {
        root.appsOpen = false
        root.overviewOpen = false
        root.overWindows = false
        root.query = ""
        root.view = "windows"
        root.searchScope = "all"
    }
    function toggleOverview(which: string): void {
        if ((root.overviewOpen || root.appsOpen) && root.view === which) root.closeOverview()
        else root.openOverview(which)
    }
    // The shell's launcher key (Super+Space): the launcher, from wherever. Over the windows it opens in place, as a letter
    // typed there would, and the windows wait under it.
    function openLauncher(): void {
        root.openOverview(root.overviewOpen && root.view === "windows" ? "search" : "apps")
    }
    // A second press goes back to what was there: the windows, or the desktop.
    function toggleLauncher(): void {
        if (root.launcherOpen) root.leaveLauncher()
        else root.openLauncher()
    }
    function setQuery(text: string): void {
        // A letter typed over the windows opens the search over them; the windows wait under it.
        if (root.overviewOpen && root.view === "windows" && text.length > 0) root.overWindows = true
        root.query = text
        root.view = text.length > 0 || root.searchScope !== "all" ? "search" : root.launcherHome
    }
    function searchFor(text: string, scope: string): void {
        root.openOverview("search")
        root.searchScope = scope
        root.query = text
    }
    function closeAll(): void {
        root.closeOverview()
        root.dismiss()
    }
    function toggle(which: string): void {
        switch (which) {
        case "overview": root.toggleOverview("windows"); break
        case "apps": root.toggleOverview("apps"); break
        case "search": root.toggleOverview("search"); break
        case "control": root.controlOpen = !root.controlOpen; break
        case "today": root.todayOpen = !root.todayOpen; break
        case "weather": if (Weather.enabled || root.weatherOpen) root.weatherOpen = !root.weatherOpen; break
        case "sidebarLeft": GlobalStates.toggleSidebarLeft(); break
        case "sidebarRight": GlobalStates.toggleSidebarRight(); break
        case "media": root.mediaOpen = !root.mediaOpen; break
        case "focus": root.focusOpen = !root.focusOpen; break
        case "calculator": root.calculatorOpen = !root.calculatorOpen; break
        case "clipboard": GlobalStates.clipboardOpen = !GlobalStates.clipboardOpen; break
        case "wallpapers": GlobalStates.wallpaperSelectorOpen = !root.wallpapersOpen; break
        case "dashboard":
            if (root.dashboardOpen && !root.individual) root.dismiss()
            else {
                root.sidebar = ""
                root.forceDashboard = true
                root.controlSection = ""
                const target = root.availablePage(root.lastPage) ? root.lastPage : root.pages.find(page => root.availablePage(page))
                if (target) root.show(target)
            }
            break
        case "power": GlobalStates.sessionOpen = !GlobalStates.sessionOpen; break
        }
    }
    // Opens a page of the dashboard, or moves the open dashboard to it: the dashboard's own navigation.
    function show(which: string): void {
        if (root.page === which) return
        switch (which) {
        case "apps": root.openOverview("apps"); break
        case "control": root.controlOpen = true; break
        case "today": root.todayOpen = true; break
        case "weather": if (Weather.enabled) root.weatherOpen = true; break
        case "media": root.mediaOpen = true; break
        case "focus": root.focusOpen = true; break
        case "calculator": root.calculatorOpen = true; break
        case "clipboard": GlobalStates.clipboardOpen = true; break
        case "wallpapers": GlobalStates.wallpaperSelectorOpen = true; break
        }
    }
    // The page the dashboard comes back to.
    property string lastPage: "apps"
    // A step through the dashboard's pages, for its keys.
    function stepPage(by: int): void {
        const enabled = root.pages.filter(page => root.availablePage(page))
        if (!enabled.length) return
        const at = enabled.indexOf(root.page)
        root.show(enabled[((at < 0 ? (by > 0 ? -1 : 0) : at) + by + enabled.length) % enabled.length])
    }

    // One action by name: the Super key, the hot corner.
    function trigger(action: string): void {
        switch (action) {
        case "follow": root.toggleOverview("windows"); break
        case "windows": root.openOverview("windows"); break
        case "apps": root.toggleOverview("apps"); break
        case "searchWindows": root.searchFor("", "windows"); break
        case "recentFiles": root.searchFor("", "recent"); break
        }
    }
    // A second press soon after the first is the double action.
    property double _lastSuper: 0
    function pressSuper(): void {
        const now = Date.now()
        const twice = now - root._lastSuper < 320
        root._lastSuper = twice ? 0 : now
        root.trigger(twice ? (root.nihil?.overview?.superKeyDouble ?? "apps") : (root.nihil?.overview?.superKey ?? "follow"))
    }

    // Each keeps its screen, the spot it rests on and its width.
    function pin(win: var): void {
        if (root.pips.some(item => item.id === win.id)) return
        const taken = root.pips.map(item => item.spot)
        const spot = ["bottomRight", "topRight", "bottomLeft", "topLeft"].find(item => !taken.includes(item)) ?? "bottomRight"
        root.pips = [...root.pips, { id: win.id, appId: win.app_id, output: root.outputOf(win), spot: spot, side: 0 }]
    }
    function setPip(id: var, changes: var): void {
        root.pips = root.pips.map(item => item.id === id ? Object.assign({}, item, changes) : item)
    }
    function unpin(id: var): void { root.pips = root.pips.filter(item => item.id !== id) }

    // The compositor's overview stands under NiHiL while the windows are on show, and stays under the apps or a search
    // opened from it: going there and back moves nothing behind the sheet. Opened from the desktop they are a page of the
    // sheet over it. The sheet holds the keys throughout, so the compositor never takes Escape.
    // The compositor only offers a toggle and answers later: one request at a time, or a second one undoes the first.
    function followStage(): void {
        if (!root.nativeStage || root._stageAsked) return
        // Worked out here: a handler can run before the `onStage` binding has seen the change.
        const wantsStage = root.overviewOpen && (root.view === "windows" || root.overWindows)
        if (wantsStage === NiriService.inOverview) return
        root._stageAsked = true
        stageAnswer.restart()
        NiriService.toggleOverview()
    }
    property bool _stageAsked: false
    Timer {
        id: stageAnswer
        interval: 700
        onTriggered: {
            root._stageAsked = false
            root.followStage()
        }
    }
    // The overview has just opened or closed: what the pointer does at a hot corner now is not a new request.
    property real _stageMovedAt: 0
    function settling(): bool { return Date.now() - root._stageMovedAt < 700 }

    // Keeps the shell's shared flags and NiHiL's overview saying the same thing.
    onOverviewOpenChanged: {
        if (root.overviewOpen) GlobalStates.settingsOverlayOpen = false
        root._stageMovedAt = Date.now()
        root.followStage()
        CompositorService.setSortingConsumer("nihil-overview", root.overviewOpen)
        if (root.overviewOpen) WindowPreviewService.captureForTaskView()
        if (GlobalStates.overviewOpen !== root.overviewOpen) GlobalStates.overviewOpen = root.overviewOpen
        if (!root.overviewOpen && GlobalStates.searchOpen) GlobalStates.searchOpen = false
    }
    Connections {
        target: GlobalStates
        enabled: root.worn
        function onOverviewOpenChanged(): void {
            if (GlobalStates.overviewOpen !== root.overviewOpen) {
                if (GlobalStates.overviewOpen) root.openOverview("windows")
                else root.closeOverview()
            }
        }
        function onSearchOpenChanged(): void {
            if (GlobalStates.searchOpen) root.openOverview("search")
            else if (root.view === "search") root.closeOverview()
        }
    }

    // The compositor's overview opened or closed on its own (its key, a hot corner, a click on a window): NiHiL follows.
    Connections {
        target: NiriService
        enabled: root.worn && root.nativeStage
        function onConfigLoadFinished(ok: bool): void {
            if (ok) root.readStage()
        }
        function onInOverviewChanged(): void {
            root._stageMovedAt = Date.now()
            // The answer to NiHiL's own request: only what was asked for since then is left to do.
            if (root._stageAsked) {
                root._stageAsked = false
                stageAnswer.stop()
                root.followStage()
                return
            }
            if (NiriService.inOverview && !root.overviewOpen) root.openOverview("windows")
            else if (!NiriService.inOverview && root.overviewOpen && root.view === "windows") root.closeOverview()
            // The overview left from under the launcher: the launcher stays, over the desktop now.
            else if (!NiriService.inOverview && root.overWindows) root.overWindows = false
            else if (NiriService.inOverview && root.launcherOpen && !root.overWindows) root.showWindows()
        }
    }
    onViewChanged: if (root.overviewOpen) root.followStage()

    // The session starts where the person asked.
    Connections {
        target: Config
        enabled: root.worn && !root._started
        function onReadyChanged(): void { root.start() }
    }
    property bool _started: false
    onWornChanged: root.start()
    function start(): void {
        if (root._started || !Config.ready || !root.worn) return
        root._started = true
        root.readStage()
        if (root.nativeStage && NiriService.inOverview && !root.overviewOpen) {
            root.openOverview("windows")
            return
        }
        const startup = root.nihil?.overview?.startup ?? "desktop"
        if (startup !== "desktop") root.openOverview(startup === "apps" ? "apps" : "windows")
    }
    Component.onCompleted: root.start()

    // A window asking for attention, handled once each time it asks.
    property var _urgent: ({})
    Connections {
        target: NiriService
        enabled: root.worn
        function onWindowsChanged(): void {
            const mode = root.nihil?.attention?.mode ?? "show"
            const seen = {}
            for (const win of NiriService.windows ?? []) {
                if (!win.is_urgent) continue
                seen[win.id] = true
                if (root._urgent[win.id] || mode === "hide") continue
                if (mode === "focus") {
                    NiriService.focusWindow(win.id)
                } else {
                    const pinned = (TaskbarApps.apps ?? []).some(app => app.appId === win.app_id && app.pinned)
                    if (pinned || !(root.nihil?.attention?.favoritesNotify ?? false))
                        Quickshell.execDetached(["notify-send", "-a", String(win.app_id ?? ""), String(win.title ?? ""),
                            Translation.tr("Needs your attention")])
                }
            }
            root._urgent = seen
        }
    }

    // The desktop, per screen.
    function workspacesOn(output: string): var {
        return (NiriService.allWorkspaces ?? []).filter(ws => ws.output === output).sort((a, b) => a.idx - b.idx)
    }
    function outputOf(win: var): string {
        return (NiriService.allWorkspaces ?? []).find(ws => ws.id === win.workspace_id)?.output ?? NiriService.currentOutput
    }
    // The workspaces a step moves through: the empty last one can be left out.
    function cycleOn(output: string): var {
        const list = root.workspacesOn(output)
        const last = list[list.length - 1]
        if ((root.nihil?.switcher?.ignoreLast ?? false) && list.length > 1 && last && root.windowsOn(last.id).length === 0)
            return list.slice(0, -1)
        return list
    }
    // TaskbarApps uses resolved, lowercase identities, not raw Wayland app_id values.
    readonly property var windowsByApp: {
        const map = Object.create(null)
        for (const win of NiriService.windows ?? []) {
            const key = AppSearch.resolveWindowIdentity(win).toLowerCase()
            if (!map[key]) map[key] = []
            map[key].push(win)
        }
        return map
    }
    function windowsOfApp(appId: string): var { return root.windowsByApp[appId.toLowerCase()] ?? [] }

    function windowsOn(workspaceId: var): var {
        const list = (NiriService.windows ?? []).filter(win => win.workspace_id === workspaceId)
        const order = root.nihil?.overview?.sortWindows ?? "position"
        if (order === "stable") return list.sort((a, b) => a.id - b.id)
        if (order === "recent") {
            const recent = NiriService.mruWindowIds ?? []
            const rank = id => { const at = recent.indexOf(id); return at < 0 ? recent.length : at }
            return list.sort((a, b) => rank(a.id) - rank(b.id))
        }
        return list
    }
    function activeIndexOn(output: string): int {
        return Math.max(0, root.workspacesOn(output).findIndex(ws => ws.is_active))
    }
    function stepWorkspace(output: string, by: int): void {
        if (CompositorService.isJay) {
            CompositorService.stepJayWorkspace(output, by, root.nihil?.switcher?.wrap ?? false)
            return
        }
        const list = root.cycleOn(output)
        if (list.length === 0) return
        const at = list.findIndex(ws => ws.is_active)
        const wrap = root.nihil?.switcher?.wrap ?? false
        const next = wrap ? list[(at + by + list.length) % list.length] : list[at + by]
        if (next) NiriService.switchToWorkspaceById(next.id)
    }

    // Profiles: whole desktop layouts. A preset can be saved over and restored to how it came.
    readonly property var profiles: Profiles.list
    readonly property var savedProfiles: root.nihil?.savedProfiles ?? ({})
    NihilConfigSchema { id: profileDefaults }
    function profileValues(id: string, factoryOnly: bool): var {
        const preset = Profiles.list.find(item => item.id === id)
        if (!preset) return null
        const values = {}
        for (const key of Profiles.keys)
            values[key] = key.split(".").reduce((node, part) => node?.[part], profileDefaults)
        return Object.assign(values, preset.values, factoryOnly ? {} : (root.savedProfiles[id] ?? {}))
    }
    function applyProfile(id: string): void {
        const values = root.profileValues(id, false)
        if (!values) return
        const updates = { "nihil.profile": id }
        for (const key in values) updates["nihil." + key] = values[key]
        Config.setNestedValues(updates)
    }
    // Keeps the current structure as this profile.
    function saveProfile(id: string): void {
        const values = {}
        for (const key of Profiles.keys) values[key] = Config.getNestedValue("nihil." + key, undefined)
        Config.setNestedValues({ "nihil.savedProfiles": Object.assign({}, root.savedProfiles, { [id]: values }), "nihil.profile": id })
    }
    function restoreProfile(id: string): void {
        const saved = Object.assign({}, root.savedProfiles)
        delete saved[id]
        const updates = { "nihil.savedProfiles": saved }
        if (root.nihil?.profile === id) {
            const values = root.profileValues(id, true)
            for (const key in values) updates["nihil." + key] = values[key]
        }
        Config.setNestedValues(updates)
    }
}
