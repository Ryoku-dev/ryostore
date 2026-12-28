pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.waffle.looks

Flickable {
    id: root
    contentWidth: row.implicitWidth
    contentHeight: height
    clip: contentWidth > width
    interactive: clip
    flickableDirection: Flickable.HorizontalFlick
    boundsBehavior: Flickable.StopAtBounds
    onContentWidthChanged: if (contentX + width > contentWidth) returnToBounds()
    onWidthChanged: if (contentX + width > contentWidth) returnToBounds()

    MouseArea {
        anchors.fill: parent
        z: 1
        acceptedButtons: Qt.NoButton
        enabled: root.interactive
        onWheel: event => {
            const angle = event.angleDelta.x || event.angleDelta.y
            const delta = Math.abs(angle) >= 120 ? angle * Lattice.barHeight / 120
                : event.pixelDelta.x || event.pixelDelta.y || angle * Lattice.barHeight / 120
            root.contentX = Lattice.clamp(root.contentX - delta, 0, root.contentWidth - root.width)
        }
    }

    readonly property var pinned: TaskbarApps.apps.filter(app => app.pinned && app.toplevels.length === 0)
    readonly property var running: TaskbarApps.apps.filter(app => app.toplevels.length > 0)
    readonly property bool hovered: hover.hovered

    Layout.fillHeight: true
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    HoverHandler { id: hover }

    RowLayout {
        id: row
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        spacing: Lattice.space2

        Repeater {
            model: ScriptModel {
                objectProp: "appId"
                values: root.pinned
            }
            delegate: TaskAppButton {
                required property var modelData
                appEntry: modelData
                preview: popup
            }
        }

        LDivider {
            vertical: true
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: Lattice.space2
            Layout.rightMargin: Lattice.space2
            visible: root.pinned.length > 0 && root.running.length > 0
        }

        Repeater {
            model: ScriptModel {
                objectProp: "appId"
                values: root.running
            }
            delegate: TaskAppButton {
                required property var modelData
                appEntry: modelData
                preview: popup
            }
        }
    }

    TaskPreview {
        id: popup
        tasksHovered: root.hovered
        anchor.window: root.QsWindow.window
    }
}
