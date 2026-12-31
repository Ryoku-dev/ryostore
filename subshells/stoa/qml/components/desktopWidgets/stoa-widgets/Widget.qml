import QtQuick

// The desktop host's contract: one face by faceId, scaled, sized by the face.
Item {
    id: root
    property string faceId: "clock"
    property string kind: "face"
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

    readonly property real k: scaleCfg > 0 ? scaleCfg : 1
    readonly property var files: ({ clock: "Clock.qml", poster: "Small.qml", heads: "Heads.qml", player: "Player.qml", month: "Month.qml", moon: "Sky.qml" })

    implicitWidth: (face.item ? face.item.implicitWidth : 320) * k
    implicitHeight: (face.item ? face.item.implicitHeight : 200) * k
    width: implicitWidth
    height: implicitHeight
    function tapped(x, y) { face.item?.tapped?.(x / k, y / k) }

    Loader {
        id: face
        scale: root.k
        transformOrigin: Item.TopLeft
        source: root.files[root.faceId] || ""
    }
    Binding { target: face.item; property: "opts"; value: root.optionOverrides || ({}); when: face.item !== null }
}
