//@ pragma Env QML_XHR_ALLOW_FILE_READ=1
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons as Platform
import shell.services as Host
import "../qml/services" as Services

Scope {
    id: capture
    property var entries: ({})
    readonly property var screen: Quickshell.screens[0]
    PanelWindow {
        anchors { top: true; bottom: true; left: true; right: true }
        screen: capture.screen
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "tansu-capture-background"
        WlrLayershell.layer: WlrLayer.Background
        mask: Region {}
        Image { anchors.fill: parent; source: "file://" + Quickshell.env("TANSU_CAPTURE_WALLPAPER"); fillMode: Image.PreserveAspectCrop }
    }
    function create(path, name) {
        const component = Qt.createComponent("file://" + path);
        if (component.status !== Component.Ready) throw new Error(component.errorString());
        entries[name] = component.createObject(capture, name === "launcher" ? {} : {modelData: capture.screen});
        if (!entries[name]) throw new Error("Could not create " + path);
    }
    function barWindow(object, seen) {
        if (!object || seen.has(object)) return null;
        seen.add(object);
        if (typeof object.toggleCalendarPopup === "function") return object;
        for (const child of [...(object.children ?? []), ...(object.data ?? []), ...(object.instances ?? []), ...(object.surfaces ?? [])]) {
            const found = barWindow(child, seen);
            if (found) return found;
        }
        return null;
    }
    Component.onCompleted: {
        Platform.Wm._apply({ready:true,provider:"hyprland",caps:{focusGrab:true},outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:screen.name,windows:[],workspaces:[{id:"1",index:1,name:"1",output:screen.name,active:true,windows:0},{id:"2",index:2,name:"2",output:screen.name,active:false,windows:0},{id:"3",index:3,name:"3",output:screen.name,active:false,windows:0}]});
        // CREATE_ENTRIES
    }
    Timer { interval: 4000; running: true; onTriggered: console.log("TANSU_CAPTURE_READY") }
    IpcHandler {
        target: "tansu-capture"
        function state(name: string): void {
            if (capture.entries.launcher) capture.entries.launcher.hide();
            const phone = Services.PhoneLink.panel;
            if (phone) phone.close();
            const bar = capture.entries.bar ? capture.barWindow(capture.entries.bar, new Set()) : null;
            if (bar) {
                bar.calendarPopupOpen = false;
                bar.resourcePopupOpen = false;
                bar.weatherPopupOpen = false;
            }
            if (name === "quick-panel") phone.openAt(capture.screen, "topRight");
            if (name === "settings") phone.openSettings(capture.screen);
            if (name === "wallpapers") phone.openWallpapers(capture.screen);
            if (name === "applications" || name === "search" || name === "no-matches") {
                capture.entries.launcher.show(capture.screen.name);
                if (name !== "applications") capture.entries.launcher.search(name === "search" ? "fire" : "no matching application");
            }
            if (name === "calendar") {
                if (!bar) throw new Error("Missing native bar");
                bar.toggleCalendarPopup();
            }
            if (name === "resources") {
                if (!bar) throw new Error("Missing native bar");
                bar.toggleResourcePopup();
            }
        }
    }
}
