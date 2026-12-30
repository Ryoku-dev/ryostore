import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../kit"

Column {
    id: root
    signal leave()
    Group {
        title: I18n.tr("Launcher")
        Choice { key: "columns"; label: I18n.tr("Tiles in a row"); options: [[0, I18n.tr("Fit")], [4, "4"], [5, "5"], [6, "6"]] }
        Switch { key: "lean"; label: I18n.tr("Leaning wall"); note: I18n.tr("Off sets the tiles straight") }
        Choice { key: "web"; label: I18n.tr("Web search"); note: I18n.tr("Start with ? to search the web"); options: [["duckduckgo", "Duck"], ["google", "Google"], ["brave", "Brave"], ["startpage", "Start"]] }
        Option {
            width: parent.width; label: I18n.tr("See it")
            Act { implicitHeight: Look.px(42); icon: "apps"; text: I18n.tr("Open"); onClicked: { root.leave(); Quickshell.execDetached(["ryoku-shell", "launcher"]) } }
        }
    }
}
