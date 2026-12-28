import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.waffle.looks

// What the welcome wizard shows with Waffle: its look and its words; the steps are the base ones.
Item {
    visible: false

    readonly property color welcomeSurfaceRaised: Looks.colors.bg0
    readonly property color welcomeSurfaceHigh: Looks.colors.bg1Base
    readonly property color welcomeSurfaceHighest: Looks.colors.bg2Base
    readonly property color welcomeSurfaceRaisedHover: Looks.colors.bg1Hover
    readonly property color welcomeOnSurface: Looks.colors.fg
    readonly property color welcomeOnSurfaceVariant: Looks.colors.subfg
    readonly property color welcomeOutline: Looks.settings.strokeStrong
    readonly property color welcomePrimary: Looks.colors.accent
    readonly property color welcomeOnPrimary: Looks.colors.accentFg
    readonly property color welcomePrimaryContainer: ColorUtils.mix(Looks.colors.bg1Base, Looks.colors.accent, 0.84)
    readonly property color welcomeOnPrimaryContainer: Looks.colors.fg
    readonly property color welcomeSecondary: Looks.colors.accentUnfocused
    readonly property color welcomeSecondaryContainer: Looks.settings.tile
    readonly property color welcomeOnSecondaryContainer: Looks.colors.fg
    readonly property color welcomeTertiary: Looks.colors.accentUnfocused
    readonly property color welcomeTertiaryContainer: Looks.settings.tile
    readonly property color welcomeOnTertiaryContainer: Looks.colors.subfg
    readonly property color welcomeAccentHover: ColorUtils.mix(Looks.colors.bg1Hover, Looks.colors.accent, 0.80)
    readonly property string welcomeFontMain: Looks.fontFamily
    readonly property string welcomeFontTitle: Looks.fontFamily
    readonly property real welcomePanelRadius: Looks.settings.radiusXLarge
    readonly property real welcomeControlRadius: Looks.settings.radiusMedium
    readonly property real welcomeChoiceRadius: Looks.settings.radiusLarge
    readonly property real welcomeCardRadius: Looks.settings.radiusLarge

    readonly property real welcomePlateRadius: Lattice.radiusCard
    readonly property color welcomeQuietFill: Lattice.layer
    readonly property real welcomeKeyRadius: Lattice.radiusSmall
    readonly property bool chosenFrame: true

    readonly property Component desktopArt: Component { WaffleDesktop {} }
    readonly property Component shell: Component { WaffleWelcomeShell {} }
    readonly property Component mark: Component { LEmblem { size: parent ? parent.width : 30; lit: true } }
    readonly property Component icon: Component {
        LGlyph {
            readonly property var spec: parent?.spec ?? null
            text: ({ speed: "top-speed", energy_savings_leaf: "leaf-two", rocket_launch: "sparkle", menu_book: "library", bug_report: "warning", wallpaper: "image", dark_mode: "weather-moon", light_mode: "weather-sunny", arrow_forward: "chevron-right" })[spec?.text] ?? spec?.text ?? ""
            size: spec?.iconSize ?? 16
            color: spec?.color ?? Lattice.text
        }
    }
    readonly property Component button: Component {
        LButton {
            readonly property var spec: parent?.spec ?? null
            kind: spec?.primary ? "accent" : "standard"
            text: spec?.label ?? ""
            onClicked: spec.clicked()
        }
    }
    readonly property Component segmented: Component {
        LSegmented {
            readonly property var spec: parent?.spec ?? null
            options: (spec?.choices ?? []).map(choice => ({ value: choice.value, label: choice.label }))
            current: spec?.currentValue
            onPicked: value => spec.selected(value)
        }
    }
    readonly property Component plate: Component { LSurface { level: "layer" } }
    readonly property var placementRows: [
        { label: Translation.tr("Taskbar"), key: "waffles.bar.bottom", fallback: true, options: [
            { displayName: Translation.tr("Bottom"), icon: "vertical_align_bottom", value: true },
            { displayName: Translation.tr("Top"), icon: "vertical_align_top", value: false }] },
        { label: Translation.tr("Alignment"), key: "waffles.bar.leftAlignApps", fallback: false, options: [
            { displayName: Translation.tr("Center"), icon: "format_align_center", value: false },
            { displayName: Translation.tr("Left"), icon: "format_align_left", value: true }] }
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
            subtitle: Translation.tr("Choose where the taskbar sits and how it lines up apps.")
        }
    ]
}
