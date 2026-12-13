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
    Component.onCompleted: open('{"menu":"style.bar"}')
}
