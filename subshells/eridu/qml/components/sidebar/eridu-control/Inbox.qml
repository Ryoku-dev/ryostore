pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The message history, grouped by sender.
Item {
    id: root
    property bool open: false
    signal acted()
    property bool sweeping: false

    // flat rows: a head for every sender, then their messages, newest sender first
    readonly property var rows: {
        const groups = new Map();
        for (const n of Ryoku.Notifs.inbox) {
            const app = n.appName || I18n.tr("System");
            if (!groups.has(app)) groups.set(app, []);
            groups.get(app).push(n);
        }
        const out = [];
        for (const [app, list] of groups) {
            out.push({ head: true, app: app, list: list, n: list[0] });
            for (const n of list) out.push({ head: false, app: app, n: n });
        }
        return out;
    }
    function icon(n) {
        if (!n) return "";
        return Ryoku.Notifs.imageUrl(n.image, false) || Ryoku.Notifs.imageUrl(n.appIcon, true) || Ryoku.Icons.appIcon(n.desktopEntry || n.appName || "");
    }
    function follow(n) {
        const a = (n.actions || []).find(x => x.identifier === "default");
        if (!a) return;
        a.invoke();
        root.acted();
    }
    onRowsChanged: Ryoku.Notifs.markSeen()

    Timer { id: sweep; interval: Look.ms(420); onTriggered: { Ryoku.Notifs.clearAll(); root.sweeping = false } }

    Row {
        id: bar
        width: parent.width; height: Look.px(46); spacing: Look.px(10)
        Say { width: parent.width - clear.width - quiet.width - parent.spacing * 2; anchors.verticalCenter: parent.verticalCenter; voice: "micro"; size: 13; text: Ryoku.Toggles.dnd ? I18n.tr("Quiet is on: new ones wait here") : I18n.tr("Messages %1").arg(Ryoku.Notifs.inbox.length) }
        Dial { id: quiet; anchors.verticalCenter: parent.verticalCenter; icon: "do_not_disturb_on"; tip: I18n.tr("Quiet"); on: Ryoku.Toggles.dnd; press.activeFocusOnTab: true; onClicked: Ryoku.Toggles.toggleDnd() }
        Act { id: clear; anchors.verticalCenter: parent.verticalCenter; height: Look.px(42); icon: "delete_sweep"; disk: Look.danger; text: I18n.tr("Clear all"); Keys.onReturnPressed: press.fire(); enabled_: Ryoku.Notifs.inbox.length > 0 && !root.sweeping; onClicked: { root.sweeping = true; sweep.restart() } }
    }
    ListView {
        id: list
        anchors { top: bar.bottom; topMargin: Look.px(8); bottom: parent.bottom }
        width: parent.width; clip: true; spacing: Look.px(8)
        boundsBehavior: Flickable.StopAtBounds
        model: root.rows
        activeFocusOnTab: count > 0
        keyNavigationEnabled: true
        currentIndex: 0
        Keys.onReturnPressed: { const r = root.rows[currentIndex]; if (r && !r.head) root.follow(r.n) }
        Keys.onDeletePressed: { const r = root.rows[currentIndex]; if (!r) return; r.head ? r.list.slice().forEach(Ryoku.Notifs.dismiss) : Ryoku.Notifs.dismiss(r.n) }

        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            readonly property bool head: modelData.head
            readonly property var n: modelData.n
            readonly property bool picked: list.activeFocus && list.currentIndex === index
            width: list.width
            height: head ? Look.px(34) : card.height
            x: 0; opacity: 1
            states: State { when: root.sweeping; PropertyChanges { cell.x: list.width; cell.opacity: 0 } }
            transitions: Transition {
                to: "*"
                SequentialAnimation {
                    PauseAnimation { duration: Look.ms(Math.min(cell.index, 8) * 28) }
                    NumberAnimation { properties: "x,opacity"; duration: Look.ms(180); easing.type: Easing.InCubic }
                }
            }

            Item {
                visible: cell.head; anchors.fill: parent
                ClippingRectangle {
                    id: appIcon
                    x: Look.px(4); width: Look.px(24); height: width; radius: width / 2; color: Look.shell; anchors.verticalCenter: parent.verticalCenter
                    Image { id: ai; anchors.fill: parent; source: cell.head ? Ryoku.Notifs.imageUrl(cell.n?.appIcon, true) || Ryoku.Icons.appIcon(cell.n?.desktopEntry || cell.modelData.app) : ""; sourceSize: Qt.size(48, 48); asynchronous: true }
                    Say { anchors.centerIn: parent; visible: ai.status !== Image.Ready; voice: "act"; size: 12; text: cell.modelData.app.slice(0, 1).toUpperCase() }
                }
                Say { anchors { left: appIcon.right; leftMargin: Look.px(9); right: tally.left; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter } voice: "act"; size: 15; text: cell.modelData.app }
                Row {
                    id: tally
                    anchors { right: parent.right; rightMargin: Look.px(2); verticalCenter: parent.verticalCenter }
                    spacing: Look.px(8)
                    Count { visible: cell.head; value: cell.head ? cell.modelData.list.length : 0; digits: 2; size: 15; anchors.verticalCenter: parent.verticalCenter }
                    Dial { size: 28; iconSize: 16; icon: "close"; tip: I18n.tr("Dismiss all from %1").arg(cell.modelData.app); onClicked: cell.modelData.list.slice().forEach(Ryoku.Notifs.dismiss) }
                }
                Rectangle { visible: cell.picked; anchors.fill: parent; radius: height / 2; color: "transparent"; border.width: Look.px(3); border.color: Look.volt }
            }

            Item {
                id: card
                visible: !cell.head
                width: parent.width; height: words.height + Look.px(30)
                Rectangle { anchors.fill: parent; radius: Look.px(18); color: Look.hair }
                Rectangle { anchors.fill: parent; anchors.margins: 1; radius: Look.px(17); color: over.hovered ? Look.rimHi : Look.rim }
                Rectangle { anchors.fill: parent; anchors.margins: Look.px(4); radius: Look.px(14); color: Look.panel }
                HoverHandler { id: over }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.follow(cell.n) }
                ClippingRectangle {
                    id: pic
                    x: Look.px(12); y: Look.px(12); width: Look.px(52); height: width; radius: Look.px(10); color: Look.void_
                    Image { id: pi; anchors.fill: parent; source: cell.head ? "" : root.icon(cell.n); sourceSize: Qt.size(120, 120); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                    Icon { anchors.centerIn: parent; visible: pi.status !== Image.Ready; name: "mail"; size: 24; color: Look.steel }
                }
                Column {
                    id: words
                    anchors { left: pic.right; leftMargin: Look.px(12); right: parent.right; rightMargin: Look.px(40) }
                    y: Look.px(10)
                    height: Math.max(implicitHeight, Look.px(44))
                    Say { width: parent.width; size: 14; font.weight: Font.Bold; text: cell.n?.summary || "" }
                    Say { width: parent.width; visible: text !== ""; size: 12; font.weight: Font.Medium; color: Look.steel; wrapMode: Text.Wrap; maximumLineCount: 2; text: String(cell.n?.body || "").replace(/<[^>]*>/g, "").trim() }
                    Say { width: parent.width; voice: "micro"; size: 11; text: cell.head ? "" : Ryoku.Notifs.timeLabel(cell.n) }
                }
                // the urgency bar at the foot, like a rarity mark
                Slab { x: Look.px(20); anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(4); width: Look.px(36); height: Look.px(4); lean: 0.5; color: cell.n?.urgency === 2 ? Look.danger : cell.n?.urgency === 0 ? Look.rimHi : Look.elements.electric }
                Dial { x: parent.width - width - Look.px(10); y: Look.px(10); size: 28; iconSize: 16; icon: "close"; tip: I18n.tr("Dismiss"); onClicked: Ryoku.Notifs.dismiss(cell.n) }
                Rectangle { visible: cell.picked; anchors.fill: parent; anchors.margins: -1; radius: Look.px(19); color: "transparent"; border.width: Look.px(4); border.color: Look.volt }
            }
        }
        Empty {
            width: parent.width; height: Math.min(parent.height, Look.px(220)); y: Look.px(30)
            visible: list.count === 0
            text: I18n.tr("No messages")
        }
    }
}
