import QtQuick
import Quickshell
import shell.services as Ryoku
import ".."
import "."
pragma Singleton

// Ryoku adapter for minflair's ClipboardService. Upstream listed, decoded,
// copied and deleted through cliphist and wl-copy. In Ryoku the history lives
// in the daemon (Ryoku.Clipboard, `clipboard` topic, newest first) with a
// thumbnail file for every picture, and copy/delete/clear go back to it. The
// model keeps upstream's roles: itemId (the daemon entry id), text (the
// preview), fullLine (the same id; upstream's raw cliphist line) and isImage.
Item {
    id: root

    property alias model: clipboardModel
    property alias filteredModel: filteredModel
    readonly property int historyCount: clipboardModel.count
    property bool isDeleting: false
    property string currentSearchQuery: ""
    // itemId -> { id, thumb } for the entries in the model.
    property var entryIndex: ({
    })

    function refresh() {
        rebuild();
    }

    function entryText(e) {
        if (e.kind === "image")
            return "[[ binary data " + (e.mime || "image") + " " + (e.w || 0) + "x" + (e.h || 0) + " ]]";

        if (e.kind === "binary")
            return "[[ binary data " + (e.mime || "") + " " + (e.size || 0) + " B ]]";

        return e.preview || "";
    }

    function rebuild() {
        let entries = Ryoku.Clipboard.entries || [];
        if (SettingsService.clipboardMaxItems > 0)
            entries = entries.slice(0, SettingsService.clipboardMaxItems);

        let index = {
        };
        let rows = [];
        for (let i = 0; i < entries.length; i++) {
            let e = entries[i];
            if (!e || e.id === undefined)
                continue;

            let key = String(e.id);
            index[key] = {
                "id": e.id,
                "thumb": e.thumb || ""
            };
            rows.push({
                "itemId": key,
                "text": entryText(e),
                "fullLine": key,
                "isImage": e.kind === "image"
            });
        }
        root.entryIndex = index;
        syncModel(clipboardModel, rows);
        filterClipboard(root.currentSearchQuery);
    }

    // A picture's thumbnail, kept by Ryoku's clipboard daemon.
    function thumbUrl(itemId) {
        let e = root.entryIndex[String(itemId)];
        return (e && e.thumb) ? "file://" + e.thumb : "";
    }

    function syncModel(listModel, sourceArray) {
        let sourceIds = {
        };
        for (let i = 0; i < sourceArray.length; i++) {
            sourceIds[sourceArray[i].itemId] = true;
        }
        for (let i = listModel.count - 1; i >= 0; i--) {
            if (!sourceIds[listModel.get(i).itemId])
                listModel.remove(i);

        }
        for (let i = 0; i < sourceArray.length; i++) {
            let src = sourceArray[i];
            if (i >= listModel.count) {
                listModel.append(src);
                continue;
            }
            let dest = listModel.get(i);
            if (dest.itemId === src.itemId)
                continue;

            let foundIdx = -1;
            for (let j = i + 1; j < listModel.count; j++) {
                if (listModel.get(j).itemId === src.itemId) {
                    foundIdx = j;
                    break;
                }
            }
            if (foundIdx !== -1)
                listModel.move(foundIdx, i, 1);
            else
                listModel.insert(i, src);
        }
    }

    // Upstream's search words: "img", "link", "color" or "text", then the text.
    function filterClipboard(query) {
        currentSearchQuery = query;
        const parts = query.trim().toLowerCase().split(/\s+/);
        const types = { img: "image", image: "image", link: "url", url: "url", color: "color", colour: "color", text: "text" };
        const kind = Object.prototype.hasOwnProperty.call(types, parts[0]) ? types[parts.shift()] : "";
        const needle = parts.join(" ");
        const matched = [];
        for (let i = 0; i < clipboardModel.count; i++) {
            const item = clipboardModel.get(i);
            const text = item.isImage ? "" : item.text.toLowerCase();
            const value = text.trim();
            const type = item.isImage ? "image" : /^https?:\/\//.test(value) ? "url"
                : /^#(?:[0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/.test(value) ? "color" : "text";
            if ((!kind || type === kind) && (!needle || text.includes(needle)))
                matched.push({ "itemId": item.itemId, "text": item.text, "fullLine": item.fullLine, "isImage": item.isImage });
        }
        syncModel(filteredModel, matched);
    }

    function requestImage(image) {
        image.source = thumbUrl(image.itemId);
    }

    function copyItem(itemId, closeWidgetCallback) {
        if (!itemId)
            return ;

        let e = root.entryIndex[String(itemId)];
        if (e)
            Ryoku.Clipboard.copy(e.id);

        if (closeWidgetCallback)
            closeWidgetCallback();

    }

    function deleteItem(index, fullLine) {
        if (index < 0 || index >= filteredModel.count)
            return ;

        isDeleting = true;
        deletingResetTimer.restart();
        filteredModel.remove(index);
        for (let i = 0; i < clipboardModel.count; i++) {
            if (clipboardModel.get(i).fullLine === fullLine) {
                clipboardModel.remove(i);
                break;
            }
        }
        let e = root.entryIndex[String(fullLine)];
        if (e)
            Ryoku.Clipboard.del(e.id);

    }

    function clearHistory() {
        if (filteredModel.count === 0)
            return ;

        isDeleting = true;
        deletingResetTimer.restart();
        clipboardModel.clear();
        filteredModel.remove(0, filteredModel.count);
        Ryoku.Clipboard.clear();
    }

    Component.onCompleted: rebuild()

    ListModel {
        id: clipboardModel
    }

    ListModel {
        id: filteredModel
    }

    Connections {
        function onEntriesChanged() {
            root.rebuild();
        }

        target: Ryoku.Clipboard
    }

    Connections {
        function onClipboardMaxItemsChanged() {
            root.rebuild();
        }

        target: SettingsService
    }

    Timer {
        id: deletingResetTimer

        interval: Math.round(550 * Constants.durationFactor)
        repeat: false
        onTriggered: root.isDeleting = false
    }

}
