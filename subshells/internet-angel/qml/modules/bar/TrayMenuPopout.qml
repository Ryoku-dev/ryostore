/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

// Windose 20 System Tray context menu using real QsMenuOpener entries, flush against taskbar
PanelWindow {
    id: pop

    property var targetScreen: null
    property var trayItem: null
    property real anchorX: 0

    signal closeRequested()

    property var menuStack: []
    property var titleStack: []

    readonly property var activeMenu: menuStack.length > 0
        ? menuStack[menuStack.length - 1] : (trayItem ? trayItem.menu : null)
    readonly property bool inSubmenu: menuStack.length > 1
    readonly property string rootTitle: {
        if (!trayItem) return "Tray Menu";
        var t = String(trayItem.title || trayItem.tooltipTitle || trayItem.id || "Tray Menu").trim();
        return t.length > 0 ? t : "Tray Menu";
    }
    readonly property string currentTitle: titleStack.length > 0
        ? titleStack[titleStack.length - 1] : rootTitle

    function cleanLabel(raw) {
        return String(raw || "").replace(/&&/g, "\u0001").replace(/&/g, "").replace(/\u0001/g, "&").trim();
    }

    function resetStack() {
        if (trayItem && trayItem.menu) {
            menuStack = [trayItem.menu];
            titleStack = [rootTitle];
        } else {
            menuStack = [];
            titleStack = [];
        }
    }

    function pushSubmenu(entry) {
        if (!entry || !entry.hasChildren) return;
        var nm = menuStack.slice();
        var nt = titleStack.slice();
        nm.push(entry);
        nt.push(cleanLabel(entry.text) || "Submenu");
        menuStack = nm;
        titleStack = nt;
    }

    function popSubmenu() {
        if (menuStack.length <= 1) return;
        menuStack = menuStack.slice(0, menuStack.length - 1);
        titleStack = titleStack.slice(0, titleStack.length - 1);
    }

    onTrayItemChanged: resetStack()
    Component.onCompleted: resetStack()

    QsMenuOpener {
        id: menuOpener
        menu: pop.activeMenu
    }

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Normal
    color: "transparent"
    WlrLayershell.namespace: "internet-angel-traymenu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    MouseArea {
        anchors.fill: parent
        onClicked: pop.closeRequested()
    }

    FocusScope {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: {
            if (pop.inSubmenu) pop.popSubmenu();
            else pop.closeRequested();
        }
    }

    WindoseWindow {
        id: menuWin
        title: pop.currentTitle
        showMinimize: false
        showMaximize: false
        showStatusBar: false
        width: 256
        height: Math.min(420, Math.max(112, menuCol.implicitHeight + 76))
        x: Math.max(6, Math.min(pop.width - width - 6, pop.anchorX - width / 2))
        y: Settings.barEdge === "top"
            ? 2
            : (pop.height - height - 2)
        onCloseClicked: pop.closeRequested()

        Flickable {
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            contentWidth: width
            contentHeight: menuCol.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: menuCol
                width: parent.width
                spacing: 4

                WindoseButton {
                    visible: pop.inSubmenu
                    width: parent.width
                    compact: true
                    text: "< Back"
                    fontSize: Typography.xs
                    bold: true
                    onClicked: pop.popSubmenu()
                }

                Repeater {
                    model: menuOpener.children
                    delegate: Item {
                        id: entryRow
                        required property QsMenuEntry modelData
                        width: menuCol.width
                        height: modelData.isSeparator ? 8 : 28

                        PixelDivider {
                            visible: entryRow.modelData.isSeparator
                            vertical: false
                            width: parent.width
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Rectangle {
                            visible: !entryRow.modelData.isSeparator
                            anchors.fill: parent
                            color: rowMouse.containsMouse && entryRow.modelData.enabled
                                ? WindosePalette.menuSelected : "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                spacing: 6
                                opacity: entryRow.modelData.enabled ? 1.0 : 0.45

                                Text {
                                    Layout.fillWidth: true
                                    text: (entryRow.modelData.checkState === Qt.Checked ? "[x] " : "")
                                        + pop.cleanLabel(entryRow.modelData.text)
                                    color: rowMouse.containsMouse && entryRow.modelData.enabled
                                        ? WindosePalette.textOnSelected : WindosePalette.ink
                                    font.family: Typography.pixel
                                    font.pixelSize: Typography.sm
                                    elide: Text.ElideRight
                                    renderType: Text.NativeRendering
                                }

                                Text {
                                    visible: entryRow.modelData.hasChildren
                                    text: ">"
                                    color: rowMouse.containsMouse && entryRow.modelData.enabled
                                        ? WindosePalette.textOnSelected : WindosePalette.ink
                                    font.family: Typography.pixelBold
                                    font.pixelSize: Typography.sm
                                    renderType: Text.NativeRendering
                                }
                            }

                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: entryRow.modelData.enabled
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (entryRow.modelData.hasChildren) {
                                        pop.pushSubmenu(entryRow.modelData);
                                    } else {
                                        entryRow.modelData.triggered();
                                        pop.closeRequested();
                                    }
                                }
                            }
                        }
                    }
                }

                // Fallback when tray app exposes no DBusMenu items
                Column {
                    visible: menuOpener.children.values.length === 0
                    width: parent.width
                    spacing: 6

                    WindoseButton {
                        width: parent.width
                        compact: true
                        text: "Open / Activate"
                        onClicked: {
                            if (pop.trayItem && typeof pop.trayItem.activate === "function") pop.trayItem.activate();
                            pop.closeRequested();
                        }
                    }
                }
            }
        }
    }
}
