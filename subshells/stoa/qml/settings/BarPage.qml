import QtQuick
import Ryoku.Ui.Singletons
import "../kit"

Column {
    Choice { key: "bar"; label: I18n.tr("Bar"); options: [["always", I18n.tr("Stays")], ["auto", I18n.tr("Hides")]] }
    Choice { key: "clock"; label: I18n.tr("Hours"); options: [["auto", I18n.tr("As in Ryoku")], ["24", "24"], ["12", "12"]] }
    Tick { key: "seconds"; label: I18n.tr("Seconds in the clock") }
    Tick { key: "barMedia"; label: I18n.tr("What plays") }
    Tick { key: "barTray"; label: I18n.tr("Tray icons") }
    Choice { key: "dock"; label: I18n.tr("Dock"); note: I18n.tr("Hides goes away while a window needs its place."); options: [["auto", I18n.tr("Hides")], ["always", I18n.tr("Stays")], ["off", I18n.tr("Off")]] }
    Range { key: "dockSize"; label: I18n.tr("Size of the dock"); from: 0.75; to: 1.4 }
    Choice { key: "web"; label: I18n.tr("The launcher searches the web with"); options: [["duckduckgo", "DuckDuckGo"], ["google", "Google"], ["brave", "Brave"]] }
}
