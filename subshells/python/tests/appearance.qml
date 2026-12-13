import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Host
import Ryoku.Ui.Singletons as Platform
import "../qml" as ItemTheme
Scope {
    id: test
    property var entries: []
    property bool unloaded: false
    property int initialStats: 0
    property int initialAudio: 0
    property var controls: []
    function walk(item, seen) {
        if (!item || seen.has(item)) return 0;
        seen.add(item);
        let total = String(item).indexOf("StyleRect_QMLTYPE") >= 0 ? 1 : 0;
        try {
            const list = item.children;
            if (list) for (let i=0; i<list.length; i++) total += walk(list[i],seen);
        } catch (error) {}
        for (const key of ["contentItem", "item", "surface"]) {
            try { if (item[key]) total += walk(item[key], seen); } catch (error) {}
        }
        return total;
    }
    function create(path, props) {
        const c = Qt.createComponent("file://" + path);
        if (c.status !== Component.Ready) throw new Error(c.errorString());
        const entry = c.createObject(test, props);
        if (!entry) throw new Error("Could not create " + path);
        entries.push(entry);
        return entry;
    }
    Component.onCompleted: {
        initialStats = Host.StatsFeed.owners.length;
        initialAudio = Host.AudioBars.activeOwners.length;
        Platform.Wm._apply({ready:true,provider:"niri",caps:{focusGrab:true},outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:Quickshell.screens[0].name,windows:[],workspaces:[]});
        const root = Quickshell.env("ITEM_ROOT") + "/qml/";
        create(root + "Scene.qml", {modelData:Quickshell.screens[0]});
        create(root + "components/bar/python/Main.qml", {modelData:Quickshell.screens[0]});
        create(root + "components/dock/python/Main.qml", {screen:Quickshell.screens[0]});
        create(root + "components/launcher/python/Main.qml", {}).show(Quickshell.screens[0].name);
        create(root + "components/launcher/python/Preview.qml", {});
        controls = [create(root + "reusables/buttons/ClickButton.qml", {}),
            create(root + "reusables/inputs/Input.qml", {})];
        console.log("APPEARANCE_READY");
    }
    IpcHandler {
        target: "appearance-test"
        function state(): string {
            return JSON.stringify({design:Host.Theme.design,subshellDesign:Host.Theme.subshellDesign,colours:Host.Theme.colours,contrast:Host.Theme.contrast,tint:Host.Theme.tint,dark:Host.Theme.dark,
                roles: test.unloaded ? true : (ItemTheme.ThemeBackend.base == Host.Theme.surfaceContainerLowest && ItemTheme.ThemeBackend.text == Host.Theme.onSurface && ItemTheme.ThemeBackend.mauve == Host.Theme.primary && ItemTheme.ThemeBackend.dockLauncherBase == Host.Theme.surfaceContainerLowest && ItemTheme.ThemeBackend.borderRadius == (Host.Theme.useSubshellDesign ? 0 : Host.Theme.cuts.mid)
                    && test.controls[0].textColor == Host.Theme.onSurface && test.controls[1].subTextColor == Host.Theme.onSurfaceVariant),
                shapes:test.entries.reduce((n,e) => n + test.walk(e,new Set()),0),
                clean: test.unloaded && Host.StatsFeed.owners.length === test.initialStats && Host.AudioBars.activeOwners.length === test.initialAudio && (ItemTheme.Runtime.barUsers === 0 && ItemTheme.Runtime.dockUsers === 0 && ItemTheme.Runtime.launcherUsers === 0 && ItemTheme.Runtime.subshellUsers === 0)});
        }
        function services(): bool {
            const stats = Host.StatsFeed.owners.length;
            const audio = Host.AudioBars.activeOwners.length;
            ItemTheme.SysData.subscribe();
            ItemTheme.Cava.registerConsumer();
            const shared = Host.StatsFeed.owners.length === stats + 1 && Host.AudioBars.activeOwners.length === audio + 1;
            ItemTheme.SysData.unsubscribe();
            ItemTheme.Cava.unregisterConsumer();
            return shared;
        }
        function unload(): void {
            for (const entry of test.entries) entry.destroy();
            test.entries = [];
            test.unloaded = true;
        }
    }
}
