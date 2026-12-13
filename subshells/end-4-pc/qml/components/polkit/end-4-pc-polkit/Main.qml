import QtQuick
import "../../../ryoku"

// end-4-PC's authentication prompt. Ryoku keeps the polkit agent; the panel
// reads it through the item's PolkitService, which follows Ryoku's Polkit.
Item {
    Component.onCompleted: Panels.acquire("polkit", { polkit: Qt.resolvedUrl("../../../end4pc/modules/ii/polkit/Polkit.qml") })
    Component.onDestruction: Panels.release("polkit")
}
