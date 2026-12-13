pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../modules/common"

// Ryoku adapter: Tansu is a RyoStore item, so the store (Ryoku Settings -> Updates)
// installs its updates; nothing here fetches, compares or swaps folders. The members
// upstream's About page reads stay, with honest values: the version is the item's own
// VERSION file, `managed` is true (an installed copy someone else updates), `canApply`
// is false (this shell never applies an update itself) and `status` is "managed".
// check() and update() open Ryoku's Updates page, where the store does the work.
Singleton {
    id: root

    property string version: ""
    readonly property bool isGit: false
    readonly property bool managed: true
    readonly property bool unknown: false
    readonly property bool canApply: false
    readonly property string branch: ""
    readonly property string commit: ""
    readonly property string remote: ""

    readonly property string status: "managed"
    readonly property int behind: 0
    readonly property string latest: ""
    readonly property string rev: ""
    readonly property string seen: ""
    readonly property bool byUser: false
    readonly property bool watching: false
    readonly property string reason: "Updated by the RyoStore from Ryoku Settings"
    readonly property double checkedAt: 0
    readonly property var pending: []
    property var changelog: []

    readonly property bool updating: false
    readonly property string updateMessage: ""
    readonly property string updateError: ""

    function openUpdates() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "updates"])
    }

    function check(byUser) {
        root.openUpdates()
    }

    function update() {
        root.openUpdates()
    }

    // ===== changelog =====
    function parseChangelog(text) {
        const out = []
        let cur = null
        for (const raw of text.split("\n")) {
            const line = raw.trim()
            if (line.startsWith("## ")) {
                cur = { title: line.slice(3), items: [] }
                out.push(cur)
            } else if (cur && line.startsWith("- ")) {
                cur.items.push(line.slice(2).replace(/`/g, ""))
            }
        }
        return out
    }

    FileView {
        path: Directories.shell + "/VERSION"
        printErrors: false
        onLoaded: root.version = text().trim()
        onLoadFailed: root.version = ""
    }

    FileView {
        path: Directories.shell + "/CHANGELOG.md"
        printErrors: false
        onLoaded: root.changelog = root.parseChangelog(text())
        onLoadFailed: root.changelog = []
    }
}
