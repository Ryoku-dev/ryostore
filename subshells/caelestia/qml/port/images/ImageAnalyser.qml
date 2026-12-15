import QtQuick
import Quickshell
import Quickshell.Io

// The plugin's analyser over Quickshell's quantizer, which reads files: a path is read as
// it is, an item (a tray icon) is first written to a private file.
Item {
    id: root

    property string source
    property Item sourceItem
    property int rescaleSize: 128
    readonly property color dominantColour: quantizer.colors[0] ?? "black"
    readonly property real luminance: {
        const colours = Array.from(quantizer.colors);
        return colours.reduce((sum, c) => sum + Math.sqrt(0.299 * c.r ** 2 + 0.587 * c.g ** 2 + 0.114 * c.b ** 2), 0) / (colours.length || 1);
    }

    function requestUpdate(): void {
        if (sourceItem) {
            if (sourceItem.width <= 0 || sourceItem.height <= 0 || !sourceItem.visible)
                return;
            sourceItem.grabToImage(result => {
                const path = `${Quickshell.env("XDG_RUNTIME_DIR")}/caelestia-grab-${Math.random().toString(36).slice(2)}.png`;
                if (!result.saveToFile(path))
                    return;
                quantizer.grab = path;
                quantizer.source = Qt.url(`file://${path}`);
            }, Qt.size(rescaleSize, rescaleSize));
        } else {
            quantizer.source = source ? Qt.url(source.startsWith("/") ? `file://${encodeURI(source)}` : source) : "";
        }
    }

    onSourceChanged: requestUpdate()
    onSourceItemChanged: requestUpdate()

    ColorQuantizer {
        id: quantizer

        property string grab

        depth: 3
        rescaleSize: root.rescaleSize
        onColorsChanged: {
            if (grab)
                Quickshell.execDetached(["rm", "-f", "--", grab]);
            grab = "";
        }
    }
}
