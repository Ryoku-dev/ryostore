pragma ComponentBehavior: Bound

import QtQuick
import shell.barkit as PlatformShape
import QtQuick.Layouts
import inir.modules.iris.components
import inir.modules.iris.style

PlatformShape.StyleRect {
    id: root

    property var links: []
    // Every link opens on its identity mark, as every group row does: one grammar on the page.
    property bool tinted: true
    // A host that boxes nothing (Prism) lays the links straight on its page.
    property bool boxed: true

    Layout.fillWidth: true
    implicitHeight: linkColumn.implicitHeight
    radius: IrisStyle.radiusTile
    color: root.boxed ? IrisStyle.readingCard : "transparent"

    Column {
        id: linkColumn
        width: parent.width
        Repeater {
            model: root.links
            IrisLinkRow {
                required property var modelData
                required property int index
                entry: modelData
                tinted: root.tinted
                last: index === root.links.length - 1
            }
        }
    }
}
