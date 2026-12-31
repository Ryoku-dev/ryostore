import QtQuick
import nomarchy
import "../../../plugins/menu" as MenuPlugin

MenuPlugin.Menu {
    id: settings
    surfaceNamespace: "nomarchy-settings"
    shell: QtObject {
        readonly property var appLibrary: null
        function summon(id, payload) { return Runtime.host ? Runtime.host.summon(id, payload) : false }
    }
    // The menu files load after the first open, which then shows the root: open the route again.
    property bool routed: false
    function route() {
        open(JSON.stringify({ menu: Runtime.settingsMenu }))
        routed = items[resolveRoute(Runtime.settingsMenu)] !== undefined
    }
    Component.onCompleted: route()
    onItemsChanged: if (!routed && items[resolveRoute(Runtime.settingsMenu)]) route()
}
