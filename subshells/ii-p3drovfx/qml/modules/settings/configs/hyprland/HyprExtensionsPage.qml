pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../../services"
import "../../../common"
import "../../../common/functions"
import "../../../common/widgets"
import "../colors"

/**
 * Settings -> Hyprland -> Extensions: third-party features kept outside the shell.
 *
 * One pane to add an extension, then a tile for each: on or off, its own settings page,
 * update and remove. The format is documented in .github/EXTENSIONS.md.
 */
HyprSubPage {
    id: page

    title: Translation.tr("Extensions")
    subtitle: Translation.tr("Features made by other people")

    readonly property var tileShapes: [MaterialShape.Shape.Cookie12Sided, MaterialShape.Shape.Flower,
        MaterialShape.Shape.SoftBurst, MaterialShape.Shape.Clover4Leaf]
    readonly property bool installing: ExtensionManager.busy && ExtensionManager.busyId === ""

    Component.onCompleted: ExtensionManager.discover()

    headerActions: HyprPill {
        materialIcon: "menu_book"
        mainText: page.wide ? Translation.tr("Create an extension") : Translation.tr("Create")
        onClicked: Qt.openUrlExternally("https://github.com/P3DROVFX/ii-p3drovfx/blob/dev/.github/EXTENSIONS.md")
    }

    // Ryoku: what a person should know about one before adding it, by repository name.
    readonly property var notes: ({
        "ii-music-downloader": Translation.tr("Changes the maker's own Music app, so its download buttons do not show in Ryoku."),
        "ii-hyprimate": Translation.tr("Builds a compositor plugin from source and loads that code into Hyprland. Hyprland only.")
    })
    function noteFor(repo: var): string {
        return page.notes[String(repo ?? "").replace(/(\.git)?\/*$/, "").split("/").pop()] ?? "";
    }

    // Ryoku: the catalogue entry waiting for a yes. Nothing is fetched before it.
    property var pending: null

    HyprPane {
        symbol: "extension"
        shape: MaterialShape.Shape.Cookie9Sided
        title: page.pending ? Translation.tr("Install %1?").arg(page.pending.name) : Translation.tr("Made by others")
        subtitle: page.installing ? Translation.tr("Installing…") : page.pending
            ? Translation.tr("By %1, github.com/%2").arg(page.pending.author).arg(page.pending.repo)
            : Translation.tr("It stays off until you turn it on")

        StyledText {
            Layout.fillWidth: true
            text: Translation.tr("Made by others, not checked by Ryoku. It runs with your rights.")
            wrapMode: Text.WordWrap
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colOnSurfaceVariant
        }
        NoticeBox {
            Layout.fillWidth: true
            visible: page.noteFor(page.pending?.repo) !== ""
            materialIcon: "info"
            text: page.noteFor(page.pending?.repo)
        }

        RowLayout {
            visible: page.pending !== null
            spacing: 8

            HyprPill {
                prominent: true
                enabled: !ExtensionManager.busy
                materialIcon: "download"
                mainText: Translation.tr("Install")
                onClicked: {
                    ExtensionManager.install(page.pending.repo);
                    page.pending = null;
                }
            }
            HyprPill {
                materialIcon: "open_in_new"
                mainText: Translation.tr("Source")
                onClicked: Qt.openUrlExternally(`https://github.com/${page.pending.repo}`)
            }
            HyprPill {
                materialIcon: "close"
                mainText: Translation.tr("Cancel")
                onClicked: page.pending = null
            }
        }
    }

    // On its own, so its corners do not join the pane above as if they were one group.
    ColumnLayout {
        Layout.fillWidth: true
        visible: ExtensionManager.lastError !== ""

        NoticeBox {
            Layout.fillWidth: true
            materialIcon: "error"
            text: ExtensionManager.lastError
        }
    }

    NoticeBox {
        Layout.fillWidth: true
        visible: ExtensionManager.offReason !== ""
        materialIcon: "warning"
        text: ExtensionManager.offReason
    }

    HyprPill {
        visible: ExtensionManager.ids.some(id => ExtensionManager.installed[id].enabled)
            || Object.values(WidgetExtensionManager.installedWidgets).some(w => w.enabled)
        materialIcon: "power_settings_new"
        mainText: Translation.tr("Turn all off")
        onClicked: ExtensionManager.disableAll()
    }

    GridLayout {
        id: tiles
        Layout.fillWidth: true
        visible: ExtensionManager.ids.length > 0
        columns: page.wide ? 2 : 1
        columnSpacing: 12
        rowSpacing: 12
        uniformCellWidths: true

        Repeater {
            model: ExtensionManager.ids
            delegate: ExtensionTile {}
        }
    }

    M3EEmptyState {
        Layout.fillWidth: false
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 36
        visible: ExtensionManager.ready && ExtensionManager.ids.length === 0 && ExtensionManager.available.length === 0
        icon: "extension"
        title: Translation.tr("No extensions yet")
        subtitle: Translation.tr("Hyprland plugins and other features live in their own repositories. Pick one from the list below.")
    }

    AppSettingsSection {
        Layout.topMargin: 12
        visible: ExtensionManager.available.length > 0
        title: Translation.tr("Discover")
        symbol: "explore"
        description: Translation.tr("From GitHub, where anyone can publish. The verified ones were reviewed by the ii maintainer.")

        GridLayout {
            id: discoverTiles
            Layout.fillWidth: true
            columns: page.wide ? 2 : 1
            columnSpacing: 12
            rowSpacing: 12
            uniformCellWidths: true

            Repeater {
                model: ExtensionManager.available
                delegate: DiscoverTile {}
            }
        }
    }

    /// Something to install. Clicking it opens the source, which is what there is to look at.
    component DiscoverTile: ColorsFeatureTile {
        id: offer

        required property var modelData
        required property int index

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.columnSpan: offer.index === 0 && ExtensionManager.available.length % 2 === 1 ? discoverTiles.columns : 1
        implicitHeight: page.noteFor(offer.modelData.repo) !== "" ? 244 : 200

        symbol: offer.modelData.icon
        shapeOff: offer.engaged ? MaterialShape.Shape.Cookie12Sided : MaterialShape.Shape.Cookie7Sided
        title: offer.modelData.name
        summary: offer.modelData.description
        showSwitch: false
        onToggled: Qt.openUrlExternally(`https://github.com/${offer.modelData.repo}`)

        MaterialSymbol {
            visible: offer.modelData.verified
            text: "verified"
            fill: 1
            iconSize: 20
            color: Appearance.colors.colPrimary

            HoverHandler {
                id: verifiedHover
            }
            StyledToolTip {
                extraVisibleCondition: verifiedHover.hovered
                text: Translation.tr("Verified")
            }
        }
        StyledText {
            Layout.fillWidth: true
            visible: text !== ""
            text: page.noteFor(offer.modelData.repo)
            wrapMode: Text.WordWrap
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: offer.colContent
        }
        StyledText {
            Layout.fillWidth: true
            text: [offer.modelData.repo.split("/")[0], offer.modelData.stars > 0 ? `★ ${offer.modelData.stars}` : ""]
                .filter(part => part).join(" · ")
            elide: Text.ElideRight
            font.pixelSize: Appearance.font.pixelSize.smaller
            font.weight: Font.DemiBold
            color: offer.colContent
        }
        HyprPill {
            implicitHeight: 36
            prominent: true
            enabled: !ExtensionManager.busy
            materialIcon: "download"
            mainText: page.installing && ExtensionManager.busySource === offer.modelData.repo
                ? Translation.tr("Installing…") : Translation.tr("Install")
            onClicked: page.pending = offer.modelData
        }
    }

    component ExtensionTile: ColorsFeatureTile {
        id: tile

        required property string modelData
        required property int index

        readonly property var entry: ExtensionManager.installed[tile.modelData] ?? ({ manifest: {} })
        readonly property var manifest: tile.entry.manifest
        readonly property string problem: ExtensionManager.handles[tile.modelData]?.error ?? ""
        readonly property bool working: ExtensionManager.busyId === tile.modelData

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        // The first one takes the whole row when the rest would leave a hole at the end.
        Layout.columnSpan: tile.index === 0 && ExtensionManager.ids.length % 2 === 1 ? tiles.columns : 1
        implicitHeight: page.noteFor(tile.entry.repoUrl) !== "" ? 244 : 200
        enabled: !ExtensionManager.busy
        // Ryoku: it can only work inside Hyprland, so elsewhere there is no switch.
        readonly property bool usable: tile.modelData !== "hyprimate" || HyprlandData.onHyprland
        showSwitch: tile.usable

        symbol: tile.manifest.icon ?? "extension"
        shapeOn: page.tileShapes[tile.index % page.tileShapes.length]
        title: tile.manifest.name ?? tile.modelData
        summary: tile.working ? Translation.tr("Working…")
            : tile.problem !== "" ? Translation.tr("Could not start. Details are in the shell log.")
            : (tile.manifest.description ?? "")
        checked: tile.entry.enabled ?? false
        configurable: tile.usable && tile.checked && !!tile.manifest.settings
        onToggled: value => ExtensionManager.setEnabled(tile.modelData, value)
        onConfigureRequested: {
            ExtensionManager.openId = tile.modelData;
            HyprNavigation.open(page, Qt.resolvedUrl("HyprExtensionSettingsPage.qml"));
        }

        StyledText {
            Layout.fillWidth: true
            visible: text !== ""
            text: page.noteFor(tile.entry.repoUrl)
            wrapMode: Text.WordWrap
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: tile.colContent
        }
        StyledText {
            Layout.fillWidth: true
            text: [tile.manifest.author, tile.manifest.version, tile.entry.isLocal ? Translation.tr("Local folder") : (tile.entry.commit ?? "").slice(0, 7)]
                .filter(part => part).join(" · ")
            elide: Text.ElideRight
            font.pixelSize: Appearance.font.pixelSize.smaller
            font.weight: Font.DemiBold
            color: tile.colContent

            HoverHandler {
                id: originHover
            }
            StyledToolTip {
                extraVisibleCondition: originHover.hovered
                text: tile.entry.repoUrl || (tile.entry.path ?? "")
            }
        }
        TileAction {
            symbol: "refresh"
            label: tile.entry.isLocal ? Translation.tr("Reload") : Translation.tr("Update")
            colContent: tile.colContent
            onClicked: ExtensionManager.update(tile.modelData)
        }
        TileAction {
            symbol: "delete"
            label: Translation.tr("Remove")
            colContent: Appearance.colors.colOnErrorContainer
            colBackground: Appearance.colors.colErrorContainer
            colBackgroundHover: Appearance.colors.colErrorContainerHover
            colRipple: Appearance.colors.colErrorContainerActive
            onClicked: ExtensionManager.uninstall(tile.modelData)
        }
    }

    component TileAction: RippleButton {
        id: action

        property string symbol: ""
        property string label: ""
        property color colContent: Appearance.colors.colOnLayer1

        implicitWidth: 36
        implicitHeight: 36
        buttonRadius: height / 2
        buttonRadiusPressed: Appearance.rounding.small
        colBackground: ColorUtils.applyAlpha(action.colContent, 0.1)
        colBackgroundHover: ColorUtils.applyAlpha(action.colContent, 0.18)
        colRipple: ColorUtils.applyAlpha(action.colContent, 0.26)
        Accessible.name: action.label

        contentItem: MaterialSymbol {
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: action.symbol
            iconSize: 20
            color: action.colContent
        }

        StyledToolTip {
            text: action.label
        }
    }
}
