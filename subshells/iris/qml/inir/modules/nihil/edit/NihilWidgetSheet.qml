pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.nihil.style

Item {
    id: root

    required property string outputName

    Component.onCompleted: DesktopEditStage.setSheetHost(root.outputName, true)
    Component.onDestruction: DesktopEditStage.setSheetHost(root.outputName, false)

    readonly property var widget: DesktopEditStage.inspected?.output === root.outputName ? DesktopEditStage.inspected.widget : null
    readonly property bool open: root.widget !== null && GlobalStates.widgetEditMode

    Loader {
        id: content
        anchors.fill: parent
        anchors.leftMargin: NihilStyle.s(16)
        anchors.rightMargin: anchors.leftMargin
        active: root.open
        sourceComponent: root.widget?.sheetPages ?? null
    }
    Binding { target: content.item; property: "availableWidth"; value: content.width; when: content.item !== null }
    Binding { target: content.item; property: "availableHeight"; value: content.height; when: content.item !== null }
    Binding { target: content.item; property: "embedded"; value: true; when: content.item !== null }
}
