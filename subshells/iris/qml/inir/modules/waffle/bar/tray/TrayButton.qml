pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import inir.services
import inir.modules.waffle.looks
import inir.modules.waffle.bar

BarButton {
    id: root

    required property SystemTrayItem item
    property bool dragged: false
    readonly property bool menuOpen: menu.open
    readonly property bool tinted: Lattice.bar.tintTrayIcons ?? false

    tip: TrayService.getTooltipForItem(root.item)
    tipWhen: !root.pointer.drag.active && !menu.open
    onClicked: {
        if (root.dragged) return
        if (root.item?.onlyMenu && root.item.hasMenu) menu.popupFrom(root)
        else if (!TrayService.smartToggle(root.item)) root.item?.activate()
    }
    onContextRequested: if (root.item?.hasMenu) menu.popupFrom(root)

    Connections {
        target: root.pointer
        function onPressed(): void { root.dragged = false }
    }

    IconImage {
        id: picture
        anchors.centerIn: parent
        implicitSize: Lattice.iconSize
        visible: !root.tinted
        source: root.item?.icon ?? ""
        scale: 0
        Component.onCompleted: picture.scale = 1
        Behavior on scale { NumberAnimation { duration: Lattice.calm; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.decelerate } }
    }
    MultiEffect {
        anchors.fill: picture
        visible: root.tinted
        scale: picture.scale
        source: picture
        saturation: -0.8
        colorization: 0.1
        colorizationColor: Lattice.accent
    }

    WaffleTrayMenu {
        id: menu
        handle: root.item?.menu ?? null
    }
}
