import QtQuick
import "../../Components"

BaseNotifLayer {
    id: root

    required property int flareW

    flareW: root.flareW
    lockScope: "convex"
    isConvex: true
}
