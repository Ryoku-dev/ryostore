import QtQuick
import "../parts"

// The apps opened most and a button for the launcher.
PanelBody {
    id: root

    objectName: "panel-launcher"
    title: root.look.tr("Applications")
    topics: ["apps"]
    spacing: 10

    Meta {
        look: root.look
        label: root.look.tr("Most used")
    }
    T {
        visible: root.backend.topApps.length === 0
        width: parent.width
        height: 74
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        look: root.look
        text: root.look.tr("No apps opened yet")
        color: root.look.muted
    }
    Row {
        visible: root.backend.topApps.length > 0
        spacing: 10
        Repeater {
            model: root.backend.topApps
            delegate: Item {
                id: app
                required property var modelData
                required property int index
                objectName: "app-" + app.modelData.id
                width: (root.width - 30) / 4
                height: 74
                Plate {
                    anchors.fill: parent
                    radius: root.look.ink ? 14 : root.look.radius
                    chamfer: root.look.chamfer
                    property color tint: area.containsMouse ? root.look.selectedFill : root.look.alpha(root.look.raised, 0.7)
                    Behavior on tint {
                        enabled: root.look.fadeMs > 0
                        ColorAnimation { duration: root.look.fadeMs; easing.type: root.look.ease }
                    }
                    fill: tint
                    stroke: root.look.selectedLine
                    line: area.containsMouse && !root.look.brutal ? 1 : 0
                }
                Column {
                    anchors.centerIn: parent
                    width: parent.width - 10
                    spacing: 8
                    AppIcon {
                        id: appMark
                        anchors.horizontalCenter: parent.horizontalCenter
                        look: root.look
                        name: app.modelData.icon
                        size: 28
                        // the icon lifts towards the pointer, and sinks when pressed
                        property real lift: area.pressed ? -1 : area.containsMouse ? 1 : 0
                        Behavior on lift {
                            enabled: root.look.lively
                            NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
                        }
                        transform: Translate { y: -3 * appMark.lift }
                    }
                    T {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        look: root.look
                        text: app.modelData.name
                        color: area.containsMouse ? root.look.selectedText : root.look.text
                        font.pixelSize: 10
                    }
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const backend = root.backend, id = app.modelData.id;
                        root.desk.controller.close();
                        backend.launchApp(id);
                    }
                }
            }
        }
    }
    Button {
        objectName: "openLauncher"
        width: parent.width
        filled: true
        look: root.look
        label: root.look.tr("Open the launcher")
        onClicked: {
            const backend = root.backend;
            root.desk.controller.close();
            backend.openLauncher();
        }
    }
}
