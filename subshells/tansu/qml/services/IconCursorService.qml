pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku adapter: icons resolve through Ryoku.Icons (the shell's own name -> file index,
// which follows the icon theme Ryoku has set), and the icon theme, cursor theme and
// cursor size belong to Ryoku (Ryoku Settings -> Fonts & icons). This shell writes no
// theme file, runs no cursor command and converts no cursor packs: every setter opens
// Ryoku's Fonts & icons page instead of pretending a change happened, and the lists of
// installed themes stay empty.
Singleton {
    id: root

    readonly property var iconThemes: []
    readonly property var cursorThemes: []

    readonly property string shownIcon: ""
    readonly property string shownCursor: ""
    readonly property int shownSize: 0

    readonly property bool busy: false
    // Goes up whenever Ryoku's icon index is (re)loaded, so everything that asked path()
    // asks again.
    readonly property int revision: Ryoku.Icons.rev
    // Upstream kept its own name -> file answers here; Ryoku.Icons holds them now.
    readonly property var resolved: ({})
    readonly property string resolveNote: ""

    readonly property bool picking: false
    readonly property bool importing: false
    readonly property string importNote: ""

    // A file path as a URL, each part percent-encoded (a folder with a space or a # in its
    // name still loads).
    function fileUrl(p) {
        if (p.startsWith("file://") || p.startsWith("image://"))
            return p
        return "file://" + p.split("/").map(encodeURIComponent).join("/")
    }

    // The icon's file for an icon name. `fallbackOrCheck` is what Quickshell.iconPath takes
    // (a fallback icon name, or true to get "" when there is no such icon).
    function path(name, fallbackOrCheck) {
        return fallbackOrCheck === undefined
            ? Ryoku.Icons.path(name)
            : Ryoku.Icons.path(name, fallbackOrCheck)
    }

    function openAppearance() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "fonts-icons"])
    }

    function setIcons(name) {
        root.openAppearance()
    }

    function setCursor(name, size) {
        root.openAppearance()
    }

    function setCursorSize(size) {
        root.openAppearance()
    }

    function forgetChoice() {
    }

    function pickPack(reopen) {
        root.openAppearance()
    }

    function refresh() {
    }
}
