import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The agent's card, with this computer's load as their base stats.
Plate {
    id: root
    readonly property bool portrait: opts.portrait !== false
    readonly property var who: Agents.current
    implicitWidth: Look.px(360); implicitHeight: Look.px(portrait ? 470 : 250)

    Component.onCompleted: Ryoku.StatsFeed.setActive(root, true)
    Component.onDestruction: Ryoku.StatsFeed.setActive(root, false)

    function pct(v) { return Math.round(Math.max(0, Math.min(1, v)) * 100) + "%" }

    Slab {
        visible: root.portrait
        x: Look.px(10); width: parent.width - Look.px(20); height: Look.px(214)
        lean: 0.1; radius: Look.px(18); color: Agents.accent
        Backdrop { anchors.fill: parent; anchors.margins: Look.px(14); word: root.who.name; size: 90; running: false; tone: Qt.rgba(0, 0, 0, 0.22) }
        Image {
            id: pic
            anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
            width: parent.width; height: parent.height * 1.18     // the art has air above the head
            source: root.who.id ? Qt.resolvedUrl("../../../select/faces/" + root.who.id + ".webp") : ""
            fillMode: Image.PreserveAspectFit; asynchronous: true
            sourceSize.height: height * 2
        }
        Say { visible: pic.status !== Image.Ready; anchors.centerIn: parent; voice: "anton"; size: 64; text: "?"; color: Look.readable(Agents.accent) }
    }
    Column {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        spacing: Look.px(6)
        Item {
            width: parent.width; height: Look.px(38)
            Say { voice: "title"; size: 26; width: parent.width - sign.width - Look.px(8); height: parent.height; text: root.who.full }
            Element { id: sign; kind: root.who.element; size: 30; anchors { right: parent.right; verticalCenter: parent.verticalCenter } }
        }
        Say { voice: "micro"; width: parent.width; text: root.who.faction; bottomPadding: Look.px(4) }
        Stat { width: parent.width; label: I18n.tr("Processor"); icon: "memory"; value: root.pct(Ryoku.Sysinfo.cpu); part: Ryoku.Sysinfo.cpu; marked: part > 0.85 }
        Stat {
            width: parent.width; label: I18n.tr("Graphics"); icon: "developer_board"
            readonly property bool has: Ryoku.StatsFeed.gpuAvailable
            part: has ? Ryoku.StatsFeed.gpuPct / 100 : 0; value: has ? root.pct(part) : "—"; marked: part > 0.85
        }
        Stat { width: parent.width; label: I18n.tr("Memory"); icon: "memory_alt"; value: root.pct(Ryoku.Sysinfo.mem); part: Ryoku.Sysinfo.mem; marked: part > 0.85 }
        Stat {
            width: parent.width; label: I18n.tr("Disk"); icon: "hard_drive"
            readonly property bool has: Ryoku.StatsFeed.diskTotalGiB > 0
            part: has ? Ryoku.StatsFeed.diskUsedGiB / Ryoku.StatsFeed.diskTotalGiB : 0; value: has ? root.pct(part) : "—"; marked: part > 0.9
        }
    }
}
