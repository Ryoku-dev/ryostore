import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// What plays, with its live line; without music, the name of the window in front.
Item {
    id: root
    signal clicked()
    property real limit: 400
    readonly property bool music: Prefs.barMedia && Ryoku.Media.present
    readonly property string words: music ? Ryoku.Media.player.trackTitle : Wm.focusedWindow?.title ?? ""
    readonly property string sub: music ? Ryoku.Media.player.trackArtist || "" : ""
    visible: words !== "" && limit > Look.px(120)
    width: Math.min(limit, row.width)
    Accessible.role: Accessible.Button; Accessible.name: words
    Row {
        id: row
        height: parent.height; spacing: Look.px(10)
        Wave { visible: root.music; width: Look.px(54); height: Look.px(18); anchors.verticalCenter: parent.verticalCenter }
        Say { id: a; width: Math.min(implicitWidth, root.limit * 0.6, Look.px(360)); anchors.verticalCenter: parent.verticalCenter; voice: root.music ? "gothic" : "micro"; size: root.music ? 19 : 10.5; text: root.words; color: press.containsMouse || root.music ? Look.paper : Look.ash }
        Say { visible: root.sub !== ""; width: Math.min(implicitWidth, root.limit * 0.25, Look.px(200)); anchors.verticalCenter: parent.verticalCenter; voice: "micro"; text: root.sub }
    }
    Scrawl { kind: "line"; on: press.containsMouse && root.music; width: parent.width; height: Look.px(6); anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(3); span: 220; thick: Look.px(1.8) }
    Press { id: press; anchors.fill: parent; enabled: root.music; acceptedButtons: Qt.LeftButton | Qt.MiddleButton; onActed: m => m && m.button === Qt.MiddleButton ? Ryoku.Media.toggle() : root.clicked() }
}
