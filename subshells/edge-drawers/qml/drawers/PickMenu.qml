pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "look.js" as Look

// A small menu over a drawer's page. It fills the page: a click beside it closes
// it. `rows`: { name, run, on } to choose, `on` for the one in force, or
// { heading }.
FocusScope {
    id: menu

    required property var cfg
    property var rows: []
    signal closed()

    readonly property real fs: menu.cfg.fontSize
    readonly property real rowH: Math.round(menu.fs * 2.3)
    anchors.fill: parent
    z: 10
    visible: false

    // at a point of the page, or as near as it fits
    function open(rows, x, y) {
        menu.rows = rows;
        menu.visible = true;
        plate.x = Math.max(0, Math.min(x, menu.width - plate.width));
        plate.y = Math.max(0, Math.min(y, menu.height - plate.height));
        list.currentIndex = -1;
        menu.move(1);
        menu.forceActiveFocus();
    }
    function close() { if (menu.visible) { menu.visible = false; menu.closed(); } }
    function pick(row) { if (!row || !row.run) return; menu.close(); row.run(); }
    function move(by) {
        for (let i = list.currentIndex + by; i >= 0 && i < menu.rows.length; i += by)
            if (menu.rows[i].run) { list.currentIndex = i; return; }
    }
    Keys.onPressed: event => {
        const plain = event.modifiers === Qt.ControlModifier || event.modifiers === Qt.NoModifier, k = event.key;
        if (k === Qt.Key_Down || (plain && k === Qt.Key_J)) menu.move(1);
        else if (k === Qt.Key_Up || (plain && k === Qt.Key_K)) menu.move(-1);
        else if (k === Qt.Key_Return || k === Qt.Key_Enter) { if (!event.isAutoRepeat) menu.pick(menu.rows[list.currentIndex]); }
        else if (k === Qt.Key_Escape || ((event.modifiers & Qt.ControlModifier) && k === Qt.Key_M)) menu.close();
        // nothing typed goes to the page behind it
        event.accepted = true;
    }

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onPressed: menu.close(); onWheel: wheel => wheel.accepted = true }
    Plate {
        id: plate
        style: menu.cfg.stripStyle
        part: "menu"
        width: Math.min(220, menu.width)
        height: Math.min(menu.rows.length * menu.rowH + 12, menu.height)
        // the page must not shine through; Ryoku's own menu is solid
        Rectangle { visible: menu.cfg.stripStyle !== "ryoku"; anchors.fill: parent; anchors.margins: 4; z: -1; radius: Math.max(0, Look.of(menu.cfg.stripStyle).radius - 4); color: Theme.cardTop }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        ListView {
            id: list
            objectName: "menu"
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: menu.rows
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool can: row.modelData.run !== undefined
                objectName: "pick-" + (row.modelData.name || "")
                width: list.width
                height: menu.rowH
                RowPlate { id: back; cfg: menu.cfg; selected: row.can && row.index === list.currentIndex; hovered: area.containsMouse }
                PlainLabel {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: mark.left
                    anchors.verticalCenter: parent.verticalCenter
                    cfg: menu.cfg
                    fs: row.can ? menu.fs : menu.fs - 2
                    text: row.modelData.name || row.modelData.heading || ""
                    color: back.on(row.can ? Theme.bright : Theme.faint)
                }
                Text {
                    id: mark
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.on ? "check" : ""
                    color: back.on(Theme.accent)
                    font.family: Theme.icons
                    font.pixelSize: menu.fs + 2
                }
                MouseArea { id: area; anchors.fill: parent; enabled: row.can; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: menu.pick(row.modelData) }
            }
        }
    }
}
