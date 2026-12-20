/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../theme"
import "../services"

Item {
    id: root

    property var targetScreen: null
    property bool needed: true
    property bool liveWindows: Settings.glassRealtime

    property real screenX: 0
    property real screenY: 0
    property real screenW: 1920
    property real screenH: 1080
    property string screenName: ""

    readonly property real edgePad: 160
    readonly property Item surfaceItem: backdropLoader.item ? backdropLoader.item.flatRootItem : null
    readonly property bool ready: screenW > 0 && screenH > 0 && surfaceItem !== null

    function _syncScreen() {
        var s = targetScreen;
        if (!s || !(s.width > 0) || !(s.height > 0)) return;
        screenX = Number(s.x || 0);
        screenY = Number(s.y || 0);
        screenW = Number(s.width);
        screenH = Number(s.height);
        if (s.name) screenName = String(s.name);
    }

    onTargetScreenChanged: _syncScreen()
    Component.onCompleted: _syncScreen()
    onNeededChanged: if (needed) refreshTimer.restart()

    Timer {
        id: refreshTimer
        interval: 40
        repeat: false
        onTriggered: {
            if (backdropLoader.item && typeof backdropLoader.item.scheduleAll === "function") {
                backdropLoader.item.scheduleAll();
            }
        }
    }

    Connections {
        target: root.targetScreen
        ignoreUnknownSignals: true
        function onGeometryChanged() { root._syncScreen(); }
    }

    width: 1
    height: 1
    opacity: 0.01

    readonly property real topReserve: (Settings.barVisible && Settings.barEdge === "top")
        ? (Dimens.barHeight + Dimens.chromeInset + 6) : 0

    readonly property var activeWindows: {
        if (!root.needed || !root.liveWindows || !root.ready) return [];
        var list = WmBridge.windowsOnOutputActiveWorkspace(root.screenName) || [];
        var out = [];
        for (var i = 0; i < list.length; ++i) {
            var w = list[i];
            if (!w || w.width <= 0 || w.height <= 0) continue;
            if (!WmBridge.toplevelFor(w.id)) continue;

            var lx = w.x - root.screenX;
            var ly = w.y - root.screenY;

            if (!w.fullscreen && !w.floating && ly < root.topReserve && root.topReserve > 0) {
                ly += root.topReserve;
            }
            if (lx + w.width <= -root.edgePad || lx >= root.screenW + root.edgePad) continue;
            if (ly + w.height <= -root.edgePad || ly >= root.screenH + root.edgePad) continue;
            out.push({
                id: String(w.id),
                lx: lx,
                ly: ly,
                lw: w.width,
                lh: w.height,
                z: (w.floating ? 200 : 10) + (w.focused ? 50 : 0) + i
            });
        }
        return out;
    }

    Loader {
        id: backdropLoader
        active: root.needed && root.screenW > 0 && root.screenH > 0
        sourceComponent: Item {
            readonly property alias flatRootItem: flatRoot
            function scheduleAll() {
                flatSrc.scheduleUpdate();
                mirrorLeft.scheduleUpdate();
                mirrorRight.scheduleUpdate();
                mirrorTop.scheduleUpdate();
                mirrorBottom.scheduleUpdate();
                flatKeep.scheduleUpdate();
            }
            Component.onCompleted: Qt.callLater(() => {
                if (typeof flatSrc !== "undefined" && flatSrc) scheduleAll();
            })

            Item {
                id: bd
                opacity: 0
                width: root.screenW
                height: root.screenH

                Rectangle {
                    anchors.fill: parent
                    z: -3
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: ValenPalette.washHigh }
                        GradientStop { position: 0.55; color: ValenPalette.washMid }
                        GradientStop { position: 1.0; color: ValenPalette.washFloor }
                    }
                }

                Image {
                    id: wallImg
                    anchors.fill: parent
                    z: -2
                    visible: status === Image.Ready
                    source: WallpaperService.resolvedWallpaper.length > 0
                        ? ("file://" + WallpaperService.resolvedWallpaper) : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: false
                    cache: true
                    smooth: true
                    sourceSize: Qt.size(Math.min(1920, Math.round(root.screenW)), Math.min(1080, Math.round(root.screenH)))
                }

                Repeater {
                    model: root.activeWindows
                    delegate: Item {
                        id: winItem
                        required property var modelData
                        required property int index

                        x: modelData.lx
                        y: modelData.ly
                        width: modelData.lw
                        height: modelData.lh
                        z: modelData.z

                        property bool startOk: index <= 0
                        Timer {
                            interval: Math.min(200, 25 * winItem.index)
                            running: !winItem.startOk && root.needed
                            onTriggered: winItem.startOk = true
                        }

                        ValenGlassCapture {
                            anchors.fill: parent
                            placeholder: "transparent"
                            glassOn: root.needed
                            want: (winItem.startOk && !RecorderService.active) ? WmBridge.toplevelFor(winItem.modelData.id) : null
                            wantLive: root.needed && root.liveWindows && !RecorderService.active && winItem.startOk
                        }
                    }
                }
            }

            Item {
                id: flatRoot
                opacity: 0
                width: root.screenW + root.edgePad * 2
                height: root.screenH + root.edgePad * 2

                Rectangle {
                    anchors.fill: parent
                    color: "#000000"
                }

                ShaderEffectSource {
                    id: flatSrc
                    x: root.edgePad
                    y: root.edgePad
                    width: root.screenW
                    height: root.screenH
                    sourceItem: bd
                    live: root.needed
                    hideSource: false
                }

                ShaderEffectSource {
                    id: mirrorLeft
                    x: 0
                    y: root.edgePad
                    width: root.edgePad
                    height: root.screenH
                    sourceItem: flatSrc
                    sourceRect: Qt.rect(0, 0, Math.min(root.edgePad, root.screenW), root.screenH)
                    textureMirroring: ShaderEffectSource.MirrorHorizontally
                    live: root.needed
                    hideSource: false
                }

                ShaderEffectSource {
                    id: mirrorRight
                    x: root.edgePad + root.screenW
                    y: root.edgePad
                    width: root.edgePad
                    height: root.screenH
                    sourceItem: flatSrc
                    sourceRect: Qt.rect(Math.max(0, root.screenW - root.edgePad), 0, Math.min(root.edgePad, root.screenW), root.screenH)
                    textureMirroring: ShaderEffectSource.MirrorHorizontally
                    live: root.needed
                    hideSource: false
                }

                ShaderEffectSource {
                    id: mirrorTop
                    x: root.edgePad
                    y: 0
                    width: root.screenW
                    height: root.edgePad
                    sourceItem: flatSrc
                    sourceRect: Qt.rect(0, 0, root.screenW, Math.min(root.edgePad, root.screenH))
                    textureMirroring: ShaderEffectSource.MirrorVertically
                    live: root.needed
                    hideSource: false
                }

                ShaderEffectSource {
                    id: mirrorBottom
                    x: root.edgePad
                    y: root.edgePad + root.screenH
                    width: root.screenW
                    height: root.edgePad
                    sourceItem: flatSrc
                    sourceRect: Qt.rect(0, Math.max(0, root.screenH - root.edgePad), root.screenW, Math.min(root.edgePad, root.screenH))
                    textureMirroring: ShaderEffectSource.MirrorVertically
                    live: root.needed
                    hideSource: false
                }
            }

            ShaderEffectSource {
                id: flatKeep
                sourceItem: flatRoot
                hideSource: true
                live: root.needed
                width: 1
                height: 1
                sourceRect: Qt.rect(root.edgePad, root.edgePad, 1, 1)
            }
        }
    }
}
