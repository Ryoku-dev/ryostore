pragma Singleton

import QtQuick
import Quickshell
import shell.services as Host
import stage.services as Services
import "."
import "utilities/DockUtilityCatalog.js" as DockUtilityCatalog

Singleton {
    id: root
    property int users: 0
    readonly property bool active: users > 0
    readonly property QtObject actions: QtObject {
            // The receiver is session-owned, not tile-owned: incoming shares
            // must be accepted even when the Send utility is not on the dock.
            readonly property var localSendService: Services.LocalSend
            readonly property var presets: DockPresets.presetsList ?? []
            readonly property int activePreset: {
                Config.options.dock.pinnedApps;
                Config.options.dock.order;
                Config.options.dock.enableMediaWidget;
                Config.options.dock.enableWeatherWidget;
                Config.options.dock.enableSportsWidget;
                Config.options.dock.enableLivePreviewWidget;
                DockPresets.presetsList;
                return DockPresets.findMatchingPresetIndex();
            }
            function applyPreset(index: int): void {
                const preset = DockPresets.presetsList[index];
                if (preset)
                    DockPresets.applyPreset(preset);
            }
            function savePreset(name: string): void {
                DockPresets.saveCurrentAsPreset(name);
            }
            function deletePreset(index: int): void {
                DockPresets.deletePreset(index);
            }
            function addFolder(path: string): void {
                TaskbarApps.addPinnedFile(path);
            }
            function removeFolder(path: string): void {
                TaskbarApps.removePinnedFile(path);
            }
            function moveFolder(from: int, to: int): void {
                TaskbarApps.reorderPinnedFileByIndex(from, to);
            }
            readonly property var utilityGroups: DockUtilityCatalog.groups
            readonly property var utilityKinds: DockUtilityCatalog.kinds
            readonly property var utilities: DockUtilityCatalog.normalize(Config.options.dock.utilityWidgets ?? [])
            function setUtility(kind: string, on: bool): void {
                const current = Config.options.dock.utilityWidgets ?? [];
                const key = DockUtilityCatalog.orderKey(kind);
                const order = Array.from(Config.options.dock.order ?? []);
                Host.Dock.setDesignCfg("ii", "utilityWidgets", on
                    ? DockUtilityCatalog.withKind(current, kind, false)
                    : DockUtilityCatalog.withoutKind(current, kind));
                const at = order.indexOf(key);
                if (on && at < 0) {
                    let index = order.length;
                    while (index > 0 && ["trash", "overview", "pin"].indexOf(order[index - 1]) >= 0)
                        index--;
                    order.splice(index, 0, key);
                    Host.Dock.setDesignCfg("ii", "order", order);
                } else if (!on && at >= 0) {
                    order.splice(at, 1);
                    Host.Dock.setDesignCfg("ii", "order", order);
                }
            }
        }
    Binding {
        when: root.users > 0
        target: Host.Dock
        property: "designActions"
        value: root.actions
    }
    readonly property Auxiliaries auxiliaries: Auxiliaries { active: root.active }

    onUsersChanged: if (users === 0) {
        GlobalStates.dismissDockPopup();
        GlobalStates.mediaControlsOpen = false;
        GlobalStates.clockAppOpen = false;
    }
}
