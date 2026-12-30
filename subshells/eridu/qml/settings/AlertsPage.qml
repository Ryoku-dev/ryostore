import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../kit"

Column {
    id: root
    signal leave()
    readonly property var places: [["Left", I18n.tr("Left")], ["Center", I18n.tr("Middle")], ["Right", I18n.tr("Right")], ["BottomRight", I18n.tr("Low right")]]
    component Shell: Option {
        id: row
        property string path
        width: parent?.width ?? 0
        Flip { label: row.label; on: ShellSettings.get(row.path, true); onToggled: v => ShellSettings.patch(row.path, v) }
    }
    Group {
        title: I18n.tr("Messages")
        Option {
            width: parent.width; label: I18n.tr("Where they appear")
            Tabs {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(Look.px(112) * 4, root.width * 0.52); size: 14
                model: root.places.map(p => p[1])
                index: Math.max(0, root.places.findIndex(p => p[0] === ShellSettings.get("notifications.notification_position", "Right")))
                onChosen: i => ShellSettings.patch("notifications.notification_position", root.places[i][0])
            }
        }
        Option {
            width: parent.width; label: I18n.tr("Do not disturb"); note: I18n.tr("Messages wait in the control menu")
            Flip { label: I18n.tr("Do not disturb"); on: Ryoku.Flags.dnd; onToggled: v => Ryoku.Flags.dnd = v }
        }
        Shell { path: "notifications.critical_bypass_dnd"; label: I18n.tr("Urgent ones still come through") }
        Shell { path: "notifications.show_images"; label: I18n.tr("Show pictures") }
        Option {
            width: parent.width; label: I18n.tr("See one")
            Act { implicitHeight: Look.px(42); icon: "campaign"; text: I18n.tr("Send"); onClicked: Quickshell.execDetached(["notify-send", "-a", "Eridu", Agents.current.name, Agents.current.line || I18n.tr("Testing, testing.")]) }
        }
    }
}
