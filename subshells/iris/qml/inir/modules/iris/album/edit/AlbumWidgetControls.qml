pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir.modules.shared.background.widgets
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls
import inir.modules.iris.widgets
import inir.modules.iris.album.edit.sheet

// A widget's quick controls: its mark and name, its pages as a segmented pill, then each page (`sheet/`): choices drawn
// as cards that stand on the accent when chosen, settings as lines on a hairline. Hosted by the edit card (AlbumInspector) and by the lock's.
ColumnLayout {
    id: root

    required property var widget
    property bool onLock: false
    // Beside its widget (Edit Mode): as tall as its page, closed from its corner.
    property bool floating: false
    // Inside a page that says its name, holds its pages and scrolls (AlbumPage): only what the page holds.
    property bool headless: false
    property Component headerActions: null
    signal closeRequested()
    readonly property real d: IrisStyle.density
    // The corner of its plates: the sheet that hosts it sets it, so they stay concentric with that sheet (DI29).
    property real plateRadius: IrisStyle.radiusRow
    // Draws a list of rows, given by a host that can (the edit sheet). `AlbumRows`-shaped: `specs`.
    property Component optionRows: null
    // The keys this sheet draws itself; every other row of the widget comes from the manifest, on its page.
    readonly property var drawn: ["sizeClass", DesktopWidgetDesign.spec.key, "widgetScale", "placementStrategy", "locked"]
        .concat(root.widget.familyFaced ? ["showBackground", "cornerRadius", "iris.material", "iris.opacity"] : [])
        .concat(root.widget.ownControlKeys)
    readonly property var widgetRows: root.optionRows ? DesktopWidgetOptions.sheetRows(root.widget.configEntryName, "widget", root.drawn)
        .map(spec => Object.assign({}, spec, { group: "" })) : []
    readonly property var lookRows: root.optionRows ? DesktopWidgetOptions.sheetRows(root.widget.configEntryName, "look", root.drawn)
        .map(spec => Object.assign({}, spec, { group: "" })) : []
    readonly property bool faced: root.widget.familyFaced
    readonly property bool plated: root.widget.showBackground
    readonly property var pages: [
        { value: "widget", label: "Widget" },
        { value: "look", label: "Look" },
        { value: "arrange", label: "Arrange" }
    ].concat(root.widget.stacked ? [{ value: "stack", label: "Stack" }] : [])
    readonly property string page: root.pages.some(entry => entry.value === root.widget._quickTab) ? root.widget._quickTab : "widget"
    readonly property string wallpaperUrl: WallpaperListener.wallpaperUrlForScreen(root.QsWindow?.window?.screen ?? null)
    readonly property string ownMaterial: String(root.widget._readConfigKey("iris.material") ?? "auto")
    readonly property string sharedMaterial: String(Config.options?.iris?.widgets?.material ?? "glass")
    // What stands behind the widget, one row: no plate at all, the one every widget shares (from Settings), or its own.
    readonly property var materials: [
        { value: "none", label: Translation.tr("None") },
        { value: "auto", label: Translation.tr("Shared") },
        { value: "glass", label: Translation.tr("Glass") },
        { value: "solid", label: Translation.tr("Solid") },
        { value: "tinted", label: Translation.tr("Tinted") }
    ].filter(entry => entry.value !== "auto" || root.sharedMaterial !== "clear")
    readonly property string surface: !root.plated ? "none"
        : ["glass", "solid", "tinted"].includes(root.ownMaterial) ? root.ownMaterial
        : root.sharedMaterial === "clear" ? "glass" : "auto"
    function pickSurface(value: string): void {
        root.widget._setOutputValues(value === "none" ? { showBackground: false } : { showBackground: true, "iris.material": value })
    }
    readonly property real cornerMax: 40
    readonly property int cornerValue: Number(root.widget.cornerRadiusOverride)
    readonly property real opacityMin: 20
    readonly property int opacityValue: Math.round(root.widget.look.surfaceOpacity(root.widget) * 100)
    readonly property real scaleMin: 60
    readonly property real scaleMax: 160
    readonly property real scaleValue: Math.round(root.widget.scaleFactor * 100)

    function materialColor(value: string): color {
        const material = value === "none" ? "clear" : value === "auto" ? root.sharedMaterial : value
        if (material === "tinted")
            return root.widget.look.tintedPlate
        if (material === "solid")
            return IrisStyle.surface
        return ColorUtils.applyAlpha(IrisStyle.surface, IrisStyle.materialVeil[material] ?? 1)
    }

    spacing: PrismTheme.dp(10)
    onPageChanged: pagesView.contentY = 0
    readonly property string designLabel: root.widget.stacked ? ""
        : (root.widget.designChoices.find(entry => entry.value === root.widget.widgetDesign)?.label ?? "")

    RowLayout {
        visible: !root.headless
        Layout.fillWidth: true
        spacing: PrismTheme.dp(8)

        IrisIconButton {
            visible: !root.onLock && !root.floating
            implicitWidth: PrismTheme.dp(34)
            implicitHeight: implicitWidth
            materialIcon: "arrow_back"
            iconSize: PrismTheme.dp(20)
            Accessible.name: Translation.tr("Back to widgets")
            tooltip: Translation.tr("Back to widgets")
            onClicked: root.closeRequested()
        }
        IrisSquircle {
            Layout.preferredWidth: PrismTheme.dp(36)
            Layout.preferredHeight: Layout.preferredWidth
            tint: root.widget.identityTint
            glyph: root.widget.identityGlyph
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: PrismTheme.dp(2)
            PrismText {
                Layout.fillWidth: true
                text: root.widget.displayName
                font.family: IrisStyle.fontTitle
                font.pixelSize: IrisStyle.typeTitle
                font.weight: IrisStyle.weight(Font.Bold)
            }
            PrismText {
                Layout.fillWidth: true
                visible: text.length > 0
                text: [root.widget.sizeChoices.length > 1 ? (root.widget.sizeLabels[root.widget.sizeClass] ?? "") : "",
                    root.designLabel].filter(part => part.length > 0).join(" · ")
                color: PrismTheme.ink2
                font.pixelSize: PrismTheme.small
            }
        }
        Loader {
            active: root.headerActions !== null
            sourceComponent: root.headerActions
        }
        PrismRound {
            implicitWidth: PrismTheme.dp(30)
            glyph: "close"
            glyphSize: PrismTheme.dp(16)
            onClicked: root.closeRequested()
            Accessible.role: Accessible.Button
            visible: root.onLock || root.floating
            Accessible.name: Translation.tr("Close")
        }
    }

    PrismChoice {
        visible: !root.headless
        Layout.fillWidth: true
        choices: root.pages
        current: root.page
        room: Number.POSITIVE_INFINITY
        thumbFill: PrismTheme.accent
        thumbInk: PrismTheme.inkAccent
        onPicked: value => root.widget._quickTab = value
        Accessible.name: Translation.tr("Quick controls")
    }

    Flickable {
        id: pagesView
        Layout.fillWidth: true
        Layout.fillHeight: !root.onLock
        Layout.preferredHeight: root.onLock || root.floating ? contentHeight : 0
        contentWidth: width
        contentHeight: pageStack.height + PrismTheme.dp(8)
        boundsBehavior: Flickable.StopAtBounds
        interactive: !root.onLock && !root.headless
        clip: !root.onLock && !root.headless
        ScrollBar.vertical: IrisScrollBar { enabled: pagesView.interactive; visible: enabled }

        StackLayout {
            id: pageStack
            width: pagesView.width
            height: children[currentIndex]?.implicitHeight ?? 0
            currentIndex: Math.max(0, ["widget", "stack", "look", "arrange"].indexOf(root.page))

            SheetWidgetPage { controls: root }

            // Built only for a widget in a stack: the sheet measures every page, and an empty one counts nothing.
            Loader {
                Layout.fillWidth: true
                Layout.fillHeight: false
                Layout.alignment: Qt.AlignTop
                active: root.widget.stacked
                sourceComponent: IrisStackControls {
                    widget: root.widget
                    rowRadius: PrismTheme.dp(12)
                    part: "manage"
                }
            }

            SheetLookPage { controls: root }

            SheetArrangePage {
                controls: root
                joinControls: Component {
                    IrisStackControls {
                        widget: root.widget
                        rowRadius: PrismTheme.dp(12)
                        part: "join"
                    }
                }
            }
        }
    }
}
