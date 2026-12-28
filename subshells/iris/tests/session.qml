// The host of session_check.py: what Ryoku does for the complete subshell and for the parts its preset selects.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons as Platform
import shell.services as Ryoku

ShellRoot {
    id: host
    property var parts: ({})
    function create(file: string, properties: var): var {
        const made = Qt.createComponent("file://" + Quickshell.env("CATALOGUE_ITEM_ROOT") + "/qml/" + file)
        if (made.status !== Component.Ready) {
            console.error("failed to load: " + made.errorString())
            return null
        }
        return made.createObject(host, properties)
    }
    // The parts chosen on their own, without the complete subshell and its bar.
    readonly property bool alone: Quickshell.env("CATALOGUE_ALONE") === "1"
    Component.onCompleted: {
        Platform.Wm._apply(JSON.parse(Quickshell.env("CATALOGUE_WM_SNAPSHOT")))
        if (!host.alone) host.create("Scene.qml", { modelData: Quickshell.screens[0] })
    }
    IpcHandler {
        target: "host"
        // Idle's rest screen would cover what a long run looks at.
        function awake(): void { Ryoku.Flags.keepAwake = true }
        // The bar entry and the part entries the preset selects, loaded the way Ryoku's hosts load them.
        function load(): void {
            const screen = Quickshell.screens[0]
            const entry = (kind, id) => "components/" + kind + "/" + id + "/Main.qml"
            if (!host.alone) host.create(entry("bar", "iris"), { modelData: screen })
            host.parts = {
                dock: host.create(entry("dock", "shima"), { screen: screen }),
                sidebar: host.create(entry("sidebar", "iris-control-center"), { screen: screen }),
                launcher: host.create(entry("launcher", "spotlight"), {}),
                overview: host.create(entry("overview", "iris-orbit"), {}),
                wallpaperPicker: host.create(entry("wallpaperPicker", "iris-wallpapers"), {}),
                powerMenu: host.create(entry("powerMenu", "iris-session"), {}),
                cheatsheet: host.create(entry("cheatsheet", "iris-cheatsheet"), {}),
                clipboard: host.create(entry("clipboard", "iris-clipboard"), {}),
                polkit: host.create(entry("polkit", "iris-polkit"), {}),
                osd: host.create(entry("osd", "iris-onscreendisplay"), { screen: screen }),
                // The window is the complete subshell's; alone there is none.
                settings: host.alone ? null : host.create("settings/Main.qml", {})
            }
            // Ryoku's sidebar host drops `active` when the panel asks to close.
            const sidebar = host.parts.sidebar
            sidebar?.closeRequested.connect(() => sidebar.active = false)
        }
        // Ryoku destroys a sidebar part some seconds after its route closes.
        function drop(kind: string): void {
            host.parts[kind]?.destroy()
            host.parts[kind] = null
        }
        function shown(kind: string): bool { return host.parts[kind]?.shown ?? false }
        function toggle(kind: string): string {
            const part = host.parts[kind]
            if (!part) return "not found"
            if (kind === "sidebar") {
                part.active = !part.active
                return "ok"
            }
            part.toggle(Quickshell.screens[0].name)
            return "ok"
        }
    }
    // desktop_check.py's stand-in for Ryoku's wallpaper: whatever still shows it is not covered.
    Loader {
        active: !!Quickshell.env("CATALOGUE_WALLPAPER")
        sourceComponent: PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "catalogue:wallpaper"
            color: Quickshell.env("CATALOGUE_WALLPAPER")
        }
    }
}
