pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// Ryoku's collectible card of this machine, for the Terminal menu. Ryoku
// draws it (ryoku-hub cards render) and owns all that is on it; here is only
// the picture. Its doors - the binder, Card Studio, sharing - are Ryoku's own.
Singleton {
    id: root

    // Asked once: whether this Ryoku has a card at all. An older one has not.
    property bool able: false
    readonly property bool offered: Host.inRyoku && root.able
    // Not while streaming: the card carries your name and your machine.
    readonly property bool on: root.offered && Settings.o.ryokuCard && !Privacy.on && !ShellState.retired

    readonly property string dir: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") ?? "") + "/.cache") + "/sparkfrost"
    readonly property string script: String(Qt.resolvedUrl("ryoku-card.sh")).replace("file://", "")
    // Changes with each new drawing, so the picture is read again.
    property int turn: 0
    readonly property string source: root.turn > 0 ? "file://" + root.dir.split("/").map(encodeURIComponent).join("/") + "/ryoku-card.png?" + root.turn : ""
    property bool drawing: false
    property string error: ""
    // "" | "busy" | "done" | "failed", for the share button.
    property string share: ""

    function probe() {
        if (Host.inRyoku && !root.able)
            asker.run(["sh", "-c", "command -v ryoku-hub >/dev/null 2>&1 && ryoku-hub cards render 2>&1 | grep -q still && echo yes"], text => root.able = String(text).trim() === "yes");
    }
    Connections {
        target: Host
        function onInRyokuChanged() {
            root.probe();
        }
    }
    Component.onCompleted: root.probe()

    function refresh(now) {
        if (!root.on || root.drawing)
            return;
        root.drawing = true;
        painter.run(Session.clean(["sh", root.script, "draw", root.dir].concat(now ? ["now"] : [])), text => {
            root.drawing = false;
            const said = String(text).trim();
            root.error = said.startsWith("failed") ? said.slice(7) || "?" : "";
            if (said === "fresh" || (said === "kept" && root.turn === 0))
                root.turn++;
        });
    }
    function copy() {
        if (root.share === "busy")
            return;
        root.share = "busy";
        copier.run(Session.clean(["sh", root.script, "copy", root.dir]), text => {
            root.share = String(text).trim() === "copied" ? "done" : "failed";
            if (root.share === "done")
                root.turn++;
            said.restart();
        });
    }
    function binder() {
        ShellState.close();
        Quickshell.execDetached(Session.clean(["ryoku-shell", "hub", "open", "binder"]));
    }
    function customise() {
        ShellState.close();
        Quickshell.execDetached(Session.clean(["ryoku-shell", "studio", "open", "current"]));
    }

    Timer {
        id: said
        interval: 4000
        onTriggered: root.share = ""
    }
    Cmd {
        id: asker
    }
    Cmd {
        id: painter
    }
    Cmd {
        id: copier
    }
}
