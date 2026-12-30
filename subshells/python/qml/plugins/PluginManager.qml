pragma Singleton
import QtQuick
import Quickshell

// Ryoku seam: Serpantinum's plugin system installs third-party code from its
// marketplace through serpantinum-core, which Ryoku does not ship. Nothing is
// ever installed, so every list the maker's files read is empty.
Singleton {
    readonly property var quickActionTabs: []
    readonly property var settingsCards: []
    readonly property var settingsTabs: []

    function additionsFor(place, kind) { return []; }
    function faceProps(id) { return ({}); }
    function pluginInfo(id) { return null; }
    function runAddition(entry, info) {}
    function runMenuItem(id) {}
    function pressNotice(id) {}
}
