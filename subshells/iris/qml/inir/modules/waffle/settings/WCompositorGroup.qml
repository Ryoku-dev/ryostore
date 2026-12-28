pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.waffle.looks

// One group of the compositor's settings as a Windows expander: its icon, its name and a line of what it holds,
// closed until pressed. Rows come from CompositorSettingRows by group; a group the running compositor cannot do hides.
WSettingsCard {
    id: root

    property string group: ""
    property var rows: CompositorSettingRows.of(root.group)

    collapsible: true
    expanded: false
    visible: root.rows.length > 0

    Repeater {
        model: ScriptModel { values: root.rows; objectProp: "key" }
        WCompositorRow {}
    }
}
