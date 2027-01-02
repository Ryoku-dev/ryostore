import QtQuick
import QtQuick.Controls
import "kit"
import "look.js" as Look

// Changes a name or a line where it stands. Enter gives it to `done`; Escape, or
// going elsewhere, leaves it as it was.
TextField {
    id: edit

    required property var cfg
    property real fs: edit.cfg.fontSize
    signal done(string text)
    signal cancelled()
    function start(text) {
        edit.text = text;
        edit.forceActiveFocus();
        edit.selectAll();
    }

    background: null
    padding: 0
    color: Theme.bright
    selectionColor: Theme.accent
    font.family: Look.font(edit.cfg.stripStyle, Theme.font)
    font.pixelSize: edit.fs
    onAccepted: edit.done(edit.text)
    onActiveFocusChanged: if (!edit.activeFocus) edit.cancelled()
    Keys.onEscapePressed: event => { edit.cancelled(); event.accepted = true; }
    // Tab and the drawer's other keys are not for it
    Keys.onTabPressed: event => { event.accepted = true; }
}
