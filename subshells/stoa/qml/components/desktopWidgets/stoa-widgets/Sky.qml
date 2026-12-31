import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// Tonight's moon, with the weather beside it when Ryoku has one.
Card {
    id: root
    readonly property bool ok: Ryoku.Weather.available
    implicitWidth: Look.px(ok ? 400 : 230); implicitHeight: Look.px(230)
    SystemClock { id: clock; precision: SystemClock.Hours }
    Moon { width: parent.height; anchors.right: parent.right; day: clock.date }
    Say { visible: root.ok; voice: "micro"; text: Ryoku.Weather.city; width: Look.px(160) }
    Say { visible: root.ok; y: Look.px(14); voice: "gothic"; size: 104; text: Ryoku.Weather.tempNow + "°" }
    Say { visible: root.ok; anchors.bottom: parent.bottom; voice: "serif"; size: 26; width: Look.px(165); wrapMode: Text.WordWrap; maximumLineCount: 2; text: Ryoku.Weather.conditionText }
}
