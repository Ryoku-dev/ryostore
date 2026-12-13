pragma Singleton
import Ryoku.Ui.Singletons
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * cliphist bridge: keeps a warm in-memory snapshot of the clipboard history so
 * the clipboard surface opens instantly without shelling out on demand. A
 * wl-paste watcher fires on every clipboard change; after a short debounce
 * magick regenerates missing image previews (and prunes stale ones), then
 * `cliphist list` is re-read into `entries`. Thumbnails are written before
 * the list lands so image delegates never bind to a not-yet-existing file. A
 * change arriving while the pipeline runs sets `pending` and replays once the
 * list lands, so no clipboard event is ever silently dropped; the watcher
 * respawns through a cooldown timer if wl-paste dies.
 *
 * Entries are plain objects: { id, preview, isImage, meta, label, sizeLabel,
 * thumb } where meta is cliphist's raw binary descriptor ("245 KiB png
 * 1920x1080"), label/sizeLabel its display split ("png 1920×1080" / "245 KiB")
 * and thumb the absolute path of the cached preview png (empty for text).
 */
Singleton {
    id: root

    property var entries: []
    readonly property int count: entries.length
    property bool pending: false

    /**
     * False until one `cliphist list` succeeded, so the surface can tell a
     * genuinely empty history apart from a failed early-boot read (the list
     * collides with a `cliphist store` write lock right after login).
     */
    property bool loaded: false

    readonly property string thumbDir: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/cliphist-thumbs/"
    /**
     * Inline replacement for the previous helper script: enumerate cliphist's
     * own list, decode each image entry with `cliphist decode` and shrink it to
     * a cached preview png with magick (shipped in base), pruning thumbs whose
     * id has aged out of history. magick-less boxes fall back to writing the raw
     * decoded image so previews still render rather than going blank. The cache
     * dir arrives as a positional arg, never interpolated into the script text.
     */
    readonly property string thumbCmd:
        "d=\"${1%/}\"\n" +
        "[ -n \"$d\" ] || exit 0\n" +
        "mkdir -p \"$d\" 2>/dev/null || exit 0\n" +
        "command -v cliphist >/dev/null 2>&1 || exit 0\n" +
        "have=0; command -v magick >/dev/null 2>&1 && have=1\n" +
        "keep=$(mktemp 2>/dev/null) || exit 0\n" +
        "trap 'rm -f \"$keep\"' EXIT\n" +
        "cliphist list 2>/dev/null | while IFS=$(printf '\\t') read -r id rest; do\n" +
        "  case \"$id\" in ''|*[!0-9]*) continue ;; esac\n" +
        "  case \"$rest\" in *'binary data'*) ;; *) continue ;; esac\n" +
        "  case \"$rest\" in *png*|*jpg*|*jpeg*|*gif*|*bmp*|*webp*) ;; *) continue ;; esac\n" +
        "  printf '%s\\n' \"$id\" >> \"$keep\"\n" +
        "  out=\"$d/$id.png\"\n" +
        "  [ -s \"$out\" ] && continue\n" +
        "  if [ \"$have\" = 1 ]; then\n" +
        "    printf '%s' \"$id\" | cliphist decode 2>/dev/null | magick - -auto-orient -strip -thumbnail 256x256 \"png:$out\" 2>/dev/null || rm -f \"$out\"\n" +
        "  else\n" +
        "    printf '%s' \"$id\" | cliphist decode 2>/dev/null > \"$out\" 2>/dev/null || rm -f \"$out\"\n" +
        "    [ -s \"$out\" ] || rm -f \"$out\"\n" +
        "  fi\n" +
        "done\n" +
        "for f in \"$d\"/*.png; do\n" +
        "  [ -e \"$f\" ] || continue\n" +
        "  b=${f##*/}; id=${b%.png}\n" +
        "  grep -qxF \"$id\" \"$keep\" 2>/dev/null || rm -f \"$f\"\n" +
        "done\n"

    function refresh() {
        if (thumbProc.running || listProc.running || delProc.running || delQueue.length) {
            pending = true;
            return;
        }
        thumbProc.running = true;
    }

    function copy(entry) {
        if (!/^\d+$/.test(String(entry.id)))
            return;
        Spawn.run(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "_", String(entry.id)]);
    }

    function wipe() {
        entries = [];
        wipeProc.running = true;
    }

    /**
     * Deletes are queued through a tracked process and any refresh is held
     * until the queue drains: a fire-and-forget delete racing an in-flight
     * `cliphist list` used to resurrect the removed entry from the stale
     * snapshot. The local prune stays optimistic so the row vanishes
     * immediately.
     */
    property var delQueue: []

    function remove(entry) {
        var id = String(entry.id);
        if (!/^\d+$/.test(id))
            return;
        var kept = [];
        for (var i = 0; i < entries.length; i++)
            if (entries[i].id !== id)
                kept.push(entries[i]);
        entries = kept;
        delQueue.push(id);
        pumpDeletes();
    }

    function pumpDeletes() {
        if (delProc.running || !delQueue.length)
            return;
        var id = delQueue.shift();
        delProc.command = ["sh", "-c", "printf '%s' \"$1\" | cliphist delete", "_", id];
        delProc.running = true;
    }

    Process {
        id: delProc
        onExited: {
            if (root.delQueue.length)
                root.pumpDeletes();
            else
                root.refresh();
        }
    }

    // give up after five exits with no clipboard event so a broken wl-paste can't respawn forever
    property int watchExits: 0

    Process {
        id: watchProc
        command: ["wl-paste", "--watch", "echo", "x"]
        running: true
        stdout: SplitParser {
            onRead: {
                root.watchExits = 0;
                debounce.restart();
            }
        }
        onExited: {
            if (++root.watchExits <= 5)
                respawn.restart();
        }
    }

    Timer {
        id: respawn
        interval: 2000
        onTriggered: watchProc.running = true
    }

    Timer {
        id: debounce
        interval: 300
        onTriggered: root.refresh()
    }

    Process {
        id: wipeProc
        command: ["cliphist", "wipe"]
        onExited: root.refresh()
    }

    Process {
        id: thumbProc
        command: ["sh", "-c", root.thumbCmd, "ricelin", root.thumbDir]
        onExited: listProc.running = true
    }

    /**
     * A failed read (boot-time store lock, db hiccup) must not wipe the last
     * good snapshot; one quiet retry heals the race without looping.
     */
    Timer {
        id: listRetry
        interval: 2000
        onTriggered: root.refresh()
    }

    function applyList(text) {
        var lines = text.split("\n");
        var out = [];
        var metaRe = /^\[\[ binary data (.*) \]\]$/;
        var imgRe = /\b(png|jpg|jpeg|gif|bmp|webp)\b/;
        var splitRe = /^(\S+ \S+) (\w+) (\d+)x(\d+)$/;
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i];
            var tab = line.indexOf("\t");
            if (tab < 1)
                continue;
            var id = line.substring(0, tab);
            if (!/^\d+$/.test(id))
                continue;
            var preview = line.substring(tab + 1);
            var m = metaRe.exec(preview);
            var isImage = m !== null && imgRe.test(m[1]);
            var label = "";
            var sizeLabel = "";
            if (isImage) {
                var p = splitRe.exec(m[1]);
                label = p ? p[2] + " " + p[3] + "×" + p[4] : m[1];
                sizeLabel = p ? p[1] : "";
            }
            out.push({
                id: id,
                preview: preview,
                isImage: isImage,
                label: label,
                sizeLabel: sizeLabel,
                thumb: isImage ? root.thumbDir + id + ".png" : ""
            });
        }
        root.entries = out;
        root.loaded = true;
    }

    Process {
        id: listProc
        command: ["cliphist", "list"]
        stdout: StdioCollector { id: collected }
        onExited: {
            if (listProc.exitCode !== 0) {
                console.warn("cliphist list failed with exit code " + listProc.exitCode + ", retrying once");
                root.pending = false;
                listRetry.restart();
                return;
            }
            root.applyList(collected.text);
            if (root.pending) {
                root.pending = false;
                Qt.callLater(root.refresh);
            }
        }
    }

    Component.onCompleted: refresh()
}
