pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: the clipboard history is the daemon `clipboard` topic
// (Ryoku.Clipboard). Entries keep upstream's cliphist line format,
// "<id>\t<text>", with images as "[[ binary data <size> <type> <w>x<h> ]]" so
// entryIsImage and the launcher parse them unchanged. Pins are Ryoku stars,
// which survive a clear, so no pin is ever missing. There is no synthetic
// paste in Ryoku: paste and superpaste only set the selection.

import "../modules/common"
import "../modules/common/functions"
import QtQuick
import Quickshell
import shell.services as Ryoku

Singleton {
    id: root

    // Kept for callers that still name it; Ryoku does not run cliphist.
    property string cliphistBinary: "cliphist"
    property real pasteDelay: 0.05
    property string pressPasteCommand: ""
    property bool sloppySearch: Config.options?.search.sloppy ?? false
    property real scoreThreshold: 0.2

    function sizeLabel(bytes) {
        if (bytes >= 1048576) return (bytes / 1048576).toFixed(1) + " MiB";
        if (bytes >= 1024) return Math.round(bytes / 1024) + " KiB";
        return bytes + " B";
    }

    function lineFor(e) {
        if (e.kind === "image")
            return `${e.id}\t[[ binary data ${root.sizeLabel(e.size || 0)} ${(e.mime || "image/png").split("/").pop()} ${e.w || e.thumbW || 0}x${e.h || e.thumbH || 0} ]]`;
        if (e.kind === "binary")
            return `${e.id}\t[[ binary data ${root.sizeLabel(e.size || 0)} ${e.mime || ""} ]]`;
        return `${e.id}\t${(e.preview || "").replace(/\s+/g, " ").trim()}`;
    }

    readonly property list<string> entries: (Ryoku.Clipboard.entries || []).map(e => root.lineFor(e))

    // Daemon entry for a line, for callers that want its thumbnail or star.
    function entryObject(entry) {
        const id = Number(root.entryId(entry));
        return (Ryoku.Clipboard.entries || []).find(e => e.id === id) ?? null;
    }

    function entryThumbnail(entry) {
        return root.entryObject(entry)?.thumb ?? "";
    }

    readonly property var preparedEntries: entries.map(a => ({
        name: Fuzzy.prepare(`${a.replace(/^\s*\S+\s+/, "")}`),
        entry: a
    }))

    function fuzzyQuery(search: string): var {
        if (search.trim() === "") {
            return entries;
        }
        if (root.sloppySearch) {
            const results = entries.slice(0, 100).map(str => ({
                entry: str,
                score: Levendist.computeTextMatchScore(str.toLowerCase(), search.toLowerCase())
            })).filter(item => item.score > root.scoreThreshold)
                .sort((a, b) => b.score - a.score)
            return results.map(item => item.entry)
        }

        return Fuzzy.go(search, preparedEntries, {
            all: true,
            key: "name"
        }).map(r => {
            return r.obj.entry
        });
    }

    function entryIsImage(entry) {
        return !!(/^\d+\t\[\[.*binary data.*\d+x\d+.*\]\]$/.test(entry))
    }

    function entryId(entry) {
        return entry.split("\t")[0]
    }

    function entryText(entry) {
        return entry.replace(/^\s*\S+\s+/, "")
    }

    function isPinned(entry) {
        return root.entryObject(entry)?.starred === true
    }

    function togglePin(entry) {
        const e = root.entryObject(entry);
        if (e)
            Ryoku.Clipboard.star(e.id, !e.starred);
    }

    function missingPins(search) {
        return [];
    }

    function removePin(pin) {
        const id = Number(pin?.id);
        if (!isNaN(id))
            Ryoku.Clipboard.star(id, false);
    }

    // The topic streams every change; nothing to re-read.
    function refresh() {}

    function copy(entry) {
        const id = Number(root.entryId(entry));
        if (!isNaN(id))
            Ryoku.Clipboard.copy(id);
    }

    function paste(entry) {
        root.copy(entry);
    }

    // Puts the newest matching entry on the selection for the user to paste.
    function superpaste(count, isImage = false) {
        const target = entries.find(entry => !isImage || root.entryIsImage(entry));
        if (target)
            root.copy(target);
    }

    function deleteEntry(entry) {
        const id = Number(root.entryId(entry));
        if (!isNaN(id))
            Ryoku.Clipboard.del(id);
    }

    function wipe() {
        Ryoku.Clipboard.clear();
    }
}
