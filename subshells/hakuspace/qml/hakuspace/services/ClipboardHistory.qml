pragma Singleton
import QtQuick
import shell.services as Ryoku

// Ryoku bridge, not upstream code: the clipboard_ctl.sh rows HakuSpace's
// clipboard views read (cliphist under the hood), from Ryoku's clipboard
// history instead. Ryoku's daemon watches the selection and streams the
// history; copying an entry re-sets the Wayland selection through it. Rows keep
// upstream's fields (raw, id, preview, isImage) and add the picture's
// thumbnail, which Ryoku already stores.
QtObject {
    id: root

    function size(bytes) {
        return bytes >= 1048576 ? (bytes / 1048576).toFixed(1) + " MiB" : bytes >= 1024 ? Math.round(bytes / 1024) + " KiB" : bytes + " B"
    }
    readonly property var entries: (Ryoku.Clipboard.entries || []).map(function(entry) {
        var image = entry.kind === "image"
        var preview = entry.kind === "text" ? String(entry.preview || "")
            : image ? "[[ binary data " + size(entry.size || 0) + " " + String(entry.mime || "image") + " " + (entry.w || 0) + "x" + (entry.h || 0) + " ]]"
            : "[[ binary data " + size(entry.size || 0) + " " + String(entry.mime || "") + " ]]"
        return {raw: String(entry.id), id: String(entry.id), preview: preview.replace(/\s+/g, " ").trim(),
            isImage: image, thumb: image && entry.thumb ? "file://" + entry.thumb : ""}
    })

    function copy(raw) {
        if (raw) Ryoku.Clipboard.copy(Number(raw))
    }
    function preview(raw) {
        var row = root.entries.find(function(entry) { return entry.raw === raw })
        return row ? row.thumb : ""
    }
}
