import QtQuick
import Quickshell
import Quickshell.Io
import stage.services as PlatformServices
import "../qml/shared/services" as ItemServices
import shell.services as Host
import Ryoku.Ui.Singletons as Platform
import "../qml/shared/common" as ItemTheme
import "../qml/dock" as DockTheme
import "../qml/shared" as Lifecycle
Scope {
    id: test
    property var entries: []
    property bool unloaded: false
    property int initialStats: 0
    property int initialAudio: 0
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
        Platform.Wm._apply({ready:true,provider:"hyprland",caps:{focusGrab:true},outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:Quickshell.screens[0].name,windows:[],workspaces:[]});
        const root = Quickshell.env("ITEM_ROOT") + "/qml/";
        create(root + "Scene.qml", {modelData:Quickshell.screens[0]});
        create(root + "components/bar/imi/Main.qml", {modelData:Quickshell.screens[0]});
        create(root + "components/dock/ii/Main.qml", {screen:Quickshell.screens[0]});
        console.log("APPEARANCE_READY");
    }
    IpcHandler {
        target: "appearance-test"
        function state(): string {
            return JSON.stringify({design:Host.Theme.design,subshellDesign:Host.Theme.subshellDesign,colours:Host.Theme.colours,contrast:Host.Theme.contrast,tint:Host.Theme.tint,dark:Host.Theme.dark,
                roles: test.unloaded ? true : (ItemTheme.Appearance.m3colors.m3surface == Host.Theme.surface && ItemTheme.Appearance.colors.colSubtext == Host.Theme.onSurfaceVariant && DockTheme.Appearance.m3colors.m3primary == Host.Theme.primary && ItemTheme.Appearance.rounding.normal == (Host.Theme.useSubshellDesign ? Math.round(17 * 28 / 24) : Host.Theme.cuts.mid)),
                shapes:test.entries.reduce((n,e) => n + test.walk(e,new Set()),0),
                clean: test.unloaded && Host.StatsFeed.owners.length === test.initialStats && Host.AudioBars.activeOwners.length === test.initialAudio && (Lifecycle.Runtime.barUsers === 0 && Lifecycle.Runtime.dockUsers === 0 && Lifecycle.Runtime.subshellUsers === 0)});
        }
        function services(): bool {
            const before = PlatformServices.ResourceUsage.resourcePopupMonitoringRequests;
            ItemServices.ResourceUsage.requestResourcePopup(true);
            const shared = PlatformServices.ResourceUsage.resourcePopupMonitoringRequests === before + 1;
            ItemServices.ResourceUsage.requestResourcePopup(false);
            return shared;
        }
        function unload(): void {
            for (const entry of test.entries) entry.destroy();
            test.entries = [];
            test.unloaded = true;
        }
    }
}
