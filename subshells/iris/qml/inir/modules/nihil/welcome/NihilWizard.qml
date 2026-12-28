import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.nihil.style

Item {
    visible: false

    readonly property bool welcomeDark: NihilStyle.dark
    readonly property color welcomeSurfaceRaised: NihilStyle.surface
    readonly property color welcomeSurfaceHigh: ColorUtils.mix(NihilStyle.surface, NihilStyle.text, 0.92)
    readonly property color welcomeSurfaceHighest: ColorUtils.mix(NihilStyle.surface, NihilStyle.text, 0.86)
    readonly property color welcomeSurfaceRaisedHover: ColorUtils.mix(NihilStyle.surface, NihilStyle.text, 0.90)
    readonly property color welcomeOnSurface: NihilStyle.text
    readonly property color welcomeOnSurfaceVariant: NihilStyle.textSecondary
    readonly property color welcomeOutline: NihilStyle.border
    readonly property color welcomePrimary: NihilStyle.accent
    readonly property color welcomeOnPrimary: NihilStyle.accentText
    readonly property color welcomePrimaryContainer: ColorUtils.mix(NihilStyle.surface, NihilStyle.accent, 0.84)
    readonly property color welcomeOnPrimaryContainer: NihilStyle.text
    readonly property color welcomeSecondary: NihilStyle.textSecondary
    readonly property color welcomeSecondaryContainer: ColorUtils.mix(NihilStyle.surface, NihilStyle.text, 0.90)
    readonly property color welcomeOnSecondaryContainer: NihilStyle.text
    readonly property color welcomeTertiary: NihilStyle.textSecondary
    readonly property color welcomeTertiaryContainer: ColorUtils.mix(NihilStyle.surface, NihilStyle.text, 0.90)
    readonly property color welcomeOnTertiaryContainer: NihilStyle.textSecondary
    readonly property color welcomeAccentHover: ColorUtils.mix(NihilStyle.surface, NihilStyle.accent, 0.80)
    readonly property string welcomeFontMain: NihilStyle.fontFamily
    readonly property string welcomeFontTitle: NihilStyle.fontFamily
    readonly property real welcomePanelRadius: NihilStyle.radiusPanel
    readonly property real welcomeControlRadius: NihilStyle.radiusSmall
    readonly property real welcomeChoiceRadius: NihilStyle.radiusCard
    readonly property real welcomeCardRadius: NihilStyle.radiusCard
    readonly property real welcomePlateRadius: NihilStyle.radiusCard
    readonly property bool welcomeBorderless: true
    readonly property color welcomeQuietFill: NihilStyle.fill

    readonly property Component desktopArt: Component { NihilDesktop {} }
    readonly property Component shell: Component { NihilWelcomeShell {} }
    readonly property Component mark: Component { NLogo { size: parent ? parent.width : 30 } }
    readonly property Component icon: Component {
        NIcon {
            readonly property var spec: parent?.spec ?? null
            text: ({ speed: "gear", energy_savings_leaf: "leaf", rocket_launch: "bolt", menu_book: "page", open_in_new: "open", bug_report: "warning", wallpaper: "image", dark_mode: "moon", light_mode: "sun" })[spec?.text] ?? spec?.text ?? ""
            size: spec?.iconSize ?? 18
            color: spec?.color ?? NihilStyle.text
        }
    }
    readonly property Component button: Component {
        NButton {
            readonly property var spec: parent?.spec ?? null
            implicitHeight: NihilStyle.s(38)
            highlighted: spec?.primary ?? false
            label: spec?.label ?? ""
            onClicked: spec.clicked()
        }
    }
    readonly property Component segmented: Component {
        NSegmented {
            readonly property var spec: parent?.spec ?? null
            options: (spec?.choices ?? []).map(choice => ({ value: choice.value, label: choice.label }))
            current: spec?.currentValue
            onPicked: value => spec.selected(value)
        }
    }
    readonly property Component plate: Component { NInset { radius: NihilStyle.radiusCard } }
    readonly property var placementRows: [
        { label: Translation.tr("Bar"), key: "nihil.panel.position", fallback: "left", options: [
            { displayName: Translation.tr("Left"), icon: "align_horizontal_left", value: "left" },
            { displayName: Translation.tr("Right"), icon: "align_horizontal_right", value: "right" },
            { displayName: Translation.tr("Top"), icon: "vertical_align_top", value: "top" },
            { displayName: Translation.tr("Bottom"), icon: "vertical_align_bottom", value: "bottom" }] },
        { label: Translation.tr("Style"), key: "nihil.panel.style", fallback: "float", options: [
            { displayName: Translation.tr("Floating"), icon: "crop_free", value: "float" },
            { displayName: Translation.tr("On the edge"), icon: "border_left", value: "edge" }] }
    ]

    readonly property var steps: [
        {
            icon: "tune", title: Translation.tr("Starting point"),
            headline: Translation.tr("Choose your effects"),
            subtitle: Translation.tr("How much motion and blur the desktop uses.")
        },
        {
            icon: "palette", title: Translation.tr("Appearance"),
            headline: Translation.tr("Make it yours"),
            subtitle: Translation.tr("Wallpaper sets the colors across the shell and your apps.")
        },
        {
            icon: "dashboard", title: Translation.tr("Layout"),
            headline: Translation.tr("Arrange the desktop"),
            subtitle: Translation.tr("Choose the edge the glass bar sits on and how it meets it.")
        }
    ]
}
