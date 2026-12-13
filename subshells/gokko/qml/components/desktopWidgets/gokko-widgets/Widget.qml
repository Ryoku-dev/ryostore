import QtQuick
import gokko
import "../../../macshell"

// One MacShell desktop widget in Ryoku's desktop widget host. The face is
// upstream's own WidgetVisual; FaceHost gives it the data MacShell's widget
// layer used to provide.
Item {
    id: face

    property string faceId: "clock"
    property string kind: "face"
    property string prefix: "gokkoClock"
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: "small"
    property string inkColorA: ""
    property bool ryokuStyle: true
    property var optionOverrides: ({})

    readonly property string size: ["small", "medium", "large"].indexOf(face.sizeCfg) >= 0 ? face.sizeCfg : "small"
    readonly property var footprint: faceHost.dims(face.size)

    implicitWidth: face.footprint[0] * face.scaleCfg
    implicitHeight: face.footprint[1] * face.scaleCfg
    width: implicitWidth
    height: implicitHeight

    FaceHost {
        id: faceHost
        active: face.visible
    }

    WidgetVisual {
        width: face.footprint[0]
        height: face.footprint[1]
        scale: face.scaleCfg
        transformOrigin: Item.TopLeft
        host: faceHost
        wtype: face.faceId
        wstyle: typeof face.optionOverrides.style === "string" ? face.optionOverrides.style : "liquid"
        wsize: face.size
        wmode: typeof face.optionOverrides.mode === "string" ? face.optionOverrides.mode : "auto"
        wsrc: typeof face.optionOverrides.imagePath === "string" ? face.optionOverrides.imagePath : ""
        sx: face.hostX
        sy: face.hostY
        sname: face.screen ? face.screen.name : ""
        sw: face.screen ? face.screen.width : 1920
        sh: face.screen ? face.screen.height : 1080
    }
}
