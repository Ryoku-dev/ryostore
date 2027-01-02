import QtQuick
import "kit"

// The line under a list: what the keys do there, or what the last one did. It counts
// the presses of a key that only acts the second time (Twice.qml).
PlainLabel {
    id: hint
    readonly property Twice sure: Twice {}
    property string again: "Press again to delete it"
    property string first: ""            // said before the undo, if anything
    property string usual: ""
    property bool undo: false            // what was just deleted can come back
    function removed() { hint.undo = true; fade.restart(); }
    objectName: "hint"
    text: hint.sure.waiting !== "" ? hint.again : hint.first || (hint.undo ? "Ctrl+Z to undo" : hint.usual)
    color: hint.sure.waiting !== "" ? Theme.danger : Theme.faint
    Timer { id: fade; interval: 5000; onTriggered: hint.undo = false }
}
