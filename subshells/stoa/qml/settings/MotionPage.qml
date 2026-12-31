import QtQuick
import Ryoku.Ui.Singletons
import "../kit"

Column {
    Choice { key: "motion"; label: I18n.tr("How much moves"); note: ({ full: I18n.tr("Everything is drawn, torn and pressed in front of you."), calm: I18n.tr("Short and quiet, nothing trembles."), still: I18n.tr("Nothing moves.") })[Prefs.motion] ?? ""; options: [["full", I18n.tr("Full")], ["calm", I18n.tr("Calm")], ["still", I18n.tr("Still")]] }
    Range { key: "size"; label: I18n.tr("Size of everything"); from: 0.8; to: 1.3 }
    Item { width: 1; height: Look.px(26) }
    Item {
        width: parent.width; height: Look.px(250)
        Horse { id: horse; width: Look.px(330); height: Look.px(200); load: Prefs.motion === "full" ? 0.8 : 0.2 }
        Column {
            x: Look.px(370); width: parent.width - x; spacing: Look.px(10)
            Say { width: parent.width; voice: "serif"; size: 30; wrapMode: Text.WordWrap; text: I18n.tr("The horse is Annie G., photographed step by step by Muybridge and printed in 1887. It runs as fast as your processor works.") }
        }
    }
}
