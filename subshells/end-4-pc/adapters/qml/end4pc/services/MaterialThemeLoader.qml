pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../modules/common"

// Ryoku owns the palette. The item's Appearance follows Ryoku's colours, so
// there is no generated theme file to load here; the calls stay for the lock
// screen and startup code that make them.
Singleton {
    id: root

    property string filePath: Directories.generatedMaterialThemePath

    function reapplyTheme() {
    }

    function applyColors(fileContent) {
    }

    function resetFilePathNextTime() {
    }

    function useLockTheme() {
    }

    function useLiveTheme() {
    }
}
