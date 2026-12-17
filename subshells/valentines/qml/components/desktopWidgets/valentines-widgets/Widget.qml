/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../../ryoku"

Item {
    id: adapter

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

    RyokuAdapter {}

    readonly property real k: adapter.scaleCfg > 0 ? adapter.scaleCfg : 1
    implicitWidth: faceLoader.item ? faceLoader.item.implicitWidth * k : 240
    implicitHeight: faceLoader.item ? faceLoader.item.implicitHeight * k : 150
    width: implicitWidth
    height: implicitHeight

    readonly property var faceFiles: ({
        clock:  "../../../modules/widgets/ClockFace.qml",
        poster: "../../../modules/widgets/PosterFace.qml",
        tv:     "../../../modules/widgets/TvFace.qml",
        pulse:  "../../../modules/widgets/PulseFace.qml"
    })

    Item {
        scale: adapter.k
        transformOrigin: Item.TopLeft
        width: faceLoader.item ? faceLoader.item.implicitWidth : 0
        height: faceLoader.item ? faceLoader.item.implicitHeight : 0

        Loader {
            id: faceLoader
            source: adapter.faceFiles[adapter.faceId] ? Qt.resolvedUrl(adapter.faceFiles[adapter.faceId]) : ""
        }
    }
}
