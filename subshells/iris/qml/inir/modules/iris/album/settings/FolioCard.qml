import QtQuick
import inir.modules.iris.style
import inir.modules.iris.prism.core

// One thing of the side column, on the page itself under a rule, as tall as what it holds.
Item {
    id: root
    default property alias content: inner.data
    // Off: nothing to say now, so it takes no room.
    property bool shown: true
    property real pad: PrismTheme.dp(14)
    readonly property real radius: PrismTheme.rowRadius

    implicitHeight: root.shown ? inner.tall + 2 * root.pad : 0
    visible: root.shown

    Rectangle { width: parent.width; height: 1; color: IrisTone.line }
    Item {
        id: inner
        readonly property real tall: inner.children.length > 0 ? inner.children[0].implicitHeight : 0
        y: root.pad
        width: root.width
        height: inner.tall
    }
}
