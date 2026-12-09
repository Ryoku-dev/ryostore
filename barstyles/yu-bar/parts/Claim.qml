import QtQuick

// Holds a polling claim on the backend while `wanted`, and gives it back when
// the view goes away.
Item {
    id: root

    property var backend
    property string topic: ""
    property bool wanted: true
    property bool held: false

    function sync(want) {
        if (want === root.held || !root.backend)
            return;
        root.held = want;
        root.backend.watch(root.topic, want);
    }

    onWantedChanged: root.sync(root.wanted)
    Component.onCompleted: root.sync(root.wanted)
    Component.onDestruction: root.sync(false)
}
