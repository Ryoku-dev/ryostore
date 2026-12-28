import QtQuick
import QtQuick.Effects
import inir
import inir.services
import inir.modules.common.functions
import inir.modules.shared.mediaControls.components
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.album.kit
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

Item {
    id: root
    property bool active: true
    property string form: "cover"
    readonly property bool bar: root.form === "bar"
    readonly property var tone: IrisTone.song
    readonly property var player: MprisController.activePlayer
    readonly property bool playing: root.player !== null && media.effectiveTitle.length > 0
    readonly property real share: media.effectiveIsLive ? 1 : media.effectiveLength > 0 ? Math.min(1, media.effectivePosition / media.effectiveLength) : 0
    implicitHeight: !root.playing ? PrismTheme.dp(48) : root.bar ? PrismTheme.dp(68) : width

    PlayerBase { id: media; player: root.player; positionUpdatesActive: root.active && root.visible && root.playing }

    // The cover fills the card and melts into its own colour, where the song is written.
    Item {
        id: art
        anchors.fill: parent
        visible: root.playing && !root.bar
        layer.enabled: art.visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: shape
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
        Rectangle { anchors.fill: parent; visible: !PrismTheme.glass; color: root.tone.ground }
        IrisArtwork {
            width: parent.width
            height: Math.round(parent.height * 0.82)
            visible: art.visible
            source: art.visible ? media.displayedArtFilePath : ""
            radius: 0
            circular: false
            melt: 1
            way: 90
            start: 0.38
            end: 1
            decodeSize: Math.max(width, height)
        }
    }
    // The bar: the cover blurred into its own ground, the cover small at the left, the song, its two keys, and the time
    // as a hairline along the foot.
    Item {
        id: strip
        anchors.fill: parent
        visible: root.playing && root.bar
        layer.enabled: strip.visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: shape
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
        IrisArtwork {
            id: ground
            anchors.fill: parent
            source: strip.visible ? media.displayedArtFilePath : ""
            radius: 0
            decodeSize: PrismTheme.dp(96)
        }
        ShaderEffectSource {
            id: groundBlurSource
            anchors.fill: parent
            sourceItem: strip.visible ? ground : null
            hideSource: true
            visible: false
            live: root.active && strip.visible
        }
        MultiEffect {
            anchors.fill: parent
            source: groundBlurSource
            blurEnabled: true
            blur: 1
            blurMax: 48
            brightness: -0.3
            saturation: 0.15
        }
        // With no picture the ground is Prism's own smoke.
        Rectangle {
            anchors.fill: parent
            color: ground.bare ? PrismTheme.glassSheet : "transparent"
        }
        IrisArtwork {
            id: thumb
            x: PrismTheme.dp(10)
            anchors.verticalCenter: parent.verticalCenter
            width: PrismTheme.dp(48)
            height: width
            radius: PrismTheme.dp(12)
            source: strip.visible ? media.displayedArtFilePath : ""
            decodeSize: width * 2
        }
        Column {
            anchors.left: thumb.right
            anchors.leftMargin: PrismTheme.dp(12)
            anchors.right: barKeys.left
            anchors.rightMargin: PrismTheme.dp(8)
            anchors.verticalCenter: parent.verticalCenter
            spacing: PrismTheme.dp(1)
            PrismText {
                width: parent.width
                text: media.effectiveTitle
                color: PrismTheme.paper
                font.pixelSize: PrismTheme.body
                font.weight: Font.DemiBold
            }
            PrismText {
                width: parent.width
                text: media.effectiveArtist
                color: Qt.rgba(1, 1, 1, 0.64) // iris-literal: Prism's own ink over its art, the same in every scheme
                font.pixelSize: PrismTheme.small
            }
        }
        Row {
            id: barKeys
            anchors.right: parent.right
            anchors.rightMargin: PrismTheme.dp(10)
            anchors.verticalCenter: parent.verticalCenter
            spacing: PrismTheme.dp(4)
            PrismRound { Accessible.name: media.effectiveIsPlaying ? Translation.tr("Pause") : Translation.tr("Play"); overArt: true; solid: true; implicitWidth: PrismTheme.dp(38); glyph: media.effectiveIsPlaying ? "pause" : "play_arrow"; glyphSize: PrismTheme.dp(22); anchors.verticalCenter: parent.verticalCenter; onClicked: media.togglePlaying() }
            PrismRound { Accessible.name: Translation.tr("Next track"); overArt: true; implicitWidth: PrismTheme.dp(32); glyph: "skip_next"; enabled_: media.effectiveCanGoNext; anchors.verticalCenter: parent.verticalCenter; onClicked: media.next() }
        }
        Rectangle {
            anchors.bottom: parent.bottom
            width: Math.round(parent.width * root.share * 2) / 2
            height: PrismTheme.dp(2)
            color: Qt.rgba(1, 1, 1, 0.8) // iris-literal: Prism's own ink over its art, the same in every scheme
        }
    }

    Rectangle { id: shape; anchors.fill: parent; radius: PrismTheme.rowRadius; visible: false; layer.enabled: art.visible || strip.visible }

    Item {
        anchors.fill: parent
        visible: !root.playing
        // The idle player is a quiet line on the column's card, leaving the page's art alone.
        PrismGlyph {
            id: rest
            x: 0
            anchors.verticalCenter: parent.verticalCenter
            text: "music_note"
            iconSize: PrismTheme.dp(20)
            filled: true
            color: IrisTone.ink2
        }
        PrismText {
            anchors.left: rest.right
            anchors.leftMargin: PrismTheme.dp(12)
            anchors.right: parent.right
            anchors.rightMargin: PrismTheme.dp(12)
            anchors.verticalCenter: parent.verticalCenter
            text: Translation.tr("Nothing playing")
            color: PrismTheme.ink2
            font.pixelSize: PrismTheme.body
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
    }
    component Transport: AlbumMark { anchors.verticalCenter: parent.verticalCenter; implicitWidth: PrismTheme.dp(34); ink: root.tone.ink; size: PrismTheme.dp(20) }

    Column {
        id: song
        visible: art.visible
        x: PrismTheme.dp(14)
        y: parent.height - height - PrismTheme.dp(8)
        width: parent.width - 2 * x
        PrismText {
            width: parent.width
            text: media.effectiveTitle
            color: root.tone.ink
            font.pixelSize: PrismTheme.head
            font.weight: Font.Bold
            font.letterSpacing: -PrismTheme.head * 0.012
        }
        PrismText {
            width: parent.width
            text: media.effectiveArtist
            color: root.tone.ink2
            font.pixelSize: PrismTheme.small
        }
        Item { width: 1; height: PrismTheme.dp(4) }
        Rectangle {
            id: bar
            width: parent.width
            height: PrismTheme.dp(2)
            color: Qt.alpha(root.tone.ink, 0.24) // iris-literal: the track still to play
            Rectangle {
                width: Math.round(parent.width * root.share * 2) / 2
                height: seek.containsMouse || seek.pressed ? PrismTheme.dp(4) : parent.height
                anchors.verticalCenter: parent.verticalCenter
                color: root.tone.ink
                Behavior on height { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
            }
            MouseArea {
                id: seek
                anchors.fill: parent
                anchors.topMargin: -PrismTheme.dp(8)
                anchors.bottomMargin: -PrismTheme.dp(8)
                hoverEnabled: true
                enabled: media.effectiveCanSeek
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => media.seek(media.effectiveLength * Math.max(0, Math.min(1, mouse.x / bar.width)))
            }
        }
        Item {
            width: parent.width
            height: PrismTheme.dp(38)
            PrismText { anchors.verticalCenter: parent.verticalCenter; text: StringUtils.friendlyTimeForSeconds(media.effectivePosition); figures: true; color: root.tone.ink2; font.pixelSize: PrismTheme.caption }
            PrismText { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: media.lengthText; figures: true; color: root.tone.ink2; font.pixelSize: PrismTheme.caption }
            Row {
                anchors.centerIn: parent
                height: parent.height
                Transport { glyph: "fast_rewind"; label: Translation.tr("Previous track"); enabled: media.effectiveCanGoPrevious; onClicked: media.previous() }
                Transport { glyph: media.effectiveIsPlaying ? "pause" : "play_arrow"; label: media.effectiveIsPlaying ? Translation.tr("Pause") : Translation.tr("Play"); size: PrismTheme.dp(28); implicitWidth: PrismTheme.dp(42); onClicked: media.togglePlaying() }
                Transport { glyph: "fast_forward"; label: Translation.tr("Next track"); enabled: media.effectiveCanGoNext; onClicked: media.next() }
            }
        }
    }
}
