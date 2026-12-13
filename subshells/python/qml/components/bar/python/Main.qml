import QtQuick
import "../../.."
import "../../../bar"

Item {
    property var modelData: null
    width: 0
    height: 0

    Component.onCompleted: Runtime.barUsers++
    Component.onDestruction: Qt.callLater(function() { Runtime.barUsers--; })

    Bar {}
    Popouts {}
}
