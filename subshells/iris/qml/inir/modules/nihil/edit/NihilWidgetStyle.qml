pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.background.widgets
import inir.modules.nihil.style

// Every widget at once, as the shelf's Style page and Settings show it: the design they wear, the glass NiHiL's faces
// stand on, what every widget shares, the rows of the other designs, and the lock. A row shows only while a widget on
// the desktop answers to it; "Mixed" when they differ.
Column {
    id: root

    // Settings has its own Arranging rows; the shelf carries the fade here.
    property bool arrange: true

    readonly property var look: DesktopWidgetLook.look
    readonly property bool owned: typeof root.look?.wearMaterial === "function"
    readonly property var options: Config.options?.nihil?.widgets ?? ({})
    readonly property var designLabels: ({ nihil: "NiHiL", iris: "Shima", prism: "Prism", material: "Material", instrument: "iNstrument", readout: "Readout" })
    readonly property var designGlyphs: ({ nihil: "blur_circular", iris: "blur_on", prism: "flare", material: "widgets", instrument: "avg_pace", readout: "view_agenda" })
    readonly property var designs: DesktopWidgetDesign.spec.choices.map(value => [value, root.designLabels[value] ?? value, root.designGlyphs[value] ?? "widgets"])
    // Some widget on the desktop wears NiHiL's own face: the glass below is what it stands on.
    readonly property bool faced: {
        void Config.revision
        return DesktopWidgetRegistry.entries.some(entry => {
            if (!DesktopWidgetOptions.on(entry.key)) return false
            const worn = DesktopWidgetOptions.resolved(entry.key)
            return worn.face && worn.wear === DesktopWidgetDesign.faceDesign
        })
    }
    readonly property string surface: DesktopWidgetOptions.everyState("showBackground") === "false" ? "clear" : root.look?.sharedMaterial ?? "glass"
    readonly property var borrowed: DesktopWidgetOptions.batchRows(["iris.material", "iris.opacity", ...DesktopWidgetOptions.batchPrism])
    readonly property bool glassy: root.surface === "glass" || root.surface === "tinted"

    function write(key: string, value: var): void {
        const path = "nihil.widgets." + key
        DesktopEditHistory.trackBasePaths([path])
        Config.setNestedValue(path, value)
    }

    width: parent?.width ?? 0
    spacing: NihilStyle.s(20)

    component Part: Column {
        id: part
        required property string title
        required property string glyph
        width: parent?.width ?? 0
        spacing: NihilStyle.s(10)
        Item {
            width: part.width
            height: NihilStyle.s(30)
            NIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: part.glyph
                size: NihilStyle.s(18)
                color: NihilStyle.textSecondary
            }
            NText {
                anchors.verticalCenter: parent.verticalCenter
                x: NihilStyle.s(28)
                width: parent.width - x
                text: part.title
                elide: Text.ElideRight
                font.pixelSize: NihilStyle.textBody
                font.weight: Font.DemiBold
            }
        }
    }
    component Caption: Item {
        id: caption
        required property string label
        property string reading: ""
        width: parent?.width ?? 0
        height: NihilStyle.s(22)
        NText {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - shown.implicitWidth - NihilStyle.s(10)
            text: caption.label
            elide: Text.ElideRight
            font.pixelSize: NihilStyle.textSmall
        }
        NText {
            id: shown
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: caption.reading
            color: NihilStyle.textSecondary
            font.pixelSize: NihilStyle.textCaption
            font.weight: Font.Medium
        }
    }
    component Pick: Column {
        id: pick
        required property string label
        property var options: []
        property var current
        property bool mixed: false
        signal picked(var value)
        width: parent?.width ?? 0
        spacing: NihilStyle.s(8)
        Caption { label: pick.label; reading: pick.mixed ? Translation.tr("Mixed") : "" }
        NihilChips {
            width: pick.width
            options: pick.options
            current: pick.current
            onPicked: value => pick.picked(value)
        }
    }
    component EverySwitch: Item {
        id: every
        required property string key
        required property string label
        readonly property string shared: DesktopWidgetOptions.everyState(every.key)
        visible: every.shared !== ""
        width: parent?.width ?? 0
        height: NihilStyle.s(36)
        NText {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - toggle.width - (mixed.visible ? mixed.implicitWidth + NihilStyle.s(10) : 0) - NihilStyle.s(10)
            text: every.label
            elide: Text.ElideRight
            font.pixelSize: NihilStyle.textSmall
        }
        NText {
            id: mixed
            anchors.right: toggle.left
            anchors.rightMargin: NihilStyle.s(10)
            anchors.verticalCenter: parent.verticalCenter
            visible: every.shared === "mixed"
            text: Translation.tr("Mixed")
            color: NihilStyle.textSecondary
            font.pixelSize: NihilStyle.textCaption
            font.weight: Font.Medium
        }
        NSwitch {
            id: toggle
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            on: every.shared === "true"
            name: every.label
            onToggled: DesktopWidgetOptions.setEvery(every.key, every.shared !== "true")
        }
    }
    component Range: Column {
        id: range
        required property string label
        property real value: 0
        property real from: 0
        property real to: 100
        property real step: 5
        property string unit: " %"
        property string lowLabel: ""
        property bool mixed: false
        signal picked(real value)
        width: parent?.width ?? 0
        spacing: NihilStyle.s(2)
        Caption {
            label: range.label
            reading: range.mixed ? Translation.tr("Mixed")
                : range.lowLabel.length > 0 && range.value <= range.from ? range.lowLabel : Math.round(range.value) + range.unit
        }
        NSlider {
            wheelEnabled: !GlobalStates.widgetEditMode
            width: range.width
            height: NihilStyle.s(20)
            from: range.from
            to: range.to
            stepSize: range.step
            value: range.value
            name: range.label
            onSeekRequested: next => range.picked(next)
        }
    }
    component EveryRange: Range {
        id: everyRange
        required property string key
        property real factor: 1
        property real fallback: 0
        readonly property string shared: DesktopWidgetOptions.everyState(everyRange.key)
        visible: everyRange.shared !== ""
        mixed: everyRange.shared === "mixed"
        value: everyRange.mixed || everyRange.shared === "" ? everyRange.fallback : Math.round(Number(everyRange.shared) * everyRange.factor)
        onPicked: next => DesktopWidgetOptions.setEvery(everyRange.key, next / everyRange.factor)
    }
    // A count of widgets that keep something of their own, and the button that puts them back with the rest.
    component Strays: Item {
        id: strays
        required property string label
        required property int count
        signal matched()
        visible: strays.count > 0
        width: parent?.width ?? 0
        height: NihilStyle.s(40)
        NText {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - matchButton.width - NihilStyle.s(10)
            text: strays.label + " · " + strays.count
            elide: Text.ElideRight
            color: NihilStyle.textSecondary
            font.pixelSize: NihilStyle.textSmall
        }
        NButton {
            id: matchButton
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            icon: "done_all"
            label: Translation.tr("Match")
            onClicked: strays.matched()
        }
    }

    Part {
        title: Translation.tr("Design")
        glyph: "palette"
        NihilChips {
            width: parent.width
            options: root.designs
            current: DesktopWidgetDesign.shared
            onPicked: value => DesktopWidgetDesign.apply(String(value))
        }
        Strays {
            label: Translation.tr("Widgets with a look of their own")
            count: DesktopWidgetDesign.exceptionCount
            onMatched: DesktopWidgetDesign.apply(DesktopWidgetDesign.current)
        }
        NButton {
            visible: !GlobalStates.widgetEditMode && DesktopWidgetDesign.canUndo
            icon: "undo"
            label: Translation.tr("Undo")
            tone: "transparent"
            onClicked: DesktopWidgetDesign.undo()
        }
    }

    Part {
        visible: root.owned && root.faced
        title: Translation.tr("Surface")
        glyph: "blur_circular"
        NihilChips {
            width: parent.width
            options: [["glass", "Glass", "blur_circular"]].concat(NihilStyle.monochrome ? [] : [["tinted", "Tinted", "format_color_fill"]],
                [["solid", "Solid", "square"], ["clear", "Transparent", "select"]])
            current: NihilStyle.monochrome && root.surface === "tinted" ? "glass" : root.surface
            onPicked: value => root.look.wearMaterial(String(value))
        }
        Pick {
            visible: root.surface !== "clear"
            label: Translation.tr("Tone")
            options: [["default", "Auto", "contrast"], ["light", "Light", "light_mode"], ["dark", "Dark", "dark_mode"]]
            current: root.look?.tone ?? "default"
            onPicked: value => root.write("tone", value)
        }
        Pick {
            visible: root.surface !== "clear"
            label: Translation.tr("Material")
            options: [["shell", "Shell"], ["smoke", "Smoked"], ["frost", "Frosted"], ["fluted", "Fluted"], ["prism", "Prism"], ["glass", "Glass"], ["liquid", "Liquid"], ["blur", "Blur"]]
            current: ["smoke", "frost", "fluted", "prism", "glass", "liquid", "blur"].includes(String(root.options.texture)) ? String(root.options.texture) : "shell"
            onPicked: value => root.write("texture", value)
        }
        Range {
            visible: root.glassy
            label: Translation.tr("Glass opacity")
            value: Math.round((root.look?.glassOpacity ?? 0.62) * 100)
            onPicked: next => root.write("opacity", Math.round(next) / 100)
        }
        Range {
            visible: root.glassy && NihilStyle.blur
            label: Translation.tr("Frost")
            value: Math.round((root.look?.blur ?? 1) * 100)
            lowLabel: Translation.tr("Off")
            onPicked: next => root.write("blur", Math.round(next) / 100)
        }
        Range {
            visible: root.surface !== "clear"
            label: Translation.tr("Corners")
            value: NihilStyle.clamp(Number(root.options.radius ?? 18), 0, 40)
            to: 40
            step: 1
            unit: " px"
            onPicked: next => root.write("radius", Math.round(next))
        }
        Strays {
            label: Translation.tr("Widgets with their own surface")
            count: root.look?.ownSurfaceCount ?? 0
            onMatched: root.look.matchSurfaces()
        }
    }

    Part {
        title: Translation.tr("Every widget")
        glyph: "select_all"
        EverySwitch {
            id: plate
            visible: plate.shared !== "" && !(root.owned && root.faced)
            key: "showBackground"
            label: Translation.tr("Background")
        }
        EverySwitch { key: "showBorder"; label: Translation.tr("Outline") }
        EveryRange { key: "borderOpacity"; factor: 100; fallback: 8; step: 2; label: Translation.tr("Outline strength") }
        EveryRange { key: "borderWidth"; fallback: 1; to: 8; unit: " px"; label: Translation.tr("Outline width") }
        EveryRange { key: "widgetOpacity"; fallback: 100; from: 10; label: Translation.tr("Opacity") }
        EveryRange { key: "dim"; lowLabel: Translation.tr("Off"); label: Translation.tr("Dimming") }
    }

    Part {
        id: drawn
        readonly property string ink: DesktopWidgetOptions.everyState("colorMode")
        visible: drawn.ink !== ""
        title: Translation.tr("Other designs")
        glyph: "widgets"
        EveryRange { key: "backgroundOpacity"; factor: 100; fallback: 16; step: 2; label: Translation.tr("Background strength") }
        EverySwitch { key: "useBlur"; label: Translation.tr("Blur background") }
        EveryRange { key: "blurStrength"; fallback: 100; to: 150; label: Translation.tr("Blur strength") }
        EveryRange { key: "cornerRadius"; fallback: -1; from: -1; to: 48; step: 1; unit: " px"; lowLabel: Translation.tr("Theme"); label: Translation.tr("Corners") }
        Pick {
            label: Translation.tr("Ink")
            options: [["auto", "Auto", "contrast"], ["light", "Light ink", "light_mode"], ["dark", "Dark ink", "dark_mode"]]
            current: drawn.ink
            mixed: drawn.ink === "mixed"
            onPicked: value => DesktopWidgetOptions.setEvery("colorMode", value)
        }
    }

    Part {
        visible: root.borrowed.length > 0
        title: "Shima / Prism"
        glyph: "blur_on"
        WidgetOptionList { width: parent.width; specs: root.borrowed }
    }

    Part {
        title: Translation.tr("Arrange")
        glyph: "drag_pan"
        Range {
            readonly property real faded: { void Config.revision; return Number(Config.getNestedValue("background.widgets.dynamicOpacity", 0)) || 0 }
            visible: root.arrange
            label: Translation.tr("Fade with windows")
            value: faded
            step: 10
            lowLabel: Translation.tr("Off")
            onPicked: next => Config.setNestedValue("background.widgets.dynamicOpacity", Math.round(next))
        }
        EveryRange { key: "widgetScale"; fallback: 100; from: 50; to: 200; step: 10; label: Translation.tr("Scale") }
        EverySwitch { key: "locked"; label: Translation.tr("Lock every widget") }
    }
}
