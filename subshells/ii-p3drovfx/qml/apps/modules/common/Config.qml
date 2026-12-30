pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import "."

/**
 * Read-only Config for standalone apps (qs -p apps/<app>.qml).
 *
 * The shell's Config is an 8.7k-line JsonAdapter that binds to dozens of services
 * and writes config.json back; an app importing it boots half the shell. This one
 * parses the shell's config.json once, keeps only the sections shared widgets read,
 * follows later edits, and never writes. App-owned settings go to their own file
 * under Directories.appsState, not here: the shell's adapter drops keys it does not know.
 */
Singleton {
    id: root

    // What the shared widgets and the generated Appearance read, as dotted paths:
    // whole sections, or single leaves of shell sections the tokens peek at (bar
    // sizes, dock height). Add a path when a reused widget needs it; anything else
    // stays out of the app's heap.
    readonly property var sections: [
        "appearance", "interactions", "language", "time", "apps", "appIcons.music", "appIcons.video", "appIcons.gallery", "musicApp", "userProfile",
        "googleDrive", // read-only: Home Cloud card shows the shell's last backup state
        "mediaDownloader.proxy", "mediaDownloader.rateLimit", "mediaDownloader.extraArgs", // read-only: ii Music reuses shell yt-dlp network settings
        "calendar", "calendarApp", "modes.enable", "modes.modes", "todo.provider", "cheatsheet.timetableTodayFirst", "cheatsheet.enableTimetable",
        "iiTools.calendar", // read-only: which phone calendars show, colors, write access
        "phone.contacts.favoriteIds", // read-only: who comes first in the Calendar's people strip
        "iiTools.vitals", "vitals",
        "clockApp", "notes", "policies.ai", "tablet.liveDraw", "weather.useUSCS",
        "bar.sizes", "bar.verbose", "bar.tooltips", "dock.height", "search.appearance", "background.widgets.gridStep",
        "contextMenu" // read-only: the Files app's right-click menus follow the shell's style and arrangement
    ]

    // Forward a config mutation to the running shell (which owns config.json) and
    // reflect it immediately in the local read-only snapshot until FileView reloads.
    function setShellOption(dottedPath: string, value): void {
        const path = String(dottedPath ?? "").trim();
        if (!path)
            return;
        const keys = path.split(".");
        let cursor = root.options;
        for (let i = 0; i < keys.length - 1; i++) {
            if (!cursor || typeof cursor[keys[i]] !== "object" || cursor[keys[i]] === null)
                cursor[keys[i]] = {};
            cursor = cursor[keys[i]];
        }
        cursor[keys[keys.length - 1]] = value;
        root.optionsChanged();
        // Ryoku: the running shell answers through `ryoku-shell ipc` (it has no `qs -c ii`).
        // When the shell has no calendar handler loaded, the value goes straight into the
        // item's settings.json, which the shell's Config watches.
        Quickshell.execDetached([
            "sh", "-c", 'ryoku-shell ipc call calendar setConfig "$2" "$3" >/dev/null 2>&1 || exec python3 -c "$4" "$1" "$2" "$3"',
            "sh", Directories.shellConfigPath, path, JSON.stringify(value), root.settingsWriter
        ]);
    }

    readonly property string settingsWriter: "import json, os, sys\n"
        + "f, keys, value = sys.argv[1], sys.argv[2].split('.'), json.loads(sys.argv[3])\n"
        + "try:\n    data = json.load(open(f))\nexcept (OSError, ValueError):\n    data = {}\n"
        + "node = data\n"
        + "for k in keys[:-1]:\n    if not isinstance(node.get(k), dict):\n        node[k] = {}\n    node = node[k]\n"
        + "node[keys[-1]] = value\n"
        + "os.makedirs(os.path.dirname(f), exist_ok=True)\n"
        + "open(f + '.tmp', 'w').write(json.dumps(data, indent=2))\nos.replace(f + '.tmp', f)\n"

    property var options: ({})
    property bool ready: false

    /** Themed icon the user chose for an app; "" when unset or missing from the theme (as in the shell's Config). */
    function appIconUrl(appId: string): string {
        const name = root.options?.appIcons?.[appId] ?? "";
        return name ? Quickshell.iconPath(name, true) : "";
    }

    // Kept so code written for the shell's Config still runs; nothing is written.
    property bool blockWrites: true
    property int readWriteDelay: 0

    function load(content: string): void {
        let parsed;
        try {
            parsed = JSON.parse(content);
        } catch (e) {
            if (!root.ready)
                console.warn("[apps Config] config.json unreadable, using defaults:", e);
            return; // the shell is mid-write: the next change event brings the full file
        }
        const picked = {};
        for (const path of root.sections) {
            const keys = path.split(".");
            let src = parsed;
            let dst = picked;
            for (let i = 0; i < keys.length - 1; i++) {
                src = src?.[keys[i]];
                if (dst[keys[i]] === undefined)
                    dst[keys[i]] = {};
                dst = dst[keys[i]];
            }
            const leaf = keys[keys.length - 1];
            dst[leaf] = src?.[leaf] ?? (keys.length === 1 ? {} : undefined);
        }
        if (picked.modes)
            picked.modes.modes = (picked.modes.modes ?? []).map(m => ({ id: m.id, name: m.name, icon: m.icon }));
        root.options = picked;
        root.ready = true;
    }

    FileView {
        id: configFile
        path: Directories.shellConfigPath // Ryoku: the item's settings.json
        watchChanges: true
        blockAllReads: true
        onFileChanged: reload()
        onLoaded: root.load(text())
    }

    // Parse before any binding asks for options: the singleton is built on first access.
    Component.onCompleted: root.load(configFile.text())
}
