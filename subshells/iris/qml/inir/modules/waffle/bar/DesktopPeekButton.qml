import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.waffle.looks

Item {
    id: root

    readonly property bool hoverPeek: Lattice.bar.desktopPeek?.hoverPeek ?? false
    readonly property string output: root.QsWindow.window?.screen?.name ?? ""
    readonly property bool hovered: pointer.containsMouse
    property bool peeking: false

    function overview(open: bool): void {
        if (CompositorService.isNiri) NiriService.toggleOverview()
        else if (open) GlobalStates.openOverview(root.output)
        else GlobalStates.overviewOpen = false
    }

    Layout.fillHeight: true
    implicitWidth: Lattice.space4

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Lattice.space2
        anchors.bottomMargin: Lattice.space2
        radius: Lattice.radiusSmall
        color: pointer.held ? Lattice.subtlePressed : root.hovered ? Lattice.subtleHover : "transparent"
        Behavior on color { ColorAnimation { duration: Lattice.quick } }
    }
    LDivider {
        vertical: true
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        opacity: root.hovered ? 1 : 0.6
    }

    Timer {
        id: wait
        interval: Lattice.bar.desktopPeek?.hoverDelay ?? 500
        onTriggered: {
            if (!root.hovered) return
            root.peeking = true
            root.overview(true)
        }
    }

    LPointer {
        id: pointer
        anchors.fill: parent
        onContainsMouseChanged: {
            if (pointer.containsMouse) {
                if (root.hoverPeek) wait.restart()
                return
            }
            wait.stop()
            if (!root.peeking) return
            root.peeking = false
            root.overview(false)
        }
        onClicked: {
            wait.stop()
            if (root.peeking) root.peeking = false
            else if (CompositorService.isNiri) NiriService.toggleOverview()
            else GlobalStates.toggleOverview(root.output)
        }
    }

    BarToolTip {
        text: Translation.tr("Show desktop")
    }
}
