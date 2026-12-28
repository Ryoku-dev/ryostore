pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style

IrisWidgetFace {
    id: root
    designFace: root.printFor("widgetNotes")

    // Nothing written and nobody writing: the page says what it is for instead of one grey line on an empty card.
    readonly property bool blank: String(root.widget.noteText ?? "").length === 0 && !root.widget.editing
    readonly property color pencil: root.accent
    readonly property int words: String(root.widget.noteText ?? "").trim().split(/\s+/).filter(word => word.length > 0).length

    // The engine writes the page: it starts on this face's margin (a base before `faceTextSide` keeps its own).
    Binding {
        target: root.widget
        property: "faceTextSide"
        value: root.padding
        when: root.widget.faceTextSide !== undefined
    }

    FaceHeader {
        face: root
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: root.dp(20)
        glyph: "edit_note"
        text: Translation.tr("Notes")
        tint: root.accent
        trailing: root.words > 0 && !root.small ? Translation.tr("%1 words").arg(root.words) : ""
    }

    FaceBlank {
        face: root
        visible: root.blank
        anchors.horizontalCenter: parent.horizontalCenter
        // Large: where the first line would be, not lost in the middle of the page.
        y: restY(parent.height, root.large ? root.dp(52) : Math.round((parent.height - height) / 2) + root.dp(10))
        width: parent.width
        glyph: "edit"
        glyphFill: true
        tint: root.pencil
        title: Translation.tr("Write something")
        detail: Translation.tr("Click anywhere on the page to start")
    }
}
