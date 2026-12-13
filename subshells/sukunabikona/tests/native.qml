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
    function workspaceMode(mode) {
        const frame = JSON.parse(Quickshell.env("BAR_NATIVE_WM"));
        const output = frame.outputs[0];
        const workspace = output.activeWorkspace;
        frame.windows = mode === "empty" ? [] : [{id:"adaptive-test",appId:"test",title:"Adaptive test window",output:output.name,workspace:workspace,floating:mode === "floating",focusOrder:0}];
        if (mode === "tiled-many") {
            const first = frame.workspaces.find(w => w.name === workspace);
            if (first) frame.workspaces = [first, ...Array.from({length:4}, (_,i) => ({id:"extra-"+i,name:String(i+2),index:i+2,output:output.name,focused:false,windows:0}))];
        }
        frame.workspaces = frame.workspaces.map(w => Object.assign({},w,{windows:mode==="empty"?0:1,fullscreen:mode==="fullscreen"}));
        Ui.Wm._apply(frame);
        entry.railPinned = false;
        entry.railHidden = false;
    }
    function state(name) {
        if (test.launcher) test.launcher.hide();
        if (name.startsWith("launcher")) {
            if (!test.launcher) test.launcher = test.create("launcher");
            test.launcher.show(Quickshell.screens[0].name);
            return;
        }
        if (name.includes(":")) {
            const parts = name.split(":");
            entry.selectStyle(Number(parts[0]));
            entry.railHidden = parts[1] === "compact";
        } else entry.railHidden = name === "compact";

        if (name.startsWith("launcher")) {
            if (!test.launcher) test.launcher = test.create("launcher");
            test.launcher.show(Quickshell.screens[0].name);
        }
    }
    function report() {
        return JSON.stringify({bar:!!entry,layout:entry ? entry.layoutStyle : -1,styles:entry ? entry.styleNames : [],compact:entry ? entry.compact : false,presentedCompact:entry ? entry.presentedCompact : false,transition:entry ? entry.transitionPhase : 0,reveal:entry ? entry.transitionReveal : 1,fullscreen:entry ? entry.hasFullscreen : false,tiled:entry ? entry.tiledCount : -1,kairo:entry ? {visible:entry.kairoSurface.visible,width:entry.kairoSurface.width,height:entry.kairoSurface.height,zone:entry.kairoSurface.exclusiveZone} : null,shinkai:entry ? {visible:entry.shinkaiSurface.visible,width:entry.shinkaiSurface.width,height:entry.shinkaiSurface.height,zone:entry.shinkaiSurface.exclusiveZone,primary:entry.shinkaiSurface.primary.toString(),secondary:entry.shinkaiSurface.secondary.toString(),mediaTone:entry.shinkaiSurface.mediaTone.toString(),workspaceCount:entry.shinkaiSurface.workspaces.length} : null,tsukiyo:entry ? {visible:entry.tsukiyoSurface.visible,width:entry.tsukiyoSurface.width,height:entry.tsukiyoSurface.height,zone:entry.tsukiyoSurface.exclusiveZone} : null,kintsugi:entry ? {visible:entry.kintsugiSurface.visible,width:entry.kintsugiSurface.width,height:entry.kintsugiSurface.height,zone:entry.kintsugiSurface.exclusiveZone,ground:entry.kintsugiSurface.roles.ground.toString(),ink:entry.kintsugiSurface.roles.fg.toString(),accent:entry.kintsugiSurface.roles.sel.toString(),container:entry.kintsugiSurface.roles.container.toString(),modules:entry.kintsugiSurface.compactBounds} : null,launcher:launcher ? launcher.stateDump() : null,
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
        function workspaceMode(mode: string): void { test.workspaceMode(mode); }
        function motion(): void { test.entry.toggleMotion(); }
        function cycle(): void { test.entry.cycleStyle(); }
        function picker(): void { test.entry.togglePicker(); }
        function reloadPalette(): void { Platform.Scheme.reload(); }
        function media(): void { test.entry.toggleMedia(); }
        function telemetry(): void { test.entry.toggleTelemetry(); }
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
