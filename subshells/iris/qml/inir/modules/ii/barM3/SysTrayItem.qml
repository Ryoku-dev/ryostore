pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick.Effects
import QtQuick.Window
import inir.services
import inir.modules.ii.barM3
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.common.m3

MouseArea {
    id: root
    required property SystemTrayItem item
    property bool targetMenuOpen: false
    readonly property bool tintIcon: Config.options?.material?.bar?.m3?.tray?.monochromeIcons ?? true

    signal menuOpened(qsWindow: var)
    signal menuClosed()

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    implicitWidth: 20
    implicitHeight: 20
    onPressed: (event) => {
        switch (event.button) {
        case Qt.LeftButton:
            if (item.onlyMenu && item.hasMenu)
                menu.open();
            else if (!TrayService.smartToggle(item))
                item.activate();
            break;
        case Qt.RightButton:
            if (item.hasMenu)
                if (menu.active && menu.item && typeof menu.item.close === "function")
                    menu.item.close();
                else
                    menu.open();
            break;
        }
        event.accepted = true;
    }
    onEntered: {
        tooltip.text = TrayService.getTooltipForItem(root.item);
    }

    // An entry's releaseAction can close its own menu. Keep its QML context
    // alive until the input handler has returned, including overflow menus.
    Timer {
        id: releaseMenu
        interval: 0
        onTriggered: {
            if (menu.item?.opened ?? false) return
            menu.active = false
            root.menuClosed()
        }
    }

    Loader {
        id: menu
        function open() {
            releaseMenu.stop()
            menu.active = true;
        }
        active: false
        sourceComponent: SysTrayMenu {
            Component.onCompleted: this.open();
            trayItemMenuHandle: root.item.menu
            trayItemId: root.item.id
            anchor {
                window: root.QsWindow.window
                item: root
                gravity: BarEdge.inward
                edges: BarEdge.inward
                adjustment: BarEdge.vertical
                    ? PopupAdjustment.SlideY
                    : PopupAdjustment.SlideX
            }
            onMenuOpened: (window) => root.menuOpened(window);
            onMenuClosed: releaseMenu.restart()
        }
    }

    IconImage {
        id: trayIcon
        source: root.item?.icon ?? ""
        anchors.centerIn: parent
        width: parent.width
        height: parent.height
        readonly property real rasterScale: Math.max(1, Screen.devicePixelRatio)
        backer.sourceSize: Qt.size(Math.ceil(actualSize * rasterScale), Math.ceil(actualSize * rasterScale))
        layer.enabled: root.tintIcon
        layer.textureSize: Qt.size(Math.ceil(width * rasterScale), Math.ceil(height * rasterScale))
        layer.smooth: true
        layer.effect: MultiEffect {
            autoPaddingEnabled: false
            saturation: -0.8
            colorization: 0.1
            colorizationColor: M3Palette.pillInk("sysTray")
        }
    }

    M3ToolTip {
        id: tooltip
        extraVisibleCondition: root.containsMouse
        alternativeVisibleCondition: extraVisibleCondition
        anchorEdges: BarEdge.inward
    }

}
