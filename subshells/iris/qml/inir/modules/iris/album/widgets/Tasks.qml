import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.widgets

// What is left to do: the count as its figure, the tasks a line each. The line at the foot takes a new one.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property bool wide: page.face.medium
        readonly property bool counted: !page.face.small && page.face.figureShown
        readonly property real line: page.face.dp(page.face.large ? 34 : 28)
        readonly property real side: page.wide ? Math.round(page.width * 0.36) : page.width
        readonly property real footH: page.face.dp(30)
        readonly property real listX: page.wide ? page.side + page.face.dp(16) : 0
        readonly property real listTop: page.wide ? 0 : page.face.large ? (page.counted ? page.face.dp(112) : page.face.dp(40)) : page.face.dp(26)
        readonly property int room: Math.max(1, Math.floor((page.height - page.listTop - page.footH - page.face.dp(4)) / page.line))

        FaceText {
            visible: !page.wide && (!page.counted || page.face.small)
            face: page.face
            text: Translation.tr("Tasks")
            size: 14.5
            weight: Font.DemiBold
            color: sheet.ink
        }
        FaceText {
            visible: page.face.small && page.face.figureShown
            face: page.face
            anchors.right: parent.right
            text: page.face.figure
            size: 14.5
            weight: Font.DemiBold
            font.features: ({ "tnum": 1 })
            color: sheet.ink2
        }
        Mark { visible: page.wide; leaf: sheet; flush: true; text: page.face.empty ? "task_alt" : "checklist"; size: 28 }
        Lead {
            visible: page.counted
            leaf: sheet
            y: page.wide ? page.height - height : 0
            width: page.side
            text: page.face.figure
            size: page.face.large ? 64 : 52
            title: page.face.progressStyle ? Translation.tr("Tasks") : Translation.tr("left")
        }
        // Nothing left.
        Foot {
            visible: page.face.empty
            leaf: sheet
            y: page.height - height - (page.wide ? 0 : page.footH)
            width: page.side
            lines: 2
            title: Translation.tr("All done")
            detail: page.face.small || page.wide ? "" : Translation.tr("Nothing waiting on you")
        }
        Rule {
            visible: page.face.progressStyle && page.face.total > 0
            leaf: sheet
            x: page.listX
            y: page.height - page.footH - page.face.dp(6)
            width: page.width - x
            value: page.face.finished / Math.max(1, page.face.total)
        }
        Column {
            x: page.listX
            y: page.listTop
            width: page.width - x
            Repeater {
                model: Math.min(page.face.entries.length, page.room)
                Item {
                    id: task
                    required property int index
                    readonly property var modelData: page.face.entries[task.index] ?? page.face.noTask
                    readonly property bool done: task.modelData.done
                    width: parent.width
                    height: page.line
                    activeFocusOnTab: true
                    function turn(): void { page.face.turn(task.modelData) }
                    Keys.onReturnPressed: task.turn()
                    Keys.onSpacePressed: task.turn()
                    Keys.onDeletePressed: { page.face.settle(); Todo.deleteItem(task.modelData.originalIndex) }
                    Accessible.role: Accessible.CheckBox
                    Accessible.checked: task.done
                    Accessible.name: task.modelData.content
                    Accessible.onPressAction: task.turn()
                    HoverHandler { id: over }
                    Item {
                        id: tick
                        width: page.face.dp(20)
                        height: parent.height
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: page.face.dp(16)
                            height: width
                            radius: width / 2
                            color: task.done ? sheet.ink : check.hovered || task.activeFocus ? sheet.key : "transparent"
                            border.width: task.done ? 0 : Math.max(1, page.face.dp(1.5))
                            border.color: sheet.ink2
                            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
                            MaterialSymbol { anchors.centerIn: parent; visible: task.done; text: "check"; iconSize: page.face.px(12); font.weight: 700; color: sheet.knock }
                        }
                        HoverHandler { id: check; cursorShape: Qt.PointingHandCursor }
                        TapHandler { gesturePolicy: TapHandler.WithinBounds; onTapped: task.turn() }
                    }
                    FaceText { face: page.face; x: page.face.dp(26); width: parent.width - x - (page.face.small ? 0 : drop.width); anchors.verticalCenter: parent.verticalCenter; text: task.modelData.content; size: page.face.large ? 15 : 13.5; weight: Font.Medium; font.strikeout: task.done; color: task.done ? sheet.ink3 : sheet.ink }
                    MaterialSymbol {
                        id: drop
                        visible: over.hovered && !page.face.small
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: "close"
                        iconSize: page.face.px(15)
                        color: dropOver.hovered ? sheet.danger : sheet.ink3
                        HoverHandler { id: dropOver; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: { page.face.settle(); Todo.deleteItem(task.modelData.originalIndex) } }
                        Accessible.role: Accessible.Button
                        Accessible.name: Translation.tr("Delete")
                    }
                }
            }
        }
        // The line a new task is written on; it is there at rest too, as its own invitation.
        Item {
            x: page.listX
            y: page.height - height
            width: page.width - x
            height: page.footH
            activeFocusOnTab: activeFocus || !page.face.adding
            Keys.onReturnPressed: page.face.beginAdding()
            Keys.onSpacePressed: page.face.beginAdding()
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("New task")
            Accessible.onPressAction: page.face.beginAdding()
            Rectangle { y: parent.height - height; width: parent.width; height: Math.max(1, page.face.dp(page.face.adding ? 2 : 1)); color: page.face.adding ? sheet.ink : sheet.key; Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } } }
            FaceText { visible: entry.text.length === 0 && !entry.inputMethodComposing; face: page.face; anchors.verticalCenter: parent.verticalCenter; width: parent.width - plus.width; text: Translation.tr("New task"); size: 13.5; color: line.hovered || parent.activeFocus ? sheet.ink : sheet.ink2 }
            Mark { id: plus; visible: !page.face.adding; leaf: sheet; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: "add"; size: 18 }
            TextInput {
                id: entry
                anchors.fill: parent
                enabled: page.face.adding
                clip: true
                verticalAlignment: TextInput.AlignVCenter
                color: sheet.ink
                selectionColor: sheet.ink
                selectedTextColor: sheet.knock
                font.family: page.face.fontMain
                font.pixelSize: page.face.px(13.5)
                cursorDelegate: TextCursor { accent: sheet.ink }
                Keys.onReturnPressed: page.face.commit(entry.text)
                Keys.onEnterPressed: page.face.commit(entry.text)
                Keys.onEscapePressed: page.face.adding = false
                onActiveFocusChanged: if (!activeFocus && text.trim().length === 0) page.face.adding = false
            }
            Connections {
                target: page.face
                function onAddingChanged(): void { if (page.face.adding) Qt.callLater(() => entry.forceActiveFocus()); else entry.text = "" }
            }
            HoverHandler { id: line; cursorShape: Qt.PointingHandCursor }
            TapHandler { enabled: !page.face.adding; onTapped: page.face.beginAdding() }
        }
    }
}
