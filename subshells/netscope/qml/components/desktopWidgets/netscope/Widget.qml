import QtQuick

Item {
    id: root
    readonly property bool editing: loader.item?.editing === true
    property string faceId: ""
    property string kind: ""
    property string prefix: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: "default"
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})

    implicitWidth: loader.item ? loader.item.implicitWidth : 280 * scaleCfg
    implicitHeight: loader.item ? loader.item.implicitHeight : 142 * scaleCfg

    Loader {
        id: loader
        anchors.fill: parent
        sourceComponent: root.faceId === "netscope" ? netScopeComponent :
            root.faceId === "leettrack" ? leetTrackComponent : null

        onLoaded: {
            item.faceId = root.faceId
            item.kind = root.kind
            item.prefix = root.prefix
            item.screen = root.screen
            item.hostX = root.hostX
            item.hostY = root.hostY
            item.scaleCfg = root.scaleCfg
            item.radiusCfg = root.radiusCfg
            // item.sizeCfg = root.sizeCfg
            item.inkColorA = root.inkColorA
            item.ryokuStyle = root.ryokuStyle
            item.optionOverrides = root.optionOverrides
        }
    }
    Binding {
        target: loader.item
        property: "sizeCfg"
        value: root.sizeCfg
        when: loader.item !== null
    }
    Component { id: netScopeComponent; NetScope {} }
    Component { id: leetTrackComponent; LeetTrack {} }
}
