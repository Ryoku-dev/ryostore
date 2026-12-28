import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.welcome
import inir.modules.iris.edit
import inir.modules.iris.settings
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls
import inir.modules.iris.components as Iris
import inir.modules.iris.wallpaper

Flickable {
    id: page
    Iris.IrisScrollFeel {}
    readonly property var root: WelcomeHost.wizard
    readonly property int columns: width < 560 ? 1 : width < 820 ? 2 : 3
    readonly property int rows: Math.ceil((root.familyWelcome?.irisWelcomeThemes?.length ?? 6) / page.columns)
    readonly property int gap: root.compact ? 12 : 14
    width: root.stepWidth
    contentHeight: column.implicitHeight
    clip: true
    interactive: contentHeight > height
    topMargin: root.compact ? 8 : 12
    bottomMargin: 8

    // The theme is worn over a wallpaper and a scheme: both are chosen here, and every card redraws on them.
    readonly property string wallpaper: Wallpapers.effectiveWallpaperPath
    readonly property var nearby: {
        const all = Array.from(Wallpapers.wallpapers ?? [])
        const at = Math.max(0, all.indexOf(page.wallpaper))
        const out = []
        for (let i = 0; i < Math.min(8, all.length); i++) out.push(all[(at + i) % all.length])
        return out
    }
    // picked here, kept by every theme worn after it (IrisWelcome.keptPaths)
    readonly property string scheme: { void Config.revision; return String(Config.getNestedValue("iris.appearance.scheme", "auto")) }

    // Welcome holds exclusive input. Open the real picker in this window, above
    // the step mask, and give the key back its focus after applying or cancelling.
    Popup {
        id: gallery
        parent: Overlay.overlay
        width: parent?.width ?? 0
        height: parent?.height ?? 0
        padding: 0
        modal: true
        focus: true
        dim: false
        closePolicy: Popup.CloseOnEscape
        background: Rectangle { color: page.root.welcomeScrim; opacity: 0.74 }
        onAboutToShow: GlobalStates.wallpaperSelectorOpen = true
        onClosed: {
            GlobalStates.wallpaperSelectorOpen = false
            more.forceActiveFocus()
        }
        contentItem: Loader {
            active: gallery.visible
            sourceComponent: IrisWallpaperPicker {
                embedded: true
                screen: page.root.focusedScreen
                onPresentChanged: if (!present && gallery.opened) gallery.close()
            }
        }
    }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: root.compact ? 12 : 16

        GridLayout {
            id: tools
            Layout.fillWidth: true
            columns: page.width < 760 ? 1 : 2
            columnSpacing: 22
            rowSpacing: 12

            Row {
                id: strip
                Layout.fillWidth: true
                Layout.preferredHeight: page.root.compact ? 46 : 54
                spacing: 8
                readonly property real tileW: Math.round(strip.height * 16 / 10)
                readonly property int fit: Math.max(1, Math.floor((strip.width + strip.spacing) / (strip.tileW + strip.spacing)) - 1)
                Repeater {
                    model: page.nearby.slice(0, strip.fit)
                    MouseArea {
                        id: tile
                        required property string modelData
                        readonly property bool chosen: tile.modelData === page.wallpaper
                        width: strip.tileW
                        height: strip.height
                        hoverEnabled: true
                        activeFocusOnTab: true
                        cursorShape: tile.chosen ? Qt.ArrowCursor : Qt.PointingHandCursor
                        Accessible.role: Accessible.Button
                        Accessible.name: FileUtils.fileNameForPath(tile.modelData)
                        function wear(): void {
                            if (!tile.chosen) Wallpapers.applySelectionTarget(tile.modelData, Wallpapers.familyTarget(), Appearance.m3colors.darkmode, "")
                        }
                        onClicked: tile.wear()
                        Keys.onReturnPressed: tile.wear()
                        Keys.onSpacePressed: tile.wear()
                        Rectangle {
                            visible: tile.chosen || tile.activeFocus
                            anchors.fill: parent
                            radius: IrisStyle.radiusRow
                            color: "transparent"
                            border.width: 2
                            border.color: IrisStyle.accentOnScene
                        }
                        ClippingRectangle {
                            anchors.fill: parent
                            anchors.margins: tile.chosen || tile.activeFocus ? 4 : 0
                            radius: tile.chosen || tile.activeFocus ? Math.max(IrisStyle.radiusMicro, IrisStyle.radiusRow - 4) : IrisStyle.radiusRow
                            color: IrisStyle.surfaceHighest
                            opacity: tile.containsMouse || tile.chosen ? 1 : 0.8
                            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
                            Iris.IrisImage { anchors.fill: parent; source: Wallpapers.stillUrlFor(tile.modelData) }
                        }
                    }
                }
                MouseArea {
                    id: more
                    width: strip.tileW
                    height: strip.height
                    hoverEnabled: true
                    activeFocusOnTab: true
                    cursorShape: Qt.PointingHandCursor
                    Accessible.role: Accessible.Button
                    Accessible.name: Translation.tr("More wallpapers")
                    onClicked: gallery.open()
                    Keys.onReturnPressed: gallery.open()
                    Keys.onSpacePressed: gallery.open()
                    PrismKey {
                        anchors.fill: parent
                        radius: IrisStyle.radiusRow
                        hovered: more.containsMouse
                        down: more.pressed
                        PrismGlyph { anchors.centerIn: parent; text: "photo_library"; color: PrismTheme.ink2; iconSize: PrismTheme.dp(20) }
                    }
                    Rectangle {
                        visible: more.activeFocus
                        anchors.fill: parent
                        radius: IrisStyle.radiusRow
                        color: "transparent"
                        border.width: 2
                        border.color: PrismTheme.accent
                    }
                }
            }
            Iris.IrisSegmented {
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                Layout.preferredWidth: fitWidth
                Layout.preferredHeight: 36
                options: [
                    { label: Translation.tr("Auto"), value: "auto", glyph: "auto_awesome" },
                    { label: Translation.tr("Dark"), value: "dark", glyph: "dark_mode" },
                    { label: Translation.tr("Ink"), value: "ink", glyph: "ink_pen" },
                    { label: Translation.tr("Light"), value: "light", glyph: "light_mode" }
                ]
                current: page.scheme
                onPicked: value => Config.setNestedValue("iris.appearance.scheme", value)
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: page.columns
            columnSpacing: page.gap
            rowSpacing: page.gap
            uniformCellWidths: true

            Repeater {
                model: root.familyWelcome?.irisWelcomeThemes
                IrisThemeCard {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.max(156, Math.floor((page.height - page.topMargin - page.bottomMargin
                        - note.implicitHeight - tools.implicitHeight - 2 * column.spacing - (page.rows - 1) * page.gap) / page.rows))
                    theme: modelData
                    screen: root.focusedScreen
                    shareable: false
                    over: root.familyWelcome?.keptArrangement ?? null
                    wearer: theme => root.familyWelcome.applyIrisTheme(theme.id)
                }
            }
        }

        WelcomeText {
            id: note
            Layout.fillWidth: true
            text: !(root.familyWelcome?.themeAsWorn ?? true) ? Translation.tr("Custom theme")
                : Translation.tr("Material, shape and motion. More themes in Studio.")
            font.pixelSize: root.welcomeFontCaption
            color: root.welcomeSecondaryText
            elide: Text.ElideRight
        }
    }
}
