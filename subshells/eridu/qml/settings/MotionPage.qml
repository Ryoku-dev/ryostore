import QtQuick
import Ryoku.Ui.Singletons
import "../kit"

Column {
    id: root
    signal leave()
    Group {
        title: I18n.tr("Motion")
        Choice { key: "motion"; label: I18n.tr("How much moves"); note: I18n.tr("Calm stops everything that loops. Still also stops openings."); options: [["full", I18n.tr("Full")], ["calm", I18n.tr("Calm")], ["still", I18n.tr("Still")]] }
        Choice { key: "fps"; label: I18n.tr("Agent at rest"); note: I18n.tr("Frames per second while she holds a pose. Turns stay smooth. On battery it is 20 at most."); options: [[15, "15"], [30, "30"], [60, "60"]] }
    }
    Group {
        visible: Prefs.stage !== "off" && Agents.has
        title: I18n.tr("Try it")
        Row {
            spacing: Look.px(10)
            Act { icon: "waving_hand"; text: I18n.tr("Wave"); onClicked: Stagehand.cue("hello") }
            Act { icon: "360"; text: I18n.tr("Spin"); onClicked: Stagehand.cue("spinR") }
        }
    }
}
