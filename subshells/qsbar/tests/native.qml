pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons as Ui
import shell.services as Platform


Scope {
    id: test
    property var entry: null
    property var launcher: null
    property var sentinel: null
    function find(item, key) {
        if (!item) return null;
        if (item[key] !== undefined) return item;
        const children = item.children || [];
        for (let i = 0; i < children.length; ++i) {
            const found = find(children[i], key);
            if (found) return found;
        }
        return null;
    }
    function create(part) {
        // Each part entry lives at qml/components/<kind>/<rowId>/; these items name their rows after themselves.
        const item = Quickshell.env("BAR_NATIVE_ITEM");
        const path = item + "/qml/components/" + part + "/" + item.split("/").filter(s => s !== "").pop() + "/Main.qml";
        const component = Qt.createComponent("file://" + path);
        if (component.status !== Component.Ready) throw new Error(component.errorString());
        const object = component.createObject(test, part === "bar" ? {modelData:Quickshell.screens[0]} : {});
        if (!object) throw new Error("Could not create " + part);
        return object;
    }
    function state(name) {
        if (test.launcher) test.launcher.hide();
        if (name.startsWith("launcher")) {
            if (!test.launcher) test.launcher = test.create("launcher");
            test.launcher.show(Quickshell.screens[0].name);
            return;
        }
        const t = find(entry, "barShellStyle");
        if (!t) throw new Error("QS Bar Theme missing");
        t.closePopups();
        if (name === "settings" || name === "layout") {
            t.controlVisible = true;
            if (name === "layout") { const cc = find(entry, "routeArg"); if (cc) cc.go("layout", null); }
        }

        if (name.startsWith("launcher")) {
            if (!test.launcher) test.launcher = test.create("launcher");
            test.launcher.show(Quickshell.screens[0].name);
        }
    }
    function report() {
        return JSON.stringify({bar:!!entry,launcher:launcher ? launcher.stateDump() : null,
            theme:{design:Platform.Theme.design,subshellDesign:Platform.Theme.subshellDesign,colours:Platform.Theme.colours,dark:Platform.Theme.dark,primary:Platform.Theme.primary.toString(),surface:Platform.Theme.surface.toString()},
            resources:{sysinfo:Platform.Sysinfo.owners.length,stats:Platform.StatsFeed.owners.length,audio:Platform.AudioBars.activeOwners.length,session:Platform.Session.watchers}});
    }
    Component.onCompleted: {
        Ui.Wm._apply(JSON.parse(Quickshell.env("BAR_NATIVE_WM")));
        if (Quickshell.env("BAR_NATIVE_ONLY") === "launcher") {
            test.launcher = test.create("launcher");
            test.launcher.show(Quickshell.screens[0].name);
        } else test.entry = test.create("bar");
    }
    Timer { interval: 2200; running: true; onTriggered: console.log("BAR_NATIVE_READY " + test.report()); }
    IpcHandler {
        target: "bar-native"
        function state(name: string): void { test.state(name); }
        function report(): string { return test.report(); }
        function unloadBar(): void {
            test.entry.destroy(); test.entry = null;
            test.sentinel = sentinelComponent.createObject(test);
        }
        function reloadBar(): void {
            if (test.sentinel) { test.sentinel.destroy(); test.sentinel = null; }
            test.entry = test.create("bar");
        }
        function unloadAll(): void {
            if (test.launcher) { test.launcher.destroy(); test.launcher = null; }
            if (test.entry) { test.entry.destroy(); test.entry = null; }
            if (test.sentinel) { test.sentinel.destroy(); test.sentinel = null; }
        }
        function quit(): void { console.log("BAR_NATIVE_DONE"); Qt.quit(); }
    }
    Component {
        id: sentinelComponent
        PanelWindow {
            anchors { bottom: true; right: true }
            implicitWidth: 24; implicitHeight: 24
            color: Platform.Theme.primary
            WlrLayershell.namespace: "bar-native-sentinel"
        }
    }
    PanelWindow {
        anchors { top:true; bottom:true; left:true; right:true }
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "bar-native-wallpaper"
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}
        Image {
            anchors.fill: parent
            source: "file://" + Quickshell.env("BAR_NATIVE_WALLPAPER")
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(1920,1080)
        }
    }
}
