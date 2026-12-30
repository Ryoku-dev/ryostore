import QtQuick
import Ryoku.Ui.Singletons
import "../kit"

Column {
    signal leave()
    Group {
        title: I18n.tr("Bar")
        Choice { key: "bar"; label: I18n.tr("When it shows"); note: I18n.tr("Hides: move the pointer to the top edge to bring it back"); options: [["always", I18n.tr("Stays")], ["auto", I18n.tr("Hides")]] }
    }
    Group {
        title: I18n.tr("Clock")
        Choice { key: "clock"; label: I18n.tr("Hours"); options: [["auto", I18n.tr("Yours")], ["24", "24"], ["12", "12"]] }
        Switch { key: "seconds"; label: I18n.tr("Show seconds") }
    }
    Group {
        title: I18n.tr("What is on it")
        Switch { key: "barMedia"; label: I18n.tr("Music and window title") }
        Switch { key: "barTray"; label: I18n.tr("Tray icons") }
        Switch { key: "barLoad"; label: I18n.tr("Processor and memory"); note: I18n.tr("Shown on screens wide enough for them") }
        Switch { key: "barSound"; label: I18n.tr("Volume") }
    }
}
