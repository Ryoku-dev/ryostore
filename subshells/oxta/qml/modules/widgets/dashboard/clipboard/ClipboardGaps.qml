pragma Singleton
import QtQuick
import Quickshell
import "../../../services"

// Ryoku adapter: which of Ambxst's clipboard features the backend can serve.
// Upstream's daemon answered every clipboard method; Ryoku's history has no
// aliases, keeps arrival order, hands pictures over as files and has no
// link-preview service, so OxtaRpc answers those methods with its named gap
// error (OxtaRpc.gap). Each method is asked once with an id no entry can
// have; a feature stays hidden while unanswered and when the answer is that
// gap, and ClipboardTab/ClipboardPreview drop its controls instead of
// offering actions that would only fail.
Singleton {
    id: root

    // Rename an entry (the Alias option and Ctrl+R).
    property bool alias: false
    // Move entries (Ctrl+Up/Down and vertical drags; upstream swaps neighbours).
    property bool reorder: false
    // Pictures as data URLs; without it pictures come from clipboard.imagePath.
    property bool dataUrl: false
    // The rich card for copied links; without it the plain link row shows.
    property bool linkPreview: false

    function isGap(method, message) {
        const marker = OxtaRpc.gap(method, "");
        const head = marker.slice(0, marker.lastIndexOf(" ("));
        return typeof message === "string" && message.startsWith(head);
    }

    function probe(method, params, feature) {
        BackendService.call(method, params, (result, error) => {
            const message = error || (result && result.error) || "";
            root[feature] = !root.isGap(method, message);
        });
    }

    // A picture entry's preview source: the decoded data URL when the backend
    // serves one, else the file clipboard.imagePath materialised.
    function imageSource(id, hash) {
        const data = ClipboardService.getImageData(id, hash);
        if (data)
            return data;
        const path = ClipboardService.getImagePath(id, hash);
        return path ? "file://" + path : "";
    }

    Component.onCompleted: {
        root.probe("clipboard.setAlias", { id: -1, alias: "" }, "alias");
        root.probe("clipboard.swap", { id1: -1, id2: -1 }, "reorder");
        root.probe("clipboard.dataUrl", { id: -1, mime: "" }, "dataUrl");
        root.probe("linkpreview.fetch", { url: "", timeout: 1 }, "linkPreview");
    }
}
