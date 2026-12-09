import QtQuick
import "../parts"
import "../lib/workspaces.js" as Spaces

// A miniature of the workspace under the pointer.
PanelBody {
    id: root

    objectName: "panel-workspace"
    readonly property var slot: root.backend.workspaces.find(w => w.id === root.desk.hoveredWorkspace)
        || root.backend.activeWorkspace
    readonly property var windows: root.slot ? root.backend.windowsOn(root.slot.id) : []
    title: root.slot ? root.look.tr("Workspace %1", [Spaces.label(root.slot)]) : ""
    meta: root.look.tr(root.windows.length === 1 ? "%1 window" : "%1 windows", [root.windows.length])
    spacing: 14

    Item {
        width: parent.width
        height: Math.round(width * Math.max(0.28, Math.min(0.62,
            root.backend.screenRect.width > 0 ? root.backend.screenRect.height / root.backend.screenRect.width : 0.5625)))
        Plate {
            anchors.fill: parent
            radius: root.look.ink ? 12 : root.look.radius
            chamfer: root.look.chamfer
            fill: root.look.alpha(root.look.raised, 0.6)
        }
        T {
            anchors.centerIn: parent
            visible: root.windows.length === 0
            look: root.look
            text: root.look.tr("Empty workspace")
            color: root.look.muted
        }
        Item {
            id: map
            anchors.fill: parent
            anchors.margins: 8
            Repeater {
                model: Spaces.miniature(root.windows, root.backend.screenRect)
                delegate: Item {
                    id: mini
                    required property var modelData
                    readonly property bool current: root.backend.activeWindow !== null
                        && root.backend.activeWindow.id === mini.modelData.id
                    readonly property var info: root.windows.find(w => w.id === mini.modelData.id)
                    objectName: "mini-" + mini.modelData.id
                    x: mini.modelData.x * map.width + 1
                    y: mini.modelData.y * map.height + 1
                    width: mini.modelData.width * map.width - 2
                    height: mini.modelData.height * map.height - 2
                    Plate {
                        anchors.fill: parent
                        radius: root.look.ink ? 6 : root.look.radius
                        chamfer: root.look.galdr ? 6 : 0
                        fill: root.look.alpha(root.look.text, mini.current ? 0.17 : area.containsMouse ? 0.12 : 0.08)
                        stroke: root.look.ink ? root.look.text : root.look.accent
                        line: mini.current ? 1 : 0
                    }
                    T {
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, parent.width - 8)
                        look: root.look
                        text: mini.info ? mini.info.name : ""
                        color: mini.current ? root.look.text : root.look.muted
                        font.pixelSize: 11
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const backend = root.backend, id = mini.modelData.id;
                            root.desk.controller.close();
                            backend.focusWindow(id);
                        }
                    }
                }
            }
        }
    }
    Meta {
        width: parent.width
        look: root.look
        label: root.look.tr("Click opens · wheel changes workspace")
    }
}
