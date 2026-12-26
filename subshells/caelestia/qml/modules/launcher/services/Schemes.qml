pragma Singleton

import QtQuick
import Quickshell
import "../../../config"
import "../../../port/state"
import "../../../port/core/Scheme"
import "../../../utils"
import ".."

Searcher {
    id: root

    readonly property string currentScheme: presets.current
    property string currentVariant

    function transformSearch(search: string): string {
        return search.slice(`${GlobalConfig.launcher.actionPrefix}scheme `.length);
    }

    function selector(item: var): string {
        return `${item.name} ${item.flavour}`;
    }

    function reload(): void {
        // Ryoku's shells index keeps itself current
    }

    list: schemes.instances
    useFuzzy: GlobalConfig.launcher.useFuzzy.schemes
    keys: ["name", "flavour"]
    weights: [0.9, 0.1]

    Variants {
        id: schemes

        model: presets.schemes

        Scheme {}
    }

    SchemePresets {
        id: presets
    }

    component Scheme: QtObject {
        required property var modelData
        readonly property string name: modelData.name
        readonly property string flavour: modelData.flavour
        readonly property list<int> modes: modelData.modes

        function onClicked(list: AppList): void {
            Colours.setScheme(modelData.name, modelData.flavour);
            list.screenState.launcher = false;
            apply();
        }

        function apply(): void {
            Quickshell.execDetached(["ryoku-shell", "shells", "apply", "caelestia", modelData.id]);
        }
    }
}
