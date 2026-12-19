pragma ComponentBehavior: Bound

import QtQuick
import inir.services

Item {
    id: root
    property string widgetId: ""
    property string slot: ""
    property var targetScreen
    // The room the host gives a module that grows to its row (0: the module takes its own width).
    property real availableWidth: 0
    readonly property var entry: CustomWidgets.ready
        ? (CustomWidgets.irisModules.find(widget => widget.id === root.widgetId) ?? null)
        : null
    readonly property string sourcePath: root.entry?.irisQmlPath ?? ""

    implicitWidth: moduleLoader.item?.implicitWidth ?? 0
    implicitHeight: moduleLoader.item?.implicitHeight ?? 0

    Loader {
        id: moduleLoader
        anchors.centerIn: parent
        active: root.sourcePath.length > 0
        source: root.sourcePath
    }
    Binding {
        when: moduleLoader.item?.hasOwnProperty("irisSlot") ?? false
        target: moduleLoader.item
        property: "irisSlot"
        value: root.slot
    }
    Binding {
        when: moduleLoader.item?.hasOwnProperty("targetScreen") ?? false
        target: moduleLoader.item
        property: "targetScreen"
        value: root.targetScreen
    }
    Binding {
        when: moduleLoader.item?.hasOwnProperty("availableWidth") ?? false
        target: moduleLoader.item
        property: "availableWidth"
        value: root.availableWidth
    }
}
