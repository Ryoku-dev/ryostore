pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../../config"

// The plugin's CUtils in QML.
Singleton {
    id: root

    // The upstream release this port is taken from.
    readonly property string version: "2.6.0"
    property string qtVersion

    // QML cannot ask Qt its version; the library's file name ends in it.
    Process {
        running: true
        command: ["readlink", "-f", "/usr/lib/libQt6Core.so.6"]
        stdout: StdioCollector {
            onStreamFinished: root.qtVersion = text.trim().split(".so.")[1] ?? ""
        }
    }

    // Ryoku ships no caelestia CLI or library; upstream's About page shows these.
    property string quickshellVersion
    Process {
        running: true
        command: ["quickshell", "--version"]
        stdout: StdioCollector {
            onStreamFinished: root.quickshellVersion = text.trim().split(" ")[1] ?? ""
        }
    }

    // The enum behind each property upstream asks a name for.
    readonly property var enums: ({
            backend: LyricsBackend.Enum,
            wallpaperTransition: WallpaperTransition.Enum
        })

    function clamp(value: real, min: real, max: real): real {
        if (!(value > min))
            return min;
        return value > max ? max : value;
    }

    function dependency(value): void {}

    function enumToString(target: QtObject, property: string, value: var): string {
        if (!target || !enums[property])
            return "";
        return Qt.enumValueToString(enums[property], value ?? target[property]);
    }

    function toLocalFile(url: url): string {
        return decodeURIComponent(url.toString().replace(/^file:\/\//, ""));
    }

    function matchesGlob(text: string, pattern: string, caseSensitive = true): bool {
        const source = pattern.replace(/[.+^${}()|[\]\\]/g, "\\$&").replace(/\*/g, ".*").replace(/\?/g, ".");
        return new RegExp(`^${source}$`, caseSensitive ? "" : "i").test(text);
    }

    // A notification body as one elided line of rich text. The body is a stranger's text: markup and markdown
    // marks are dropped and the rest is escaped, so it can show no tag and fetch no picture, as upstream's does.
    // Rows call this from bindings, so it must not read a property of the shared metrics: they would all follow it.
    function elideMarkdown(markdown: string, font: font, width: real): string {
        metrics.font = font;
        const entities = { "&lt;": "<", "&gt;": ">", "&quot;": '"', "&apos;": "'", "&amp;": "&" };
        const line = markdown.replace(/<(br|\/p)\b[^<>]*>/gi, " ").replace(/<\/?(a|b|i|u|s|p|em|img|span|font|strong|code|tt|sub|sup)\b[^<>]*>/gi, "").replace(/!?\[([^\]]*)\]\([^)]*\)/g, "$1").replace(/(\*\*|__|~~|`)/g, "").replace(/^[ \t]*(#{1,6}|>|[-*+])[ \t]+/gm, "").replace(/&(lt|gt|quot|apos|amp);/g, entity => entities[entity]).replace(/\s+/g, " ").trim();
        return metrics.elidedText(line, Qt.ElideRight, width).replace(/&/g, "&amp;").replace(/</g, "&lt;");
    }

    FontMetrics {
        id: metrics
    }

    function copyFile(source: url, target: url, overwrite = true): bool {
        const reader = fileView.createObject(root, {
            path: toLocalFile(source)
        });
        const data = reader.data();
        reader.destroy();
        if (!data?.byteLength)
            return false;
        const writer = fileView.createObject(root, {
            path: toLocalFile(target)
        });
        const write = overwrite || !writer.data()?.byteLength;
        if (write)
            writer.setData(data);
        writer.destroy();
        return write;
    }

    function deleteFile(path: url): bool {
        Quickshell.execDetached(["rm", "-f", "--", toLocalFile(path)]);
        return true;
    }

    // The rect form exists for upstream's area picker, which Ryoku does not use.
    function saveItem(target: Item, path: url, onSaved: var, onFailed: var): void {
        const file = toLocalFile(path);
        target.grabToImage(result => {
            if (result.saveToFile(file))
                onSaved?.(file);
            else
                onFailed?.(file);
        });
    }

    function findChildren(item: Item, name: string): list<Item> {
        return matching(item, child => child.objectName === name);
    }

    function findChild(item: Item, name: string): Item {
        return findChildren(item, name)[0] ?? null;
    }

    function findChildrenMatching(item: Item, pattern: string): list<Item> {
        const re = new RegExp(pattern);
        return matching(item, child => re.test(child.objectName));
    }

    function matching(item: Item, test: var): var {
        const out = [];
        const walk = node => {
            for (const child of node?.children ?? []) {
                if (test(child))
                    out.push(child);
                walk(child);
            }
        };
        walk(item);
        return out;
    }

    Component {
        id: fileView

        FileView {
            blockLoading: true
            blockWrites: true
            printErrors: false
        }
    }
}
