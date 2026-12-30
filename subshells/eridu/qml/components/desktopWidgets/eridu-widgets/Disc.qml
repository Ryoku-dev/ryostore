import QtQuick
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// Now playing as a drive disc. Click the disc to play or pause, the arrows to skip.
Plate {
    id: root
    readonly property var player: Ryoku.Media.present ? Ryoku.Media.player : null
    readonly property bool playing: player !== null && player.isPlaying
    implicitWidth: Look.px(480); implicitHeight: Look.px(190)
    Accessible.role: Accessible.Button
    Accessible.name: player ? player.trackTitle : I18n.tr("Nothing playing")

    function tapped(x, y) {
        if (!player) return;
        if (x < Look.px(172)) { if (player.canTogglePlaying) player.togglePlaying(); }
        else if (y > height - Look.px(72)) {
            if (x > width - Look.px(70)) { if (player.canGoNext) player.next(); }
            else if (x > width - Look.px(130)) { if (player.canGoPrevious) player.previous(); }
        }
    }

    Item {
        id: disc
        width: Look.px(154); height: width
        Rectangle { anchors.fill: parent; radius: width / 2; color: Look.hair; border.width: Look.px(3); border.color: Look.rim }
        Repeater {
            model: 3
            Rectangle {
                required property int index
                anchors.centerIn: parent; width: disc.width - Look.px(18 + index * 14); height: width; radius: width / 2
                color: "transparent"; border.width: 1; border.color: Look.rim
            }
        }
        ClippingRectangle {
            id: label
            anchors.centerIn: parent; width: Look.px(92); height: width; radius: width / 2
            color: Agents.accent
            Image { id: art; anchors.fill: parent; source: root.player?.trackArtUrl || ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(200, 200) }
            RotationAnimation on rotation { running: root.playing && root.visible && !Look.calm; from: label.rotation; to: label.rotation + 360; duration: 6000; loops: Animation.Infinite }
        }
        Rectangle { anchors.centerIn: parent; width: Look.px(22); height: width; radius: width / 2; color: Look.void_; border.width: Look.px(3); border.color: Look.rimHi }
        Icon { visible: root.player !== null && !root.playing; anchors.centerIn: parent; name: "play_arrow"; size: 48; color: Look.voltA }
    }
    Item {
        anchors { left: disc.right; leftMargin: Look.px(18); right: parent.right; top: parent.top; bottom: parent.bottom }
        Say { voice: "micro"; text: root.playing ? I18n.tr("Now playing") : root.player ? I18n.tr("Paused") : I18n.tr("Drive disc"); color: root.playing ? Look.voltA : Look.mute }
        Say { y: Look.px(24); width: parent.width; voice: "act"; size: 23; text: root.player ? root.player.trackTitle : I18n.tr("Nothing playing") }
        Say { y: Look.px(60); width: parent.width; color: Look.steel; text: root.player ? root.player.trackArtist : I18n.tr("The slot is empty.") }
        Row {
            visible: root.player !== null
            anchors { right: parent.right; bottom: parent.bottom }
            spacing: Look.px(20)
            Repeater {
                model: ["skip_previous", "skip_next"]
                Capsule {
                    required property string modelData
                    width: Look.px(44); height: width; rim: Look.px(3); fill: Look.panel
                    Icon { anchors.centerIn: parent; name: modelData; size: 24; color: Look.paper }
                }
            }
        }
    }
}
