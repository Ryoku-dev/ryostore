import QtQuick
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// A disc in its slot with the track beside it; without music, the name of the window in front.
Item {
    id: root
    signal clicked()
    property real maxWidth: 400
    property bool shown: true
    readonly property bool music: Ryoku.Media.present
    readonly property string words: music ? Ryoku.Media.player.trackTitle : Wm.focusedWindow?.title ?? ""
    readonly property string sub: music ? Ryoku.Media.player.trackArtist || "" : ""
    visible: shown && words !== "" && maxWidth > Look.px(120)
    implicitWidth: Math.min(maxWidth, Look.px(430), a.implicitWidth + (sub ? b.implicitWidth + Look.px(8) : 0) + Look.px(music ? 72 : 42)); implicitHeight: Look.px(40)
    Behavior on implicitWidth { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
    Accessible.role: Accessible.Button; Accessible.name: words
    Capsule { visible: root.music; anchors.fill: parent; rim: Look.px(3); rimColor: press.hot ? Look.rimHi : Look.rim; fill: Look.panel; dotted: true }
    Item {
        id: disc
        visible: root.music
        width: Look.px(46); height: width; x: -Look.px(4); anchors.verticalCenter: parent.verticalCenter
        Rectangle { anchors.fill: parent; radius: width / 2; color: "#0a0a0a"; border.width: Look.px(3); border.color: press.hot ? Look.rimHi : Look.rim }
        ClippingRectangle {
            anchors.centerIn: parent; width: parent.width - Look.px(10); height: width; radius: width / 2; color: Look.shell
            Image { anchors.fill: parent; source: Ryoku.Media.player?.trackArtUrl ?? ""; sourceSize: Qt.size(96, 96); fillMode: Image.PreserveAspectCrop; asynchronous: true }
            Rectangle { anchors.centerIn: parent; width: Look.px(11); height: width; radius: width / 2; color: "#0a0a0a"; border.width: Look.px(2); border.color: Look.voltA }
            RotationAnimator on rotation { running: root.music && root.visible && !Look.calm; paused: running && !Ryoku.Media.playing; from: 0; to: 360; duration: 5200; loops: Animation.Infinite }
        }
    }
    Say {
        id: a
        x: root.music ? Look.px(50) : Look.px(20)
        width: Math.min(implicitWidth, root.width - x - Look.px(20))
        anchors.verticalCenter: parent.verticalCenter
        voice: root.music ? "act" : "body"; size: root.music ? 15 : 14; text: root.words; color: root.music ? Look.paper : Look.steel
    }
    Say {
        id: b
        x: a.x + a.width + Look.px(8); width: Math.min(implicitWidth, root.width - x - Look.px(20))
        visible: root.sub !== "" && width > Look.px(24)
        anchors.verticalCenter: a.verticalCenter; size: 13; color: Look.steel; text: root.sub
    }
    Press { id: press; anchors.fill: parent; enabled: root.music; acceptedButtons: Qt.LeftButton | Qt.MiddleButton; onActed: m => m && m.button === Qt.MiddleButton ? Ryoku.Media.toggle() : root.clicked() }
}
