pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import shell.services as R
import "../../../shared" as S

ColumnLayout {
    id: root
    required property var colors
    property bool compact: false
    readonly property var player: R.Media.player
    readonly property real duration: R.Music.duration
    readonly property real position: R.Music.position
    spacing: 8
    Component.onCompleted: R.Music.holdClock(root,visible)
    onVisibleChanged: R.Music.holdClock(root,visible)
    Component.onDestruction: R.Music.holdClock(root,false)
    Text { text: "Now playing"; color: root.colors.muted; font.pixelSize: 12; font.weight: Font.Medium }
    RowLayout {
        Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
        Rectangle {
            Layout.preferredWidth: root.compact ? 64 : 82
            Layout.preferredHeight: root.compact ? 64 : 82
            radius: 7; clip: true; color: root.colors.field
            S.Glyph { visible: art.status!==Image.Ready; anchors.centerIn: parent; text: "music_note"; color: root.colors.muted; font.pixelSize: 32 }
            Image {
                id: art
                anchors.fill: parent; source: R.Music.coverFor(root.player)
                fillMode: Image.PreserveAspectCrop; asynchronous: true
                sourceSize.width: 256; sourceSize.height: 256
            }
        }
        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            Text { Layout.fillWidth: true; text: R.Media.present ? R.Music.title : "Nothing playing"; color: root.colors.ink; font.pixelSize: 15; font.weight: Font.DemiBold; elide: Text.ElideRight }
            Text { Layout.fillWidth: true; text: R.Media.present ? R.Music.artist : "Open a music app"; color: root.colors.muted; font.pixelSize: 12; elide: Text.ElideRight }
            RowLayout {
                spacing: 4
                S.Tile { colors: root.colors; glyph: "skip_previous"; hint: "Previous"; implicitWidth: 30; implicitHeight: 30; enabled: !!root.player && root.player.canGoPrevious; onClicked: root.player.previous() }
                S.Tile {
                    colors: root.colors; glyph: R.Media.playing ? "pause" : "play_arrow"; hint: R.Media.playing ? "Pause" : "Play"
                    implicitWidth: 36; implicitHeight: 32; selected: true; enabled: !!root.player && (root.player.canPlay || root.player.canPause)
                    onClicked: R.Media.toggle()
                }
                S.Tile { colors: root.colors; glyph: "skip_next"; hint: "Next"; implicitWidth: 30; implicitHeight: 30; enabled: !!root.player && root.player.canGoNext; onClicked: root.player.next() }
            }
        }
    }
    RowLayout {
        visible: !root.compact && root.duration>0
        Layout.fillWidth: true; spacing: 6
        Text { text: R.Music.stamp(root.position); color: root.colors.muted; font.pixelSize: 10 }
        S.FluentSlider {
            colors: root.colors; Layout.fillWidth: true; Layout.preferredHeight: 24
            from: 0; to: Math.max(1,root.duration); value: Math.min(to,root.position)
            enabled: !!root.player && root.player.canSeek
            onMoved: if(!pressed && enabled) R.Music.seekPosition(value)
            onPressedChanged: if(!pressed && enabled) R.Music.seekPosition(value)
        }
        Text { text: R.Music.stamp(root.duration); color: root.colors.muted; font.pixelSize: 10 }
    }
}
