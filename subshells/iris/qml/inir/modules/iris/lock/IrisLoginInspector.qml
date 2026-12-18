pragma ComponentBehavior: Bound
import QtQuick
import inir.modules.iris.field
import inir.modules.iris.style

// Login edits borrow the lock rehearsal's inspector, field and Design skins.
Item {
    id: root
    readonly property var editor: parent.editor
    readonly property bool peeking: inspector.peeking
    IrisField {
        anchors.fill: parent
        shapes: inspector.fieldShapes
        opacity: root.peeking ? 0 : 1
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
    }
    IrisLockInspector {
        id: inspector
        anchors.fill: parent
        login: root.editor
        avoid: root.editor.avoid
    }
}
