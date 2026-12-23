/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../../ryoku"

Item {
    id: adapter

    property string faceId: "webcam"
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
    implicitWidth: faceLoader.item ? faceLoader.item.implicitWidth * k : 320
    implicitHeight: faceLoader.item ? faceLoader.item.implicitHeight * k : 260
    width: implicitWidth
    height: implicitHeight

    readonly property var faceFiles: ({
        webcam:      "../../../modules/widgets/WebcamWidget.qml",
        taskManager: "../../../modules/widgets/TaskManagerWidget.qml",
        jine:        "../../../modules/widgets/JineWidget.qml",
        media:       "../../../modules/widgets/MediaPlayerWidget.qml",
        calendar:    "../../../modules/widgets/CalendarWidget.qml",
        pien:        "../../../modules/widgets/PienCatWidget.qml"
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
