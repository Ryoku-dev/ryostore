pragma ComponentBehavior: Bound
import QtQuick
import "../components"
import Ryoku.Ui.Singletons
import inir.modules.common as Inir

Column {
    id: opts
    property string widget: ""
    property var config: null
    readonly property string path: "background.widgets.dayProgress"
    width: parent ? parent.width : 0
    spacing: Theme.s1
    MenuSection { label: I18n.tr("Day"); gloss: "一日" }
    MenuRow {
        label: I18n.tr("Hour labels")
        value: Inir.Config.getNestedValue(opts.path + ".hourLabels", true) ? I18n.tr("On") : I18n.tr("Off")
        on: Inir.Config.getNestedValue(opts.path + ".hourLabels", true)
        closeOnTrigger: false
        onTriggered: Inir.Config.setNestedValue(opts.path + ".hourLabels", !Inir.Config.getNestedValue(opts.path + ".hourLabels", true))
    }
}
