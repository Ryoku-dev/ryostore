import QtQuick
import "../parts"
import "../lib/hover.js" as Hover

// Actions on the active window. Closing it asks twice.
PanelBody {
    id: root

    objectName: "panel-window"
    // the window the panel was opened for: an action never follows the focus to
    // another one while the panel is up
    property string windowId: ""
    readonly property var win: root.backend.windows.find(w => w.id === root.windowId)
        || (root.windowId === "" ? root.backend.activeWindow : null)
    title: root.look.tr("Active window")
    meta: {
        const slot = root.win ? root.backend.workspaces.find(w => w.id === root.win.workspace
            || w.name === root.win.workspace) : null;
        return slot ? root.look.tr("Workspace %1", [(slot.number < 10 ? "0" : "") + slot.number]) : "";
    }
    spacing: 10

    property bool moving: false
    property string armed: ""
    function cancel() {
        if (!root.armed && !root.moving)
            return false;
        root.armed = "";
        root.moving = false;
        return true;
    }
    function shut() {
        if (!root.win)
            return;
        const next = Hover.confirm(root.armed, "close:" + root.win.id, true);
        root.armed = next.armed;
        if (next.run) {
            const backend = root.backend, id = root.win.id;
            root.desk.controller.close();
            backend.closeWindow(id);
        }
    }
    Component.onCompleted: root.windowId = root.backend.activeWindow ? root.backend.activeWindow.id : ""

    Timer {
        interval: 5000
        running: root.armed !== ""
        onTriggered: root.armed = ""
    }

    T {
        visible: root.win === null
        look: root.look
        text: root.look.tr("No window")
        color: root.look.muted
    }
    ListRow {
        visible: root.win !== null
        width: parent.width
        look: root.look
        title: root.win ? root.win.name : ""
        detail: root.win ? root.win.detail : ""
        appIcon: root.win ? root.win.icon : ""
        usable: false
    }
    Row {
        id: actions
        visible: root.win !== null
        width: parent.width
        spacing: 8
        readonly property real each: (width - 16) / 3
        Button {
            objectName: "float"
            width: actions.each
            visible: root.backend.canFloat
            look: root.look
            label: root.win && root.win.floating ? root.look.tr("Tile") : root.look.tr("Float")
            onClicked: if (root.win) root.backend.toggleFloat(root.win.id)
        }
        Button {
            objectName: "fullscreen"
            width: actions.each
            visible: root.win !== null && root.win.canFullscreen
            look: root.look
            label: root.look.tr("Full screen")
            onClicked: {
                const backend = root.backend, id = root.win.id;
                root.desk.controller.close();
                backend.toggleFullscreen(id);
            }
        }
        Button {
            objectName: "move"
            width: actions.each
            look: root.look
            label: root.look.tr("Move")
            lit: root.moving
            onClicked: root.moving = !root.moving
        }
    }
    Column {
        visible: root.win !== null && root.moving
        width: parent.width
        spacing: 6
        Meta { look: root.look; label: root.look.tr("Move to workspace") }
        Flow {
            width: parent.width
            spacing: 6
            Repeater {
                model: root.moving ? root.backend.workspaces.filter(w => !w.active) : []
                delegate: Button {
                    id: place
                    required property var modelData
                    objectName: "moveTo-" + place.modelData.id
                    width: 40
                    look: root.look
                    label: place.modelData.number ? String(place.modelData.number) : place.modelData.name
                    onClicked: {
                        const backend = root.backend, id = root.win.id, to = place.modelData.id;
                        root.desk.controller.close();
                        backend.moveWindow(id, to);
                    }
                }
            }
        }
    }
    Button {
        objectName: "closeWindow"
        visible: root.win !== null
        width: parent.width
        filled: true
        look: root.look
        label: root.armed ? root.look.tr("Click again to close") : root.look.tr("Close window")
        onClicked: root.shut()
    }
}
