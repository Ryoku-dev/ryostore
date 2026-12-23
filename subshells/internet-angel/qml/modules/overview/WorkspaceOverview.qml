/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// Windose 20 Task View with live multi-compositor ScreencopyView previews + drag-and-drop window moving
PanelWindow {
    id: overlay

    property var targetScreen: null
    property var draggingWin: null
    property real dragX: 0
    property real dragY: 0
    property var hoveredWsId: null

    signal closeRequested()

    readonly property string wallSource: WallpaperService.resolvedWallpaper.length > 0
        ? ("file://" + WallpaperService.resolvedWallpaper)
        : String(WallpaperService.bundledUrl("FHDbg.png"))

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Normal
    color: "#66160A3C"

    WlrLayershell.namespace: "internet-angel-overview"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    MouseArea {
        anchors.fill: parent
        onClicked: overlay.closeRequested()
    }

    FocusScope {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: overlay.closeRequested()

        WindoseWindow {
            id: mainWin
            title: "Task View — Windose Desktops"
            iconSource: Qt.resolvedUrl("../../assets/icons/icon_taskbar_taskmanager.png")
            showMinimize: false
            showMaximize: false
            statusText: overlay.draggingWin
                ? ("Dragging \"" + (overlay.draggingWin.title || overlay.draggingWin.appId) + "\" — drop onto any Desktop")
                : (WmBridge.workspaces.length + " Desktops · " + WmBridge.windows.length + " Windows · Drag window to move · Right-click to close")
            width: Math.min(1140, overlay.width - 64)
            height: WmBridge.workspaces.length <= 3
                ? Math.min(350, overlay.height - 96)
                : Math.min(620, overlay.height - 72)
            anchors.centerIn: parent
            onCloseClicked: overlay.closeRequested()

            GridLayout {
                id: wsGrid
                anchors.fill: parent
                anchors.margins: 12
                columns: 3
                columnSpacing: 12
                rowSpacing: 12

                Repeater {
                    model: WmBridge.workspaces.length > 0 ? WmBridge.workspaces.slice(0, 9) : [
                        { id: 1, index: 1, name: "1", active: true, occupied: true }
                    ]
                    delegate: WindoseWindow {
                        id: wsCard
                        required property var modelData
                        readonly property bool isDropTarget: !!overlay.draggingWin && overlay.hoveredWsId === modelData.id
                        readonly property var wsWindows: {
                            var out = [];
                            var wins = WmBridge.windows || [];
                            for (var i = 0; i < wins.length; ++i) {
                                if (wins[i].workspaceId === modelData.id || wins[i].workspaceId === modelData.index) {
                                    out.push(wins[i]);
                                }
                            }
                            return out;
                        }

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        title: "Desktop " + (modelData.name || modelData.index) + (modelData.active ? " (Active)" : "")
                        active: !!modelData.active || isDropTarget
                        showMinimize: false
                        showMaximize: false
                        showClose: false
                        showStatusBar: false
                        showShadow: !!modelData.active || isDropTarget
                        contentColor: WindosePalette.paperAlt

                        Item {
                            anchors.fill: parent
                            clip: true

                            // Desktop wallpaper thumbnail inside each workspace card
                            Image {
                                anchors.fill: parent
                                source: overlay.wallSource
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                opacity: wsCard.modelData.active ? 0.85 : 0.55
                            }

                            Rectangle {
                                anchors.fill: parent
                                color: wsCard.isDropTarget ? WindosePalette.statusPill : WindosePalette.paper
                                opacity: wsCard.isDropTarget ? 0.35 : 0.22
                            }

                            // Drop highlight border when dragging a window over this desktop
                            Rectangle {
                                visible: wsCard.isDropTarget
                                anchors.fill: parent
                                color: "transparent"
                                border.width: 4
                                border.color: WindosePalette.menuSelected
                                z: 20
                            }

                            // Click empty space on card to switch desktop
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    WmBridge.focusWorkspace(wsCard.modelData.id);
                                    overlay.closeRequested();
                                }
                            }

                            // Empty desktop label
                            Rectangle {
                                visible: wsCard.wsWindows.length === 0
                                anchors.centerIn: parent
                                width: emptyLbl.implicitWidth + 16
                                height: 24
                                color: WindosePalette.taskbarFace
                                border.width: 2
                                border.color: WindosePalette.ink
                                Text {
                                    id: emptyLbl
                                    anchors.centerIn: parent
                                    text: wsCard.isDropTarget ? "Drop window here!" : "Empty Desktop"
                                    color: WindosePalette.ink
                                    font.family: Typography.pixel
                                    font.pixelSize: Typography.xs
                                    renderType: Text.NativeRendering
                                }
                            }

                            // Live window preview grid inside this desktop card
                            GridLayout {
                                visible: wsCard.wsWindows.length > 0
                                anchors.fill: parent
                                anchors.margins: 8
                                columns: wsCard.wsWindows.length <= 1 ? 1 : 2
                                columnSpacing: 6
                                rowSpacing: 6

                                Repeater {
                                    model: wsCard.wsWindows.slice(0, 4)
                                    delegate: Rectangle {
                                        id: winTile
                                        required property var modelData
                                        readonly property var tlSource: WmBridge.toplevelFor(modelData)
                                        readonly property var appEntry: AppService.findById(modelData.appId)
                                        readonly property bool isBeingDragged: !!overlay.draggingWin && overlay.draggingWin.id === modelData.id

                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        color: WindosePalette.paper
                                        border.width: 2
                                        border.color: modelData.focused ? WindosePalette.menuSelected : WindosePalette.ink
                                        opacity: isBeingDragged ? 0.35 : 1.0
                                        clip: true

                                        // Mini Windose titlebar strip on each window preview
                                        Rectangle {
                                            id: miniBar
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.top: parent.top
                                            height: 20
                                            color: winTile.modelData.focused ? WindosePalette.menuSelected : WindosePalette.titleActive
                                            border.width: 1
                                            border.color: WindosePalette.ink

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 4
                                                anchors.rightMargin: 4
                                                spacing: 4

                                                Image {
                                                    Layout.preferredWidth: 12
                                                    Layout.preferredHeight: 12
                                                    source: winTile.appEntry && winTile.appEntry.icon
                                                        ? Quickshell.iconPath(winTile.appEntry.icon, true)
                                                        : Qt.resolvedUrl("../../assets/icons/icon_desktop_folder_open1.png")
                                                    smooth: false
                                                    fillMode: Image.PreserveAspectFit
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    text: String(winTile.modelData.title || winTile.modelData.appId || "Window")
                                                    color: winTile.modelData.focused ? WindosePalette.textOnSelected : WindosePalette.ink
                                                    font.family: Typography.pixelBold
                                                    font.pixelSize: 10
                                                    elide: Text.ElideRight
                                                    renderType: Text.NativeRendering
                                                }
                                            }
                                        }

                                        // Preview body: live Wayland ScreencopyView with crisp app-icon fallback
                                        Item {
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.top: miniBar.bottom
                                            anchors.bottom: parent.bottom
                                            clip: true

                                            ScreencopyView {
                                                id: livePreview
                                                anchors.fill: parent
                                                captureSource: overlay.visible ? winTile.tlSource : null
                                                live: overlay.visible && wsCard.modelData.active && !Motion.reducedMotion
                                                visible: hasContent
                                            }

                                            Column {
                                                visible: !livePreview.hasContent
                                                anchors.centerIn: parent
                                                spacing: 4
                                                width: parent.width - 12

                                                Image {
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    width: 32
                                                    height: 32
                                                    source: winTile.appEntry && winTile.appEntry.icon
                                                        ? Quickshell.iconPath(winTile.appEntry.icon, true)
                                                        : Qt.resolvedUrl("../../assets/icons/icon_taskbar_taskmanager.png")
                                                    smooth: false
                                                    fillMode: Image.PreserveAspectFit
                                                }

                                                Text {
                                                    width: parent.width
                                                    horizontalAlignment: Text.AlignHCenter
                                                    text: String(winTile.modelData.appId || winTile.modelData.title || "App")
                                                    color: WindosePalette.inkMuted
                                                    font.family: Typography.pixel
                                                    font.pixelSize: 10
                                                    elide: Text.ElideRight
                                                    renderType: Text.NativeRendering
                                                }
                                            }
                                        }

                                        // Click to focus, Right-click to close, Drag to move to another Desktop!
                                        MouseArea {
                                            id: tileMouse
                                            anchors.fill: parent
                                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                                            cursorShape: overlay.draggingWin ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                                            property real pressX: 0
                                            property real pressY: 0
                                            property bool didDrag: false

                                            function _findWorkspaceAt(globalPt) {
                                                for (var i = 0; i < wsGrid.children.length; ++i) {
                                                    var c = wsGrid.children[i];
                                                    if (!c || !c.modelData || c.modelData.id === undefined) continue;
                                                    var topLeft = c.mapToItem(overlay.contentItem, 0, 0);
                                                    if (globalPt.x >= topLeft.x && globalPt.x <= topLeft.x + c.width
                                                        && globalPt.y >= topLeft.y && globalPt.y <= topLeft.y + c.height) {
                                                        return c.modelData.id;
                                                    }
                                                }
                                                return null;
                                            }

                                            onPressed: function(ev) {
                                                if (ev.button !== Qt.LeftButton) return;
                                                pressX = ev.x;
                                                pressY = ev.y;
                                                didDrag = false;
                                            }

                                            onPositionChanged: function(ev) {
                                                if (!(ev.buttons & Qt.LeftButton)) return;
                                                var pt = mapToItem(overlay.contentItem, ev.x, ev.y);
                                                if (!didDrag && (Math.abs(ev.x - pressX) > 8 || Math.abs(ev.y - pressY) > 8)) {
                                                    didDrag = true;
                                                    overlay.draggingWin = winTile.modelData;
                                                }
                                                if (didDrag) {
                                                    overlay.dragX = pt.x;
                                                    overlay.dragY = pt.y;
                                                    overlay.hoveredWsId = _findWorkspaceAt(pt);
                                                }
                                            }

                                            onReleased: function(ev) {
                                                if (ev.button === Qt.RightButton) {
                                                    WmBridge.closeWindow(winTile.modelData.id);
                                                    return;
                                                }
                                                if (didDrag) {
                                                    var pt = mapToItem(overlay.contentItem, ev.x, ev.y);
                                                    var dropWs = _findWorkspaceAt(pt);
                                                    if (dropWs !== null && dropWs !== winTile.modelData.workspaceId) {
                                                        WmBridge.moveWindowToWorkspace(winTile.modelData.id, dropWs);
                                                    }
                                                    overlay.draggingWin = null;
                                                    overlay.hoveredWsId = null;
                                                    didDrag = false;
                                                } else if (ev.button === Qt.LeftButton) {
                                                    WmBridge.focusWindow(winTile.modelData.id);
                                                    overlay.closeRequested();
                                                }
                                            }

                                            onCanceled: {
                                                overlay.draggingWin = null;
                                                overlay.hoveredWsId = null;
                                                didDrag = false;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Floating Ghost Card following cursor during drag
        Rectangle {
            visible: !!overlay.draggingWin
            x: overlay.dragX - width / 2
            y: overlay.dragY - 14
            width: 210
            height: 36
            color: WindosePalette.titleActive
            border.width: 2
            border.color: WindosePalette.ink
            z: 99

            RowLayout {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 6
                Rectangle { width: 10; height: 10; color: WindosePalette.ink }
                Text {
                    Layout.fillWidth: true
                    text: overlay.draggingWin ? String(overlay.draggingWin.title || overlay.draggingWin.appId || "Window") : ""
                    color: WindosePalette.ink
                    font.family: Typography.pixelBold
                    font.pixelSize: Typography.xs
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }
            }
        }
    }
}
