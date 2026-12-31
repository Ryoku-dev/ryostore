import QtQuick
import Ryoku.Ui.Singletons
import "../kit"

Column {
    id: root
    Tick { key: "poster"; label: I18n.tr("Poster on the left"); note: I18n.tr("Windows leave it its own room.") }
    Choice { key: "width"; label: I18n.tr("Its width"); options: [["slim", I18n.tr("Slim")], ["normal", I18n.tr("Normal")], ["wide", I18n.tr("Wide")]] }
    Row_ { label: I18n.tr("Which one hangs there"); note: Prefs.series === "each" ? I18n.tr("Every workspace has its own. Press one below to hang it everywhere.") : I18n.tr("The same on every workspace."); Key { text: I18n.tr("One for each workspace"); on: Prefs.series === "each"; onClicked: Prefs.set("series", "each") } }
    Item { width: 1; height: Look.px(20) }
    Grid {
        id: wall
        width: parent.width; columns: 5; spacing: Look.px(14)
        Repeater {
            model: Posters.all
            Item {
                id: one
                required property var modelData
                required property int index
                readonly property bool on: Prefs.series === modelData.id
                width: (wall.width - 4 * wall.spacing) / 5; height: width * 1.42
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton; Accessible.name: modelData.word; Accessible.checked: on; Accessible.onPressAction: Prefs.set("series", modelData.id)
                Keys.onReturnPressed: Prefs.set("series", modelData.id)
                Keys.onSpacePressed: Prefs.set("series", modelData.id)
                Mini { anchors.fill: parent; p: one.modelData; lit: press.containsMouse || one.on }
                Rectangle { anchors.fill: parent; color: "transparent"; border.width: one.activeFocus ? 2 : 1; border.color: one.on || one.activeFocus || press.containsMouse ? Look.paper : Look.line }
                Say { visible: Prefs.series === "each"; anchors { right: parent.right; bottom: parent.bottom; margins: Look.px(7) } voice: "gothic"; size: 26; text: String(one.index + 1).padStart(2, "0") }
                Scrawl { kind: "circle"; on: one.on; anchors.fill: parent; anchors.margins: -Look.px(6); ink: Look.red; thick: Look.px(4); seed: one.index + 2 }
                Press { id: press; anchors.fill: parent; onActed: Prefs.set("series", one.modelData.id) }
            }
        }
    }
}
