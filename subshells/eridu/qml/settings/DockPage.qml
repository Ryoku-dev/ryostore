import QtQuick
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../kit"

Column {
    signal leave()
    // Ryoku has a switch of its own above ours; asking for the dock here turns that on too
    Connections { target: Prefs; function onDockChanged() { if (Prefs.dock !== "off" && !ShellSettings.get("dock.enabled", false)) ShellSettings.patch("dock.enabled", true) } }
    Group {
        title: I18n.tr("Dock")
        Choice { key: "dock"; label: I18n.tr("When it shows"); note: I18n.tr("Hides: it comes back at the bottom edge and on an empty workspace"); options: [["auto", I18n.tr("Hides")], ["always", I18n.tr("Stays")], ["off", I18n.tr("Off")]] }
        Slider { key: "dockSize"; label: I18n.tr("Size"); from: 0.7; to: 1.3 }
        Switch { key: "dockNames"; label: I18n.tr("Names over the icons") }
        Switch { key: "dockAgent"; label: I18n.tr("The agent's own key"); note: I18n.tr("Tap it for a hello, right click it for the agent screen") }
    }
    Group {
        title: I18n.tr("Kept on the dock")
        Flow {
            width: parent.width; spacing: Look.px(10)
            Repeater {
                model: Ryoku.Dock.pinnedOrStarter()
                Rectangle {
                    id: pin
                    required property string modelData
                    width: Look.px(96); height: Look.px(104); radius: Look.px(20)
                    color: off.hot ? Look.rim : Look.shell
                    Behavior on color { ColorAnimation { duration: Look.snap } }
                    IconImage { source: Ryoku.Dock.iconFor(pin.modelData); implicitSize: Look.px(48); anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: Look.px(14) } }
                    Say { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(10) } width: parent.width - Look.px(12); horizontalAlignment: Text.AlignHCenter; size: 12; text: off.hot ? I18n.tr("Take off") : Ryoku.Dock.entryFor(pin.modelData)?.name ?? pin.modelData; color: off.hot ? Look.danger : Look.paper }
                    Press { id: off; anchors.fill: parent; activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: I18n.tr("Take off"); onActed: Ryoku.Dock.togglePin(pin.modelData) }
                }
            }
        }
        Say { width: parent.width; size: 13; color: Look.steel; wrapMode: Text.WordWrap; text: I18n.tr("To add one, open it and right click its icon on the dock. Drag icons on the dock to change their order.") }
    }
}
