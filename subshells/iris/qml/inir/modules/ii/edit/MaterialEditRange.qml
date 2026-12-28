import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets

MaterialEditTile {
    id: root

    property real value: 0
    property bool mixed: false
    property bool applyOnRelease: false
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property string unit: "%"
    property string lowLabel: ""
    signal picked(real value)

    compact: true

    readonly property real shown: slider.pressed ? slider.value : root.value
    valueText: root.mixed && !slider.pressed ? Translation.tr("Mixed")
        : root.lowLabel.length > 0 && root.shown <= root.from ? root.lowLabel
        : Math.round(root.shown) + (root.unit === "%" ? "%" : " " + root.unit)

    StyledSlider {
        id: slider
        Layout.fillWidth: true
        Layout.preferredHeight: Math.round(30 * Appearance.fontSizeScale)
        enableSettingsSearch: false
        scrollable: false
        configuration: StyledSlider.Configuration.XS
        handleHeight: Math.round(24 * Appearance.fontSizeScale)
        stopIndicatorValues: []
        from: root.from
        to: root.to
        stepSize: root.stepSize
        value: root.value
        Accessible.name: root.label
        onMoved: if (!root.applyOnRelease && !write.running) write.start()
        onPressedChanged: if (!pressed) { write.stop(); root.picked(slider.value) }
    }
    Timer { id: write; interval: 120; onTriggered: root.picked(slider.value) }
}
