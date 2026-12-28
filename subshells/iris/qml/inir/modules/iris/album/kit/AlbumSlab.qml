import QtQuick
import inir.modules.iris.style

// A run of Album's page: what it tells, on the page itself. A hairline (`ruled`) keeps it from the run before it; a plate
// inside a card that is already a plate would only draw a second frame.
Item {
    id: root
    default property alias content: inside.data
    property bool ruled: false
    property real pad: Math.round(10 * IrisStyle.density)
    implicitHeight: inside.childrenRect.height + 2 * root.pad
    Rectangle { visible: root.ruled; width: root.width; height: 1; color: IrisTone.line }
    Item { id: inside; y: root.pad; width: root.width; height: parent.height - 2 * root.pad }
}
