import QtQuick
import "../parts"
import "../lib/tray.js" as Tray
import "../lib/draw.js" as Draw

// An app's own menu, drawn in the style. Submenus open in place.
PanelBody {
    id: root

    objectName: "panel-traymenu"
    bare: true
    width: 232
    spacing: 8

    readonly property var entry: Tray.find(root.backend.trayItems, root.desk.trayService)
    property var opened: ({})
    readonly property var rows: root.entry ? Tray.rows(root.entry.menu, root.opened) : []
    property int current: -1

    function prepare() {
        root.opened = ({});
        root.current = -1;
        if (root.entry)
            root.backend.trayAboutToShow(root.entry.service);
    }
    Component.onCompleted: root.prepare()
    Connections {
        target: root.desk
        function onTrayServiceChanged() { root.prepare(); }
    }
    // the app left the tray
    onEntryChanged: if (!root.entry) root.desk.controller.close()

    function choose(row) {
        if (!row || row.separator || !row.enabled)
            return;
        if (row.parent) {
            const next = Object.assign({}, root.opened);
            if (next[row.id])
                delete next[row.id];
            else
                next[row.id] = true;
            root.opened = next;
            root.backend.trayAboutToShow(root.entry.service);
        } else {
            const backend = root.backend, service = root.entry.service;
            root.desk.controller.close();
            backend.trayMenuEvent(service, row.id);
        }
    }
    function handleKey(event) {
        switch (event.key) {
        case Qt.Key_Down:
        case Qt.Key_Tab: root.current = Tray.step(root.rows, root.current, 1); return true;
        case Qt.Key_Up:
        case Qt.Key_Backtab: root.current = Tray.step(root.rows, root.current < 0 ? 0 : root.current, -1); return true;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (!event.isAutoRepeat)
                root.choose(root.rows[root.current]);
            return true;
        }
        return false;
    }

    Row {
        width: parent.width
        spacing: 10
        TrayIcon {
            anchors.verticalCenter: parent.verticalCenter
            look: root.look
            item: root.entry
            size: 22
            tinted: false
        }
        Title {
            objectName: "trayMenuName"
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - 32
            elide: Text.ElideRight
            look: root.look
            text: root.look.brutal ? Tray.name(root.entry) : root.look.caps(Tray.name(root.entry))
            font.pixelSize: root.look.galdr ? 19 : root.look.ink ? 13 : 15
            font.letterSpacing: root.look.ink ? 2 : 0
        }
    }
    Divider { look: root.look; width: parent.width }
    T {
        visible: root.rows.length === 0
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        look: root.look
        text: root.look.tr("No menu")
        color: root.look.muted
    }
    ListView {
        id: list
        width: parent.width
        // from the rows: a list of no height builds nothing to measure
        height: Math.min(420, root.rows.reduce((sum, r) => sum + (r.separator ? 11 : 32), 0))
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height
        currentIndex: root.current
        model: root.rows.length
        delegate: Item {
            id: line
            required property int index
            readonly property var row: root.rows[line.index] || ({})
            readonly property bool lit: !line.row.separator && line.row.enabled === true
                && (over.containsMouse || root.current === line.index)
            readonly property color ink: line.lit && root.look.brutal ? root.look.accentInk
                : line.row.enabled === false ? root.look.muted : root.look.text
            objectName: line.row.separator ? "" : "menu-" + line.row.id
            width: ListView.view.width
            height: line.row.separator ? 11 : 32

            Divider {
                visible: line.row.separator === true
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                look: root.look
            }
            Plate {
                anchors.fill: parent
                visible: line.lit
                radius: root.look.ink ? 16 : root.look.radius
                chamfer: root.look.chamfer
                fill: root.look.brutal ? root.look.accent : root.look.raised
            }
            Rectangle {
                visible: line.lit && root.look.galdr
                y: 4; width: 3; height: parent.height - 8
                color: root.look.accent
            }
            Mark {
                visible: line.lit && root.look.ink
                d: Draw.blob(11, 16, 4, 8, 0.4)
                fill: root.look.text
            }
            T {
                visible: !line.row.separator
                x: 10 + 14 * (line.row.depth || 0)
                    // the ink drop pushes the words along
                    + (line.lit && root.look.ink ? 12 : 0)
                Behavior on x {
                    enabled: root.look.lively && root.look.ink
                    NumberAnimation { duration: root.look.hoverMs }
                }
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - x - 32
                look: root.look
                text: line.row.label || ""
                color: line.ink
                font.pixelSize: 12
            }
            Icon {
                visible: line.row.parent === true
                anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter }
                name: line.row.open ? "chevronDown" : "chevronRight"
                size: 14
                tone: line.lit && root.look.brutal ? root.look.accentInk : root.look.muted
            }
            Plate {
                visible: line.row.check !== undefined && line.row.check !== ""
                anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                width: 14
                height: 14
                radius: line.row.check === "radio" || root.look.ink ? 7 : root.look.radius
                chamfer: root.look.galdr && line.row.check !== "radio" ? 4 : 0
                fill: line.row.checked ? (root.look.brutal && line.lit ? root.look.accentInk : root.look.controlFill)
                    : "transparent"
                stroke: root.look.lineStrong
                line: line.row.checked ? 0 : 1
                Icon {
                    anchors.centerIn: parent
                    visible: line.row.checked === true
                    name: "check"
                    size: 12
                    weight: 3
                    tone: root.look.brutal && line.lit ? root.look.accent : root.look.controlInk
                }
            }
            MouseArea {
                id: over
                anchors.fill: parent
                enabled: !line.row.separator && line.row.enabled === true
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: root.current = line.index
                onClicked: root.choose(line.row)
            }
        }
    }
}
