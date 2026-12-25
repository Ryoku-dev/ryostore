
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

    implicitWidth: loader.item
        ? loader.item.implicitWidth
        : 280 * scaleCfg

    implicitHeight: loader.item
        ? loader.item.implicitHeight
        : 142 * scaleCfg

    Loader {
        id: loader

        anchors.fill: parent

        sourceComponent: root.faceId === "netscope"
            ? netScopeComponent
            : root.faceId === "leettrack"
                ? leetTrackComponent
                : null
    }

    // Keep every host property synchronized with the loaded widget.
    Binding {
        target: loader.item
        property: "faceId"
        value: root.faceId
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "kind"
        value: root.kind
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "prefix"
        value: root.prefix
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "screen"
        value: root.screen
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "hostX"
        value: root.hostX
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "hostY"
        value: root.hostY
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "scaleCfg"
        value: root.scaleCfg
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "radiusCfg"
        value: root.radiusCfg
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "sizeCfg"
        value: root.sizeCfg
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "inkColorA"
        value: root.inkColorA
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "ryokuStyle"
        value: root.ryokuStyle
        when: loader.item !== null
    }

    Binding {
        target: loader.item
        property: "optionOverrides"
        value: root.optionOverrides
        when: loader.item !== null
    }

    Component {
        id: netScopeComponent
        NetScope {}
    }

    Component {
        id: leetTrackComponent
        LeetTrack {}
    }
}
