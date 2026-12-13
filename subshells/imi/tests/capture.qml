import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons as Platform
import shell.services as Host
import "../qml" as Imi
import "../qml/shared/common" as Options
import "../qml/dock" as Design
import "../qml/shared/services" as Services

Scope {
    id: capture
    property var entries: ({})
    PanelWindow {
        anchors { left: true; right: true; top: true; bottom: true }
        screen: Quickshell.screens[0]
        color: "transparent"
        WlrLayershell.namespace: "imi-capture-background"
        WlrLayershell.layer: WlrLayer.Background
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}
        Image { anchors.fill: parent; source: "file://" + Quickshell.env("IMI_CAPTURE_WALLPAPER"); fillMode: Image.PreserveAspectCrop }
    }
    function create(path, name) {
        const component = Qt.createComponent("file://" + path);
        if (component.status !== Component.Ready) throw new Error(component.errorString());
        entries[name] = component.createObject(capture, name === "dock"
            ? {screen:Quickshell.screens[0]} : {modelData:Quickshell.screens[0]});
        if (!entries[name]) throw new Error("Could not create " + path);
    }
    function appButton(item, seen) {
        if (!item || seen.has(item)) return null;
        seen.add(item);
        if (item.appToplevel?.appId?.includes("firefox") && typeof item.altAction === "function") return item;
        for (const child of [...(item.children ?? []), ...(item.data ?? [])]) {
            const found = appButton(child, seen);
            if (found) return found;
        }
        return null;
    }
    Component.onCompleted: {
        Platform.Wm._apply({ready:true,provider:"hyprland",caps:{focusGrab:true},outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:Quickshell.screens[0].name,windows:[],workspaces:[{id:"1",index:1,name:"1",output:Quickshell.screens[0].name,active:true,windows:0}]});
        // CREATE_ENTRIES
    }
    Timer { interval: 4000; running: true; onTriggered: console.log("IMI_CAPTURE_READY") }
    IpcHandler {
        target: "imi-capture"
        function state(name: string): void {
            Services.Notifications.discardAllNotifications();
            Imi.GlobalStates.sidebarLeftOpen = false;
            Imi.GlobalStates.sidebarRightOpen = false;
            Imi.GlobalStates.sessionOpen = false;
            Imi.GlobalStates.settingsOpen = false;
            Design.GlobalStates.dismissDockPopup();
            if (name === "dashboard") Imi.GlobalStates.openRightSidebar(Quickshell.screens[0].name);
            if (name === "session") Imi.GlobalStates.sessionOpen = true;
            if (name === "settings") Imi.GlobalStates.openSettings();
            if (name === "horizontal") Options.Config.options.bar.vertical = false;
            if (name === "vertical") Options.Config.options.bar.vertical = true;
            if (name === "islands") Host.Dock.setDesignCfg("ii", "dockStyle", "islands");
            if (name === "app-menu") {
                const button = appButton(capture.entries.dock.surface.contentItem, new Set());
                if (!button) throw new Error("Missing dock application button");
                button.altAction();
            }
        }
    }
}
