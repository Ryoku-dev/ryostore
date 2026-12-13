pragma ComponentBehavior: Bound
import QtQuick
import "../components"
import Ryoku.Ui.Singletons
import inir.modules.common as Inir

Column {
    id: opts
    property string widget: ""
    property var config: null
    readonly property string path: "background.widgets.shape"
    readonly property var shapes: ["Circle", "Square", "Slanted", "Arch", "Fan", "Arrow", "SemiCircle", "Oval", "Pill", "Triangle", "Diamond", "ClamShell", "Pentagon", "Gem", "Sunny", "VerySunny", "Cookie4Sided", "Cookie6Sided", "Cookie7Sided", "Cookie9Sided", "Cookie12Sided", "Ghostish", "Clover4Leaf", "Clover8Leaf", "Burst", "SoftBurst", "Boom", "SoftBoom", "Flower", "Puffy", "PuffyDiamond", "PixelCircle", "PixelTriangle", "Bun", "Heart"]
    width: parent ? parent.width : 0
    spacing: Theme.s1
    function g(key, fallback) { return Inir.Config.getNestedValue(path + "." + key, fallback); }
    function put(key, value) { Inir.Config.setNestedValue(path + "." + key, value); }
    function cycle(list, value) { return list[(list.indexOf(value) + 1) % list.length]; }
    MenuSection { label: I18n.tr("Shape"); gloss: "形状" }
    MenuRow {
        label: I18n.tr("Shape")
        value: String(opts.g("shape", "Flower")).replace(/([A-Z])/g, " $1").trim()
        closeOnTrigger: false
        onTriggered: opts.put("shape", opts.cycle(opts.shapes, String(opts.g("shape", "Flower"))))
    }
    MenuRow {
        label: I18n.tr("Outline")
        value: opts.g("outline", false) ? I18n.tr("On") : I18n.tr("Off")
        on: opts.g("outline", false)
        closeOnTrigger: false
        onTriggered: opts.put("outline", !opts.g("outline", false))
    }
    MenuRow {
        visible: !opts.g("outline", false)
        label: I18n.tr("Treatment")
        value: String(opts.g("treatment", "flat"))
        closeOnTrigger: false
        onTriggered: opts.put("treatment", opts.cycle(["flat", "inset", "duotone"], String(opts.g("treatment", "flat"))))
    }
    MenuSlider {
        id: angle
        label: I18n.tr("Rotation")
        from: 0; to: 360; step: 15
        value: Number(opts.g("angle", 0))
        valueText: Math.round(angle.value) + "°"
        onMoved: v => opts.put("angle", Math.round(v))
        onReleased: v => opts.put("angle", Math.round(v))
    }
    MenuSlider {
        id: stroke
        visible: opts.g("outline", false)
        label: I18n.tr("Outline width")
        from: 1; to: 20; step: 1
        value: Number(opts.g("strokeWidth", 3))
        valueText: Math.round(stroke.value).toString()
        onMoved: v => opts.put("strokeWidth", Math.round(v))
        onReleased: v => opts.put("strokeWidth", Math.round(v))
    }
}
