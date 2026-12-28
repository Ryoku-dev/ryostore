import QtQuick
import inir.services
import inir.modules.ansi.style

// The page is the widget's own editor, set in the pane.
AnsiFace {
    id: root
    readonly property string note: String(root.widget.noteText ?? "")
    readonly property int words: root.note.trim().split(/\s+/).filter(word => word.length > 0).length
    title: Translation.tr("Notes")
    raw: false
    status: root.widget.editing ? "-- " + Tui.say(Translation.tr("Writing")) + " --" : root.words > 0 ? Tui.say(Translation.tr("%1 words")).arg(root.words) : ""

    Binding { target: root.widget; property: "faceTextTop"; value: Tui.ch }
    Binding { target: root.widget; property: "faceTextSide"; value: Tui.cw * 2 }
    Binding { target: root.widget; property: "faceInk"; value: Tui.fg }
    Binding { target: root.widget; property: "faceMark"; value: Tui.accent }
    Binding { target: root.widget; property: "faceDone"; value: true }

    TText {
        visible: root.note.length === 0 && !root.widget.editing
        width: parent.width
        label: true
        say: Translation.tr("Write something")
        color: Tui.dim
    }
}
