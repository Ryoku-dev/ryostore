pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// The list: what is left in the head, a ring to tick each task, a cross to drop it under the pointer, and a field that
// opens under the head for the next one.
WaffleWidgetFace {
    id: root

    readonly property var entries: Array.from(root.widget.visibleTaskEntries ?? [])
    readonly property int pending: root.widget.pendingCount ?? 0
    property bool adding: false

    function open(): void {
        root.adding = true
        focusEntry.restart()
    }
    Timer { id: focusEntry; interval: 0; onTriggered: if (root.adding) field.forceActiveFocus() }
    function close(): void {
        root.adding = false
        field.text = ""
    }
    function save(): void {
        const text = field.text.trim()
        if (text.length > 0)
            Todo.addTask(text)
        field.text = ""
        if (text.length === 0)
            root.close()
    }

    FaceHead {
        id: head
        face: root
        glyph: "check"
        title: Translation.tr("Tasks")
        trailing: root.pending > 0 ? Translation.tr("%1 left").arg(root.pending) : ""

        FaceKey {
            face: root
            implicitWidth: root.dp(24)
            implicitHeight: root.dp(24)
            glyph: root.adding ? "close" : "add"
            glyphSize: root.dp(13)
            lit: root.adding
            Accessible.name: Translation.tr("New task")
            onClicked: root.adding ? root.close() : root.open()
        }
    }

    Rectangle {
        id: entry
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: head.bottom
        anchors.topMargin: root.dp(8)
        height: root.adding ? root.dp(34) : 0
        visible: height > 0
        clip: true
        radius: root.dp(10)
        color: Qt.alpha(root.foreground, 0.08)
        border.width: 1
        border.color: field.activeFocus ? root.accent : "transparent"
        Behavior on height { NumberAnimation { duration: Looks.effectiveDuration(100); easing.type: Easing.OutCubic } }

        TextInput {
            id: field
            anchors.fill: parent
            anchors.leftMargin: root.dp(12)
            anchors.rightMargin: root.dp(12)
            verticalAlignment: TextInput.AlignVCenter
            font.family: Looks.font.family.ui
            font.pixelSize: root.dp(14)
            color: root.foreground
            selectionColor: root.accent
            selectedTextColor: root.accentForeground
            clip: true
            Keys.onReturnPressed: root.save()
            Keys.onEnterPressed: root.save()
            Keys.onEscapePressed: root.close()

            FaceText {
                anchors.verticalCenter: parent.verticalCenter
                visible: field.text.length === 0 && !field.inputMethodComposing
                text: Translation.tr("New task")
                font.pixelSize: root.dp(14)
                color: root.foregroundTertiary
            }
        }
    }

    FaceBlank {
        face: root
        visible: root.entries.length === 0 && !root.adding
        anchors.verticalCenterOffset: head.height / 2
        glyph: "check"
        title: Translation.tr("All done")
        detail: Translation.tr("Add a task with +")
    }

    ListView {
        id: list
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: entry.bottom
        anchors.topMargin: root.dp(4)
        anchors.bottom: parent.bottom
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.entries
        spacing: 0

        delegate: Item {
            id: task
            required property var modelData
            readonly property bool done: task.modelData.done

            width: ListView.view.width
            height: root.dp(root.small ? 34 : root.large ? 42 : 38)

            HoverHandler { id: hover }
            Rectangle {
                anchors.fill: parent
                radius: root.dp(8)
                color: Qt.alpha(root.foreground, hover.hovered ? 0.06 : 0)
            }

            MouseArea {
                id: tick
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: root.dp(24)
                height: width
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.CheckBox
                Accessible.checked: task.done
                Accessible.name: task.modelData.content
                onClicked: task.done ? Todo.markUnfinished(task.modelData.originalIndex) : Todo.markDone(task.modelData.originalIndex)

                Rectangle {
                    anchors.centerIn: parent
                    width: root.dp(18)
                    height: width
                    radius: width / 2
                    color: task.done ? root.accent : "transparent"
                    border.width: task.done ? 0 : root.dp(1.5)
                    border.color: tick.containsMouse ? root.accent : root.foregroundTertiary
                    Behavior on color { ColorAnimation { duration: Looks.effectiveDuration(100) } }
                    FaceIcon {
                        anchors.centerIn: parent
                        visible: task.done
                        text: "check"
                        size: root.dp(12)
                        color: root.accentForeground
                    }
                }
            }
            FaceText {
                anchors.left: tick.right
                anchors.leftMargin: root.dp(10)
                anchors.right: drop.left
                anchors.rightMargin: root.dp(6)
                anchors.verticalCenter: parent.verticalCenter
                text: task.modelData.content
                font.pixelSize: root.dp(14)
                font.strikeout: task.done
                color: task.done ? root.foregroundTertiary : root.foreground
            }
            MouseArea {
                id: drop
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: root.dp(22)
                height: width
                opacity: hover.hovered || drop.activeFocus ? 1 : 0
                enabled: hover.hovered || drop.activeFocus
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Delete")
                onClicked: Todo.deleteItem(task.modelData.originalIndex)
                Behavior on opacity { NumberAnimation { duration: Looks.effectiveDuration(100) } }
                FaceIcon {
                    anchors.centerIn: parent
                    text: "close"
                    size: root.dp(13)
                    color: root.foregroundSecondary
                }
            }
        }
    }
}
