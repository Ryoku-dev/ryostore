import QtQuick
import Ryoku.Ui.Singletons
import shell.modules.desktop.Singletons as Desk
import "../kit"

Column {
    id: root
    signal leave()
    Group {
        title: I18n.tr("On the desktop")
        Option {
            width: parent.width; label: I18n.tr("All of Eridu's widgets"); note: I18n.tr("Places the set at the right edge. Ryoku's own step aside and come back when you turn this off.")
            Flip { label: parent.parent.label ?? ""; on: Stagehand.furnished; onToggled: v => Stagehand.furnish(v, root.Window.window?.screen ?? Stagehand.screenFor("")) }
        }
    }
    Group {
        title: I18n.tr("One by one")
        Repeater {
            model: [["eriduClock", I18n.tr("Clock")], ["eriduDisc", I18n.tr("Disc player")], ["eriduWeather", I18n.tr("Weather")], ["eriduSchedule", I18n.tr("Month")], ["eriduAgent", I18n.tr("Agent card")]]
            Option {
                required property var modelData
                width: root.width; label: modelData[1]
                Flip { label: modelData[1]; on: Desk.Config.get(modelData[0] + "Enabled", ""); onToggled: v => Desk.Config.setManyFor("", { [modelData[0] + "Enabled"]: v }) }
            }
        }
        Say { width: parent.width; size: 13; color: Look.steel; wrapMode: Text.WordWrap; text: I18n.tr("Drag a widget on the desktop to move it, right click it for its own options.") }
    }
}
