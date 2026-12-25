import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.common.welcome
import inir.modules.iris.style
import inir.modules.iris.preview
import inir.modules.iris.settings
import inir.modules.iris.components as Iris

// What the welcome wizard shows with iRiS: its look, its three steps and their presets.
Item {
    id: part
    visible: false
    readonly property var wizard: WelcomeHost.wizard

    component PageMask: MultiEffect {
        maskEnabled: true
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }

    readonly property color welcomeSurfaceRaised: IrisStyle.surface
    readonly property color welcomeSurfaceHigh: IrisStyle.surfaceHigh
    readonly property color welcomeSurfaceHighest: IrisStyle.surfaceHighest
    readonly property color welcomeSurfaceRaisedHover: IrisStyle.fillHover
    readonly property color welcomeOnSurface: IrisStyle.textStrong
    readonly property color welcomeOnSurfaceVariant: IrisStyle.textSecondary
    readonly property color welcomeOutline: IrisStyle.border
    readonly property color welcomePrimary: IrisStyle.accent
    readonly property color welcomeOnPrimary: IrisStyle.inkOnAccent
    readonly property color welcomePrimaryContainer: IrisStyle.tintFill(IrisStyle.accent)
    readonly property color welcomeOnPrimaryContainer: IrisStyle.textStrong
    readonly property color welcomeSecondary: IrisStyle.secondaryAccent
    readonly property color welcomeSecondaryContainer: IrisStyle.fill
    readonly property color welcomeOnSecondaryContainer: IrisStyle.textStrong
    readonly property color welcomeTertiary: IrisStyle.secondaryAccent
    readonly property color welcomeTertiaryContainer: IrisStyle.tintFill(IrisStyle.secondaryAccent)
    readonly property color welcomeOnTertiaryContainer: IrisStyle.textStrong
    readonly property color welcomeAccentHover: IrisStyle.tintFillHover(IrisStyle.accent)
    readonly property string welcomeFontMain: IrisStyle.fontMain
    readonly property string welcomeFontTitle: IrisStyle.fontTitle
    readonly property string welcomeFontNumbers: IrisStyle.fontNumbers
    readonly property real welcomePanelRadius: IrisStyle.radiusPanel
    readonly property real welcomeControlRadius: IrisStyle.radiusRow
    readonly property real welcomeChoiceRadius: IrisStyle.radiusTile
    readonly property real welcomeCardRadius: IrisStyle.radiusPlate
    readonly property real welcomeKeyRadius: IrisStyle.radiusChip
    readonly property bool welcomeBorderless: true
    readonly property real welcomePlateRadius: IrisStyle.radiusPlate
    readonly property color welcomeQuietFill: IrisStyle.fillQuiet

    readonly property var steps: [
        {
            icon: "tune", title: Translation.tr("Starting point"),
            headline: Translation.tr("Choose an iRiS layout"),
            subtitle: Translation.tr("Signature, floating, or a full bar.")
        },
        {
            icon: "palette", title: Translation.tr("Appearance"),
            headline: Translation.tr("Choose an iRiS theme"),
            subtitle: Translation.tr("Themes set material, shape, type and motion together.")
        },
        {
            icon: "dashboard", title: Translation.tr("Layout"),
            headline: Translation.tr("Arrange the desktop"),
            subtitle: Translation.tr("Set the Island edge, Dock and desktop widgets.")
        }
    ]
    readonly property var pages: [startPage, appearancePage, layoutPage]
    readonly property Component screenPreview: Component {
        Item {
            IrisScreenPreview {
                anchors.centerIn: parent
                width: Math.min(parent.width, parent.height * part.wizard.screenAspect)
                height: width / part.wizard.screenAspect
                screen: part.wizard.focusedScreen
                maxScale: 1
                radius: IrisStyle.radiusPlate
            }
        }
    }
    // the last step, in Prism's voice instead of the base's plates
    readonly property Component readyPage: Component {
        Item {
            IrisWelcomeReady { id: page; anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.top; anchors.bottom: parent.bottom; layer.enabled: readyEdge.active; layer.effect: PageMask { maskSource: readyEdge.mask } }
            Iris.IrisScrollEdge { id: readyEdge; flick: page; anchors.fill: page; blurs: false }
        }
    }
    readonly property string startSummary: part.effectiveIrisArrangement === "custom"
        ? Translation.tr("Custom") : part.currentIrisArrangement.name
    readonly property string styleSummary: part.themeAsWorn ? (IrisThemes.active?.name ?? Translation.tr("Custom")) : Translation.tr("Custom")

    // the wizard calls this once per step in a run
    function entered(step: int): void {
        if (step !== 1)
            return
        Config.setNestedValues({
            "background.effects.enableBlur": false,
            "background.effects.dim": 0,
            "background.effects.dynamicDim": 0
        })
    }

    readonly property var irisArrangements: [
        {
            id: "signature", name: Translation.tr("Signature"), icon: "crop_free",
            badge: Translation.tr("Recommended"),
            description: Translation.tr("Island attached to its edge, Surround on, Dock opposite."),
            values: {
                "iris.bar.layout": "island",
                "iris.bar.notch": true,
                "iris.surround.enable": true,
                "iris.bar.composition": "cluster",
                "iris.dock.enable": true,
                "iris.dock.position": "auto",
                "iris.dock.notch": true
            }
        },
        {
            id: "floating", name: Translation.tr("Floating"), icon: "layers",
            description: Translation.tr("Island and Dock float above the wallpaper."),
            values: {
                "iris.bar.layout": "island",
                "iris.bar.notch": false,
                "iris.surround.enable": false,
                "iris.bar.composition": "cluster",
                "iris.dock.enable": true,
                "iris.dock.position": "auto",
                "iris.dock.notch": false
            }
        },
        {
            id: "full", name: Translation.tr("Full bar"), icon: "width_full",
            description: Translation.tr("Island spans the edge with start, center and end zones."),
            values: {
                "iris.bar.layout": "full",
                "iris.bar.notch": true,
                "iris.surround.enable": false,
                "iris.bar.composition": "unified",
                "iris.dock.enable": true,
                "iris.dock.position": "auto",
                "iris.dock.notch": false
            }
        }
    ]
    readonly property var irisWelcomeThemeIds: [
        "iris", "liquid-glass", "frost", "aurora", "terminal", "adaptive"
    ]
    readonly property var irisWelcomeThemes: IrisThemes.curated.filter(
        theme => part.irisWelcomeThemeIds.includes(theme.id))

    readonly property string effectiveIrisArrangement: {
        for (const arrangement of part.irisArrangements) {
            if (part.wizard.valuesMatch(arrangement.values))
                return arrangement.id
        }
        return "custom"
    }
    readonly property var currentIrisArrangement: part.wizard.presetById(part.irisArrangements,
        part.effectiveIrisArrangement)


    function applyIrisArrangement(id: string): void {
        Config.setNestedValues(part.wizard.presetById(part.irisArrangements, id).values)
    }

    // The arrangement was chosen a step before: a theme worn here keeps it, and each card is drawn on it.
    function applyIrisTheme(id: string): void {
        const theme = IrisThemes.find(id)
        if (theme) IrisThemes.apply(theme, part.keptPaths)
    }
    // the scheme is picked on the same page, above the themes: a theme worn after it keeps it too
    readonly property var keptPaths: IrisThemes.arrangementPaths.concat(["iris.appearance.scheme"])
    readonly property var keptArrangement: { void Config.revision; return IrisThemes.arrangement() }
    readonly property bool themeAsWorn: !IrisThemes.modifiedBesides(part.keptPaths)

    // each page brings its own edge fade: the wizard can't anchor one to an item inside a Loader
    Component {
        id: startPage
        Item {
            IrisWelcomeStart { id: page; anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.top; anchors.bottom: parent.bottom; layer.enabled: startEdge.active; layer.effect: PageMask { maskSource: startEdge.mask } }
            Iris.IrisScrollEdge { id: startEdge; flick: page; anchors.fill: page; blurs: false }
        }
    }
    Component {
        id: appearancePage
        Item {
            IrisWelcomeAppearance { id: page; anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.top; anchors.bottom: parent.bottom; layer.enabled: appearanceEdge.active; layer.effect: PageMask { maskSource: appearanceEdge.mask } }
            Iris.IrisScrollEdge { id: appearanceEdge; flick: page; anchors.fill: page; blurs: false }
        }
    }
    Component {
        id: layoutPage
        Item {
            IrisWelcomeLayout { id: page; anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.top; anchors.bottom: parent.bottom; layer.enabled: layoutEdge.active; layer.effect: PageMask { maskSource: layoutEdge.mask } }
            Iris.IrisScrollEdge { id: layoutEdge; flick: page; anchors.fill: page; blurs: false }
        }
    }

    readonly property bool centred: true
    readonly property Component shell: Component { IrisWelcomeShell {} }
    readonly property Component button: Component {
        Iris.IrisButton {
            readonly property var spec: parent?.spec ?? null
            implicitHeight: 38
            buttonRadius: height / 2
            emphasized: spec?.primary ?? false
            text: spec?.label ?? ""
            onClicked: spec.clicked()
        }
    }
    readonly property Component segmented: Component {
        Iris.IrisSegmented {
            readonly property var spec: parent?.spec ?? null
            options: spec?.choices ?? []
            current: spec?.currentValue
            onPicked: value => spec.selected(value)
        }
    }
    readonly property Component mark: Component {
        Iris.IrisMark { implicitSize: parent ? parent.width : 30 }
    }
}
