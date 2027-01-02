import QtQuick

// What only happens when its key is pressed a second time. `waiting` is what that
// would do, for a view to say so; it is forgotten after a while, and on any other key.
QtObject {
    id: twice
    property string waiting: ""
    readonly property Timer _timer: Timer { interval: 4000; onTriggered: twice.waiting = "" }

    // True the second time in a row for the same `what`. A key held down is one press.
    function press(what, event) {
        if (event.isAutoRepeat) return false;
        const sure = twice.waiting === what;
        twice.waiting = sure ? "" : what;
        if (!sure) twice._timer.restart();
        return sure;
    }
    // for every key a view gets
    function seen(event) {
        const again = event.key === Qt.Key_Delete || (event.key === Qt.Key_D && (event.modifiers & Qt.ControlModifier));
        if (!again && event.key !== Qt.Key_Control && event.key !== Qt.Key_Shift) twice.waiting = "";
    }
}
