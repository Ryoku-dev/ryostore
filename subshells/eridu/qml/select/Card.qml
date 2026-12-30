import QtQuick
import Ryoku.Ui.Singletons
import "../kit"

// AGENT INFO: the header block, the stat pills, and the one thing to do.
Item {
    id: root
    property var agent: Agents.none
    readonly property bool here: Agents.isReady(agent.id)
    readonly property bool shut: !root.here && !Agents.isOpen(agent.id)
    readonly property bool coming: Agents.busy === agent.id
    signal takeAsked()
    signal forgetAsked()
    implicitHeight: body.height + Look.px(24)
    Housing { anchors.fill: parent }
    Column {
        id: body
        x: Look.px(12); y: Look.px(12); width: parent.width - x * 2
        spacing: Look.px(8)
        Rectangle {
            width: parent.width; height: Look.px(158); radius: Look.px(22); color: Look.panel
            Pattern { anchors.fill: parent; anchors.margins: Look.px(8) }
            Say { x: Look.px(20); y: Look.px(12); voice: "micro"; size: 13; text: "Agent info" }
            Column {
                x: Look.px(20); width: parent.width - Look.px(40); anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(14)
                Say { width: parent.width; size: 14; color: Look.steel; text: root.agent.faction }
                Say { width: parent.width; voice: "title"; size: 32; fontSizeMode: Text.HorizontalFit; minimumPixelSize: Look.px(18); font.weight: Font.ExtraBold; text: root.agent.full }
                Say { width: parent.width; size: 14; font.weight: Font.Medium; color: Look.steel; text: root.agent.line; wrapMode: Text.WordWrap; maximumLineCount: 2; height: Look.px(40); verticalAlignment: Text.AlignTop }
            }
        }
        Capsule {
            width: parent.width; height: Look.px(50); rimColor: Look.rim
            Row {
                anchors.centerIn: parent; spacing: Look.px(12)
                Element { kind: root.agent.element; size: 24; anchors.verticalCenter: parent.verticalCenter }
                Say { voice: "act"; size: 17; text: root.agent.element.charAt(0).toUpperCase() + root.agent.element.slice(1) }
                Slab { width: Look.px(4); height: Look.px(24); lean: 0.4; radius: 0; color: Look.rimHi; anchors.verticalCenter: parent.verticalCenter }
                Say { voice: "act"; size: 17; text: root.agent.role }
            }
        }
        Stat { width: parent.width; label: I18n.tr("Model by"); value: root.agent.by ?? "" }
        Stat { width: parent.width; label: I18n.tr("Rights"); value: "miHoYo" }
        Stat { width: parent.width; label: root.here ? I18n.tr("On this computer") : root.shut ? I18n.tr("Rehearsing") : I18n.tr("Download"); value: root.here ? I18n.tr("Ready") : root.shut ? I18n.tr("Later") : Math.round((root.agent.bytes ?? 0) / 1048576) + " MB"; marked: !root.here }
        Stat { width: parent.width; visible: Agents.trouble !== ""; label: Agents.trouble; marked: true }
        Item {
            width: parent.width; height: Look.px(56)
            Meter { visible: root.coming; anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: Look.px(24); part: Agents.progress; count: 26 }
            Act {
                visible: !root.coming
                anchors.bottom: parent.bottom
                width: parent.width - (drop.visible ? drop.width + Look.px(8) : 0)
                primary: true; enabled_: root.here || (!root.shut && Agents.busy === "")
                icon: root.here ? "play_arrow" : root.shut ? "lock" : "download"
                text: root.here ? (root.agent.id === Prefs.agent ? I18n.tr("Say hello") : I18n.tr("On stage")) : root.shut ? I18n.tr("Coming later") : I18n.tr("Fetch from the official page")
                onClicked: root.takeAsked()
            }
            Dial { id: drop; visible: root.here && root.agent.id !== Prefs.agent; size: 46; icon: "delete"; tip: I18n.tr("Remove from this computer"); anchors { right: parent.right; bottom: parent.bottom } onClicked: root.forgetAsked() }
        }
    }
}
