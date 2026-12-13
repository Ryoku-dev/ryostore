import QtQuick
import QtQuick.Controls
import ".."

/** A Flickable with standard styling and touchpad sensitivity. */
Flickable {
    id: root
    readonly property bool touchpadScrolling: touchpadScroll.scrolling

    maximumFlickVelocity: 3500
    boundsBehavior: Flickable.DragOverBounds

    ScrollBar.vertical: StyledScrollBar {}

    TouchpadScrollArea {
        id: touchpadScroll
        flickable: root
    }
}
