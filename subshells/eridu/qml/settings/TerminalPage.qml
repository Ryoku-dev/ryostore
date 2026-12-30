import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../kit"
import "../stage"

Column {
    id: root
    signal leave()
    Group {
        title: I18n.tr("Terminal greeting")
        Option {
            width: parent.width; label: I18n.tr("Eridu's fastfetch"); note: I18n.tr("The agent's card and this computer's file, each time a terminal opens. Off gives you your own back.")
            Flip { label: I18n.tr("Eridu's fastfetch"); on: Prefs.terminal; onToggled: v => { Prefs.set("terminal", v); Quickshell.execDetached([Agents.tool, "terminal", !v ? "off" : Look.dark ? "on" : "light"]) } }
        }
        Option {
            width: parent.width; label: I18n.tr("See it")
            Act { implicitHeight: Look.px(42); icon: "terminal"; text: I18n.tr("Open"); onClicked: { root.leave(); Quickshell.execDetached(["ryoku-terminal"]) } }
        }
    }
    Item {
        width: parent.width; height: card.height * card.scale + Look.px(10)
        TerminalCard { id: card; anchors.horizontalCenter: parent.horizontalCenter; transformOrigin: Item.Top; scale: Look.px(440) / height; opacity: Prefs.terminal ? 1 : 0.4; layer.enabled: !Prefs.terminal }
    }
}
