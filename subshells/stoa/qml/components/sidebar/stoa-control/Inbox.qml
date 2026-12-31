pragma ComponentBehavior: Bound
import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// Everything that came in, grouped by sender like clippings.
Item {
    id: root
    signal acted()
    property bool sweeping: false
    readonly property var rows: {
        const groups = new Map();
        for (const n of Ryoku.Notifs.inbox) { const app = n.appName || I18n.tr("System"); if (!groups.has(app)) groups.set(app, []); groups.get(app).push(n) }
        const out = [];
        for (const [app, list] of groups) { out.push({ head: true, app: app, list: list, n: list[0] }); for (const n of list) out.push({ head: false, app: app, n: n }) }
        return out;
    }
    function picture(n) { return n ? Ryoku.Notifs.imageUrl(n.image, false) || Ryoku.Notifs.imageUrl(n.appIcon, true) || Ryoku.Icons.appIcon(n.desktopEntry || n.appName || "") : "" }
    function follow(n) { const a = (n.actions || []).find(x => x.identifier === "default"); if (!a) return; a.invoke(); root.acted() }
    onRowsChanged: Ryoku.Notifs.markSeen()
    Timer { id: sweep; interval: Look.ms(440); onTriggered: { Ryoku.Notifs.clearAll(); root.sweeping = false } }
    Item {
        id: bar
        width: parent.width; height: Look.px(40)
        Tally { height: Look.px(20); anchors.verticalCenter: parent.verticalCenter; count: Ryoku.Notifs.inbox.length; most: 25 }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: Look.px(6)
            Key { icon: "do_not_disturb_on"; text: I18n.tr("Quiet"); on: Ryoku.Toggles.dnd; onClicked: Ryoku.Toggles.toggleDnd() }
            Key { text: I18n.tr("Clear all"); danger: true; enabled_: Ryoku.Notifs.inbox.length > 0 && !root.sweeping; onClicked: { root.sweeping = true; sweep.restart() } }
        }
    }
    ListView {
        id: list
        anchors { top: bar.bottom; topMargin: Look.px(10); bottom: parent.bottom }
        width: parent.width; clip: true; boundsBehavior: Flickable.StopAtBounds
        model: root.rows; activeFocusOnTab: count > 0; keyNavigationEnabled: true; currentIndex: 0
        Keys.onReturnPressed: { const r = root.rows[currentIndex]; if (r && !r.head) root.follow(r.n) }
        Keys.onDeletePressed: { const r = root.rows[currentIndex]; if (!r) return; r.head ? r.list.slice().forEach(Ryoku.Notifs.dismiss) : Ryoku.Notifs.dismiss(r.n) }
        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            readonly property bool head: modelData.head
            readonly property var n: modelData.n
            readonly property bool hot: n?.urgency === 2
            width: list.width; height: head ? Look.px(46) : words.height + Look.px(24)
            // cleared: each clipping is torn away in turn
            transform: Translate { id: away }
            SequentialAnimation { running: root.sweeping; PauseAnimation { duration: Look.ms(Math.min(cell.index, 8) * 26) } NumberAnimation { target: away; property: "x"; to: list.width * 1.05; duration: Look.ms(190); easing.type: Easing.InCubic } }
            Item {
                visible: cell.head; anchors.fill: parent
                Say { id: app; anchors { bottom: parent.bottom; bottomMargin: Look.px(5) } width: Math.min(implicitWidth, parent.width - Look.px(70)); voice: "narrow"; size: 22; text: cell.modelData.app }
                Say { anchors { left: app.right; leftMargin: Look.px(8); bottom: app.bottom } voice: "gothic"; size: 20; color: Look.dim; text: cell.head ? cell.modelData.list.length : "" }
                Key { anchors { right: parent.right; bottom: parent.bottom; bottomMargin: Look.px(4) } implicitHeight: Look.px(26); bare: true; icon: "close"; Accessible.name: I18n.tr("Dismiss all from %1").arg(cell.modelData.app); onClicked: cell.modelData.list.slice().forEach(Ryoku.Notifs.dismiss) }
                Rectangle { width: parent.width; height: Look.px(2); anchors.bottom: parent.bottom; color: Look.paper }
            }
            Item {
                visible: !cell.head; anchors.fill: parent
                Rectangle { anchors.fill: parent; color: over.hovered || (list.activeFocus && list.currentIndex === cell.index) ? Look.alpha(Look.paper, 0.08) : "transparent" }
                Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: Look.line }
                HoverHandler { id: over }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.follow(cell.n) }
                Etching { id: pic; y: Look.px(12); width: Look.px(46); height: width; source: cell.head ? "" : root.picture(cell.n); wide: 128; how: Prefs.prints === "grain" ? "grain" : "dots"; light: cell.hot ? "#E0302F" : Look.paper; dark: Look.shade; colour: Prefs.prints === "colour" || over.hovered ? 1 : 0; Behavior on colour { NumberAnimation { duration: Look.swift } } }
                Rectangle { visible: pic.status !== Image.Ready; anchors.fill: pic; color: "transparent"; border.width: 1; border.color: cell.hot ? Look.red : Look.dim; Say { anchors.centerIn: parent; voice: "gothic"; size: 32; color: cell.hot ? "#E0302F" : Look.paper; text: cell.modelData.app.slice(0, 1) } }
                Column {
                    id: words
                    x: Look.px(60); width: parent.width - x - Look.px(34); y: Look.px(10); height: Math.max(implicitHeight, Look.px(44)); spacing: Look.px(1)
                    Say { width: parent.width; size: 14; weight: 680; color: cell.hot ? "#E0302F" : Look.paper; text: cell.n?.summary || "" }
                    Say { width: parent.width; visible: text !== ""; size: 12.5; color: Look.ash; wrapMode: Text.Wrap; maximumLineCount: 3; text: String(cell.n?.body || "").replace(/<[^>]*>/g, "").trim() }
                    Say { width: parent.width; voice: "micro"; size: 9.5; color: Look.dim; text: cell.head ? "" : Ryoku.Notifs.timeLabel(cell.n) }
                }
                Key { visible: over.hovered; anchors.right: parent.right; y: Look.px(8); implicitHeight: Look.px(26); bare: true; icon: "close"; Accessible.name: I18n.tr("Dismiss"); onClicked: Ryoku.Notifs.dismiss(cell.n) }
            }
        }
        Column {
            visible: list.count === 0; width: parent.width; y: Look.px(60); spacing: Look.px(16)
            Etching { width: Look.px(200); height: width; anchors.horizontalCenter: parent.horizontalCenter; source: Look.art("silence"); how: "grain"; whole: true; opacity: 0.85 }
            Say { anchors.horizontalCenter: parent.horizontalCenter; voice: "serif"; text: I18n.tr("Nobody has written") }
        }
    }
}
