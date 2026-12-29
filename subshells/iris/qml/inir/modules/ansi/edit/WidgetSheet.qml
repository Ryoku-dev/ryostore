pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.shared.background.widgets
import inir.modules.ansi.style
import inir.modules.ansi.settings

// The options of the widget in hand, in the desk's own pane and written as every other option is.
FocusScope {
    id: root

    required property string output
    required property var host
    readonly property var widget: DesktopEditStage.inspected?.output === root.output ? DesktopEditStage.inspected.widget : null
    readonly property string key: String(root.widget?.configEntryName ?? "")
    readonly property bool open: root.widget !== null && GlobalStates.widgetEditMode
    readonly property string name: DesktopWidgetRegistry.has(root.key) ? Translation.tr(DesktopWidgetRegistry.nameOf(root.key)) : String(root.widget?.displayName ?? "")
    readonly property var option: page.item?.option ?? null
    readonly property string help: page.item?.help ?? ""
    visible: root.open
    onOpenChanged: if (root.open) root.forceActiveFocus()
    Component.onCompleted: DesktopEditStage.setSheetHost(root.output, true)
    Component.onDestruction: DesktopEditStage.setSheetHost(root.output, false)

    Loader {
        id: page
        anchors.fill: parent
        focus: true
        active: root.open
        sourceComponent: OptionsPage {
            focus: true
            host: root.host
            topic: root.key
            // A widget with controls of its own (the mascot) shows them first.
            sections: (root.widget?.ownControls ? [{ title: "Widget", own: root.widget.ownControls, rows: [] }] : [])
                .concat(root.host.widgetSections(root.key, root.output), [{ title: "This widget", set: true, rows: [
                    { type: "action", act: "front", label: "In front", button: "Bring forward", run: () => root.widget._bringToFront() },
                    { type: "action", act: "reset", label: "As it came", button: "Reset", run: () => root.widget.resetToDefaults() }
                ] }])
        }
    }
}
