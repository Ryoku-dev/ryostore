pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.nihil.style

// The shelf's Style page: every widget at once (`NihilWidgetStyle`), scrolled when it runs past the shelf.
Item {
    id: root

    Flickable {
        id: scroller
        anchors.fill: parent
        anchors.leftMargin: NihilStyle.s(4)
        anchors.rightMargin: NihilStyle.s(4)
        contentWidth: width
        contentHeight: style.implicitHeight + NihilStyle.s(16)
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        NihilWidgetStyle {
            id: style
            y: NihilStyle.s(4)
            width: scroller.width
        }
    }
}
