pragma ComponentBehavior: Bound
import QtQuick
import "../components"
import Ryoku.Ui.Singletons
import inir.modules.common as Inir

// Face options for the vendored iRiS Controls face. Its toggles are fixed and its
// layout follows the size preset (a generic row), so the one choice it reads is
// the surface it draws in the original style; the Ryoku style uses the slot's backing.
Column {
    id: opts

    property string widget: ""
    property var config: null
    readonly property string base: "background.widgets.controls"
    readonly property var surfaces: ["glass", "clear", "solid", "tinted"]
    readonly property var surfaceLabels: ({
        glass: I18n.tr("Glass"), clear: I18n.tr("Transparent"), solid: I18n.tr("Solid"), tinted: I18n.tr("Tinted")
    })

    width: parent ? parent.width : 0
    spacing: Theme.s1

    function g(key, fb) { return Inir.Config.getNestedValue(opts.base + "." + key, fb); }
    function put(key, v) { Inir.Config.setNestedValue(opts.base + "." + key, v); }
    function cycle(list, cur) { const i = list.indexOf(cur); return list[(i + 1) % list.length]; }
    readonly property string surface: opts.surfaces.includes(String(opts.g("iris.material", "glass")))
        ? String(opts.g("iris.material", "glass")) : "glass"

    MenuSection { label: I18n.tr("Controls"); gloss: "操作" }
    MenuRow {
        label: I18n.tr("Original surface")
        value: opts.surfaceLabels[opts.surface]
        closeOnTrigger: false
        onTriggered: opts.put("iris.material", opts.cycle(opts.surfaces, opts.surface))
    }
}
