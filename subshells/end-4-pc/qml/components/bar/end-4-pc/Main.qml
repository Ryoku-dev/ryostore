import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../end4pc/modules/common"
import "../../../ryoku"

// end-4-PC's bar on its own: the horizontal bar, or the vertical one when its
// settings say so. Upstream's bar draws one window per output itself, so only
// the primary output's entry acquires it.
Item {
    id: root
    required property var modelData
    readonly property bool primary: Ryoku.Screens.uniqueByName(Quickshell.screens)[0]?.name === modelData?.name
    readonly property string edge: Config.options.bar.vertical
        ? (Config.options.bar.bottom ? "right" : "left")
        : (Config.options.bar.bottom ? "bottom" : "top")

    // Ryoku's own surfaces keep clear of the edge this bar takes.
    Binding {
        when: root.primary
        target: Ryoku.Shells
        property: "activeBarEdge"
        value: root.edge
        restoreMode: Binding.RestoreBindingOrValue
    }

    Component.onCompleted: if (root.primary) Panels.acquire("bar", {
        bar: Qt.resolvedUrl("../../../end4pc/modules/ii/bar/Bar.qml"),
        verticalBar: Qt.resolvedUrl("../../../end4pc/modules/ii/verticalBar/VerticalBar.qml")
    })
    Component.onDestruction: if (root.primary) Panels.release("bar")
}
