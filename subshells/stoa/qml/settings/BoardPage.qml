import QtQuick
import Ryoku.Ui as RyokuUi
import Ryoku.Ui.Singletons
import "../kit"

Column {
    Row_ {
        id: colours
        label: I18n.tr("Colours"); note: I18n.tr("Ink is white on black, paper is black on white. The wallpaper gives both a tint.")
        readonly property var sets: ["stoa-ink", "stoa-paper", "Wallpaper"]
        RyokuUi.ShellSetting { id: theme; path: "theme.theme"; fallback: "" }
        Tabs { size: 12.5; model: [I18n.tr("Ink"), I18n.tr("Paper"), I18n.tr("From the wallpaper")]; index: colours.sets.indexOf(String(theme.value)); onChosen: i => ShellSettings.patch("theme.theme", colours.sets[i]) }
    }
    Tick { key: "board"; label: I18n.tr("Printed board behind the windows"); note: I18n.tr("Off shows your wallpaper there.") }
    Tick { key: "quotes"; label: I18n.tr("Words of the dead"); note: I18n.tr("Marcus Aurelius, Seneca and the others on the posters.") }
    Range { key: "wear"; label: I18n.tr("Worn ink"); note: I18n.tr("How much has come off the big letters.") }
    Choice { key: "prints"; label: I18n.tr("App icons and covers"); note: I18n.tr("They turn to colour under the pointer."); options: [["dots", I18n.tr("Dots")], ["grain", I18n.tr("Grain")], ["colour", I18n.tr("Colour")]] }
}
