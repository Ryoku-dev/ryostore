pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common
import inir.services

// Publish one complete app-role generation before asking the palette generator
// to consume it. Manual presets retain their own palette.
Item {
    id: root
    visible: false

    readonly property string path: `${Directories.stateUserPath}/generated/iris-surface.json`
    readonly property bool active: ThemeService.panelFamily === "iris" && ThemeService.isAutoTheme
    readonly property bool wanted: root.active && ThemeService.familyAppsSurface
    readonly property bool accentWanted: root.active && IrisStyle.appsShareAccent
    readonly property string seed: root.wanted ? root.hex(IrisStyle.appsSurface) : ""
    readonly property string accent: root.accentWanted ? root.hex(IrisStyle.appsAccent) : ""
    readonly property var roles: root.wanted ? (IrisStyle.washi?.apps ?? ({})) : ({})
    readonly property string mode: IrisStyle.scheme === "dark" ? "dark" : "light"
    readonly property string key: Qt.md5(JSON.stringify({ seed: root.seed, accent: root.accent, roles: root.roles, mode: root.mode }))
    // A cached/fallback solve can dress the shell, but cannot publish stale app
    // roles while the current wallpaper or appearance is still being solved.
    readonly property bool ready: (!root.wanted && !root.accentWanted)
        || (IrisStyle.appsSurfaceReady && IrisWashi.data?.request === IrisWashi.requestJson)
    property string applied: ""
    property string saving: ""
    property bool loaded: false

    function hex(c: color): string {
        const part = v => ("0" + Math.round(v * 255).toString(16)).slice(-2)
        return "#" + part(c.r) + part(c.g) + part(c.b)
    }

    Timer {
        id: settle
        interval: 350
        onTriggered: root.push()
    }

    function push(): void {
        if (!root.active || !root.loaded || !root.ready || root.key === root.applied || root.saving.length > 0) return
        root.saving = root.key
        surfaceFile.setText(JSON.stringify({ generation: root.saving, mode: root.mode, seed: root.seed, accent: root.accent, roles: root.roles }))
    }

    onKeyChanged: if (root.loaded) settle.restart()
    onReadyChanged: if (root.loaded && root.ready) settle.restart()
    onActiveChanged: if (root.active) settle.restart()

    Binding { target: ThemeService; property: "familyMode"; value: root.active ? IrisTone.mode : "" }
    Binding { target: ThemeService; property: "appsSurfaceSeed"; value: root.active && root.ready ? root.seed : root.active ? "pending" : "" }
    Binding { target: ThemeService; property: "appsRoleGeneration"; value: root.active ? (root.ready ? root.key : "pending") : "" }

    FileView {
        id: surfaceFile
        path: root.path
        atomicWrites: true
        printErrors: false
        onLoaded: {
            try {
                const saved = JSON.parse(text())
                root.applied = String(saved.generation ?? "")
            } catch (e) { root.applied = "" }
            root.loaded = true
            if (root.key !== root.applied) settle.restart()
            else if (root.active && root.ready) ThemeService.regenerateAutoTheme()
        }
        onLoadFailed: {
            root.applied = ""
            root.loaded = true
            settle.restart()
        }
        onSaved: {
            root.applied = root.saving
            root.saving = ""
            if (root.active && root.ready && root.key === root.applied) ThemeService.regenerateAutoTheme()
            else if (root.key !== root.applied) settle.restart()
        }
        onSaveFailed: error => {
            root.saving = ""
            console.warn("[IrisAppsSync] Could not publish app roles:", error)
        }
    }
}
