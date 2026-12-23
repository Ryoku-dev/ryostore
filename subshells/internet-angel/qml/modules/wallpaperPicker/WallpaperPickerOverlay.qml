/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// Windose 20 Display Properties — Visual Thumbnail Gallery (Static + Live Wallpapers + Wallpaper Theming)
PanelWindow {
    id: overlay

    property var targetScreen: null
    property string category: "all" // "all" | "windose" | "static" | "live"
    property string searchQuery: ""
    property int selectedIndex: 0

    signal closeRequested()

    readonly property var filteredItems: {
        var out = [];
        var q = searchQuery.trim().toLowerCase();
        if (category === "all" || category === "windose") {
            var b = WallpaperService.bundledWallpapers || [];
            for (var i = 0; i < b.length; ++i) {
                var item = b[i];
                if (q.length > 0 && item.name.toLowerCase().indexOf(q) === -1 && item.tag.toLowerCase().indexOf(q) === -1)
                    continue;
                out.push({
                    name: item.name,
                    badge: "Windose 20",
                    isLive: false,
                    path: WallpaperService.bundledAbsolutePath(item.file),
                    previewUrl: String(WallpaperService.bundledUrl(item.file))
                });
            }
        }
        if (category === "all" || category === "static" || category === "live") {
            var u = WallpaperService.userWallpapers || [];
            for (var j = 0; j < u.length; ++j) {
                var up = u[j];
                if (category === "static" && up.isLive) continue;
                if (category === "live" && !up.isLive) continue;
                if (q.length > 0 && up.name.toLowerCase().indexOf(q) === -1)
                    continue;
                var prev = up.thumbPath && up.thumbPath.length > 0
                    ? ("file://" + up.thumbPath)
                    : (up.isLive ? String(Qt.resolvedUrl("../../assets/icons/icon_desktop_movie.png")) : ("file://" + up.path));
                out.push({
                    name: up.name,
                    badge: up.isLive ? "LIVE" : "Static",
                    isLive: !!up.isLive,
                    path: up.path,
                    previewUrl: prev
                });
            }
        }
        return out;
    }

    readonly property var selectedItem: {
        if (filteredItems.length === 0) return null;
        var idx = Math.max(0, Math.min(filteredItems.length - 1, selectedIndex));
        return filteredItems[idx];
    }

    function applyCurrent() {
        if (!selectedItem) return;
        WallpaperService.applyWallpaper(selectedItem.path);
        overlay.closeRequested();
    }

    onCategoryChanged: selectedIndex = 0
    onSearchQueryChanged: selectedIndex = 0
    Component.onCompleted: {
        WallpaperService.refreshUserWallpapers();
        Qt.callLater(function() { filterInput.forceInputFocus(); });
    }

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Normal
    color: "#66160A3C"

    WlrLayershell.namespace: "internet-angel-wallpapers"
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
        Keys.onReturnPressed: overlay.applyCurrent()
        Keys.onRightPressed: {
            if (overlay.filteredItems.length > 0)
                overlay.selectedIndex = Math.min(overlay.filteredItems.length - 1, overlay.selectedIndex + 1);
        }
        Keys.onLeftPressed: {
            if (overlay.filteredItems.length > 0)
                overlay.selectedIndex = Math.max(0, overlay.selectedIndex - 1);
        }
        Keys.onDownPressed: {
            if (overlay.filteredItems.length > 0)
                overlay.selectedIndex = Math.min(overlay.filteredItems.length - 1, overlay.selectedIndex + 3);
        }
        Keys.onUpPressed: {
            if (overlay.filteredItems.length > 0)
                overlay.selectedIndex = Math.max(0, overlay.selectedIndex - 3);
        }

        WindoseWindow {
            title: "Display Properties — Wallpaper Gallery"
            showMinimize: false
            showMaximize: false
            statusText: (WallpaperService.scanning ? "Scanning wallpapers... · " : "")
                + overlay.filteredItems.length + " items (" + WallpaperService.liveCount + " live) · Double-click or Enter to apply"
            width: Math.min(920, overlay.width - 56)
            height: Math.min(590, overlay.height - 64)
            anchors.centerIn: parent
            onCloseClicked: overlay.closeRequested()

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                // Top Filter & Search Toolbar
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    WindoseButton {
                        compact: true
                        text: "All (" + (WallpaperService.bundledWallpapers.length + WallpaperService.userWallpapers.length) + ")"
                        fontSize: Typography.xs
                        active: overlay.category === "all"
                        bold: overlay.category === "all"
                        onClicked: overlay.category = "all"
                    }
                    WindoseButton {
                        compact: true
                        text: "Windose (" + WallpaperService.bundledWallpapers.length + ")"
                        fontSize: Typography.xs
                        active: overlay.category === "windose"
                        bold: overlay.category === "windose"
                        onClicked: overlay.category = "windose"
                    }
                    WindoseButton {
                        compact: true
                        text: "Static (" + WallpaperService.staticCount + ")"
                        fontSize: Typography.xs
                        active: overlay.category === "static"
                        bold: overlay.category === "static"
                        onClicked: overlay.category = "static"
                    }
                    WindoseButton {
                        compact: true
                        text: "Live (" + WallpaperService.liveCount + ")"
                        fontSize: Typography.xs
                        active: overlay.category === "live"
                        bold: overlay.category === "live"
                        onClicked: overlay.category = "live"
                    }

                    WindoseInput {
                        id: filterInput
                        Layout.fillWidth: true
                        implicitHeight: 28
                        fontSize: Typography.sm
                        placeholderText: "Filter wallpapers..."
                        text: overlay.searchQuery
                        onTextEdited: function(v) { overlay.searchQuery = v; }
                        onAccepted: overlay.applyCurrent()
                        onEscapePressed: overlay.closeRequested()
                    }

                    WindoseButton {
                        compact: true
                        text: WallpaperService.scanning ? "..." : "Rescan"
                        fontSize: Typography.xs
                        enabled: !WallpaperService.scanning
                        onClicked: WallpaperService.refreshUserWallpapers()
                    }
                }

                // Main Split: Left 3-Column Visual Grid + Right CRT Preview & Theme Pane
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 12

                    // Visual Thumbnail Grid
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 560
                        Layout.fillHeight: true
                        color: WindosePalette.paperAlt
                        border.width: 2
                        border.color: WindosePalette.ink
                        clip: true

                        Text {
                            visible: overlay.filteredItems.length === 0
                            anchors.centerIn: parent
                            text: WallpaperService.scanning
                                ? "Scanning wallpaper folders..."
                                : (overlay.searchQuery.length > 0
                                    ? ("No wallpapers match \"" + overlay.searchQuery + "\"")
                                    : "No wallpapers in this category")
                            color: WindosePalette.inkMuted
                            font.family: Typography.pixel
                            font.pixelSize: Typography.sm
                            renderType: Text.NativeRendering
                        }

                        GridView {
                            id: thumbGrid
                            anchors.fill: parent
                            anchors.margins: 8
                            cellWidth: Math.floor(width / 3)
                            cellHeight: 126
                            clip: true
                            model: overlay.filteredItems
                            currentIndex: overlay.selectedIndex
                            onCurrentIndexChanged: positionViewAtIndex(currentIndex, GridView.Contain)

                            delegate: Item {
                                required property var modelData
                                required property int index
                                readonly property bool isSel: index === overlay.selectedIndex

                                width: thumbGrid.cellWidth
                                height: thumbGrid.cellHeight

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    color: isSel ? WindosePalette.menuSelected : WindosePalette.taskbarFace
                                    border.width: 2
                                    border.color: isSel ? WindosePalette.menuSelected : WindosePalette.ink

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 4
                                        spacing: 4

                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            color: "#160A3C"
                                            border.width: 1
                                            border.color: WindosePalette.ink
                                            clip: true

                                            Image {
                                                anchors.fill: parent
                                                source: modelData.previewUrl
                                                sourceSize: Qt.size(260, 160)
                                                asynchronous: true
                                                cache: true
                                                fillMode: Image.PreserveAspectCrop
                                            }

                                            // LIVE badge overlay on video / Wallpaper Engine items
                                            Rectangle {
                                                visible: !!modelData.isLive
                                                anchors.left: parent.left
                                                anchors.top: parent.top
                                                anchors.margins: 4
                                                width: 44
                                                height: 16
                                                color: WindosePalette.liveRed
                                                border.width: 1
                                                border.color: "#FFFFFF"
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "● LIVE"
                                                    color: "#FFFFFF"
                                                    font.family: Typography.pixelBold
                                                    font.pixelSize: 9
                                                    font.bold: true
                                                    renderType: Text.NativeRendering
                                                }
                                            }
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.name
                                            color: isSel ? WindosePalette.textOnSelected : WindosePalette.ink
                                            font.family: isSel ? Typography.pixelBold : Typography.pixel
                                            font.pixelSize: Typography.xs
                                            font.bold: isSel
                                            elide: Text.ElideRight
                                            horizontalAlignment: Text.AlignHCenter
                                            renderType: Text.NativeRendering
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: overlay.selectedIndex = index
                                        onDoubleClicked: {
                                            overlay.selectedIndex = index;
                                            overlay.applyCurrent();
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Right Sidebar: Classic CRT Monitor Live Preview + Wallpaper Theming Controls + Actions
                    ColumnLayout {
                        Layout.preferredWidth: 274
                        Layout.minimumWidth: 274
                        Layout.maximumWidth: 274
                        Layout.fillHeight: true
                        spacing: 8

                        // CRT Monitor Bezel
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 164
                            color: WindosePalette.taskbarFace
                            border.width: 2
                            border.color: WindosePalette.ink

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 10
                                color: "#160A3C"
                                border.width: 2
                                border.color: WindosePalette.ink
                                clip: true

                                Image {
                                    anchors.fill: parent
                                    source: overlay.selectedItem ? overlay.selectedItem.previewUrl : ""
                                    sourceSize: Qt.size(512, 320)
                                    asynchronous: true
                                    fillMode: Image.PreserveAspectCrop
                                }

                                Rectangle {
                                    visible: !!(overlay.selectedItem && overlay.selectedItem.isLive)
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.margins: 6
                                    width: 52
                                    height: 18
                                    color: WindosePalette.liveRed
                                    border.width: 1
                                    border.color: "#FFFFFF"
                                    Text {
                                        anchors.centerIn: parent
                                        text: "● LIVE"
                                        color: "#FFFFFF"
                                        font.family: Typography.pixelBold
                                        font.pixelSize: 10
                                        font.bold: true
                                        renderType: Text.NativeRendering
                                    }
                                }
                            }
                        }

                        // Selected Wallpaper Info Card
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            color: WindosePalette.paperAlt
                            border.width: 2
                            border.color: WindosePalette.ink

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    Rectangle {
                                        width: badgeLbl.implicitWidth + 12
                                        height: 18
                                        color: overlay.selectedItem && overlay.selectedItem.isLive
                                            ? WindosePalette.liveRed : WindosePalette.titleActive
                                        border.width: 1
                                        border.color: WindosePalette.ink
                                        Text {
                                            id: badgeLbl
                                            anchors.centerIn: parent
                                            text: overlay.selectedItem ? overlay.selectedItem.badge : "None"
                                            color: overlay.selectedItem && overlay.selectedItem.isLive
                                                ? "#FFFFFF" : WindosePalette.ink
                                            font.family: Typography.pixelBold
                                            font.pixelSize: 10
                                            renderType: Text.NativeRendering
                                        }
                                    }
                                    Item { Layout.fillWidth: true }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: overlay.selectedItem ? overlay.selectedItem.name : "Select a wallpaper"
                                    color: WindosePalette.ink
                                    font.family: Typography.pixelBold
                                    font.pixelSize: Typography.sm
                                    font.bold: true
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                    renderType: Text.NativeRendering
                                }

                                PixelDivider { vertical: false; Layout.fillWidth: true }

                                Text {
                                    text: "WALLPAPER THEMING"
                                    color: WindosePalette.inkMuted
                                    font.family: Typography.pixelBold
                                    font.pixelSize: 10
                                    renderType: Text.NativeRendering
                                }

                                WindoseButton {
                                    Layout.fillWidth: true
                                    compact: true
                                    text: Settings.followWallpaper ? "Match Wallpaper: ON" : "Match Wallpaper: OFF"
                                    fontSize: Typography.xs
                                    active: Settings.followWallpaper
                                    onClicked: Settings.followWallpaper = !Settings.followWallpaper
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    WindoseButton {
                                        Layout.fillWidth: true
                                        compact: true
                                        text: "Light Tone"
                                        fontSize: Typography.xs
                                        enabled: Settings.followWallpaper
                                        active: Settings.followWallpaper && Settings.wallpaperThemeTone === "light"
                                        onClicked: Settings.wallpaperThemeTone = "light"
                                    }
                                    WindoseButton {
                                        Layout.fillWidth: true
                                        compact: true
                                        text: "Dark Tone"
                                        fontSize: Typography.xs
                                        enabled: Settings.followWallpaper
                                        active: Settings.followWallpaper && Settings.wallpaperThemeTone === "dark"
                                        onClicked: Settings.wallpaperThemeTone = "dark"
                                    }
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }

                        WindoseButton {
                            Layout.fillWidth: true
                            text: "Apply Wallpaper"
                            bold: true
                            enabled: !!overlay.selectedItem
                            onClicked: overlay.applyCurrent()
                        }

                        WindoseButton {
                            Layout.fillWidth: true
                            text: "Cancel"
                            onClicked: overlay.closeRequested()
                        }
                    }
                }
            }
        }
    }
}
