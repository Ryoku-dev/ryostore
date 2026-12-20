/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: wallWin

    property var targetScreen: Runtime.targetScreen
    screen: targetScreen
    signal closeRequested()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:wallpapers"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property string query: ""
    property int selectedIdx: 0

    readonly property var filteredWallpapers: {
        var all = WallpaperService.wallpapers || [];
        var q = query.trim().toLowerCase();
        if (q.length === 0) return all;
        return all.filter(function(p) {
            return String(p).toLowerCase().indexOf(q) >= 0;
        });
    }

    function _basename(path) {
        var s = String(path || "");
        var idx = s.lastIndexOf("/");
        var name = idx >= 0 ? s.slice(idx + 1) : s;
        var dot = name.lastIndexOf(".");
        return dot > 0 ? name.slice(0, dot) : name;
    }

    function applyAt(idx) {
        if (idx >= 0 && idx < filteredWallpapers.length) {
            WallpaperService.applyWallpaper(filteredWallpapers[idx]);
        }
    }

    function close() {
        Runtime.wallpaperOpen = false;
        closeRequested();
    }

    Component.onCompleted: {
        WallpaperService.scan();
        if (!Motion.reducedMotion) {
            _backdropReveal = 0.65;
            _enter = 0.0;
            blurEnterAnim.restart();
            enterAnim.restart();
        } else {
            _backdropReveal = 1.0;
            _enter = 1.0;
        }
    }

    property real _backdropReveal: 1.0
    property real _enter: 1.0
    NumberAnimation {
        id: blurEnterAnim
        target: wallWin; property: "_backdropReveal"
        from: 0.65; to: 1.0
        duration: 130
        easing.type: Easing.OutCubic
    }
    NumberAnimation {
        id: enterAnim
        target: wallWin; property: "_enter"
        from: 0.0; to: 1.0
        duration: 300
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    ValenBackdrop {
        id: wallBackdrop
        targetScreen: wallWin.screen
        needed: wallWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    ValenRoomBackdrop {
        anchors.fill: parent
        reveal: wallWin._backdropReveal
        refWidth: wallBackdrop.screenW
        refHeight: wallBackdrop.screenH
        drift: wallWin.visible
        pourOrigin: Qt.point(0.50, 0.25)
        MouseArea { anchors.fill: parent; onClicked: wallWin.close() }
    }

    Item {
        id: galleryRoot
        anchors.centerIn: parent
        width: Math.min(1180, parent.width - Dimens.step10)
        height: Math.min(760, parent.height - Dimens.step10)
        opacity: wallWin._enter
        scale: 0.94 + 0.06 * wallWin._enter

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent
            spacing: Dimens.step5

            GlassSurface {
                id: headerGlass
                Layout.fillWidth: true
                Layout.preferredHeight: 82
                radius: 26
                backdrop: wallBackdrop
                screenX: galleryRoot.x
                screenY: galleryRoot.y
                blurRadius: Math.max(10, Settings.glassBlurRadius)
                tintStrength: Math.min(0.48, Settings.glassTint + 0.08)
                rimStrength: Settings.glassRim
                sweepKey: WallpaperService.resolvedWallpaper

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 24
                    anchors.rightMargin: 20
                    spacing: 16

                    ColumnLayout {
                        spacing: 0
                        KineticText {
                            text: "Wallpapers"
                            pixelSize: 28
                            underline: true
                            maxUnderlineWidth: 180
                        }
                        Text {
                            text: wallWin.filteredWallpapers.length + " pasted posters · " + wallWin._basename(WallpaperService.resolvedWallpaper)
                            color: ValenPalette.text2
                            font.family: Type.uiMediumFamily
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.maximumWidth: 280
                        Layout.preferredHeight: 40
                        radius: 20
                        color: ValenPalette.fill
                        border.width: 1
                        border.color: searchField.activeFocus ? ValenPalette.primary : ValenPalette.hairline

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 12
                            spacing: 8

                            MaterialIcon { icon: "search"; size: 17; color: ValenPalette.text2 }

                            TextInput {
                                id: searchField
                                Layout.fillWidth: true
                                focus: true
                                color: ValenPalette.text
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 13
                                clip: true
                                onTextChanged: {
                                    wallWin.query = text;
                                    wallWin.selectedIdx = 0;
                                }
                                Keys.onEscapePressed: wallWin.close()
                                Keys.onLeftPressed: wallWin.selectedIdx = Math.max(0, wallWin.selectedIdx - 1)
                                Keys.onRightPressed: wallWin.selectedIdx = Math.min(Math.max(0, wallWin.filteredWallpapers.length - 1), wallWin.selectedIdx + 1)
                                Keys.onReturnPressed: wallWin.applyAt(wallWin.selectedIdx)
                                Keys.onEnterPressed: wallWin.applyAt(wallWin.selectedIdx)

                                Text {
                                    visible: searchField.text.length === 0
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "Filter posters…"
                                    color: ValenPalette.text3
                                    font: searchField.font
                                }
                            }
                        }
                    }

                    Row {
                        spacing: 5
                        Repeater {
                            model: [ValenPalette.background, ValenPalette.container, ValenPalette.primary, ValenPalette.washHigh]
                            Rectangle {
                                required property color modelData
                                width: 14; height: 14; radius: 7
                                color: modelData
                                border.width: 1; border.color: ValenPalette.hairline
                            }
                        }
                    }

                    ValenTap {
                        width: 38; height: 38; radius: 19
                        baseColor: ValenPalette.fill
                        onClicked: WallpaperService.scan()
                        MaterialIcon { anchors.centerIn: parent; icon: "refresh"; size: 18; color: ValenPalette.text2 }
                    }

                    ValenTap {
                        width: 38; height: 38; radius: 19
                        baseColor: ValenPalette.fill
                        onClicked: wallWin.close()
                        MaterialIcon { anchors.centerIn: parent; icon: "close"; size: 18; color: ValenPalette.text }
                    }
                }
            }

            Item {
                visible: wallWin.filteredWallpapers.length === 0
                Layout.fillWidth: true
                Layout.fillHeight: true

                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    MaterialIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon: "photo_library"
                        size: 42
                        color: ValenPalette.primary
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: wallWin.query.length > 0 ? ("No posters matching \"" + wallWin.query + "\"") : "No wallpapers found"
                        color: ValenPalette.text
                        font.family: Type.displayFamily
                        font.weight: Font.DemiBold
                        font.pixelSize: 22
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Drop images into " + Settings.wallpaperDir + " and click refresh."
                        color: ValenPalette.text2
                        font.family: Type.uiMediumFamily
                        font.pixelSize: 13
                    }
                }
            }

            GridView {
                id: posterGrid
                visible: wallWin.filteredWallpapers.length > 0
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                leftMargin: 12
                rightMargin: 12
                topMargin: 8
                readonly property int cols: Math.max(2, Math.min(4, Math.floor((width - 24) / 270)))
                cellWidth: Math.floor((width - 24) / cols)
                cellHeight: 206
                cacheBuffer: 220
                model: wallWin.filteredWallpapers

                delegate: Item {
                    id: posterCell
                    required property string modelData
                    required property int index
                    readonly property bool isActive: modelData === WallpaperService.resolvedWallpaper || modelData === WallpaperService.currentWallpaper
                    readonly property bool isPicked: index === wallWin.selectedIdx

                    width: posterGrid.cellWidth
                    height: posterGrid.cellHeight

                    HoverHandler { id: cellHover }

                    ValenTap {
                        anchors.fill: parent
                        anchors.margins: 12
                        radius: Dimens.radiusCard
                        showHighlight: false
                        onClicked: {
                            wallWin.selectedIdx = posterCell.index;
                            WallpaperService.applyWallpaper(posterCell.modelData);
                        }

                        PastedPoster {
                            anchors.fill: parent
                            source: "file://" + posterCell.modelData
                            seedKey: posterCell.modelData
                            reach: 22
                            maxSourceDim: 420
                            cacheImage: false
                            taped: posterCell.isActive || cellHover.hovered
                            fallbackIcon: "image"
                        }

                        Rectangle {
                            visible: posterCell.isPicked && !posterCell.isActive
                            anchors.fill: parent
                            radius: 22
                            color: "transparent"
                            border.width: 2
                            border.color: ValenPalette.withAlpha(ValenPalette.primary, 0.72)
                        }

                        Rectangle {
                            visible: cellHover.hovered || posterCell.isActive
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            anchors.margins: 12
                            width: Math.min(parent.width - 66, nameTag.implicitWidth + 18)
                            height: 26
                            radius: 13
                            color: "#D80A090D"
                            border.width: 1
                            border.color: posterCell.isActive ? ValenPalette.primary : ValenPalette.hairline

                            Text {
                                id: nameTag
                                anchors.centerIn: parent
                                width: Math.min(implicitWidth, parent.width - 14)
                                text: wallWin._basename(posterCell.modelData)
                                color: posterCell.isActive ? ValenPalette.primary : ValenPalette.text
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            visible: posterCell.isActive
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 10
                            width: 32
                            height: 32
                            radius: 16
                            color: ValenPalette.primary

                            PenMark {
                                anchors.centerIn: parent
                                kind: "tick"
                                ink: ValenPalette.textOnPrimary
                                width: 16
                                height: 16
                            }
                        }
                    }
                }
            }
        }
    }
}
