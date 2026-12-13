import QtQuick
import QtQuick.Layouts
import Quickshell
import "../.."
import "../services"
import "../common"
import "../common/widgets"

/**
 * The Style catalogue's root: light or dark, Imi's themes and the way to
 * Ryoku's own colours. A theme is one of Imi's store presets
 * (MaterialThemeLoader.themes): choosing it applies its colours and light or
 * dark across the desktop, and "Restore my previous look" puts the user's own
 * look back. Light or dark follows the applied theme into its preset in that
 * mode. Wallpaper changes made through the catalogue are recorded in Edit
 * Mode's history (EditModeChromeSurface's style history).
 */
StyledFlickable {
    id: root

    contentHeight: column.implicitHeight
    clip: true

    readonly property var background: Config.options.background
    readonly property bool darkMode: Appearance.m3colors.darkmode
    // Themes in the mode on show; the other mode's are a tap on the chips away
    readonly property var shownThemes: MaterialThemeLoader.themes.filter(t => (t.mode === "dark") === root.darkMode)

    // A separate light wallpaper, when there is one, goes with the mode.
    function setDarkMode(dark) {
        if (dark === root.darkMode)
            return;
        if (root.background.useSeparateLightModeWallpaper) {
            const path = dark ? root.background.wallpaperPath : root.background.lightModeWallpaperPath;
            if (path && path !== "") {
                if (dark)
                    Wallpapers.apply(path, true);
                else
                    Wallpapers.applyLightModeWallpaper(path);
            }
        }
        MaterialThemeLoader.setDarkMode(dark);
    }

    ColumnLayout {
        id: column
        width: root.width
        spacing: 3

        // ── Light or dark ────────────────────────────────────────────────────
        EditOptionChips {
            Layout.topMargin: 10
            label: Translation.tr("Theme")
            compact: false
            currentValue: root.darkMode ? "dark" : "light"
            options: [
                { "displayName": Translation.tr("Light"), "icon": "light_mode", "value": "light" },
                { "displayName": Translation.tr("Dark"), "icon": "dark_mode", "value": "dark" }
            ]
            onSelected: value => root.setDarkMode(value === "dark")
        }

        // ── Themes ───────────────────────────────────────────────────────────
        EditPanelSectionLabel {
            Layout.topMargin: 10
            visible: root.shownThemes.length > 0
            text: Translation.tr("Themes")
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 2
            Layout.rightMargin: 2
            columns: 2
            columnSpacing: 6
            rowSpacing: 6

            Repeater {
                model: root.shownThemes

                delegate: ThemeCard {
                    required property var modelData
                    Layout.fillWidth: true
                    theme: modelData
                }
            }
        }

        EditPanelRow {
            Layout.fillWidth: true
            Layout.topMargin: 10
            visible: MaterialThemeLoader.restorable
            symbol: "history"
            title: Translation.tr("Restore my previous look")
            subtitle: MaterialThemeLoader.applied !== null
                ? Translation.tr("Back to the look from before %1").arg(MaterialThemeLoader.applied.name)
                : Translation.tr("Back to the look from before the theme")
            trailingKind: "none"
            onActivated: MaterialThemeLoader.restore()
        }

        // Ryoku or wallpaper colours, the scheme variant, app theming and
        // scheduling: Ryoku's, in Settings › Style.
        EditPanelRow {
            Layout.fillWidth: true
            Layout.topMargin: MaterialThemeLoader.restorable ? 3 : 10
            symbol: "palette"
            title: Translation.tr("Colours & Themes settings")
            subtitle: Translation.tr("Ryoku Settings › Style")
            trailingKind: "chevron"
            onActivated: {
                GlobalStates.closeEditMode();
                MaterialThemeLoader.openStyleSettings();
            }
        }

        Item {
            Layout.fillWidth: true
            implicitHeight: 8
        }
    }

    // One theme: its own surface with its accents on it, named in its own ink.
    component ThemeCard: Rectangle {
        id: card

        property var theme: ({})
        readonly property var roles: MaterialThemeLoader.palettes[card.theme.colorscheme] ?? ({})
        readonly property bool active: MaterialThemeLoader.appliedId === card.theme.id
        readonly property bool hovered: cardHover.hovered

        implicitHeight: 52
        radius: card.active ? Appearance.rounding.large : Appearance.rounding.normal
        color: card.roles.mSurface ?? Appearance.colors.colLayer2
        border.width: card.active ? 2 : 1
        border.color: card.active ? Appearance.colors.colPrimary
            : (card.hovered ? Appearance.colors.colOutline : Appearance.colors.colOutlineVariant)
        scale: cardTap.pressed ? 0.96 : (card.hovered ? 1.02 : 1)

        Behavior on radius {
            enabled: !Appearance.reducedMotion
            animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(card)
        }
        Behavior on scale {
            enabled: !Appearance.reducedMotion
            animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(card)
        }
        Behavior on border.color {
            enabled: !Appearance.reducedMotion
            animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(card)
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 10
            spacing: 8

            Row {
                spacing: -4
                Repeater {
                    model: ["mPrimary", "mSecondary", "mTertiary"]
                    delegate: Rectangle {
                        required property string modelData
                        width: 16
                        height: 16
                        radius: 8
                        color: card.roles[modelData] ?? Appearance.colors.colPrimary
                        border.width: 1.5
                        border.color: card.roles.mSurface ?? Appearance.colors.colLayer2
                    }
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: card.theme.name ?? ""
                elide: Text.ElideRight
                font.pixelSize: Appearance.font.pixelSize.small
                color: card.roles.mOnSurface ?? Appearance.colors.colOnLayer2
            }

            MaterialSymbol {
                visible: card.active
                text: "check_circle"
                iconSize: 18
                fill: 1
                color: card.roles.mPrimary ?? Appearance.colors.colPrimary
            }
        }

        HoverHandler {
            id: cardHover
            cursorShape: card.active ? Qt.ArrowCursor : Qt.PointingHandCursor
        }
        TapHandler {
            id: cardTap
            enabled: !card.active
            onTapped: MaterialThemeLoader.apply(card.theme.id)
        }
        StyledToolTip {
            text: card.active ? Translation.tr("%1 · applied").arg(card.theme.name) : Translation.tr("Apply %1").arg(card.theme.name)
            extraVisibleCondition: card.hovered
        }
    }
}
