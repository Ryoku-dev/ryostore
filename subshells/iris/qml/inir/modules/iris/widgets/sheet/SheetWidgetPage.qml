import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

// The sheet's Widget page: geometry first, then the widget's own controls and options.
ColumnLayout {
    id: page
    required property var controls
    readonly property var widget: page.controls.widget
    Layout.fillWidth: true
    Layout.fillHeight: false
    Layout.alignment: Qt.AlignTop
    spacing: PrismTheme.dp(18)

    ColumnLayout {
        Layout.fillWidth: true
        spacing: PrismTheme.dp(8)
        SheetCaption { text: Translation.tr("Size") }
        SheetSizes {
            visible: page.widget.sizeChoices.length > 1
            widget: page.widget
        }
        SheetLine {
            number: 1
            label: Translation.tr("Scale")
            changed: page.controls.scaleValue !== 100
            rule: false
            PrismSlider {
                wheelEnabled: false
                id: scale
                implicitWidth: PrismTheme.dp(150)
                from: page.controls.scaleMin
                to: page.controls.scaleMax
                stepSize: 5
                value: page.controls.scaleValue
                glyph: "aspect_ratio"
                label: Math.round(scale.live) + "%"
                onMoved: value => page.widget.previewScale(Math.round(value))
                onCommitted: value => page.widget.commitIrisScale(Math.round(value))
            }
        }
    }
    ColumnLayout {
        visible: own.active || rows.active
        Layout.fillWidth: true
        spacing: PrismTheme.dp(6)
        SheetCaption { text: Translation.tr("Options") }
        Loader {
            id: own
            active: page.widget.ownControls !== null
            visible: active
            Layout.fillWidth: true
            sourceComponent: page.widget.ownControls
        }
        Loader {
            id: rows
            active: page.controls.optionRows !== null && page.controls.widgetRows.length > 0
            visible: active
            Layout.fillWidth: true
            sourceComponent: page.controls.optionRows
            onLoaded: {
                item.firstNumber = 2
                item.specs = Qt.binding(() => page.controls.widgetRows)
            }
        }
    }
}
