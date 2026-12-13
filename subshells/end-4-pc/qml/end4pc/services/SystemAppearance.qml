pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// Icon, cursor and font theming are Ryoku's (Hub > Style). This keeps what the
// item's UI reads: icon lookups through the running icon theme, the font list
// Qt already knows, and the current values. Every setter opens Hub > Style
// instead of rewriting the system theme.
Singleton {
    id: root

    property var iconStatus: ({})
    property bool iconManagerPending: false
    property int iconRevision: 0
    property string startupIconTheme: ""
    property var resolvedIcons: ({})

    function defaultIconPath(name, fallback) {
        return fallback === undefined ? Quickshell.iconPath(name) : Quickshell.iconPath(name, fallback)
    }

    // Upstream only diverted from Quickshell's lookup after switching icon
    // themes at runtime, which the item never does, so this is the whole path.
    function iconPath(name, fallback) {
        void root.iconRevision
        return root.defaultIconPath(name, fallback)
    }

    property string iconTheme: ""
    property string cursorTheme: Quickshell.env("XCURSOR_THEME") ?? ""
    property int cursorSize: parseInt(Quickshell.env("XCURSOR_SIZE") ?? "") || 24
    property string fontFamily: Tokens.ui
    property int fontSize: 11
    property string monoFamily: Tokens.mono
    property int monoSize: 11

    // Only the values in use are offered; picking anything opens Hub > Style.
    readonly property var iconThemes: root.iconTheme !== "" ? [root.iconTheme] : []
    readonly property var cursorThemes: root.cursorTheme !== "" ? [root.cursorTheme] : []
    readonly property var fonts: Qt.fontFamilies()

    function toOptions(list) {
        return list.map(name => ({ displayName: name, value: name }))
    }

    function fontOptions(current) {
        const options = root.toOptions(root.fonts)
        if (current && !root.fonts.includes(current)) options.unshift({ displayName: current, value: current })
        return options
    }

    // Spin boxes call setters once per step; one Hub open per burst is enough.
    Timer {
        id: handoffTimer
        interval: 400
        repeat: false
        onTriggered: Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"])
    }

    function handOff() {
        handoffTimer.restart()
    }

    function refresh() {
    }

    function setIcons(name) {
        root.handOff()
    }

    function applyIconScheme() {
        root.handOff()
    }

    function applyIconSchemeNow() {
        root.handOff()
    }

    function restoreKdeIcons() {
        root.handOff()
    }

    // "none" greys out the icon recolouring switch: Ryoku owns icon colours.
    function iconCapability() {
        return "none"
    }

    function setCursor(name, size) {
        root.handOff()
    }

    function setFont(role, family, size) {
        root.handOff()
    }
}
