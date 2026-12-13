import QtQuick
import Quickshell
import nomarchy
import "../../../plugins/menu" as MenuPlugin

Scope {
    id: root
    readonly property bool shown: menu.item?.opened ?? false
    property string pendingMonitor: ""
    property bool pendingOpen: false
    function show(mon) {
        pendingMonitor = String(mon ?? "")
        pendingOpen = true
        openReady()
    }
    function openReady() {
        if (!menu.item || !pendingOpen) return
        menu.item.screenName = pendingMonitor
        menu.item.open(JSON.stringify({menu: Runtime.menuRequest}))
        Runtime.menuRequest = "root"
        pendingOpen = false
    }
    function hide() { pendingOpen = false; if (menu.item) menu.item.close() }
    function toggle(mon) { shown || pendingOpen ? hide() : show(mon) }
    function stateDump() {
        return {open: shown, query: menu.item?.filterText ?? "", menu: menu.item?.activeMenu ?? "",
            resultCount: menu.item?.resultCount ?? 0}
    }
    Component.onCompleted: Runtime.acquire("launcher")
    Component.onDestruction: Runtime.release("launcher")
    Loader {
        id: menu
        active: Runtime.settingsReady && !!Runtime.appLibrary
        sourceComponent: MenuPlugin.Menu {
            shell: QtObject {
                readonly property var appLibrary: Runtime.appLibrary
                function summon(id, payload) { return Runtime.host ? Runtime.host.summon(id, payload) : false }
            }
        }
        onLoaded: root.openReady()
    }
}
