pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.services

// The Liquid recipe (appearance.liquid) with the glass itself on top: every control writes what the lens reads.
ColumnLayout {
    id: root
    Layout.fillWidth: true
    spacing: 14

    readonly property var presetNames: ({ liquid: Translation.tr("Liquid"), clear: Translation.tr("Clear glass"), soft: Translation.tr("Soft"),
        frosted: Translation.tr("Frost"), drop: Translation.tr("Drop") })

    component SliderRow: ColumnLayout {
        id: row
        required property string key
        required property string label
        property string description: ""
        property string suffix: "%"
        property real from: 0
        property real to: 100
        property real fallback: LiquidStyle.factory[row.key]
        readonly property real current: Number(LiquidStyle.cfg?.[row.key] ?? row.fallback) || row.fallback
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        spacing: 3
        RowLayout {
            Layout.fillWidth: true
            StyledText {
                Layout.fillWidth: true
                text: row.label
                font.pixelSize: Appearance.font.pixelSize.small
                color: Appearance.colors.colOnLayer1
            }
            SettingResetMark { setting: "appearance.liquid." + row.key }
            StyledText {
                text: Math.round(slider.pressed ? slider.value : row.current) + row.suffix
                font.family: Appearance.font.family.monospace
                font.pixelSize: Appearance.font.pixelSize.small
                color: Appearance.colors.colPrimary
            }
        }
        StyledText {
            Layout.fillWidth: true
            visible: row.description.length > 0
            text: row.description
            wrapMode: Text.WordWrap
            font.pixelSize: Appearance.font.pixelSize.smallest
            color: Appearance.colors.colSubtext
        }
        StyledSlider {
            id: slider
            Layout.fillWidth: true
            from: row.from
            to: row.to
            stepSize: 1
            value: row.current
            configuration: StyledSlider.Configuration.S
            settingsSearchLabel: row.label
            settingsSearchDescription: row.description
            settingsSearchKeywords: ["liquid", "glass", row.label.toLowerCase()]
            onMoved: Config.setNestedValue("appearance.liquid." + row.key, Math.round(slider.value))
        }
    }

    component Caption: StyledText {
        Layout.fillWidth: true
        font.pixelSize: Appearance.font.pixelSize.small
        font.weight: Font.DemiBold
        color: Appearance.colors.colOnLayer1
    }

    // The lens over the wallpaper, sharp around it so the bend shows.
    Item {
        id: stage
        Layout.fillWidth: true
        implicitHeight: 220

        Image {
            id: scene
            anchors.fill: parent
            source: WallpaperListener.wallpaperUrlForScreen(root.QsWindow?.window?.screen ?? null)
            sourceSize.width: 1100
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: scene.width
                    height: scene.height
                    radius: Appearance.rounding.normal
                }
            }
        }
        LiquidGlass {
            id: lens
            x: 24
            y: 24
            width: stage.width - stage.height - 12
            height: stage.height - 48
            radius: Appearance.rounding.large
            screenX: lens.x
            screenY: lens.y
            screenWidth: stage.width
            screenHeight: stage.height
            ColumnLayout {
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 28 }
                spacing: 4
                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Liquid")
                    elide: Text.ElideRight
                    font.pixelSize: Appearance.font.pixelSize.huge
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnLayer0
                }
                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Clear glass that bends what is behind it")
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font.pixelSize: Appearance.font.pixelSize.small
                    color: Appearance.colors.colOnLayer0
                }
            }
        }
        LiquidGlass {
            id: disc
            x: stage.width - disc.width - 24
            anchors.verticalCenter: parent.verticalCenter
            width: stage.height - 64
            height: disc.width
            radius: disc.width / 2
            screenX: disc.x
            screenY: disc.y
            screenWidth: stage.width
            screenHeight: stage.height
            readable: false
        }
    }

    ConfigSelectionArray {
        enableSettingsSearch: false
        currentValue: LiquidStyle.preset
        onSelected: value => LiquidStyle.applyPreset(value)
        options: Object.keys(LiquidStyle.presets).map(name => ({ displayName: root.presetNames[name] ?? name, value: name }))
    }

    Caption { text: Translation.tr("Behind the glass") }
    ConfigSelectionArray {
        setting: "appearance.liquid.behind"
        currentValue: LiquidStyle.refracts ? "wallpaper" : "compositor"
        onSelected: value => Config.setNestedValue("appearance.liquid.behind", value)
        options: [
            { displayName: Translation.tr("Wallpaper, refracted"), icon: "wallpaper", value: "wallpaper" },
            { displayName: Translation.tr("Windows, blurred"), icon: "blur_on", value: "compositor" }
        ]
    }

    GridLayout {
        Layout.fillWidth: true
        columns: root.width >= 640 ? 2 : 1
        columnSpacing: 28
        rowSpacing: 12
        uniformCellWidths: true

        SliderRow { key: "blur"; label: Translation.tr("Blur"); to: 64; suffix: " px"; description: Translation.tr("How soft what is behind looks") }
        SliderRow { key: "tint"; label: Translation.tr("Tint"); from: 1; to: 95; fallback: LiquidStyle.tintPercent; description: Translation.tr("How much of the theme's colour covers what is behind") }
        SliderRow { key: "bevel"; label: Translation.tr("Liquid rim bevel"); from: 4; to: 160; suffix: " px"; description: Translation.tr("Width of the refracting liquid glass rim.") }
        SliderRow { key: "depth"; label: Translation.tr("Refraction depth"); to: 400; suffix: " px"; description: Translation.tr("How far the edge bends what is behind") }
        SliderRow { key: "ior"; label: Translation.tr("Refractive index"); from: 100; to: 250; description: Translation.tr("How strongly liquid glass bends light (crown glass is 1.52).") }
        SliderRow { key: "dispersion"; label: Translation.tr("Chromatic dispersion"); description: Translation.tr("Subtle prism colour separation along liquid glass edges.") }
        SliderRow { key: "bulge"; label: Translation.tr("Lens dome"); to: 20; description: Translation.tr("Subtle convex bulge across the centre of liquid glass.") }
        SliderRow { key: "adapt"; label: Translation.tr("Adaptive tint"); description: Translation.tr("Thickens the tint over a clashing background") }
        SliderRow { key: "rim"; label: Translation.tr("Rim light"); to: 200 }
    }
}
