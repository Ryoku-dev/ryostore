import QtQuick

// The monitor's workspaces. Click switches, the wheel steps through them,
// resting on one opens its miniature.
Item {
    id: root

    property var look
    property var backend
    property var desk
    property string model: "a"
    // whether a workspace with windows wears its mark
    property bool marks: true

    objectName: "workspaces"
    implicitWidth: row.implicitWidth
    implicitHeight: parent ? parent.height : look.px(48)
    onVisibleChanged: if (!visible) root.desk.controller.remove("workspace")
    Component.onDestruction: if (root.desk) root.desk.controller.remove("workspace")

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: wheel => {
            if (wheel.angleDelta.y !== 0)
                root.backend.stepWorkspace(wheel.angleDelta.y > 0 ? -1 : 1);
        }
    }

    Row {
        id: row
        height: parent.height

        Repeater {
            // by position, so a change of state does not rebuild the cells
            model: root.backend.workspaces.length

            delegate: Item {
                id: holder
                required property int index
                readonly property var slot: root.backend.workspaces[holder.index]
                    || { id: "", number: 0, name: "", active: false, occupied: false, urgent: false }

                objectName: "workspace-" + holder.slot.id
                width: cell.implicitWidth
                height: row.height

                WorkspaceCell {
                    id: cell
                    anchors.verticalCenter: parent.verticalCenter
                    look: root.look
                    model: root.model
                    slot: root.marks ? holder.slot : Object.assign({}, holder.slot, { occupied: false })
                    hovered: over.hovered
                }
                HoverHandler {
                    id: over
                    cursorShape: Qt.PointingHandCursor
                    onHoveredChanged: {
                        if (hovered) {
                            root.desk.hoveredWorkspace = holder.slot.id;
                            root.desk.controller.enter("workspace", holder);
                        } else {
                            root.desk.controller.leave("workspace");
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.desk.controller.close();
                        root.backend.focusWorkspace(holder.slot.id);
                    }
                    onWheel: wheel => {
                        if (wheel.angleDelta.y !== 0)
                            root.backend.stepWorkspace(wheel.angleDelta.y > 0 ? -1 : 1);
                    }
                }
            }
        }
    }
}
