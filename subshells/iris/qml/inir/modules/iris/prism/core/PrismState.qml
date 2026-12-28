pragma Singleton
import QtQuick
import Quickshell
import inir
import inir.modules.common

// Where the person is in Prism: the page on screen, the way back and forward, the search and the wide room. Lives as
// long as the shell; a visit starts where the last one was left, or on the page it was asked for.
Singleton {
    id: root

    property string page: "general"
    property var back: []
    property var forward: []
    property string query: ""
    // The query the page answers. It trails the typing by a beat, so each key echoes at once and the results are built
    // where the typing rests (a page of rows built on every key cost 40-90 ms a key); a cleared field answers at once.
    property string asked: ""
    onQueryChanged: {
        if (root.query.trim().length === 0) { askLater.stop(); root.asked = "" }
        else askLater.restart()
    }
    Timer { id: askLater; interval: 90; onTriggered: root.asked = root.query }
    // The green light: the panel takes the whole room instead of its resting size.
    property bool wide: false
    // A look pointed in Style's gallery, worn by the page's stage alone while it is pointed.
    property var triedLook: null
    // The group a long page shows, by page: a long page is read one group at a time.
    property var groupOf: ({})
    // The sidebar's chapters folded open or shut by hand (caption → bool): a chapter not named here is open while it
    // holds the page on screen. `everyPage` opens them all. Both last as long as the shell, like the page.
    property var unfolded: ({})
    property bool everyPage: false
    function fold(caption: string, open: bool): void {
        const next = Object.assign({}, root.unfolded)
        next[caption] = open
        root.unfolded = next
    }
    // A chapter shut by hand opens again when a page inside it is opened from elsewhere (search, a link, Back).
    function unshut(caption: string): void {
        if (root.unfolded[caption] !== false) return
        const next = Object.assign({}, root.unfolded)
        delete next[caption]
        root.unfolded = next
    }

    // The section Home's cards last opened, and how far down Home stood then: the way back returns to that card.
    property real homeAt: 0
    // Said before the page changes, while what is on screen can still be measured.
    signal leaving(string next, bool back)

    readonly property bool canBack: root.back.length > 0
    readonly property bool canForward: root.forward.length > 0
    readonly property bool searching: root.asked.trim().length > 0

    function go(id: string): void {
        const next = String(id ?? "")
        if (next.length === 0 || next === root.page) { root.query = ""; return }
        root.leaving(next, false)
        root.back = root.back.concat([root.page]).slice(-30)
        root.forward = []
        root.page = next
        root.query = ""
    }
    function goBack(): void {
        if (!root.canBack) return
        root.leaving(root.back[root.back.length - 1], true)
        root.forward = [root.page].concat(root.forward)
        root.page = root.back[root.back.length - 1]
        root.back = root.back.slice(0, -1)
    }
    function goForward(): void {
        if (!root.canForward) return
        root.leaving(root.forward[0], false)
        root.back = root.back.concat([root.page])
        root.page = root.forward[0]
        root.forward = root.forward.slice(1)
    }
    // The way back and the search end with the visit; the page and the group read on each long page stay, so Settings
    // reopens where it was left (clearing groupOf sent Glyph art back to its page's first group, his 11-11).
    function reset(): void {
        root.back = []
        root.forward = []
        root.query = ""
    }
    // A group asked for (the sidebar's index, a search place, a request "section/group"): the page brings it to the top.
    property int groupAsk: 0
    function pickGroup(page: string, group: string): void {
        const next = Object.assign({}, root.groupOf)
        next[page] = group
        root.groupOf = next
        root.groupAsk++
    }
}
