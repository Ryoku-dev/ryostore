import QtQuick
import gokko

// MacShell's volume and brightness popup, fed by Ryoku's OSD. MacBar draws it
// on its own overlay window, so this entry draws nothing in Ryoku's slot.
// MacShell has no microphone popup; that kind stays empty.
Item {
    id: osd

    property string kind: "volume"
    property var screen
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""
    readonly property string placement: "bottom"
    readonly property real reveal: 0

    function push() {
        if (!osd.shown || !Runtime.bar || (osd.kind !== "volume" && osd.kind !== "brightness"))
            return;
        const level = osd.maxValue > 0 ? osd.value / osd.maxValue : 0;
        Runtime.bar.showOsd(osd.kind, osd.kind === "volume" && osd.muted ? 0 : level);
    }

    implicitWidth: 0
    implicitHeight: 0
    onShownChanged: osd.push()
    onValueChanged: osd.push()
    onMutedChanged: osd.push()
    Component.onCompleted: Runtime.osdUsers++
    Component.onDestruction: Qt.callLater(function() {
        Runtime.osdUsers--;
    })
}
