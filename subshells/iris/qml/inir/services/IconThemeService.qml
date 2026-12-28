pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import inir.services
import inir.modules.common

// Icon-name resolution for the frame's own pieces, and upstream's theme API.
// The system icon theme is Ryoku's: read and set through `ryoku-hub desktop`.
// The dock's own theme is only looked up here and writes nothing outside Config.
Singleton {
    id: root

    function _log(...args): void {
        if (Quickshell.env("QS_DEBUG") === "1") console.log(...args);
    }

    property var availableThemes: []
    property string currentTheme: ""
    property string dockTheme: Config.options?.appearance?.dockIconTheme ?? ""

    function ensureInitialized(): void {
        if (!listThemes.running) listThemes.running = true
        if (!readTheme.running) readTheme.running = true
    }

    function setTheme(themeName) {
        const theme = String(themeName ?? "").trim()
        if (theme.length === 0)
            return
        root.currentTheme = theme
        writeTheme.command = ["ryoku-hub", "desktop", "icon-theme", "set", theme]
        writeTheme.running = true
    }

    function setDockTheme(themeName: string): void {
        Config.setNestedValue("appearance.dockIconTheme", themeName ?? "")
        root.dockTheme = Qt.binding(() => Config.options?.appearance?.dockIconTheme ?? "")
    }

    Process {
        id: listThemes
        command: ["ryoku-hub", "desktop", "icons"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.availableThemes = Array.from(JSON.parse(text) ?? []).map(theme => String(theme.code)) } catch (e) {}
            }
        }
    }
    Process {
        id: readTheme
        command: ["ryoku-hub", "desktop", "icon-theme"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.currentTheme = String(JSON.parse(text).theme ?? "") } catch (e) {}
            }
        }
    }
    // A refused theme is read back, so the picker shows what is really set.
    Process {
        id: writeTheme
        onExited: (code) => { if (code !== 0) readTheme.running = true }
    }

    // Smart icon resolution: preserve app-provided identity whenever possible.
    // Only repair the duplicated Electron resources path that is known-broken.
    function smartIconName(icon, appId) {
        if (!icon) {
            const guessed = AppSearch.lookupDesktopEntry(appId)?.icon ?? AppSearch.guessIcon(appId);
            return guessed || appId || "application-x-executable";
        }

        if (icon.startsWith("/") || icon.startsWith("file://")) {
            const path = icon.startsWith("file://") ? icon.substring(7) : icon;

            if (path.indexOf("/resources/app/resources/") !== -1) {
                return path.replace("/resources/app/resources/", "/resources/");
            }
        }

        return icon;
    }

    // Get all candidate paths for dock icon
    function dockIconCandidates(iconName: string): list<string> {
        if (!iconName || !root.dockTheme) return []
        
        // If iconName is already an absolute path, return it as-is (no candidates needed)
        if (iconName.startsWith("/") || iconName.startsWith("file://")) {
            return []
        }
        
        // Once the theme is indexed, the answer is the one file that exists (or none, and
        // the caller falls back to the system theme). Probing guessed paths through Image
        // loads logged a "Cannot open" for every miss, on every delegate recycle.
        if (root._dockIndexTheme === root.dockTheme) {
            const hit = root._dockIndex[iconName]
            return hit ? [`file://${hit}`] : []
        }

        return root._dockDirs(root.dockTheme).map(d => `file://${d}/${iconName}${d.includes("/scalable") ? ".svg" : ".png"}`)
    }

    // Where icon themes live, the person's own first.
    readonly property var iconRoots: {
        const home = Quickshell.env("HOME")
        const own = Quickshell.env("XDG_DATA_HOME") || `${home}/.local/share`
        const shared = (Quickshell.env("XDG_DATA_DIRS") || "/usr/local/share").split(":").concat("/usr/share")
        const roots = [`${own}/icons`, `${home}/.icons`].concat(shared.filter(Boolean).map(dir => `${dir.replace(/\/+$/, "")}/icons`))
        return Array.from(new Set(roots))
    }

    // Where a dock theme keeps app icons, in the order they win.
    function _dockDirs(theme: string): list<string> {
        return ["apps/scalable", "scalable/apps", "apps/256x256", "256x256/apps"].reduce((dirs, sub) =>
            dirs.concat(root.iconRoots.map(icons => `${icons}/${theme}/${sub}`)), [])
    }

    property var _dockIndex: ({})
    property string _dockIndexTheme: ""
    onDockThemeChanged: {
        dockIndexProc.running = false
        if (!root.dockTheme)
            return
        dockIndexProc.theme = root.dockTheme
        dockIndexProc.command = ["find", "-L", ...root._dockDirs(root.dockTheme), "-maxdepth", "1",
            "-type", "f", "(", "-name", "*.svg", "-o", "-name", "*.png", ")", "-printf", "%h/%f\n"]
        dockIndexProc.running = true
    }

    Process {
        id: dockIndexProc
        property string theme: ""
        stdout: StdioCollector {
            onStreamFinished: {
                const index = {}
                const dirs = root._dockDirs(dockIndexProc.theme)
                const rank = path => dirs.indexOf(path.substring(0, path.lastIndexOf("/")))
                for (const path of text.split("\n")) {
                    if (!path)
                        continue
                    const file = path.substring(path.lastIndexOf("/") + 1)
                    const ext = file.endsWith(".svg") ? ".svg" : ".png"
                    // Same order as the guesses: svg dirs come first, then the 256 px pngs.
                    if ((ext === ".svg") !== path.includes("/scalable/"))
                        continue
                    const name = file.slice(0, -4)
                    if (!(name in index) || rank(path) < rank(index[name]))
                        index[name] = path
                }
                root._dockIndex = index
                root._dockIndexTheme = dockIndexProc.theme
            }
        }
    }
}
