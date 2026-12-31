import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

Card {
    id: root
    readonly property var pl: Ryoku.Media.player
    readonly property bool has: Ryoku.Media.present
    pad: Look.px(12)
    implicitWidth: Look.px(460); implicitHeight: Look.px(180)
    Etching { id: cover; width: height; height: parent.height; source: root.has && root.pl.trackArtUrl ? root.pl.trackArtUrl : Look.art("hand"); how: Prefs.prints === "grain" ? "grain" : "dots"; colour: Prefs.prints === "colour" && root.has ? 1 : 0; wide: 400 }
    Item {
        x: cover.width + Look.px(16); width: parent.width - x; height: parent.height
        Say { width: parent.width; voice: "gothic"; size: 36; height: Look.px(68); wrapMode: Text.WordWrap; maximumLineCount: 2; fontSizeMode: Text.Fit; minimumPixelSize: Look.px(20); lineHeight: 0.9; text: root.has ? root.pl.trackTitle : I18n.tr("Nothing playing") }
        Say { y: Look.px(70); width: parent.width; voice: "serif"; size: 20; color: Look.ash; text: root.has ? root.pl.trackArtist : "" }
        Row {
            anchors.bottom: parent.bottom; spacing: Look.px(6)
            Key { icon: "skip_previous"; bare: true; Accessible.name: I18n.tr("Previous"); enabled_: root.pl?.canGoPrevious ?? false; onClicked: root.pl.previous() }
            Key { icon: Ryoku.Media.playing ? "pause" : "play_arrow"; on: Ryoku.Media.playing; Accessible.name: I18n.tr("Play or pause"); enabled_: root.has; onClicked: Ryoku.Media.toggle() }
            Key { icon: "skip_next"; bare: true; Accessible.name: I18n.tr("Next"); enabled_: root.pl?.canGoNext ?? false; onClicked: root.pl.next() }
        }
        Wave { anchors { right: parent.right; bottom: parent.bottom } width: parent.width - Look.px(140); height: Look.px(32) }
    }
}
