pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// The folder as a prompt writes it, ~/Pictures/Wallpapers/: each part goes to it, the last one opens the folders. A long
// one loses its beginning.
Row {
    id: root
    property var shelf: null
    property int most: 40           // cells
    signal asked()
    signal picked(string path)

    readonly property var parts: {
        if (!root.shelf) return []
        const kind = root.shelf.kind, said = root.shelf.tilde(root.shelf.folder), out = []
        let at = said.startsWith("~") ? root.shelf.home : ""
        if (!said.startsWith("~")) out.push({ say: "/", path: "/" })
        said.split("/").forEach((part, i) => {
            if (part.length === 0) return
            if (part !== "~" || i > 0) at += "/" + part
            out.push({ say: part + "/", path: at })
        })
        if (kind === "below") out.push({ say: "**", path: "" })
        else if (kind.length > 0) return [{ say: (kind === "hearts" ? "♥ " : "") + root.shelf.title, path: "" }]
        let cells = out.reduce((sum, part) => sum + part.say.length, 0), cut = null
        while (cells > root.most - (cut ? 2 : 0) && out.length > 1) { cut = out.shift(); cells -= cut.say.length }
        return cut ? [{ say: "…/", path: cut.path }].concat(out) : out
    }
    Repeater {
        model: root.parts
        THand {
            id: part
            required property var modelData
            required property int index
            readonly property bool last: part.index === root.parts.length - 1
            width: Math.min(root.most, part.modelData.say.length) * Tui.cw
            height: Tui.ch
            Accessible.role: Accessible.Button
            Accessible.name: part.modelData.path || part.modelData.say
            onClicked: part.last ? root.asked() : root.picked(part.modelData.path)
            Rectangle { anchors.fill: parent; visible: part.over; color: Tui.accent }
            TText { width: parent.width; say: part.modelData.say; color: part.over ? Tui.inkOnAccent : part.last ? Tui.fg : Tui.blue; font.bold: part.last }
        }
    }
}
