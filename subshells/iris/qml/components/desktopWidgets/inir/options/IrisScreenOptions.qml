pragma ComponentBehavior: Bound
import QtQuick
import "../components"
import Ryoku.Ui.Singletons
import inir.modules.common as Inir

// Face options for the vendored iRiS Screen Time face. It shows what the
// screen-time tracker counted, so its first choice is whether that tracker runs;
// the other is the surface it draws in the original style.
Column {
    id: opts

    property string widget: ""
    property var config: null
    readonly property string base: "background.widgets.screenTime"
    readonly property string tracking: "sidebar.screenTime.enable"
    readonly property var surfaces: ["glass", "clear", "solid", "tinted"]
    readonly property var surfaceLabels: ({
        glass: I18n.tr("Glass"), clear: I18n.tr("Transparent"), solid: I18n.tr("Solid"), tinted: I18n.tr("Tinted")
    })

    width: parent ? parent.width : 0
    spacing: Theme.s1

    function g(key, fb) { return Inir.Config.getNestedValue(opts.base + "." + key, fb); }
    function put(key, v) { Inir.Config.setNestedValue(opts.base + "." + key, v); }
    function cycle(list, cur) { const i = list.indexOf(cur); return list[(i + 1) % list.length]; }
    readonly property bool tracked: Boolean(Inir.Config.getNestedValue(opts.tracking, false))
    readonly property string surface: opts.surfaces.includes(String(opts.g("iris.material", "glass")))
        ? String(opts.g("iris.material", "glass")) : "glass"

    MenuSection { label: I18n.tr("Screen Time"); gloss: "時間" }
    MenuRow {
        label: I18n.tr("Track screen time")
        value: opts.tracked ? I18n.tr("On") : I18n.tr("Off")
        on: opts.tracked; closeOnTrigger: false
        onTriggered: Inir.Config.setNestedValue(opts.tracking, !opts.tracked)
    }
    MenuRow {
        label: I18n.tr("Original surface")
        value: opts.surfaceLabels[opts.surface]
        closeOnTrigger: false
        onTriggered: opts.put("iris.material", opts.cycle(opts.surfaces, opts.surface))
    }
}
