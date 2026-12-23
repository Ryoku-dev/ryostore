/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: overlay

    property var targetScreen: null
    property bool openRequested: true

    signal closeRequested()
    signal exitFinished()

    property string query: ""
    property int selectedIndex: 0
    property real _anim: 0.0
    property bool _closing: false
    property bool _exitSent: false
    readonly property var results: AppService.search(query)
    readonly property string mathResult: AppService.evaluateMath(query)

    function setQuery(txt) {
        query = String(txt || "");
        selectedIndex = 0;
    }

    function beginClose() {
        if (_closing) return;
        _closing = true;
        openAnim.stop();
        if (Motion.reducedMotion) {
            _anim = 0.0;
            _emitExit();
        } else {
            closeAnim.from = _anim;
            closeAnim.to = 0.0;
            closeAnim.restart();
        }
    }

    function _emitExit() {
        if (_exitSent) return;
        _exitSent = true;
        Qt.callLater(function() { overlay.exitFinished(); });
    }

    function launchSelected() {
        if (results.length === 0) return;
        var idx = Math.max(0, Math.min(results.length - 1, selectedIndex));
        var entry = results[idx].entry;
        overlay.closeRequested();
        Qt.callLater(function() { AppService.launch(entry); });
    }

    onOpenRequestedChanged: {
        if (!openRequested) {
            beginClose();
        } else if (_closing) {
            _closing = false;
            _exitSent = false;
            closeAnim.stop();
            openAnim.from = _anim;
            openAnim.to = 1.0;
            openAnim.restart();
        }
    }

    NumberAnimation {
        id: openAnim
        target: overlay
        property: "_anim"
        from: 0.0
        to: 1.0
        duration: Motion.reducedMotion ? 0 : 150
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: closeAnim
        target: overlay
        property: "_anim"
        from: 1.0
        to: 0.0
        duration: Motion.reducedMotion ? 0 : 150
        easing.type: Easing.InCubic
        onFinished: if (overlay._closing) overlay._emitExit()
    }

    Component.onCompleted: {
        if (Motion.reducedMotion) {
            _anim = 1.0;
        } else {
            openAnim.restart();
        }
        Qt.callLater(function() { searchBox.forceInputFocus(); });
    }

    screen: targetScreen || (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Normal
    color: "transparent"

    WlrLayershell.namespace: "internet-angel-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (overlay.openRequested && !overlay._closing)
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea {
        anchors.fill: parent
        enabled: !overlay._closing
        onClicked: overlay.closeRequested()
    }

    // Authentic Windose 20 Start Menu box flush left & flush against taskbar, symmetric slide/scale
    Item {
        id: menuFrame
        width: 390
        height: Math.min(520, overlay.height - 8)
        x: 0
        readonly property real baseY: Settings.barEdge === "top"
            ? 2
            : (overlay.height - height - 2)
        y: Settings.barEdge === "top"
            ? (baseY - (1.0 - overlay._anim) * 28)
            : (baseY + (1.0 - overlay._anim) * 28)
        opacity: overlay._anim
        scale: 0.96 + 0.04 * overlay._anim
        transformOrigin: Settings.barEdge === "top" ? Item.TopLeft : Item.BottomLeft

        // Hard 4px pixel drop shadow
        Rectangle {
            x: Dimens.shadowOffset
            y: Dimens.shadowOffset
            width: parent.width
            height: parent.height
            color: WindosePalette.shadow
        }

        // Main outer frame
        Rectangle {
            anchors.fill: parent
            color: WindosePalette.taskbarFace
            border.width: 2
            border.color: WindosePalette.ink

            // Inner 2px bevel highlight
            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                color: "transparent"
                border.width: 2
                border.color: WindosePalette.bevelLight
            }

            // Left vertical purple gradient sidebar (WINDOSE 20 banner!)
            Rectangle {
                id: sideBanner
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.margins: 4
                width: 28
                border.width: 2
                border.color: WindosePalette.ink
                gradient: Gradient {
                    GradientStop { position: 0.0; color: WindosePalette.sidebarTop }
                    GradientStop { position: 0.5; color: WindosePalette.sidebarMid }
                    GradientStop { position: 1.0; color: WindosePalette.sidebarBot }
                }

                Text {
                    anchors.centerIn: parent
                    rotation: -90
                    text: "WINDOSE 20  †  ANGEL"
                    color: "#FFFFFF"
                    font.family: Typography.display
                    font.pixelSize: 10
                    renderType: Text.NativeRendering
                }
            }

            // Main menu content column
            ColumnLayout {
                anchors.left: sideBanner.right
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.margins: 8
                spacing: 8

                // Header user bar
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        width: 34
                        height: 34
                        color: WindosePalette.paper
                        border.width: 2
                        border.color: WindosePalette.ink

                        Image {
                            anchors.fill: parent
                            anchors.margins: 2
                            source: AmeStateService.isKAngel
                                ? Qt.resolvedUrl("../../assets/icons/icon_cho.png")
                                : Qt.resolvedUrl("../../assets/icons/icon_ame.png")
                            smooth: false
                            fillMode: Image.PreserveAspectFit
                        }
                    }

                    Column {
                        Layout.fillWidth: true
                        spacing: 1
                        Text {
                            text: Settings.userName + " @ Windose 20"
                            color: WindosePalette.ink
                            font.family: Typography.pixelBold
                            font.pixelSize: Typography.md
                            font.bold: true
                            renderType: Text.NativeRendering
                        }
                        Text {
                            text: "DAY " + Settings.dayCounter + " · " + (AmeStateService.isKAngel ? "KAngel Mode" : "Ame-chan Online")
                            color: WindosePalette.inkMuted
                            font.family: Typography.pixel
                            font.pixelSize: Typography.xs
                            renderType: Text.NativeRendering
                        }
                    }

                    WindoseButton {
                        compact: true
                        implicitWidth: 92
                        implicitHeight: 30
                        text: "Settings"
                        showBullet: true
                        fontSize: Typography.xs
                        bold: true
                        active: Runtime.settingsOpen
                        onClicked: {
                            overlay.closeRequested();
                            Runtime.openSettings(overlay.screen);
                        }
                    }
                }

                // Instant Search Input
                WindoseInput {
                    id: searchBox
                    Layout.fillWidth: true
                    placeholderText: "Search apps or calc (e.g. 2+2)..."
                    text: overlay.query
                    onTextEdited: function(v) {
                        overlay.query = v;
                        overlay.selectedIndex = 0;
                    }
                    onAccepted: overlay.launchSelected()
                    onEscapePressed: overlay.closeRequested()

                    Keys.onDownPressed: {
                        if (overlay.results.length > 0)
                            overlay.selectedIndex = (overlay.selectedIndex + 1) % overlay.results.length;
                    }
                    Keys.onUpPressed: {
                        if (overlay.results.length > 0)
                            overlay.selectedIndex = (overlay.selectedIndex - 1 + overlay.results.length) % overlay.results.length;
                    }
                }

                // Inline Calculator Result (zero eval)
                Rectangle {
                    visible: overlay.mathResult.length > 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: 30
                    color: WindosePalette.badgeAlert
                    border.width: 2
                    border.color: WindosePalette.ink

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: "= " + overlay.mathResult
                        color: WindosePalette.badgeInk
                        font.family: Typography.pixelBold
                        font.pixelSize: Typography.lg
                        font.bold: true
                        renderType: Text.NativeRendering
                    }
                }

                // Pinned Windose Desktop Utilities
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: "Webcam"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_ame.png")
                        iconSize: 16
                        fontSize: Typography.xs
                        onClicked: { overlay.closeRequested(); Runtime.toggleWebcam(overlay.screen); }
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: "JINE"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_taskbar_jine.png")
                        iconSize: 16
                        fontSize: Typography.xs
                        onClicked: { overlay.closeRequested(); Runtime.toggleJine(overlay.screen); }
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: "Tasks"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_taskbar_taskmanager.png")
                        iconSize: 16
                        fontSize: Typography.xs
                        onClicked: { overlay.closeRequested(); Runtime.toggleTaskManager(overlay.screen); }
                    }
                }

                PixelDivider {
                    vertical: false
                    Layout.fillWidth: true
                }

                // App List
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: WindosePalette.paper
                    border.width: 2
                    border.color: WindosePalette.ink
                    clip: true

                    ListView {
                        id: appList
                        anchors.fill: parent
                        anchors.margins: 2
                        model: overlay.results
                        currentIndex: overlay.selectedIndex
                        clip: true

                        delegate: Rectangle {
                            required property var modelData
                            required property int index
                            readonly property bool isSel: index === overlay.selectedIndex || rowMouse.containsMouse

                            width: appList.width
                            height: 34
                            color: isSel ? WindosePalette.menuSelected : "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                spacing: 8

                                Image {
                                    Layout.preferredWidth: 20
                                    Layout.preferredHeight: 20
                                    source: modelData.icon.length > 0
                                        ? Quickshell.iconPath(modelData.icon, true)
                                        : Qt.resolvedUrl("../../assets/icons/icon_desktop_folder_open1.png")
                                    smooth: false
                                    fillMode: Image.PreserveAspectFit
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.name
                                    color: isSel ? WindosePalette.textOnSelected : WindosePalette.ink
                                    font.family: isSel ? Typography.pixelBold : Typography.pixel
                                    font.pixelSize: Typography.md
                                    font.bold: isSel
                                    elide: Text.ElideRight
                                    renderType: Text.NativeRendering
                                }
                            }

                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: overlay.selectedIndex = index
                                onClicked: {
                                    var entry = modelData.entry;
                                    overlay.closeRequested();
                                    Qt.callLater(function() { AppService.launch(entry); });
                                }
                            }
                        }
                    }
                }

                // Bottom Classic Footer (Display / Shortcuts / Shut Down)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: "Wallpapers"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_desktop_internet.png")
                        iconSize: 15
                        fontSize: Typography.xs
                        onClicked: { overlay.closeRequested(); Runtime.toggleWallpapers(overlay.screen); }
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: "Keys"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_desktop_text.png")
                        iconSize: 15
                        fontSize: Typography.xs
                        onClicked: { overlay.closeRequested(); Runtime.toggleCheatsheet(overlay.screen); }
                    }
                    WindoseButton {
                        Layout.fillWidth: true
                        compact: true
                        text: "Shut Down"
                        iconSource: Qt.resolvedUrl("../../assets/icons/icon_desktop_neru_night.png")
                        iconSize: 15
                        fontSize: Typography.xs
                        bold: true
                        onClicked: { overlay.closeRequested(); Runtime.togglePower(overlay.screen); }
                    }
                }
            }
        }
    }
}
