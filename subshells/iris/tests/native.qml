import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons as Platform
import shell.services as Host
import inir.modules.iris.style as ItemStyle
import inir.modules.iris.components as ItemComponents
import inir
import inir.services as WidgetData
import inir.modules.common as Options
import inir.services.deferred as Search

Scope {
    id: test
    property var entries: ({})
    property var widgetIds: []
    property var hostedWidgets: []
    property int launcherRequests: 0
    property var settingsFrame: null
    property var settingsWindow: null
    property int settingsPresentedFrames: 0
    property string wallpaper: Quickshell.env("CATALOGUE_WALLPAPER")
    PanelWindow {
        anchors { left: true; right: true; top: true; bottom: true }
        screen: Quickshell.screens[0]
        color: "transparent"
        WlrLayershell.namespace: "catalogue-background"
        WlrLayershell.layer: WlrLayer.Background
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}
        Image { anchors.fill: parent; source: test.wallpaper ? "file://" + test.wallpaper : ""; fillMode: Image.PreserveAspectCrop }
        Item { id: widgets; x: 200; y: 180; width: 1400; height: 650 }
    }
    function create(path, name) {
        const component = Qt.createComponent("file://" + path)
        if (component.status !== Component.Ready) throw new Error(component.errorString())
        const properties = name === "dock" ? {screen:Quickshell.screens[0]}
            : name === "platform" ? {screen:Quickshell.screens[0]} : name === "launcher" ? {} : {modelData:Quickshell.screens[0]}
        const entry = component.createObject(test, properties)
        if (!entry) throw new Error("Could not create " + path)
        entries = Object.assign({}, entries, {[name]:entry})
    }
    function showWidgets(ids) {
        remove("widgets")
        const container=Qt.createQmlObject("import QtQuick; Item {}", widgets)
        const component=Qt.createComponent("file://"+Quickshell.env("CATALOGUE_ITEM_ROOT")+"/qml/components/desktopWidgets/inir/Widget.qml")
        if (component.status !== Component.Ready) throw new Error(component.errorString())
        const roster=JSON.parse(Quickshell.env("CATALOGUE_WIDGET_ROSTER"))
        const instances=[]
        ids.forEach((id,index) => {
            const row=roster.find(row => row.id===id)
            if (!row) throw new Error("Unknown widget "+id)
            const widget=component.createObject(container,{faceId:row.id,prefix:row.prefix,kind:row.kind,
                screen:Quickshell.screens[0],sizeCfg:row.sizes.includes("medium") ? "medium" : row.sizes[0] ?? "",
                scaleCfg:1,ryokuStyle:false,x:(index%2)*520,y:Math.floor(index/2)*310})
            if (!widget) throw new Error("Widget could not load: "+id)
            instances.push(widget)
        })
        widgetIds=ids
        hostedWidgets=instances
        entries=Object.assign({},entries,{widgets:container})
    }
    function remove(name) {
        if (name === "widgets") { hostedWidgets=[]; widgetIds=[] }
        if (entries[name]) { entries[name].destroy(); const next=Object.assign({},entries); delete next[name]; entries=next }
    }
    function clear() { for (const key of Object.keys(entries)) remove(key) }
    function watchSettings() {
        const frame = ItemComponents.IrisMotionMeter.lastSource
        if (!frame || frame.motionSurface !== "settings" || !frame.open) return false
        settingsFrame = frame
        settingsWindow = frame.Window.window
        settingsPresentedFrames = 0
        settingsWindow.update()
        return true
    }
    Connections {
        target: test.settingsWindow
        function onFrameSwapped() {
            // IPC sees the scene state before the render thread submits it.
            // Queue the acknowledgement after a settled buffer is swapped.
            const frame = test.settingsFrame
            const settled = frame?.settled && frame.progress === 1
            Qt.callLater(() => {
                if (frame === test.settingsFrame && settled && frame?.settled) test.settingsPresentedFrames++
                else test.settingsPresentedFrames = 0
            })
        }
    }
    Connections {
        target: Host.ShellState
        function onSurfaceRequested(id, mon, context) {
            if (id !== "launcher") return
            test.launcherRequests++
            if (test.entries.platform) test.entries.platform.active = !test.entries.platform.active
            else if (test.entries.launcher) test.entries.launcher.toggle(mon)
        }
    }
    Connections {
        target: test.entries.platform ?? null
        function onRequestClose() { if (test.entries.platform) test.entries.platform.active = false }
    }
    Component.onCompleted: {
        Platform.Wm._apply(JSON.parse(Quickshell.env("CATALOGUE_WM_SNAPSHOT")))
        // CREATE_ENTRIES
    }
    Timer { interval: 6000; running: true; onTriggered: console.log("CATALOGUE_READY") }
    IpcHandler {
        target: "catalogue-test"
        function inspect(): string {
            return JSON.stringify({style:{controlCut:ItemStyle.IrisStyle.radiusTile,cut:ItemStyle.IrisStyle.radius,design:Host.Theme.design,dark:Host.Theme.dark,colours:Host.Theme.colours,contrast:Host.Theme.contrast,tint:Host.Theme.tint,accent:String(Host.Theme.primary),legacyAccent:String(Options.Appearance.colors.colPrimary),legacyDark:Options.Appearance.m3colors.darkmode,ink:String(Host.Theme.onSurface),paper:String(Host.Theme.surface),itemInk:String(ItemStyle.IrisStyle.text),itemPaper:String(ItemStyle.IrisStyle.surface)},entries:Object.keys(test.entries),requests:test.launcherRequests,
                launcher:test.entries.launcher ? test.entries.launcher.stateDump() : test.entries.platform ? {open:test.entries.platform.active,query:"",controller:true} : null,
                widgets:test.widgetIds,worldClock:{enabled:WidgetData.WorldClock.enabled,offsets:WidgetData.WorldClock.offsetsMinutes,users:WidgetData.WorldClock.users},
                widgetStyle:test.hostedWidgets.map(adapter => {
                    const widget=adapter.children.find(child => child.item?.widget)?.item?.widget
                    return {id:adapter.faceId,accent:String(widget?.irisAccent ?? ""),semanticAccent:String(widget?.widgetAccent ?? "")}
                }),
                platform:test.entries.platform ? {id:test.entries.platform.activeId,ready:test.entries.platform.variantReady,source:String(test.entries.platform.activeSource)} : null,
                privatePaths:{config:Options.Directories.shellConfig,state:Options.Directories.stateUserPath,persistent:Options.Directories.persistentStatesPath},
                settings:{settled:test.settingsFrame?.settled ?? false,progress:test.settingsFrame?.progress ?? 0,presentedFrames:test.settingsPresentedFrames},
                bar:RyokuRuntime.barActive,full:RyokuRuntime.fullActive,ready:Options.Config.ready,privateReady:Options.Directories.ready
            })
        }
        function open(name: string): void {
            if (name === "launcher") { if (test.entries.platform) test.entries.platform.active=true; else test.entries.launcher.show(Quickshell.screens[0].name) }
            else if (name === "hide-launcher") { if (test.entries.platform) test.entries.platform.active=false; else test.entries.launcher.hide() }
            else if (name === "route") Host.ShellState.requestSurfaceActive("launcher", Quickshell.screens[0].name)
            else if (name === "settings" || name === "settings-bar") {
                if (test.entries.launcher) test.entries.launcher.hide()
                test.settingsFrame=null; test.settingsWindow=null; test.settingsPresentedFrames=0
                ItemComponents.IrisMotionMeter.target="settings"
                ItemComponents.IrisMotionMeter.begin("open")
                GlobalStates.openSettingsPage(-1, name === "settings-bar" ? "bar" : "")
            }
            else if (name === "desktop") {
                GlobalStates.settingsOverlayOpen=false; GlobalStates.cheatsheetOpen=false; GlobalStates.sidebarRightOpen=false; GlobalStates.sessionOpen=false
                if (test.entries.launcher) test.entries.launcher.hide()
                ItemComponents.IrisMotionMeter.finish()
                test.settingsFrame=null; test.settingsWindow=null; test.settingsPresentedFrames=0
            }
            else if (name === "today") GlobalStates.openSidebarRight(Quickshell.screens[0].name)
            else if (name === "session") GlobalStates.sessionOpen=true
            else if (name === "cheatsheet") GlobalStates.cheatsheetOpen=true
            else if (name.startsWith("widget:")) test.showWidgets([name.slice(7)])
            else if (name === "dock-menu" || name === "dock-windows") {
                GlobalStates.irisDockMenuRequest={appId:"firefox",mode:name === "dock-menu" ? "menu" : "windows"}
            }
            else if (name === "dock-compact") {
                GlobalStates.irisDockMenuRequest={appId:"",mode:"close"}
                Host.Dock.setCfg("size",32)
            }
            else if (name === "widgets") { GlobalStates.settingsOverlayOpen=false; if (test.entries.launcher) test.entries.launcher.hide(); test.showWidgets(["clock","monthCalendar","worldClock","dateBadge"]) }
            else if (name === "widget-tools") test.showWidgets(["todo","notes","timers","systemMonitor"])
            else if (name === "widget-type") test.showWidgets(["japaneseTypography","uptime","battery","userCard"])
            else if (name === "calculator") Search.LauncherSearch.query="2+3*4"

        }
        function remove(name: string): void { test.remove(name) }
        function watchSettings(): string { return test.watchSettings() ? "ready" : "loading" }
        function create(path: string, name: string): void { test.create(path, name) }
        function clear(): void { test.clear() }
        function legacyPalette(): string {
            WidgetData.MaterialThemeLoader.applyColors(JSON.stringify({background:"#ff00ff",primary:"#00ff00",darkmode:false,term0:"#123456"}))
            return String(Options.Appearance.m3colors.term0)
        }
        function quit(): void { test.clear(); Qt.quit() }
    }
}
