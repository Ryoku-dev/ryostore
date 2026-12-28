pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.common.glyph
import inir.modules.nihil.style
import inir.modules.nihil.state

// One place on the shelf. A wallpaper is its cached thumbnail, and one that moves plays once the pointer rests on it; a
// folder is the first picture it holds, its name and how many it holds. The marked one wears the light, the one in use
// a check. A click marks a wallpaper and opens a folder; a double click wears the wallpaper.
Item {
    id: root

    property string path: ""
    property bool folder: false
    property var info: null
    property bool current: false
    property bool focused: false
    property bool live: true
    property bool motion: false

    readonly property bool video: !root.folder && Wallpapers.isVideoFile(root.path)
    readonly property bool gif: !root.folder && /\.gif$/i.test(root.path)
    readonly property string picture: root.folder ? String(root.info?.cover ?? "") : root.path
    readonly property int count: Number(root.info?.count ?? 0)
    readonly property string name: FileUtils.fileNameForPath(root.path)
    readonly property bool plays: root.live && root.motion && root.rested && (root.video || root.gif)

    property bool rested: false

    signal marked()
    signal picked()
    signal opened()

    Accessible.role: Accessible.Button
    Accessible.name: root.name

    onPathChanged: root.rested = false
    Timer {
        interval: 320
        running: hand.containsMouse && NihilState.pointerArmed && !root.rested && (root.video || root.gif)
        onTriggered: root.rested = true
    }

    ClippingRectangle {
        id: frame
        anchors.fill: parent
        anchors.margins: NihilStyle.s(4)
        radius: NihilStyle.radiusSmall
        color: NihilStyle.fill

        Loader {
            id: still
            anchors.fill: parent
            active: root.live && root.picture.length > 0
            sourceComponent: ThumbnailImage {
                generateThumbnail: true
                cleanVideoStill: true
                sourcePath: root.picture
                thumbnailSizeName: "large"
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 256
                sourceSize.height: 256
                mipmap: true
                retainWhileLoading: false
            }
        }

        GlyphField {
            anchors.fill: parent
            source: still
            tracker: root
            active: still.active && !root.plays
            tint: NihilStyle.accent
        }

        Loader {
            anchors.fill: parent
            active: root.plays && root.gif
            sourceComponent: AnimatedImage {
                source: FileUtils.fileUrl(root.path)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                playing: true
                opacity: status === AnimatedImage.Ready ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
            }
        }
        Loader {
            id: film
            anchors.fill: parent
            active: root.plays && root.video
            visible: film.item?.hasFrame ?? false
            sourceComponent: VideoCrossfader {
                source: root.path
                enableTransitions: false
            }
        }

        NIcon {
            visible: root.folder && root.picture.length === 0
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -NihilStyle.s(8)
            text: "folder"
            size: NihilStyle.s(28)
            color: NihilStyle.textSecondary
        }
        Rectangle {
            visible: root.folder && root.picture.length > 0
            anchors.bottom: parent.bottom
            width: parent.width
            height: Math.round(parent.height * 0.62)
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(NihilStyle.pictureShade, 0) }
                GradientStop { position: 1; color: Qt.alpha(NihilStyle.pictureShade, 0.66) }
            }
        }
        Row {
            visible: root.folder
            x: NihilStyle.s(10)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: NihilStyle.s(8)
            width: parent.width - NihilStyle.s(20)
            spacing: NihilStyle.s(6)

            NIcon {
                id: folderMark
                anchors.verticalCenter: parent.verticalCenter
                visible: root.picture.length > 0
                text: "folder"
                size: NihilStyle.s(15)
                color: NihilStyle.pictureInk
            }
            NText {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - (folderMark.visible ? folderMark.width + parent.spacing : 0)
                horizontalAlignment: root.picture.length > 0 ? Text.AlignLeft : Text.AlignHCenter
                text: root.name
                font.pixelSize: NihilStyle.textSmall
                font.weight: Font.Medium
                color: root.picture.length > 0 ? NihilStyle.pictureInk : NihilStyle.text
            }
        }

        Rectangle {
            visible: root.folder ? root.count > 0 : root.current || root.video || root.gif
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: NihilStyle.s(6)
            height: NihilStyle.s(22)
            width: root.folder ? Math.max(height, tally.implicitWidth + NihilStyle.s(14)) : height
            radius: height / 2
            color: root.current ? NihilStyle.accent : Qt.alpha(NihilStyle.pictureShade, 0.58)

            NIcon {
                visible: !root.folder
                anchors.centerIn: parent
                text: root.current ? "check" : "play"
                size: NihilStyle.s(13)
                color: root.current ? NihilStyle.accentText : NihilStyle.pictureInk
            }
            NText {
                id: tally
                visible: root.folder
                anchors.centerIn: parent
                text: String(root.count)
                figures: true
                font.pixelSize: NihilStyle.textCaption
                font.weight: Font.Medium
                color: NihilStyle.pictureInk
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: NihilStyle.s(1)
        radius: NihilStyle.radiusSmall + NihilStyle.s(3)
        color: "transparent"
        border.width: NihilStyle.s(2)
        border.color: NihilStyle.accent
        opacity: root.focused ? 1 : hand.containsMouse && NihilState.pointerArmed ? 0.4 : 0
        Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
    }

    MouseArea {
        id: hand
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: NihilState.pointerArmed ? Qt.PointingHandCursor : Qt.BlankCursor
        onPositionChanged: mouse => NihilState.pointerMoved(hand, mouse.x, mouse.y)
        onClicked: root.folder ? root.opened() : root.marked()
        onDoubleClicked: if (!root.folder) root.picked()
        onContainsMouseChanged: if (!hand.containsMouse) root.rested = false
    }
}
