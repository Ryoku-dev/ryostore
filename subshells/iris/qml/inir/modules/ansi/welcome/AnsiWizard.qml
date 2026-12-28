import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.ansi.style
import inir.modules.ansi.settings
import "../state/Presets.js" as Presets

// ANSi in the first run: its tokens for the shared pages, its frame and keys, and its looks to start from.
Item {
    visible: false

    readonly property bool welcomeDark: Tui.dark
    readonly property color welcomeSurfaceRaised: Tui.bg
    readonly property color welcomeSurfaceHigh: ColorUtils.mix(Tui.bg, Tui.fg, 0.94)
    readonly property color welcomeSurfaceHighest: ColorUtils.mix(Tui.bg, Tui.fg, 0.9)
    readonly property color welcomeSurfaceRaisedHover: ColorUtils.mix(Tui.bg, Tui.fg, 0.92)
    readonly property color welcomeOnSurface: Tui.fg
    readonly property color welcomeOnSurfaceVariant: Tui.soft
    readonly property color welcomeOutline: Tui.line
    readonly property color welcomePrimary: Tui.accent
    readonly property color welcomeOnPrimary: Tui.inkOnAccent
    readonly property color welcomePrimaryContainer: ColorUtils.mix(Tui.bg, Tui.accent, 0.82)
    readonly property color welcomeOnPrimaryContainer: Tui.fg
    readonly property color welcomeSecondary: Tui.magenta
    readonly property color welcomeSecondaryContainer: ColorUtils.mix(Tui.bg, Tui.fg, 0.92)
    readonly property color welcomeOnSecondaryContainer: Tui.fg
    readonly property color welcomeTertiary: Tui.cyan
    readonly property color welcomeTertiaryContainer: ColorUtils.mix(Tui.bg, Tui.fg, 0.92)
    readonly property color welcomeOnTertiaryContainer: Tui.soft
    readonly property color welcomeAccentHover: ColorUtils.mix(Tui.bg, Tui.accent, 0.8)
    readonly property string welcomeFontMain: Tui.fontFamily
    readonly property string welcomeFontTitle: Tui.fontFamily
    readonly property string welcomeFontNumbers: Tui.fontFamily
    readonly property real welcomePanelRadius: 0
    readonly property real welcomeControlRadius: 0
    readonly property real welcomeChoiceRadius: 0
    readonly property real welcomeCardRadius: 0
    readonly property real welcomeKeyRadius: 0
    readonly property real welcomePlateRadius: 0
    readonly property bool welcomeBorderless: true
    readonly property bool chosenFrame: true
    readonly property color welcomeQuietFill: Qt.alpha(Tui.fg, 0.05)

    readonly property Component desktopArt: Component { AnsiDesktop {} }
    readonly property Component shell: Component { AnsiWelcomeShell {} }
    readonly property Component icon: Component {
        TGlyph {
            readonly property var spec: parent?.spec ?? null
            text: spec?.text ?? ""
            size: spec?.iconSize ?? 18
            color: spec?.color ?? Tui.fg
        }
    }
    readonly property Component button: Component {
        TButton {
            readonly property var spec: parent?.spec ?? null
            on: spec?.primary ?? false
            label: spec?.label ?? ""
            onClicked: spec.clicked()
        }
    }
    readonly property Component segmented: Component {
        TSegmented {
            readonly property var spec: parent?.spec ?? null
            options: (spec?.choices ?? []).map(choice => ({ value: choice.value, label: choice.label }))
            current: spec?.currentValue
            onPicked: value => spec.selected(value)
        }
    }
    readonly property Component plate: Component { TBox { paint: "transparent" } }

    // The looks, to start from: each drawn as itself.
    readonly property var stylePresets: Presets.list.map(item => ({ id: item.id, name: Translation.tr(item.label), description: Translation.tr(item.note), icon: "terminal" }))
    function styleValues(id: string, profile: string): var {
        const values = { "ansi.preset": id }
        const look = Presets.values(id) ?? {}
        for (const key in look) values["ansi." + key] = look[key]
        return values
    }
    function styleLine(id: string): string { return "" }
    readonly property int styleColumns: 3
    readonly property Component styleArt: Component {
        Item {
            readonly property string look: parent?.look ?? ""
            readonly property real head: parent?.head ?? 0
            Poster {
                y: Math.round(parent.head)
                x: Tui.cw
                width: Tui.snapW(parent.width - Tui.cw * 2)
                height: Tui.snapH(parent.height - y - Tui.cw)
                enabled: false
                values: Presets.values(parent.look) ?? ({})
            }
        }
    }

    readonly property var placementRows: [
        { label: Translation.tr("Status lines"), key: "ansi.bar.style", fallback: "strip", options: [
            { displayName: Translation.tr("Whole side"), icon: "horizontal_rule", value: "strip" },
            { displayName: Translation.tr("Floating"), icon: "crop_free", value: "float" },
            { displayName: Translation.tr("Apart"), icon: "view_week", value: "blocks" }] },
        { label: Translation.tr("Board"), key: "ansi.board.place", fallback: "center", options: [
            { displayName: Translation.tr("Centre"), icon: "center_focus_strong", value: "center" },
            { displayName: Translation.tr("Under the bar"), icon: "vertical_align_top", value: "drop" },
            { displayName: Translation.tr("Whole screen"), icon: "fullscreen", value: "full" }] }
    ]
    readonly property var steps: [
        { icon: "tune", title: Translation.tr("Starting point"), headline: Translation.tr("Choose your effects"), subtitle: Translation.tr("How much motion and blur the desktop uses.") },
        { icon: "palette", title: Translation.tr("Appearance"), headline: Translation.tr("Make it yours"), subtitle: Translation.tr("A look to start from; every piece of it can change later.") },
        { icon: "dashboard", title: Translation.tr("Layout"), headline: Translation.tr("Arrange the desktop"), subtitle: Translation.tr("How the status lines stand and where the board opens.") }
    ]
}
