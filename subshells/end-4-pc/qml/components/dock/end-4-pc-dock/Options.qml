pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Lithic
import stage.modules.ii.editMode
import stage.services
import "../../../end4pc/modules/common" as Common

ColumnLayout {
    id: root

    readonly property bool ownsPlacement: true
    readonly property var dock: Common.Config.options.dock
    property string page: ""
    enabled: Common.Config.ready
    spacing: LithicTokens.space.s1

    EditOptionChips {
        label: Translation.tr("Screen edge")
        compact: false
        currentValue: root.dock.position
        options: [
            { displayName: Translation.tr("Left"), icon: "border_left", value: "left" },
            { displayName: Translation.tr("Bottom"), icon: "border_bottom", value: "bottom" },
            { displayName: Translation.tr("Right"), icon: "border_right", value: "right" }
        ]
        onSelected: value => root.dock.position = value
    }

    EditOptionChips {
        label: Translation.tr("Style")
        compact: false
        currentValue: root.dock.style
        options: [
            { displayName: Translation.tr("Floating"), icon: "call_to_action", value: "float" },
            { displayName: Translation.tr("Hug the edge"), icon: "dock_to_bottom", value: "hug" }
        ]
        onSelected: value => root.dock.style = value
    }

    component PixelStep: EditPanelRow {
        required property string setting
        required property int minimum
        required property int maximum
        readonly property int amount: root.dock[setting]
        Layout.fillWidth: true
        trailingKind: "stepper"
        valueText: amount + " px"
        stepDownEnabled: amount > minimum
        stepUpEnabled: amount < maximum
        onStepDown: root.dock[setting] = Math.max(minimum, amount - 1)
        onStepUp: root.dock[setting] = Math.min(maximum, amount + 1)
    }

    component DockToggle: EditPanelRow {
        required property string setting
        Layout.fillWidth: true
        trailingKind: "switch"
        switchChecked: root.dock[setting]
        onActivated: root.dock[setting] = !switchChecked
    }

    PixelStep {
        setting: "iconSize"
        minimum: 20
        maximum: 48
        symbol: "aspect_ratio"
        title: Translation.tr("Icon size")
    }
    PixelStep {
        setting: "iconSpacing"
        minimum: 0
        maximum: 12
        symbol: "space_bar"
        title: Translation.tr("Icon spacing")
    }
    DockToggle {
        setting: "showBackground"
        symbol: "background_dot_small"
        title: Translation.tr("Background")
    }
    DockToggle {
        visible: root.dock.position === "bottom"
        setting: "magnify"
        symbol: "zoom_in"
        title: Translation.tr("Magnify on hover")
    }
    EditPanelRow {
        visible: root.dock.position === "bottom" && root.dock.magnify
        Layout.fillWidth: true
        symbol: "zoom_out_map"
        title: Translation.tr("Magnification")
        trailingKind: "stepper"
        readonly property int percent: Math.round(root.dock.magnification * 100)
        valueText: percent + " %"
        stepDownEnabled: percent > 110
        stepUpEnabled: percent < 220
        onStepDown: root.dock.magnification = Math.max(110, percent - 10) / 100
        onStepUp: root.dock.magnification = Math.min(220, percent + 10) / 100
    }

    EditPanelSectionLabel { text: Translation.tr("Behaviour") }
    DockToggle {
        setting: "pinnedOnStartup"
        symbol: "keep"
        title: Translation.tr("Pin on startup")
    }
    DockToggle {
        setting: "hoverToReveal"
        symbol: "visibility"
        title: Translation.tr("Hover to reveal")
    }
    DockToggle {
        setting: "showTooltips"
        symbol: "label"
        title: Translation.tr("Show app names on hover")
    }
    DockToggle {
        setting: "scrollToCycleWindows"
        symbol: "swap_vert"
        title: Translation.tr("Scroll to switch windows")
    }

    EditPanelSectionLabel { text: Translation.tr("Contents") }
    DockToggle {
        setting: "showMedia"
        symbol: "music_note"
        title: Translation.tr("Media player")
    }
    DockToggle {
        setting: "showPinButton"
        symbol: "push_pin"
        title: Translation.tr("Pin button")
    }
    DockToggle {
        setting: "showAppsButton"
        symbol: "apps"
        title: Translation.tr("Apps button")
    }
    DockToggle {
        setting: "monochromeIcons"
        symbol: "palette"
        title: Translation.tr("Tint app icons")
    }
}
