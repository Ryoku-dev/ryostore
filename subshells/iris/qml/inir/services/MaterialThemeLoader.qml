pragma Singleton
pragma ComponentBehavior: Bound

import inir.modules.common
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Retains terminal swatches for code/data displays. UI roles bind to the
 * canonical Theme in Appearance; a legacy generated file must not replace
 * those live bindings or the desktop's selected light/dark mode.
 */
Singleton {
    id: root
    property string filePath: Directories.generatedMaterialThemePath
    property bool ready: false
    property string committedContent: ""
    property string previewContent: ""
    function refresh(): void {
        root.applyColors(root.previewContent || root.committedContent)
    }

    function _log(...args): void {
        if (Quickshell.env("QS_DEBUG") === "1") console.log(...args);
    }

    function colorToHex(c: color): string {
        return "#" + ((1 << 24) | (Math.round(c.r * 255) << 16) | Math.round(c.g * 255) << 8 | Math.round(c.b * 255)).toString(16).slice(1)
    }

    function reapplyTheme(): void {
        themeFileView.reload()
    }

    function applyColors(fileContent): void {
        if (!fileContent || fileContent.trim().length === 0) {
            _log("[MaterialThemeLoader] keeping defaults — empty palette file")
            return
        }

        let json
        try {
            json = JSON.parse(fileContent)
        } catch (e) {
            _log("[MaterialThemeLoader] palette file unreadable:", e)
            return
        }

        if (!json || typeof json !== "object" || !json.background) {
            _log("[MaterialThemeLoader] invalid palette structure (no background key)")
            return
        }

        _log("[MaterialThemeLoader] Applying", Object.keys(json).length, "color keys")
        for (const key in json) {
            if (json.hasOwnProperty(key) && /^term\d+$/.test(key)) {
                if (Appearance.m3colors[key] === undefined)
                    continue
                Appearance.m3colors[key] = json[key]
            }
        }
    }

    FileView {
        id: themeFileView
        path: Qt.resolvedUrl(root.filePath)
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            root.committedContent = text()
            root.refresh()
            root.ready = true
        }
        onLoadFailed: root._log("[MaterialThemeLoader] palette file not present yet")
    }
    FileView {
        id: previewFileView
        path: (Quickshell.env("XDG_RUNTIME_DIR") || "/dev/null") + "/ryoku-wall-preview.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const content = text()
            try {
                const parsed = JSON.parse(content || "{}")
                root.previewContent = parsed && parsed.background ? content : ""
            } catch (e) {
                root.previewContent = ""
            }
            root.refresh()
        }
    }
}
