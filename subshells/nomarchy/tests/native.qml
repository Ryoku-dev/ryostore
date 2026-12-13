import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons as Platform
import shell.services as Host
import nomarchy.Commons as ItemStyle
import nomarchy

Scope {
    id: test
    property var entries: ({})
    property int launcherRequests: 0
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
    function remove(name) {
        if (entries[name]) { entries[name].destroy(); const next=Object.assign({},entries); delete next[name]; entries=next }
    }
    function clear() { for (const key of Object.keys(entries)) remove(key) }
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
            return JSON.stringify({style:{controlCut:ItemStyle.Style.cornerRadius,cut:ItemStyle.Style.cornerRadius,design:Host.Theme.design,dark:Host.Theme.dark,colours:Host.Theme.colours,contrast:Host.Theme.contrast,tint:Host.Theme.tint,ink:String(Host.Theme.onSurface),paper:String(Host.Theme.surface),itemInk:String(ItemStyle.Color.foreground),itemPaper:String(ItemStyle.Color.background)},entries:Object.keys(test.entries),requests:test.launcherRequests,
                launcher:test.entries.launcher ? test.entries.launcher.stateDump() : test.entries.platform ? {open:test.entries.platform.active,query:"",controller:true} : null,
                platform:test.entries.platform ? {id:test.entries.platform.activeId,ready:test.entries.platform.variantReady,source:String(test.entries.platform.activeSource)} : null,
                bar:Runtime.barActive,full:Runtime.fullActive,host:!!Runtime.host,ready:Runtime.settingsReady
            })
        }
        function open(name: string): void {
            if (name === "launcher") { if (test.entries.platform) test.entries.platform.active=true; else test.entries.launcher.show(Quickshell.screens[0].name) }
            else if (name === "hide-launcher") { if (test.entries.platform) test.entries.platform.active=false; else test.entries.launcher.hide() }
            else if (name === "route") Host.ShellState.requestSurfaceActive("launcher", Quickshell.screens[0].name)
            else if (name === "apps") { Runtime.menuRequest="apps"; test.entries.launcher.show(Quickshell.screens[0].name) }
            else if (name === "settings") Runtime.openSettings()
            else if (name === "audio") Runtime.host.summon("omarchy.audio", "{}")
            else if (name === "calendar") Runtime.host.summon("omarchy.clock", "{}")
            else if (name === "desktop") { if (test.entries.launcher) test.entries.launcher.hide(); Runtime.settingsOpen=false; for (const id of ["omarchy.audio","omarchy.clock"]) if (Runtime.host) Runtime.host.hide(id) }
            else if (name === "osd") Runtime.host.summon("omarchy.osd", "{\"icon\":\"brightness\",\"message\":\"Display brightness\",\"value\":\"65\",\"max\":\"100\",\"duration\":\"10000\"}")

        }
        function remove(name: string): void { test.remove(name) }
        function create(path: string, name: string): void { test.create(path, name) }
        function clear(): void { test.clear() }
        function quit(): void { test.clear(); Qt.quit() }
    }
}
