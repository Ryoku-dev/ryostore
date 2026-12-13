pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common

// Ryoku seam for iNiR 3's plugin host. Ryoku installs Shima as one store subshell with iNiR's iris family bundled at
// modules/iris, so the host knows exactly one plugin: that family, read from its own plugin.json in the item. Hub
// components and Designs are separate Ryoku store items, never folders linked into the shell, so the family is the
// only manifest and no desktop entries are written. The API is upstream's (services/Plugins.qml at iNiR 3.1.1): the
// base asks here for a family's parts, flags and settings and never names its files.
Singleton {
    id: root

    readonly property string family: "iris"
    property var manifests: ({})
    readonly property bool ready: Object.keys(root.manifests).length > 0
    readonly property var families: Object.keys(root.manifests).filter(id => root.manifests[id].kind === "family").sort()
    readonly property var components: []
    readonly property string active: root.family
    readonly property string settingsFamily: root.family

    function wornWith(id: string, family: string): bool {
        const families = root.manifests[id]?.families
        return !Array.isArray(families) || families.length === 0 || families.includes(family)
    }
    function has(id: string): bool { return !!root.manifests[id] }
    // The file a plugin draws a part with, or "" when it has none (the base keeps its own). Resolved beside this
    // file so the part keeps the scheme the shell's own files load with.
    function part(id: string, name: string): string {
        const manifest = root.manifests[id]
        const file = String(manifest?.parts?.[name] ?? "")
        return file.length > 0 ? Qt.resolvedUrl(`../${manifest.provides}/${file}`).toString() : ""
    }
    // A file of the base for a plugin to load by URL. iNiR's base paths are mapped onto where the item vendors them
    // (data/upstream/integration.json rules); a base file the item does not carry resolves to "" so its loader stays
    // empty instead of failing.
    readonly property var _baseMap: [
        ["modules/shared/background/", "modules/background/"],
        ["modules/shared/overlay/", "modules/ii/overlay/"],
        ["modules/shared/cheatsheet/", "modules/cheatsheet/"],
        ["modules/shared/closeConfirm/", "modules/closeConfirm/"],
        ["modules/shared/mediaControls/", "modules/mediaControls/"],
        ["modules/shared/regionSelector/", "modules/regionSelector/"]
    ]
    readonly property var _carried: [
        "modules/background/Backdrop.qml",
        "modules/ii/overlay/Overlay.qml",
        "modules/cheatsheet/Cheatsheet.qml"
    ]
    function baseUrl(file: string): string {
        let mapped = String(file)
        for (const [from, to] of root._baseMap) {
            if (mapped.startsWith(from)) {
                mapped = to + mapped.slice(from.length)
                break
            }
        }
        if (mapped.startsWith("modules/shared/") && !root._carried.includes(mapped)) return ""
        return Qt.resolvedUrl(`../${mapped}`).toString()
    }
    function flag(id: string, name: string): bool { return Boolean(root.manifests[id]?.flags?.[name]) }
    function setting(id: string, slot: string, otherwise: var): var {
        const spec = root.manifests[id]?.settings?.[slot]
        if (!spec?.key) return otherwise
        if (spec.when && !Config.getNestedValue(String(spec.when), false)) return spec.fallback ?? otherwise
        const value = Config.getNestedValue(String(spec.key), undefined)
        return value === undefined || value === null || value === "" ? (spec.fallback ?? otherwise) : value
    }
    function settingKey(id: string, slot: string): string { return String(root.manifests[id]?.settings?.[slot]?.key ?? "") }
    function loginScreen(id: string): string { return String(root.manifests[id]?.loginScreen?.look ?? "") }
    readonly property var loginScreens: Object.keys(root.manifests).map(id => root.loginScreen(id)).filter(look => look.length > 0)
    readonly property var loginReads: Object.keys(root.manifests).sort().reduce((all, id) => all.concat(Array.from(root.manifests[id].loginScreen?.reads ?? [])), [])
    readonly property var devDestinations: Object.keys(root.manifests).sort().reduce((all, id) => all.concat(
        Array.from(root.manifests[id].devDestinations ?? []).map(entry => Object.assign({ family: id, view: "", safe: true }, entry))), [])
    function panels(id: string): var { return Array.from(root.manifests[id]?.enabledPanels ?? []) }
    // A file of a plugin on disk, for what is copied rather than loaded (a template).
    function path(id: string, file: string): string {
        const manifest = root.manifests[id]
        if (!manifest || file.length === 0) return ""
        const url = Qt.resolvedUrl(`../${manifest.provides}/${file}`).toString()
        return url.startsWith("file://") ? decodeURIComponent(url.slice(7)) : url
    }

    // The family's manifest ships inside the item; it is read once, synchronously, so Config and the first panels see
    // the parts at once. Nothing on the system is read.
    FileView {
        id: manifest
        path: {
            const url = Qt.resolvedUrl(`../modules/${root.family}/plugin.json`).toString()
            return url.startsWith("file://") ? decodeURIComponent(url.slice(7)) : url
        }
        blockLoading: true
        printErrors: true
        onLoaded: {
            try {
                const data = JSON.parse(manifest.text())
                if (data?.id === root.family && typeof data.kind === "string") {
                    const next = {}
                    next[root.family] = Object.assign({ provides: `modules/${root.family}`, parts: {}, flags: {} }, data)
                    root.manifests = next
                }
            } catch (e) {
                console.warn(`[Plugins] modules/${root.family}/plugin.json: ${e}`)
            }
        }
    }
}
