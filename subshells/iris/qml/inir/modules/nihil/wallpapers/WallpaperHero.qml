pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.common.glyph
import inir.modules.nihil.style

// The marked wallpaper, large and moving as it moves on the desktop, or the marked folder as the first picture it holds,
// with its name and how many it holds. A new one keeps the last on show until it is decoded, and walking past a moving
// one starts nothing: it plays once the mark rests on it.
ClippingRectangle {
    id: root

    property string path: ""
    property bool folder: false
    property var info: null
    property bool live: true
    property bool motion: false
    property bool large: true

    readonly property string picture: root.folder ? String(root.info?.cover ?? "") : root.path
    readonly property bool video: !root.folder && Wallpapers.isVideoFile(root.path)
    readonly property bool gif: !root.folder && /\.gif$/i.test(root.path)
    readonly property int count: Number(root.info?.count ?? 0)

    property bool rested: false
    property bool revealed: false

    onPathChanged: {
        root.rested = false
        rest.restart()
    }
    onLiveChanged: if (!root.live) root.revealed = false

    radius: NihilStyle.radiusCard
    color: NihilStyle.fill

    Timer {
        id: rest
        interval: 260
        onTriggered: root.rested = true
    }

    Image {
        id: still
        anchors.fill: parent
        asynchronous: true
        retainWhileLoading: true
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: 1280
        source: root.live && root.picture.length > 0 ? Wallpapers.stillUrlFor(root.picture) : ""
        visible: !moving.visible && !film.visible
        opacity: root.revealed ? 1 : 0
        onStatusChanged: if (still.status === Image.Ready) root.revealed = true
        Behavior on opacity { NumberAnimation { duration: NihilStyle.durationMedium } }
    }
    GlyphField {
        anchors.fill: parent
        source: still
        active: still.visible && still.status === Image.Ready
        tint: NihilStyle.accent
    }
    AnimatedImage {
        id: moving
        anchors.fill: parent
        visible: root.gif && moving.status === AnimatedImage.Ready
        source: root.live && root.gif && root.rested && root.motion ? FileUtils.fileUrl(root.path) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        playing: moving.visible && root.motion
    }
    Loader {
        id: film
        anchors.fill: parent
        active: root.live && root.video && root.rested && root.motion
        visible: film.item?.hasFrame ?? false
        sourceComponent: VideoCrossfader {
            source: root.path
            shouldPlay: root.motion
            enableTransitions: false
        }
    }
    NIcon {
        visible: root.folder && root.picture.length === 0
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -NihilStyle.s(12)
        text: "folder"
        size: NihilStyle.s(44)
        color: NihilStyle.textSecondary
    }

    Rectangle {
        visible: root.picture.length > 0
        anchors.bottom: parent.bottom
        width: parent.width
        height: NihilStyle.s(56)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(NihilStyle.pictureShade, 0) }
            GradientStop { position: 1; color: Qt.alpha(NihilStyle.pictureShade, 0.62) }
        }
    }
    Row {
        x: NihilStyle.s(14)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: NihilStyle.s(10)
        width: parent.width - NihilStyle.s(28)
        spacing: NihilStyle.s(8)

        NIcon {
            id: mark
            anchors.verticalCenter: parent.verticalCenter
            visible: root.folder
            text: "folder"
            size: Math.round(name.font.pixelSize * 1.15)
            color: name.color
        }
        NText {
            id: name
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - (mark.visible ? mark.width + parent.spacing : 0)
            text: root.folder ? FileUtils.fileNameForPath(root.path) : FileUtils.fileNameForPath(root.path).replace(/\.[^.]+$/, "")
            font.pixelSize: root.large ? NihilStyle.textLarge : NihilStyle.textBody
            font.weight: Font.Medium
            color: root.picture.length > 0 ? NihilStyle.pictureInk : NihilStyle.text
        }
    }
    Rectangle {
        visible: root.folder && root.count > 0
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: NihilStyle.s(10)
        height: NihilStyle.s(26)
        width: tally.implicitWidth + NihilStyle.s(20)
        radius: height / 2
        color: Qt.alpha(NihilStyle.pictureShade, 0.58)

        Row {
            id: tally
            anchors.centerIn: parent
            spacing: NihilStyle.s(5)
            NIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: "photo_library"
                size: NihilStyle.s(14)
                color: NihilStyle.pictureInk
            }
            NText {
                anchors.verticalCenter: parent.verticalCenter
                text: String(root.count)
                figures: true
                font.pixelSize: NihilStyle.textSmall
                font.weight: Font.Medium
                color: NihilStyle.pictureInk
            }
        }
    }
}
