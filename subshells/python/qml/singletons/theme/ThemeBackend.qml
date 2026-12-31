pragma Singleton
import QtQuick
import Qt.labs.folderlistmodel
import shell.services as Ryoku
import "../../"

Item {
    id: root

    // Serpantinum writes its glyphs into ordinary text, so the style's face must be a Nerd Font. The global
    // font is used when it is one; otherwise the bar falls back to JetBrainsMono Nerd Font, which
    // ryoku-desktop ships on every edition, rather than drawing other fonts' private-use glyphs.
    readonly property string shippedNerdFont: "JetBrainsMono Nerd Font"
    readonly property string globalFont: Config.globalFontFamily || ""
    property string fontFamily: root.makerFont || (/Nerd Font|\bNF[MP]?\b/.test(root.globalFont) ? root.globalFont : root.shippedNerdFont)

    // The maker's fonts, when the person fetched them (Theme › Appearance).
    property var makerFamilies: []
    readonly property int makerFileCount: makerFiles.count
    // Four of the maker's fonts are not fetched, their licence forbids it. An installed copy
    // of one is still Python's own to use.
    readonly property var ownFamilies: ["SF Pro Display", "SF Mono", "TT Commons Pro", "FONTSPRING DEMO - TT Commons Pro"]
    readonly property string makerFont: makerFamilies.indexOf(overrides.makerFont) >= 0
        || (ownFamilies.indexOf(overrides.makerFont) >= 0 && Qt.fontFamilies().indexOf(overrides.makerFont) >= 0) ? overrides.makerFont : ""

    // The folder is new after the first download, which the model does not notice by itself.
    function rescanMakerFonts() {
        makerFiles.folder = "file://" + Caching.partsDir;
        makerFiles.folder = "file://" + Caching.partsDir + "/packs/fonts";
    }

    FolderListModel {
        id: makerFiles
        folder: "file://" + Caching.partsDir + "/packs/fonts"
        nameFilters: ["*.ttf", "*.otf"]
        showDirs: false
    }

    Instantiator {
        model: makerFiles
        delegate: FontLoader {
            required property url fileUrl
            source: fileUrl
            onStatusChanged: if (status === FontLoader.Ready && root.makerFamilies.indexOf(name) < 0) root.makerFamilies = root.makerFamilies.concat([name])
        }
    }
    readonly property string iconFont: "JetBrainsMono Nerd Font Mono"
    readonly property bool iconFontReady: true
    // Upstream lists the fonts it bundles; Ryoku's Fonts page owns fonts, so
    // pickers start from the system families.
    readonly property var bundledNames: []

    property var overrides: Config.getSetting("theme", {})
    // A theme made in the theme editor: colours for Python's own surfaces; the rest of the desktop keeps Ryoku's.
    readonly property var custom: (overrides.customTheme && overrides.customTheme.colors) || ({})
    // The python-<theme> preset Ryoku applied last (the shells index's lookApplied), or "".
    readonly property string appliedPreset: {
        const applied = Ryoku.Shells.index ? Ryoku.Shells.index.lookApplied : null;
        return applied && applied.item === "python" ? String(applied.preset || "") : "";
    }
    // Python's own radius applies with Ryoku's Subshell design (Settings › Style).
    readonly property bool authoredShapes: Ryoku.Theme.useSubshellDesign
    readonly property int borderRadius: Ryoku.Theme.designRadius(overrides.borderRadius !== undefined ? Number(overrides.borderRadius) : 8, Ryoku.Theme.cuts.mid)
    readonly property int clampedBorderRadius: {
        if (!Ryoku.Theme.useSubshellDesign) return borderRadius;
        return Math.floor(borderRadius <= 24 ? borderRadius : 24 + Math.pow(borderRadius - 24, 0.55));
    }

    readonly property real configuredOpacity: {
        const value = overrides.elementOpacity !== undefined ? Number(overrides.elementOpacity) : 100;
        return isNaN(value) ? 1.0 : Math.max(0.2, Math.min(1.0, value / 100.0));
    }
    readonly property bool blurBackground: overrides.blurBackground === true
    readonly property string blurStyle: overrides.blurStyle === "liquid" ? "liquid" : "blur"
    readonly property real liquidGlassOpacity: 0.1
    readonly property bool liquidGlass: blurBackground && blurStyle === "liquid"
    readonly property real elementOpacity: liquidGlass ? liquidGlassOpacity : configuredOpacity
    readonly property bool glassActive: blurBackground && elementOpacity < 0.999

    readonly property color dockLauncherBase: custom.base || Ryoku.Theme.surfaceContainerLowest
    readonly property color dockLauncherText: custom.text || Ryoku.Theme.onSurface
    readonly property color dockLauncherSubtext0: custom.subtext0 || Ryoku.Theme.onSurfaceVariant
    readonly property color dockLauncherSurface0: custom.surface0 || Ryoku.Theme.surfaceContainer
    readonly property color dockLauncherSurface1: custom.surface1 || Ryoku.Theme.surfaceContainerHigh
    readonly property color dockLauncherSurface2: custom.surface2 || Ryoku.Theme.surfaceContainerHighest
    readonly property color dockLauncherAccent: custom.mauve || Ryoku.Theme.primary
    readonly property color dockLauncherOnAccent: custom.crust || Ryoku.Theme.onPrimary

    function isAccentValue(value) {
        let v = String(value || "");
        return accentNames.indexOf(v) !== -1 || /^#[0-9a-fA-F]{6}$/.test(v);
    }

    function accentColor(value) {
        let v = String(value || "");
        return v.charAt(0) === "#" ? v : root[v];
    }

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t,
                       a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t,
                       a.a + (b.a - a.a) * t);
    }

    readonly property color base: custom.base || Ryoku.Theme.surfaceContainerLowest
    readonly property color mantle: custom.mantle || Ryoku.Theme.surfaceContainerLow
    readonly property color crust: custom.crust || Ryoku.Theme.surface
    readonly property color text: custom.text || Ryoku.Theme.onSurface
    readonly property color subtext0: custom.subtext0 || Ryoku.Theme.onSurfaceVariant
    readonly property color subtext1: custom.subtext1 || Ryoku.Theme.onSurfaceVariant
    readonly property color surface0: custom.surface0 || Ryoku.Theme.surfaceContainer
    readonly property color surface1: custom.surface1 || Ryoku.Theme.surfaceContainerHigh
    readonly property color surface2: custom.surface2 || Ryoku.Theme.surfaceContainerHighest
    readonly property color overlay0: custom.overlay0 || Ryoku.Theme.onSurfaceVariant
    readonly property color overlay1: custom.overlay1 || Ryoku.Theme.onSurfaceVariant
    readonly property color overlay2: custom.overlay2 || Ryoku.Theme.onSurfaceVariant
    readonly property color blue: custom.blue || Ryoku.Theme.primary
    readonly property color sapphire: custom.sapphire || Ryoku.Theme.secondary
    readonly property color peach: custom.peach || Ryoku.Theme.tertiary
    readonly property color green: custom.green || Ryoku.Theme.secondary
    readonly property color red: custom.red || Ryoku.Theme.error
    readonly property color mauve: custom.mauve || Ryoku.Theme.primary
    readonly property color pink: custom.pink || Ryoku.Theme.tertiary
    readonly property color yellow: custom.yellow || Ryoku.Theme.tertiary
    readonly property color maroon: custom.maroon || Ryoku.Theme.error
    readonly property color teal: custom.teal || Ryoku.Theme.secondary

    readonly property color primary: custom.mauve || Ryoku.Theme.primary
    readonly property color surfaceVariant: root.surface0
    readonly property color primaryContainer: custom.surface1 || Ryoku.Theme.primaryContainer
    readonly property color secondaryContainer: custom.surface2 || Ryoku.Theme.secondaryContainer
    readonly property color onSurface: root.text
    readonly property color onSecondaryContainer: custom.text || Ryoku.Theme.onSecondaryContainer
    readonly property color lavender: custom.lavender || mix(root.blue, root.mauve, 0.45)
    readonly property color flamingo: custom.flamingo || mix(root.peach, root.pink, 0.5)
    readonly property color rosewater: custom.rosewater || mix(root.pink, root.text, 0.4)
    readonly property color sky: custom.sky || mix(root.blue, root.teal, 0.5)

    // Upstream lightens its mid accents for bars and pills. Ryoku's accent is often light
    // already, and lightening that washes it out to white.
    function lift(colour, factor) {
        return colour.hslLightness > 0.7 ? colour : Qt.lighter(colour, factor);
    }
    readonly property var accentNames: ["mauve", "blue", "sapphire", "teal", "green", "yellow", "peach", "red", "maroon", "pink"]

    readonly property var matugenColors: ({
        "primary": root.mauve.toString(),
        "primary_container": root.surface0.toString(),
        "on_primary_container": root.text.toString(),
        "secondary": root.peach.toString(),
        "tertiary": root.teal.toString()
    })

    function faded(color) {
        return Qt.alpha(color, root.elementOpacity);
    }

    function reloadColors() {
        root.updateColors();
    }

    function updateColors() {
        root.overrides = Config.getSetting("theme", {});
    }

    Connections {
        target: Config
        function onSettingsLoaded() { root.updateColors(); }
        function onRawSettingsChanged() { root.updateColors(); }
    }

    Component.onCompleted: updateColors()
}
