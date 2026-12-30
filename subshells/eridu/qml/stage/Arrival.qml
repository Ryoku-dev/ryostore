import QtQuick
import Ryoku.Ui.Singletons
import "../kit"

// The stage while nobody is on it: an invitation, or the agent on their way.
Item {
    id: root
    signal pickAsked()
    readonly property bool coming: Agents.busy !== ""
    readonly property var who: Agents.byId(Agents.busy)
    readonly property var steps: ({ fetching: I18n.tr("On the way"), unpacking: I18n.tr("Unpacking"), reading: I18n.tr("Unpacking"), shaping: I18n.tr("Getting dressed"), dressing: I18n.tr("Getting dressed"), rehearsing: I18n.tr("Rehearsing the moves"), ready: I18n.tr("Ready") })
    Column {
        anchors.centerIn: parent
        width: parent.width - Look.px(56)
        spacing: Look.px(14)
        Item {
            width: parent.width; height: Look.px(190)
            Say { visible: !root.coming; voice: "anton"; size: 120; text: "EMPTY"; color: Look.dark ? "#E8E8E8" : Look.paper; anchors.centerIn: parent; rotation: -8 }
            Row {
                visible: root.coming; anchors.centerIn: parent
                Say { voice: "anton"; size: 150; text: String(Math.round(Agents.progress * 100)).padStart(2, "0") }
                Say { voice: "stamp"; size: 40; text: "%"; anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(36) }
            }
        }
        Meter { width: parent.width; height: Look.px(20); visible: root.coming; part: Agents.progress; count: 22 }
        Say {
            width: parent.width; horizontalAlignment: Text.AlignHCenter; voice: "act"; size: 20
            text: root.coming ? (root.who?.name ?? "") + "  /  " + (root.steps[Agents.step] || "") : Agents.trouble || I18n.tr("Nobody is on stage yet")
        }
        Act { visible: !root.coming; anchors.horizontalCenter: parent.horizontalCenter; primary: true; icon: "group"; text: I18n.tr("Choose an agent"); onClicked: root.pickAsked() }
    }
}
