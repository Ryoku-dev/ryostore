pragma Singleton

import QtQuick
import Quickshell
import "../modules/common"
import "."

// Icon, GTK and cursor themes and app colour templates are Ryoku's
// (Hub > Style). The lists mirror what SystemAppearance knows and every apply
// opens Hub > Style; no theme script, gsettings call or template rewrite runs.
Singleton {
    id: root

    readonly property string scriptDir: ""
    readonly property string matugenConfigPath: ""

    readonly property list<string> iconThemes: SystemAppearance.iconThemes
    readonly property list<string> gtkThemes: []
    readonly property list<string> cursorThemes: SystemAppearance.cursorThemes
    readonly property string currentIconTheme: SystemAppearance.iconTheme
    readonly property string currentGtkTheme: ""
    readonly property string currentCursorTheme: SystemAppearance.cursorTheme
    readonly property int currentCursorSize: SystemAppearance.cursorSize

    property string matugenPreamble: ""
    property list<var> matugenTemplates: []

    function templateEnabled(name) {
        return !(Config.options?.appearance?.matugenDisabled ?? []).includes(name)
    }

    function setTemplateEnabled(name, on) {
        SystemAppearance.handOff()
    }

    function refresh() {
    }

    function applyIconTheme(theme) {
        SystemAppearance.handOff()
    }

    function applyGtkTheme(theme) {
        SystemAppearance.handOff()
    }

    // The pointer theme and size are leaves of Ryoku's desktop store; saving
    // it re-applies the live cursor. "" (Default) returns to Ryoku's default.
    function applyCursorTheme(theme, size) {
        if (String(theme ?? "") === "")
            HyprlandConfig.reset("cursor:theme")
        else
            HyprlandConfig.set("cursor:theme", theme)
        if (size !== undefined && size !== null && Number(size) > 0)
            HyprlandConfig.set("cursor:size", size)
    }

    function regenerateMatugenConfig() {
    }

    function regenerateColors() {
    }
}
