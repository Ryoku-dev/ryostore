pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// The last things copied, text and pictures, for the launcher's page
// (Settings → Launcher). Off until you turn it on. They are kept in the
// shell's memory only, never on disk, so they go when it stops; what a
// password manager marks as secret is not taken at all (copied.sh).
Singleton {
    id: root

    readonly property bool on: Settings.o.clipKeep
    readonly property string script: String(Qt.resolvedUrl("copied.sh")).replace("file://", "")
    // wl-clipboard is not installed.
    property bool missing: false
    // [{ id, image, data, text, at, bytes }], newest first
    property var list: []
    property int serial: 0
    readonly property int most: 40
    readonly property int mostPictures: 6

    readonly property var items: !root.on ? [] : root.list.map(c => {
        const seen = !Privacy.on;
        const picture = c.image && seen ? "data:image/png;base64," + c.data : "";
        return {
            kind: "copy",
            id: "copy:" + c.id,
            title: !seen ? I18n.t("contentHidden") : c.image ? I18n.t("clipPicture") : c.text.slice(0, 2000).trim().replace(/\s+/g, " ").slice(0, 160),
            sub: root.clock(c.at) + " · " + root.size(c.bytes),
            about: seen && !c.image && (c.text.trim().includes("\n") || c.text.trim().length > 60) ? c.text.trim().slice(0, 420) : "",
            icon: picture,
            wide: picture,
            glyph: c.image ? "image" : "copy",
            words: [],
            serial: c.id
        };
    })

    function clock(at) {
        return I18n.time(new Date(at), false);
    }
    function size(bytes) {
        return bytes < 1000 ? bytes + " B" : bytes < 1e6 ? Math.round(bytes / 1000) + " kB" : (bytes / 1e6).toFixed(1) + " MB";
    }
    function hear(line) {
        const cut = line.indexOf(" "), kind = line.slice(0, cut), data = line.slice(cut + 1);
        if (line === "missing") {
            root.missing = true;
            return;
        }
        if (!["text", "image"].includes(kind) || data === "")
            return;
        const image = kind === "image", text = image ? "" : root.decode(data);
        if (!image && text.trim() === "")
            return;
        // The same thing again only moves to the front.
        const next = [{
                id: ++root.serial,
                image: image,
                data: image ? data : "",
                text: text,
                at: Date.now(),
                bytes: Math.floor(data.length * 3 / 4)
            }].concat(root.list.filter(c => c.image !== image || (image ? c.data !== data : c.text !== text)));
        let pictures = 0;
        root.list = next.filter(c => !c.image || ++pictures <= root.mostPictures).slice(0, root.most);
    }
    // Base64 of UTF-8.
    function decode(data) {
        const bytes = root.raw(data);
        let out = "", i = 0;
        while (i < bytes.length) {
            const b = bytes[i++];
            let n = b < 0x80 ? 0 : b >= 0xf0 ? 3 : b >= 0xe0 ? 2 : b >= 0xc0 ? 1 : -1;
            if (n < 0)
                continue;
            let c = n === 0 ? b : b & (0x3f >> n);
            while (n-- > 0 && i < bytes.length)
                c = (c << 6) | (bytes[i++] & 0x3f);
            out += String.fromCodePoint(Math.min(c, 0x10ffff));
        }
        return out;
    }
    function raw(data) {
        const abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
        const at = {}, out = [];
        for (let i = 0; i < 64; i++)
            at[abc[i]] = i;
        let hold = 0, bits = 0;
        for (let i = 0; i < data.length; i++) {
            const v = at[data[i]];
            if (v === undefined)
                continue;
            hold = ((hold << 6) | v) & 0xffffff;
            bits += 6;
            if (bits >= 8) {
                bits -= 8;
                out.push((hold >> bits) & 0xff);
            }
        }
        return out;
    }

    function take(item) {
        const c = root.list.find(c => c.id === item.serial);
        if (!c)
            return;
        if (!c.image) {
            Quickshell.clipboardText = c.text;
            return;
        }
        giver.data = c.data;
        giver.running = true;
    }
    function drop(item) {
        root.list = root.list.filter(c => c.id !== item.serial);
    }
    function clear() {
        root.list = [];
    }
    Connections {
        target: ShellState
        function onRetiredChanged() {
            root.clear();
        }
    }
    onOnChanged: {
        root.turned = Date.now();
        root.missing = false;
        again.stop();
        root.up = true;
        root.clear();
    }

    // A picture goes back through the pipe: too long for a command line.
    Process {
        id: giver
        property string data: ""
        command: ["sh", "-c", "head -n1 | base64 -d | wl-copy --type image/png"]
        stdinEnabled: true
        onStarted: giver.write(giver.data + "\n")
        onExited: giver.data = ""
    }
    // It ends with the shell; if it falls, once more after a while.
    property bool up: true
    property real turned: 0
    component Watcher: Process {
        id: watcher
        required property string kind
        command: ["sh", root.script, "watch", watcher.kind]
        running: root.on && root.up && !root.missing && !ShellState.retired
        stdout: SplitParser {
            onRead: line => root.hear(line)
        }
        onExited: {
            // Turned off, not fallen.
            if (!root.on)
                return;
            // Off and on again before the old ones had ended: at once.
            again.interval = Date.now() - root.turned < 2000 ? 200 : 15000;
            root.up = false;
            again.restart();
        }
    }
    Watcher {
        kind: "text"
    }
    Watcher {
        kind: "image"
    }
    Timer {
        id: again
        interval: 15000
        onTriggered: root.up = true
    }
}
