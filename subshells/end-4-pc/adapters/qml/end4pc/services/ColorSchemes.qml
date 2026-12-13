pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import ".."
import "../modules/common"
import "../modules/common/functions"
import shell.services as Ryoku

// Upstream's named schemes, with Ryoku's palette as the colour writer. The
// shipped schemes (data/end4pc/schemes) are "builtin"; schemes the user adds
// (Add scheme, or files dropped in the schemes folder) are "user" and live in
// the item's own config folder, as upstream's do. Choosing a scheme, an accent
// or light/dark runs scripts/colors/switchwall.sh like upstream, whose Ryoku
// stand-in records the choice in the item's settings and hands the palette to
// Ryoku: a shipped scheme with its default accents is the item's store preset
// (`ryoku-shell shells apply end-4-pc end-4-pc-<id>[-light]`); a user scheme or
// other accents become Ryoku colour schemes end-4-pc-<id>-custom[-light] in
// Ryoku's scheme library, applied with `ryoku-shell theme`. "Material" is
// upstream's wallpaper palette: Ryoku's Wallpaper scheme. The scheme in use is read back
// from Ryoku's applied theme, so a change made in Hub > Style shows here too.
Singleton {
    id: root

    readonly property string scriptPath: FileUtils.trimFileProtocol(`${Directories.scriptPath}/colors/named_scheme.py`)
    readonly property url builtinFolder: Qt.resolvedUrl("../../../data/end4pc/schemes/")
    readonly property string builtinDir: FileUtils.trimFileProtocol(root.builtinFolder.toString()).replace(/\/+$/, "")
    readonly property string userDir: FileUtils.trimFileProtocol(`${Directories.shellConfig}/schemes`)
    readonly property string templatePath: `${root.builtinDir}/_template.json`
    property var schemes: ({})
    readonly property var schemeIds: Object.keys(root.schemes).sort()

    // Ryoku's applied theme, end-4-pc-<id>[-custom][-light] when it is one of
    // this item's schemes; "" (Material) otherwise.
    readonly property string appliedTheme: String(Ryoku.Config.value("theme.theme") ?? "")
    readonly property string current: {
        const match = /^end-4-pc-(.+?)(-custom)?(-light)?$/.exec(root.appliedTheme)
        return match && match[1] in root.schemes ? match[1] : ""
    }
    readonly property var currentData: root.schemes[root.current] ?? null

    function schemeOptions() {
        const options = [{ displayName: "Material", value: "" }]
        for (const id of root.schemeIds)
            options.push({ displayName: root.schemes[id].name, value: id })
        return options
    }

    function materialPreview() {
        const colors = Appearance.colors
        return [
            { value: "primary", color: colors.colPrimary, displayName: "Primary" },
            { value: "secondary", color: colors.colSecondary, displayName: "Secondary" },
            { value: "tertiary", color: colors.colTertiary, displayName: "Tertiary" },
            { value: "primaryContainer", color: colors.colPrimaryContainer, displayName: "Primary container" },
            { value: "secondaryContainer", color: colors.colSecondaryContainer, displayName: "Secondary container" },
            { value: "tertiaryContainer", color: colors.colTertiaryContainer, displayName: "Tertiary container" },
            { value: "error", color: colors.colError, displayName: "Error" }
        ]
    }

    function accentOptions() {
        const data = root.currentData
        if (!data) return root.materialPreview()
        const accents = data.accents[Appearance.m3colors.darkmode ? "dark" : "light"]
        return Object.keys(accents).map(name => ({
            value: name,
            color: accents[name],
            displayName: name.charAt(0).toUpperCase() + name.slice(1)
        }))
    }

    function currentAccent(slot) {
        const data = root.currentData
        if (!data) return slot === "primary" ? "primary" : "secondary"
        const chosen = Config.options.appearance.palette[slot === "primary" ? "namedSchemePrimary" : "namedSchemeSecondary"]
        const accents = data.accents[Appearance.m3colors.darkmode ? "dark" : "light"]
        return chosen in accents ? chosen : data.defaults[slot]
    }

    property var pendingArgs: []

    function run(args, closeSettings = true) {
        const shouldClose = closeSettings && Config.options.settings.style !== "dashboard"
        root.pendingArgs = args
        if (shouldClose) GlobalStates.settingsOpen = false
        applyTimer.interval = shouldClose ? 800 : 100
        applyTimer.restart()
    }

    Timer {
        id: applyTimer
        interval: 800
        onTriggered: Quickshell.execDetached(["bash", FileUtils.trimFileProtocol(Directories.wallpaperSwitchScriptPath), "--noswitch", ...root.pendingArgs])
    }

    function setScheme(id, closeSettings = true) {
        if (id !== "" && !(id in root.schemes)) return
        root.run(["--scheme-name", id === "" ? "clear" : id], closeSettings)
    }

    function setAccent(slot, name, closeSettings = true) {
        if (root.current === "") return
        root.run(["--scheme-name", root.current, slot === "primary" ? "--scheme-primary" : "--scheme-secondary", name], closeSettings)
    }

    function reload() {
        root.schemes = ({})
        for (const model of [builtinFiles, userFiles]) {
            const folder = model.folder
            model.folder = ""
            model.folder = folder
        }
    }

    function openFolder() {
        GlobalStates.settingsOpen = false
        Quickshell.execDetached(["bash", "-c",
            `mkdir -p "${root.userDir}" && cp -n "${root.templatePath}" "${root.userDir}/_template.json"; xdg-open "${root.userDir}"`])
    }

    function addScheme() {
        GlobalStates.settingsOpen = false
        pickTimer.restart()
    }

    Timer {
        id: pickTimer
        interval: 500
        onTriggered: {
            pickProc.running = false
            pickProc.running = true
        }
    }

    // Upstream asks kdialog for the file; zenity is the picker where KDE's is
    // not installed.
    Process {
        id: pickProc
        command: ["bash", "-c",
            'if command -v kdialog >/dev/null 2>&1; then kdialog --getopenfilename "$HOME" application/json; else zenity --file-selection --filename="$HOME/" --file-filter="JSON | *.json"; fi']
        stdout: StdioCollector { id: pickOutput }
        onExited: code => {
            const path = pickOutput.text.trim()
            if (code !== 0 || path === "") return
            importProc.command = ["python3", root.scriptPath, "--import-file", path]
            importProc.running = true
        }
    }

    Process {
        id: importProc
        stdout: StdioCollector { id: importOutput }
        stderr: StdioCollector { id: importError }
        onExited: code => {
            if (code === 0) {
                root.reload()
                Quickshell.execDetached(["notify-send", Translation.tr("Color scheme added"), importOutput.text.trim(), "-a", "Shell"])
            } else {
                Quickshell.execDetached(["notify-send", Translation.tr("Invalid color scheme"), importError.text.trim(), "-a", "Shell", "-u", "critical"])
            }
        }
    }

    // Same checks as upstream's scheme validator, minus the hex details (the
    // import script checks those before a file reaches the folder).
    function validScheme(data) {
        if (!data || typeof data.name !== "string" || typeof data.defaults !== "object" || data.defaults === null)
            return false
        for (const mode of ["dark", "light"]) {
            const block = data[mode]
            if (!block || typeof block.accents !== "object" || block.accents === null || Object.keys(block.accents).length === 0)
                return false
        }
        return true
    }

    // A user scheme with a shipped scheme's id replaces it, as upstream's
    // discovery reads the user folder after the shipped one.
    function storeScheme(id, source, text) {
        let data = null
        try {
            data = JSON.parse(text)
        } catch (e) {
            console.warn("[ColorSchemes] could not parse scheme", id, e)
            return
        }
        if (!root.validScheme(data)) return
        if (source === "builtin" && root.schemes[id]?.source === "user") return
        const next = Object.assign({}, root.schemes)
        next[id] = {
            name: data.name,
            source: source,
            defaults: data.defaults,
            accents: { dark: data.dark.accents, light: data.light.accents }
        }
        root.schemes = next
    }

    function dropScheme(id, source) {
        if (root.schemes[id]?.source !== source) return
        const next = Object.assign({}, root.schemes)
        delete next[id]
        root.schemes = next
    }

    FolderListModel {
        id: builtinFiles
        folder: root.builtinFolder
        showDirs: false
        nameFilters: ["*.json"]
    }

    FolderListModel {
        id: userFiles
        folder: Qt.resolvedUrl(`file://${root.userDir}/`)
        showDirs: false
        nameFilters: ["*.json"]
    }

    Instantiator {
        model: builtinFiles
        delegate: FileView {
            id: builtinFile
            required property string fileName
            required property string filePath
            readonly property string schemeId: fileName.replace(/\.json$/, "")
            path: schemeId.startsWith("_") ? "" : filePath
            printErrors: false
            onLoaded: root.storeScheme(builtinFile.schemeId, "builtin", builtinFile.text())
            Component.onDestruction: root.dropScheme(builtinFile.schemeId, "builtin")
        }
    }

    Instantiator {
        model: userFiles
        delegate: FileView {
            id: userFile
            required property string fileName
            required property string filePath
            readonly property string schemeId: fileName.replace(/\.json$/, "")
            path: schemeId.startsWith("_") ? "" : filePath
            printErrors: false
            watchChanges: true
            onFileChanged: userFile.reload()
            onLoaded: root.storeScheme(userFile.schemeId, "user", userFile.text())
            Component.onDestruction: root.dropScheme(userFile.schemeId, "user")
        }
    }
}
