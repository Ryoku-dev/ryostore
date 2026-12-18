/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Effects
import "../theme"
import "../services"

Item {
    id: root

    property real reveal: 1.0
    property bool drift: true
    property point pourOrigin: Qt.point(0.5, 0.5)
    property real refWidth: 1920
    property real refHeight: 1080

    readonly property bool useValenRoom: Settings.overlayBackdrop === "valen"
    readonly property bool hasWallpaper: WallpaperService.resolvedWallpaper.length > 0

    Rectangle {
        anchors.fill: parent
        color: ValenPalette.withAlpha(ValenPalette.background, root.useValenRoom ? 0.92 * root.reveal : 0.78 * root.reveal)
    }

    Item {
        id: blurHost
        anchors.fill: parent
        visible: !root.useValenRoom && root.hasWallpaper
        opacity: visible ? root.reveal : 0.0

        Item {
            anchors.fill: parent
            layer.enabled: blurHost.visible && width > 4 && height > 4
            layer.textureSize: Qt.size(Math.max(2, Math.round(width * 0.5)), Math.max(2, Math.round(height * 0.5)))
            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 64
                blurMultiplier: 1.5
                blur: Motion.reducedMotion ? 0.65 : 0.92
                autoPaddingEnabled: false
            }

            Image {
                anchors.fill: parent
                source: root.hasWallpaper ? ("file://" + WallpaperService.resolvedWallpaper) : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: false
                cache: true
                smooth: true
                sourceSize: Qt.size(Math.min(1920, Math.round(root.refWidth)), Math.min(1080, Math.round(root.refHeight)))
            }
        }

        Rectangle {
            anchors.fill: parent
            color: ValenPalette.withAlpha(ValenPalette.washFloor, 0.34)
        }
        Rectangle {
            anchors.fill: parent
            color: "#74060508"
        }
    }

    AmbientWash {
        anchors.fill: parent
        visible: root.useValenRoom || !root.hasWallpaper
        opacity: visible ? root.reveal : 0.0
        drift: root.drift
        lit: true
        fade: 0.42
        strength: 0.74 * Settings.washStrength
        pourOrigin: root.pourOrigin
    }

    WallGrain {
        anchors.fill: parent
        opacity: (root.useValenRoom ? 0.72 : 0.34) * root.reveal
        strength: Settings.grainStrength
    }
}
