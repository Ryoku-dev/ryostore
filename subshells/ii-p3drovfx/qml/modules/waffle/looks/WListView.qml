import "../../common"
import "../../common/widgets"
import QtQuick
import QtQuick.Controls

ListView {
    id: root

    boundsBehavior: Flickable.DragOverBounds

    ScrollBar.vertical: WScrollBar {}

    displaced: Transition {
        animations: [Looks.transition.enter.createObject(this, {
                property: "y"
            })]
    }

    maximumFlickVelocity: 3500

    TouchpadScrollHandler {
        flickable: root
    }
}

