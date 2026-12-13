pragma Singleton
import QtQuick
import Quickshell

// Ryoku adapter: Ryoku sets the fonts other apps use (Ryoku Settings -> Fonts & icons).
// This shell writes no GTK / Qt / KDE font file. The members upstream's Settings read stay
// with honest values: nothing is chosen here, no families are offered, and every setter
// opens Ryoku's Fonts & icons page instead of pretending a change happened.
Singleton {
    id: root

    readonly property var families: []
    readonly property var monoFamilies: []

    readonly property string currentUi: ""
    readonly property int currentUiSize: 0
    readonly property string currentMono: ""
    readonly property int currentMonoSize: 0
    readonly property bool known: true

    readonly property bool chosen: false
    readonly property string shownUi: ""
    readonly property int shownUiSize: 0
    readonly property string shownMono: ""
    readonly property int shownMonoSize: 0

    readonly property bool busy: false
    readonly property bool ready: true
    readonly property string note: "App fonts are set in Ryoku Settings \u2192 Fonts & icons"

    function openFonts() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "fonts-icons"])
    }

    function setUi(family, size) {
        root.openFonts()
    }

    function setMono(family, size) {
        root.openFonts()
    }

    function setUiSize(size) {
        root.openFonts()
    }

    function setMonoSize(size) {
        root.openFonts()
    }

    function forget() {
    }

    function matches(text, mono, limit) {
        return []
    }

    function exact(text, mono) {
        return ""
    }

    function refresh() {
    }
}
