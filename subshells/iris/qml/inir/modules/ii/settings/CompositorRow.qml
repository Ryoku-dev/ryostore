pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit

// One row of the compositor page: a function of the base's vocabulary drawn with Material's own controls.
ColumnLayout {
    id: row

    required property var modelData
    readonly property var spec: row.modelData
    readonly property var now: { CompositorConfig.revision; return CompositorConfig.value(row.spec) }
    readonly property var setting: ConfigFactory.kept(row.now, CompositorConfig.factory(row.spec), value => CompositorConfig.set(row.spec, value))
    // A fraction is shown as a percentage: Material's stepper counts whole steps.
    readonly property real factor: Number(row.spec.scale ?? (Number(row.spec.step ?? 1) < 1 ? 100 : 1))
    readonly property var picks: {
        CompositorConfig.revision
        if (row.spec.kind !== "choice") return []
        const own = (row.spec.choices ?? []).length > 0
        const found = own ? row.spec.choices : (row.spec.comp === "display" ? CompositorConfig.displayChoices(row.spec.key)
            : row.spec.choicesFrom === "cursors" ? CompositorConfig.cursorThemes.map(name => ({ label: name, value: name }))
            : CompositorConfig.choicesFor(row.spec))
        return found.map(pick => ({ displayName: own ? pick.label : Translation.tr(String(pick.label)), value: pick.value, icon: pick.glyph ?? "" }))
    }

    Layout.fillWidth: true
    spacing: 0

    Loader {
        Layout.fillWidth: true
        sourceComponent: row.spec.kind === "switch" ? switchRow : row.spec.kind === "range" ? (row.spec.slider ? sliderRow : rangeRow)
            : row.spec.kind === "text" ? textRow : row.picks.length > 5 ? listRow : choiceRow
    }

    Component {
        id: switchRow
        ConfigSwitch {
            id: flip
            setting: row.setting
            text: row.spec.label
            description: row.spec.description ?? ""
            Binding { target: flip; property: "checked"; value: row.now === true }
            onCheckedChanged: if (flip.checked !== (row.now === true)) CompositorConfig.set(row.spec, flip.checked)
        }
    }
    Component {
        id: rangeRow
        ConfigSpinBox {
            id: stepper
            setting: row.setting
            text: row.spec.label
            description: row.spec.description ?? ""
            unit: row.factor === 100 ? "%" : String(row.spec.unit ?? "").trim()
            from: Math.round(Number(row.spec.min ?? 0) * row.factor)
            to: Math.round(Number(row.spec.max ?? 100) * row.factor)
            stepSize: Math.max(1, Math.round(Number(row.spec.step ?? 1) * row.factor))
            Binding { target: stepper; property: "value"; value: Math.round(Number(row.now ?? row.spec.fallback ?? 0) * row.factor) }
            onValueModified: CompositorConfig.set(row.spec, row.factor === 1 ? stepper.value : Math.round(stepper.value) / row.factor)
        }
    }
    Component {
        id: sliderRow
        ContentSubsection {
            title: row.spec.label
            tooltip: row.spec.description ?? ""
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                StyledSlider {
                    id: slider
                    Layout.fillWidth: true
                    from: Number(row.spec.min ?? 0)
                    to: Number(row.spec.max ?? 1)
                    stepSize: Number(row.spec.step ?? 0.01)
                    configuration: StyledSlider.Configuration.S
                    Binding { target: slider; property: "value"; value: Number(row.now ?? row.spec.fallback ?? 0); when: !slider.pressed && !slider._userInteracting }
                    onMoved: CompositorConfig.set(row.spec, slider.value)
                }
                StyledText {
                    Layout.preferredWidth: Math.round(44 * Appearance.fontSizeScale)
                    horizontalAlignment: Text.AlignRight
                    text: `${Math.round(slider.value * row.factor)}${String(row.spec.unit ?? "")}`
                    font.pixelSize: SettingsMaterialPreset.supportingSize
                    font.features: ({ "tnum": 1 })
                    color: Appearance.colors.colSubtext
                }
            }
        }
    }
    Component {
        id: textRow
        ContentSubsection {
            title: row.spec.label
            tooltip: row.spec.description ?? ""
            MaterialTextField {
                id: field
                setting: row.setting
                Layout.fillWidth: true
                font.pixelSize: Appearance.font.pixelSize.small
                color: Appearance.colors.colOnSurface
                text: String(row.now ?? "")
                background: Rectangle {
                    color: Appearance.colors.colLayer1
                    radius: Appearance.rounding.small
                    border.width: field.activeFocus ? 2 : 1
                    border.color: field.activeFocus ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
                }
                onEditingFinished: if (text.trim() !== String(row.now ?? "")) CompositorConfig.set(row.spec, text.trim())
            }
        }
    }
    Component {
        id: choiceRow
        ContentSubsection {
            title: row.spec.label
            tooltip: row.spec.description ?? ""
            ConfigSelectionArray {
                setting: row.setting
                options: row.picks
                currentValue: row.now
                onSelected: newValue => CompositorConfig.set(row.spec, newValue)
            }
        }
    }
    Component {
        id: listRow
        ContentSubsection {
            title: row.spec.label
            tooltip: row.spec.description ?? ""
            StyledComboBox {
                id: combo
                setting: row.setting
                Layout.fillWidth: true
                model: row.picks
                textRole: "displayName"
                Binding { target: combo; property: "currentIndex"; value: Math.max(0, row.picks.findIndex(pick => String(pick.value) === String(row.now))) }
                onActivated: index => CompositorConfig.set(row.spec, row.picks[index].value)
            }
        }
    }
}
