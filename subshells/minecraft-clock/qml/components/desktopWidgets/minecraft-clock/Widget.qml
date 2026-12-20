import QtQuick
import Quickshell

// Ryoku places, drags and resizes this, and sets the properties in the first group.
Item {
    id: root

    property string faceId: ""
    property string kind: ""
    property string prefix: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})

    // pixel fonts with nine pixels to the em that the person may have installed themselves
    readonly property var known: ["Ryokucraft"]
    readonly property string installed: root.known.find(name => Qt.fontFamilies().includes(name)) ?? ""

    implicitWidth: face.implicitWidth
    implicitHeight: face.implicitHeight

    SystemClock {
        id: clock
        precision: root.sizeCfg === "seconds" ? SystemClock.Seconds : SystemClock.Minutes
        enabled: root.visible
    }

    ClockFace {
        id: face
        now: clock.date
        s: root.scaleCfg > 0 ? root.scaleCfg : 1
        showDate: root.sizeCfg !== "time"
        showSeconds: root.sizeCfg === "seconds"
        ink: root.inkColorA !== "" ? root.inkColorA : "white"
        family: root.installed
    }
}
