pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "TaskbarModel.js" as Model

Rectangle {
    id: root
    required property var colors
    required property var workspaces
    required property var windows
    property string output: ""
    signal closeRequested()
    implicitHeight: 210
    radius: 8; color: colors.panel; border.color: colors.border
    MouseArea { anchors.fill: parent }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 12; spacing: 8
        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: "Desktops"; color: root.colors.ink; font.pixelSize: 14; font.weight: Font.DemiBold }
            Tile { colors: root.colors; visible: Wm.caps.nativeOverview; text: "Overview"; glyph: "open_in_new"; onClicked: { root.closeRequested(); Wm.toggleOverview() } }
        }
        ListView {
            id: list
            Layout.fillWidth: true; Layout.fillHeight: true
            orientation: ListView.Horizontal; spacing: 8; clip: true
            model: root.workspaces.slice().sort((a,b)=>(a.index || 0)-(b.index || 0))
            ScrollBar.horizontal: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: Rectangle {
                id: desktop
                required property var modelData
                readonly property var clients: Model.workspaceWindows(root.windows,modelData.id,root.output).slice(0,4)
                width: 208; height: list.height-6
                radius: 6; color: root.colors.field
                border.color: modelData.active ? root.colors.accent : root.colors.border
                Button {
                    anchors.fill: parent; padding: 0; background: Item {}
                    Accessible.name: "Desktop "+(desktop.modelData.index || desktop.modelData.name)
                    onClicked: { Wm.focusWorkspace(String(desktop.modelData.id)); root.closeRequested() }
                }
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 8; spacing: 6
                    GridLayout {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        columns: desktop.clients.length>1 ? 2 : 1
                        rowSpacing: 4; columnSpacing: 4
                        Repeater {
                            model: desktop.clients
                            delegate: Button {
                                id: client
                                required property var modelData
                                Layout.fillWidth: true; Layout.fillHeight: true
                                padding: 0
                                background: Rectangle { radius: 3; color: client.hovered ? root.colors.hover : root.colors.panel; border.color: root.colors.border }
                                contentItem: Item {
                                    Icon { anchors.centerIn: parent; appId: client.modelData.appId; width: 25; height: 25 }
                                    ScreencopyView { id: capture; anchors.fill: parent; anchors.margins: 2; captureSource: client.modelData.toplevel || null; live: false; visible: capture.hasContent }
                                }
                                onClicked: { Wm.focusWindow(modelData.id); root.closeRequested() }
                            }
                        }
                        Text { visible: desktop.clients.length===0; Layout.fillWidth: true; Layout.fillHeight: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; text: "Empty desktop"; color: root.colors.muted; font.pixelSize: 11 }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { Layout.fillWidth: true; text: "Desktop "+(desktop.modelData.index || desktop.modelData.name); color: root.colors.ink; font.pixelSize: 12 }
                        Text { text: desktop.modelData.active ? "Current" : ""; color: root.colors.accent; font.pixelSize: 10 }
                    }
                }
            }
        }
    }
}
