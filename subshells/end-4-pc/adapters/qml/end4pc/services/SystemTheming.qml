pragma Singleton

import QtQuick
import Quickshell
import "../modules/common"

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

    function applyCursorTheme(theme, size) {
        SystemAppearance.handOff()
    }

    function regenerateMatugenConfig() {
    }

    function regenerateColors() {
    }
}
