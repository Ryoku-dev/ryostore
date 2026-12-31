pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// A tray program's own menu. Submenus unfold in place.
Item {
    id: root
    property var extra: null
    signal closeAsked()
    implicitWidth: Look.px(300)
    implicitHeight: Look.px(62) + Math.max(Look.px(50), Math.min(list.contentHeight, Look.px(520)))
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
    function unfold(id, on) { const next = Object.assign({}, root.unfolded); if (on) next[id] = true; else delete next[id]; root.unfolded = next }
    function act(row) {
        if (!row || row.sep || row.node.enabled === false) return;
        if (row.kids) { unfold(row.node.id, !row.open); return }
        Ryoku.Tray.menuEvent(root.item.service, row.node.id); root.closeAsked();
    }
    function move(d) {
        let i = list.currentIndex;
        for (let n = 0; n < rows.length; n++) { i = (i + d + rows.length) % rows.length; if (!rows[i].sep && rows[i].node.enabled !== false) break }
        list.currentIndex = i; list.positionViewAtIndex(i, ListView.Contain);
    }
    onExtraChanged: { unfolded = ({}); if (extra) Ryoku.Tray.aboutToShow(extra.service); list.currentIndex = -1 }
    Component.onCompleted: list.forceActiveFocus()
    Say { x: Look.px(16); y: Look.px(10); width: parent.width - open.width - Look.px(40); voice: "gothic"; size: 26; text: root.item?.title || root.item?.tooltipTitle || root.item?.id || I18n.tr("Program") }
    Key { id: open; anchors { right: parent.right; rightMargin: Look.px(10) } y: Look.px(8); bare: true; icon: "open_in_new"; onClicked: { Ryoku.Tray.activate(root.item.service, 0, 0); root.closeAsked() } }
    Rectangle { x: Look.px(14); y: Look.px(46); width: parent.width - 2 * x; height: 1; color: Look.line }
    ListView {
        id: list
        x: Look.px(8); y: Look.px(52); width: parent.width - 2 * x; height: parent.height - y - Look.px(8)
        clip: true; boundsBehavior: Flickable.StopAtBounds; model: root.rows; currentIndex: -1; focus: true; keyNavigationEnabled: false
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
            width: list.width; height: modelData.sep ? Look.px(11) : Look.px(32)
            Accessible.role: Accessible.MenuItem; Accessible.name: root.clean(node.label)
            Rectangle { visible: row.modelData.sep; anchors.verticalCenter: parent.verticalCenter; x: Look.px(8); width: parent.width - x * 2; height: 1; color: Look.line }
            Rectangle { visible: !row.modelData.sep; height: parent.height; width: row.here ? parent.width : 0; color: Look.paper; Behavior on width { NumberAnimation { duration: Look.snap } } }
            Icon { visible: row.node.toggleState === 1 && !row.modelData.sep; x: Look.px(8) + row.modelData.depth * Look.px(14); anchors.verticalCenter: parent.verticalCenter; name: "close"; size: 16; color: row.here ? Look.ground : Look.paper }
            Say { visible: !row.modelData.sep; anchors { left: parent.left; leftMargin: Look.px(30) + row.modelData.depth * Look.px(14); right: parent.right; rightMargin: Look.px(28); verticalCenter: parent.verticalCenter } weight: 560; color: row.here ? Look.ground : row.can ? Look.paper : Look.dim; text: root.clean(row.node.label) }
            Icon { visible: row.modelData.kids; anchors { right: parent.right; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter } name: "chevron_right"; rotation: row.modelData.open ? 90 : 0; color: row.here ? Look.ground : Look.ash }
            MouseArea { id: hov; anchors.fill: parent; enabled: row.can; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: list.currentIndex = row.index; onClicked: root.act(row.modelData) }
        }
    }
    Say { visible: root.rows.length === 0; anchors.centerIn: list; color: Look.dim; text: I18n.tr("No menu") }
    onRowsChanged: if (list.currentIndex >= rows.length) list.currentIndex = -1
}
