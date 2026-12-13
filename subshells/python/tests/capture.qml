import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons as Platform
import shell.services as Shell
import "../qml" as Python

Scope {
    id: capture
    property var entries: ({})

    PanelWindow {
        anchors { left: true; right: true; top: true; bottom: true }
        screen: Quickshell.screens[0]
        color: "transparent"
        WlrLayershell.namespace: "python-capture-background"
        WlrLayershell.layer: WlrLayer.Background
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}
        Image { anchors.fill: parent; source: "file://" + Quickshell.env("PYTHON_CAPTURE_WALLPAPER"); fillMode: Image.PreserveAspectCrop }
    }
    function create(path, name) {
        const component = Qt.createComponent("file://" + path);
        if (component.status !== Component.Ready) throw new Error(component.errorString());
        const props = name === "dock" ? {screen:Quickshell.screens[0]} : name === "launcher" ? {} : {modelData:Quickshell.screens[0]};
        const entry = component.createObject(capture, props);
        if (!entry) throw new Error("Could not create " + path);
        entries[name] = entry;
    }
    Component.onCompleted: {
        Platform.Wm._apply({ready:true,provider:"niri",outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:Quickshell.screens[0].name,windows:[],workspaces:[]});
        // CREATE_ENTRIES
    }
    Timer {
        interval: 3000; running: true
        onTriggered: {
            if (capture.entries.dock) capture.entries.dock.stageEditing = true;
            console.log("PYTHON_CAPTURE_READY");
        }
    }
    IpcHandler {
        target: "python-capture"
        function state(name: string): void {
            Python.Runtime.command("close", "", "");
            Python.Runtime.settingsHost.hide();
            if (capture.entries.launcher) capture.entries.launcher.hide();
            if (name === "calendar" || name === "volume") Python.Runtime.command("open", name, "");
            if (name === "launcher") capture.entries.launcher.show(Quickshell.screens[0].name);
            if (name === "settings") Python.Runtime.openSettings();
            if (name === "quick-actions") Python.FloatingController.showNotes(Quickshell.screens[0]);
            if (name === "app-menu") Python.DockAppMenuController.show(Quickshell.screens[0], 900, 980, "bottom", "firefox", "Firefox", "firefox", true, [], 52);
            if (name === "compact") Shell.Config.dock = Object.assign({}, Shell.Config.dock, {size:34});
        }
    }
}
