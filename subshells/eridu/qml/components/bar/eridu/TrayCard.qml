pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// A tray program's own menu, drawn in Eridu's rows. Submenus unfold in place.
Housing {
    id: root
    property var extra: null
    signal closeAsked()
    implicitWidth: Look.px(320)
    implicitHeight: head.height + Math.max(Look.px(60), Math.min(list.contentHeight, Look.px(520))) + Look.px(44)
    radius: Look.px(28)

    // the item is re-read from the service so its menu stays current
    readonly property var item: extra ? Ryoku.Tray.items.find(i => i.service === extra.service) ?? extra : null
    property var unfolded: ({})

    function clean(s) { return String(s || "").replace(/_([^_])/g, "$1") }
    function walk(node, depth, out) {
        for (const c of node?.children ?? []) {
            if (!c || c.visible === false) continue;
            const sep = c.type === "separator", kids = !sep && c.children?.length > 0;
            out.push({ node: c, depth: depth, sep: sep, kids: kids, open: !!root.unfolded[c.id] });
            if (kids && root.unfolded[c.id]) walk(c, depth + 1, out);
        }
        return out;
    }
    readonly property var rows: walk(item?.menu, 0, [])
    function unfold(id, on) {
        const next = Object.assign({}, root.unfolded);
        if (on) next[id] = true; else delete next[id];
        root.unfolded = next;
    }
    function act(row) {
        if (!row || row.sep || row.node.enabled === false) return;
        if (row.kids) { unfold(row.node.id, !row.open); return }
        Ryoku.Tray.menuEvent(root.item.service, row.node.id);
        root.closeAsked();
    }
    function move(d) {
        let i = list.currentIndex;
        for (let n = 0; n < rows.length; n++) {
            i = (i + d + rows.length) % rows.length;
            if (!rows[i].sep && rows[i].node.enabled !== false) break;
        }
        list.currentIndex = i;
        list.positionViewAtIndex(i, ListView.Contain);
    }
    onExtraChanged: { unfolded = ({}); if (extra) Ryoku.Tray.aboutToShow(extra.service); list.currentIndex = -1 }

    Component.onCompleted: list.forceActiveFocus()

    Item {
        id: head
        x: Look.px(10); y: Look.px(8); width: root.width - Look.px(36); height: Look.px(42)
        Image {
            id: logo
            x: Look.px(8); width: Look.px(24); height: width; anchors.verticalCenter: parent.verticalCenter; sourceSize: Qt.size(48, 48); asynchronous: true
            source: !root.item ? "" : root.item.iconPath ? "file://" + root.item.iconPath : Quickshell.iconPath(root.item.iconName || "application-x-executable", "application-x-executable")
        }
        Say { anchors { left: logo.right; leftMargin: Look.px(10); right: open.left; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter } voice: "act"; size: 16; text: root.item?.title || root.item?.tooltipTitle || root.item?.id || I18n.tr("Program") }
        Dial {
            id: open
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            size: 32; icon: "open_in_new"; tip: I18n.tr("Open"); press.activeFocusOnTab: true
            onClicked: { Ryoku.Tray.activate(root.item.service, 0, 0); root.closeAsked() }
        }
        Rectangle { anchors.bottom: parent.bottom; anchors.bottomMargin: -Look.px(3); width: parent.width; height: Look.px(2); radius: 1; color: Look.shell }
    }

    ListView {
        id: list
        x: Look.px(10); y: head.y + head.height + Look.px(10); width: root.width - Look.px(36); height: root.height - y - Look.px(18)
        clip: true; boundsBehavior: Flickable.StopAtBounds
        model: root.rows
        currentIndex: -1
        focus: true
        keyNavigationEnabled: false
        Keys.onUpPressed: root.move(-1)
        Keys.onDownPressed: root.move(1)
        Keys.onReturnPressed: root.act(root.rows[currentIndex])
        Keys.onSpacePressed: root.act(root.rows[currentIndex])
        Keys.onRightPressed: { const r = root.rows[currentIndex]; if (r?.kids) root.unfold(r.node.id, true) }
        Keys.onLeftPressed: { const r = root.rows[currentIndex]; if (r?.kids) root.unfold(r.node.id, false) }

        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property var node: modelData.node
            readonly property bool can: !modelData.sep && node.enabled !== false
            readonly property bool here: can && (hov.containsMouse || list.activeFocus && list.currentIndex === index)
            readonly property bool toggled: node.toggleState === 1
            width: list.width; height: modelData.sep ? Look.px(12) : Look.px(36)
            Accessible.role: Accessible.MenuItem; Accessible.name: root.clean(node.label)

            Rectangle { visible: row.modelData.sep; anchors.verticalCenter: parent.verticalCenter; x: Look.px(14); width: parent.width - x * 2; height: Look.px(2); radius: 1; color: Look.shell }
            Rectangle { visible: !row.modelData.sep; anchors.fill: parent; anchors.topMargin: 1; anchors.bottomMargin: 1; radius: height / 2; color: row.here ? Look.volt : "transparent" }
            Item {
                visible: !row.modelData.sep
                x: Look.px(12) + row.modelData.depth * Look.px(16); width: Look.px(22); height: parent.height
                Rectangle {
                    anchors.centerIn: parent
                    visible: !!row.node.toggleType
                    width: Look.px(18); height: width; radius: row.node.toggleType === "radio" ? width / 2 : Look.px(6)
                    color: row.toggled ? (row.here ? Look.onVolt : Look.ok) : "transparent"
                    border.width: row.toggled ? 0 : Look.px(2); border.color: row.here ? Look.onVolt : Look.rimHi
                    Icon { anchors.centerIn: parent; visible: row.toggled; name: "check"; size: 13; color: row.here ? Look.voltA : "#0a0a0a" }
                }
                Image {
                    anchors.centerIn: parent; width: Look.px(18); height: width; sourceSize: Qt.size(36, 36)
                    visible: !row.node.toggleType && !!row.node.iconName
                    source: visible ? Ryoku.Icons.path(row.node.iconName, "") : ""
                    opacity: row.can ? 1 : 0.4
                }
            }
            Say {
                visible: !row.modelData.sep
                anchors { left: parent.left; leftMargin: Look.px(42) + row.modelData.depth * Look.px(16); right: more.left; rightMargin: Look.px(6); verticalCenter: parent.verticalCenter }
                size: 14; font.weight: Font.Bold
                color: row.here ? Look.onVolt : row.can ? Look.paper : Look.mute
                text: root.clean(row.node.label)
            }
            Icon {
                id: more
                anchors { right: parent.right; rightMargin: Look.px(10); verticalCenter: parent.verticalCenter }
                width: Look.px(18); visible: row.modelData.kids
                name: "chevron_right"; size: 18; color: row.here ? Look.onVolt : Look.steel
                rotation: row.modelData.open ? 90 : 0
            }
            MouseArea { id: hov; anchors.fill: parent; enabled: row.can; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: list.currentIndex = row.index; onClicked: root.act(row.modelData) }
        }
    }
    Empty {
        x: list.x; y: list.y; width: list.width; height: Look.px(60)
        visible: root.rows.length === 0; size: 22
        text: I18n.tr("No menu")
    }
    onRowsChanged: if (list.currentIndex >= rows.length) list.currentIndex = -1
}
