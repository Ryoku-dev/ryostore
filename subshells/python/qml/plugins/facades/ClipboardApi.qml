import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../"

QtObject {
    id: root

    // Ryoku keeps the clipboard history; plugins get it in upstream's shape.
    function list(offset, limit, cb) {
        let from = Number(offset) || 0;
        let items = (Ryoku.Clipboard.entries || []).slice(from, from + (Number(limit) || 20)).map(e => ({
            "id": e.id,
            "pinned": Boolean(e.starred),
            "type": e.kind === "image" ? "image" : "text",
            "content": e.kind === "image" ? (e.thumb || "") : (e.preview || e.mime || "")
        }));
        Qt.callLater(cb, items);
    }

    function copy(text) {
        Quickshell.execDetached(["wl-copy", "--", String(text)]);
    }
}
