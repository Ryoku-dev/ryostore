pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common
import inir.services
import inir.modules.nihil.style
import inir.modules.nihil.state

// The workspaces of one screen as a list: the icons of what lives there and its name. The active one sits on a raised
// plate; a click goes there, the wheel walks through them. Short of room, the list keeps the icons only.
NGlass {
    id: root

    required property string output
    readonly property var workspaces: NihilState.workspacesOn(root.output)
    readonly property real rowH: NihilStyle.s(44)
    // The width it may take; the overview gives it the room the compositor leaves beside the workspace.
    property real room: NihilStyle.s(210)
    readonly property bool compact: root.room < NihilStyle.s(132)

    implicitWidth: root.compact ? NihilStyle.s(88) : Math.min(NihilStyle.s(210), root.room)
    implicitHeight: column.implicitHeight + NihilStyle.s(20)
    width: implicitWidth
    height: implicitHeight
    radius: NihilStyle.radiusPanel
    followPointer: true

    function appName(win: var): string {
        return AppSearch.lookupDesktopEntry(win?.app_id ?? "")?.name ?? String(win?.app_id ?? "")
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => NihilState.stepWorkspace(root.output, event.angleDelta.y > 0 ? -1 : 1)
    }

    Column {
        id: column
        x: NihilStyle.s(8)
        y: NihilStyle.s(10)
        width: root.width - NihilStyle.s(16)
        spacing: NihilStyle.s(2)

        Repeater {
            model: root.workspaces
            MouseArea {
                id: row
                required property var modelData
                required property int index
                readonly property bool active: row.modelData.is_active
                readonly property var windows: NihilState.windowsOn(row.modelData.id)
                readonly property string name: String(row.modelData.name ?? "")
                width: column.width
                height: root.rowH
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Workspace %1").arg(row.index + 1) + (row.name.length > 0 ? ": " + row.name : "")
                onClicked: NiriService.switchToWorkspaceById(row.modelData.id)

                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: row.active ? NihilStyle.fillPressed : row.containsMouse ? NihilStyle.fill : "transparent"
                    Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                }
                // What lives there: up to three icons, overlapping a little; an empty workspace shows a quiet ring.
                Item {
                    id: faces
                    // As wide as the icons when the list keeps only them, so they sit in the middle.
                    readonly property real content: row.windows.length === 0 ? NihilStyle.s(20)
                        : NihilStyle.s(22) + (Math.min(row.windows.length, 3) - 1) * NihilStyle.s(14)
                    x: root.compact ? (row.width - faces.width) / 2 : NihilStyle.s(10)
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.compact ? faces.content : NihilStyle.s(52)
                    height: NihilStyle.s(22)
                    Rectangle {
                        visible: row.windows.length === 0
                        anchors.verticalCenter: parent.verticalCenter
                        width: NihilStyle.s(20)
                        height: width
                        radius: width / 2
                        color: "transparent"
                        border.width: 1
                        border.color: NihilStyle.textTertiary
                    }
                    Repeater {
                        model: row.windows.slice(0, 3)
                        NAppIcon {
                            required property var modelData
                            required property int index
                            x: index * NihilStyle.s(14)
                            size: NihilStyle.s(22)
                            appId: modelData.app_id ?? ""
                            opacity: row.active || row.containsMouse ? 1 : 0.7
                        }
                    }
                }
                NText {
                    visible: !root.compact
                    anchors.left: faces.right
                    anchors.leftMargin: NihilStyle.s(6)
                    anchors.right: parent.right
                    anchors.rightMargin: NihilStyle.s(10)
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.name.length > 0 ? row.name
                        : row.windows.length > 0 ? root.appName(row.windows.find(win => win.id === row.modelData.active_window_id) ?? row.windows[0]) : Translation.tr("Empty")
                    color: row.active ? NihilStyle.text : NihilStyle.textSecondary
                    font.weight: row.active ? Font.DemiBold : Font.Medium
                }
            }
        }
    }
}
