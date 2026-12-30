import QtQuick
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import "../kit"

Column {
    id: root
    signal leave()
    readonly property bool on: Prefs.stage !== "off"
    ClippingRectangle {
        id: card
        width: parent.width; height: Look.px(190); radius: Look.px(24)
        color: Qt.darker(Agents.accent, 1.5)
        Behavior on color { ColorAnimation { duration: Look.quick } }
        Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.10 }
        Say { x: -Look.px(10); anchors.verticalCenter: parent.verticalCenter; voice: "anton"; size: 210; text: Agents.current.name.toUpperCase(); color: Look.alpha(Look.readable(card.color), 0.13); elide: Text.ElideNone }
        Image { visible: Prefs.agent !== ""; source: Prefs.agent ? Qt.resolvedUrl("../select/faces/" + Prefs.agent + ".webp") : ""; height: card.height * 1.85; fillMode: Image.PreserveAspectFit; anchors { right: parent.right; rightMargin: Look.px(10); top: parent.top; topMargin: -card.height * 0.22 } mipmap: true }
        Column {
            x: Look.px(28); anchors.verticalCenter: parent.verticalCenter; spacing: Look.px(2)
            Say { size: 14; text: Agents.current.faction; color: Look.readable(card.color); opacity: 0.8 }
            Say { voice: "title"; size: 36; font.weight: Font.ExtraBold; text: Agents.current.full; color: Look.readable(card.color) }
            Item { width: 1; height: Look.px(10) }
            Act { icon: "groups"; text: I18n.tr("Choose an agent"); onClicked: { root.leave(); Stagehand.openSelect("") } }
        }
    }
    Item { width: 1; height: Look.px(20) }
    Group {
        title: I18n.tr("Stage")
        Choice { key: "stage"; label: I18n.tr("Agent on the desktop"); note: I18n.tr("Off gives the whole screen back to your windows"); options: [["left", I18n.tr("On")], ["off", I18n.tr("Off")]] }
        Choice { visible: root.on; key: "width"; label: I18n.tr("Width of the stage"); options: [["slim", I18n.tr("Slim")], ["normal", I18n.tr("Normal")], ["wide", I18n.tr("Wide")]] }
        Choice { visible: root.on; key: "pose"; label: I18n.tr("Camera"); options: [["full", I18n.tr("Whole")], ["close", I18n.tr("Close")]] }
        Switch { visible: root.on; key: "inside"; label: I18n.tr("Keep the agent off the windows"); note: I18n.tr("They step back while windows are open, and come forward on an empty workspace") }
    }
    Group {
        visible: root.on
        title: I18n.tr("The agent")
        Switch { key: "gaze"; label: I18n.tr("Looks at your pointer") }
        Switch { key: "talk"; label: I18n.tr("Says a line now and then") }
        Switch { key: "spin"; label: I18n.tr("Spins when the workspace changes") }
        Switch { key: "crawl"; label: I18n.tr("Moving name behind the agent") }
    }
}
