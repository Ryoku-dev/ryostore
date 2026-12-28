// The host of settings_walk.py: session.qml, and a way to read the rows Settings has made.
import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons as Platform

ShellRoot {
    id: host
    property var reader: null
    Component.onCompleted: {
        Platform.Wm._apply(JSON.parse(Quickshell.env("CATALOGUE_WM_SNAPSHOT")))
        const root = "file://" + Quickshell.env("CATALOGUE_ITEM_ROOT") + "/qml/"
        const scene = Qt.createComponent(root + "Scene.qml")
        if (scene.status !== Component.Ready) console.error("failed to load: " + scene.errorString())
        else scene.createObject(host, { modelData: Quickshell.screens[0] })
    }
    IpcHandler {
        target: "walk"
        function page(): var {
            if (!host.reader) host.reader = Qt.createQmlObject('import QtQuick; import inir.modules.common.widgets; QtObject {
                function entries() { return SettingsSearchRegistry.entries } }', host)
            for (const entry of host.reader.entries()) {
                let item = entry.control
                if (!item || !item.visible) continue
                while (item.parent && item.settingsPageIndex === undefined) item = item.parent
                if (item.visible) return item
            }
            return null
        }
        // Material's pages hide their tasks behind tabs: their names, and a way to one.
        function tasks(): string {
            return JSON.stringify(Array.from(page()?.settingsTaskNavigator?.options ?? [], option => String(option.value)))
        }
        function task(value: string): void { page()?.settingsTaskNavigator?.selected(value) }
        // Every row and label under the page of the first row Settings registered that is on screen.
        function read(): string {
            const out = []
            const walk = node => {
                for (const kid of node.children ?? []) {
                    if (!kid.visible) continue
                    // A card given over to a link still names the option it stands for.
                    const setting = kid.ryokuForced ? "" : typeof kid.setting === "string" ? kid.setting : Array.isArray(kid.setting) ? kid.setting.join(" ") : ""
                    const text = typeof kid.text === "string" ? kid.text : typeof kid.label === "string" ? kid.label : typeof kid.title === "string" ? kid.title : ""
                    if (setting || text) out.push([setting, text.slice(0, 120)])
                    walk(kid)
                }
            }
            const shown = page()
            if (shown) walk(shown)
            return JSON.stringify(out)
        }
    }
}
