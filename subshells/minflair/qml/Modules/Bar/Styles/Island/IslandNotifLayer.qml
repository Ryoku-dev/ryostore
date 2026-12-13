import QtQuick
import "../../Components"

BaseNotifLayer {
    id: root

    property alias isHostPanel: root.isExpandedOpen

    lockScope: "island"
    isConvex: false
}
