pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.pieces
import inir.modules.iris.frame
import inir.modules.iris.settings
import inir.modules.iris.state

ColumnLayout {
    id: root
    property string screenName: GlobalStates.focusedScreen?.name ?? ""
    readonly property real d: IrisStyle.density
    readonly property bool barred: { Config.revision; return IrisOptions.islandZoned() }
    readonly property var extras: root.barred ? IrisPieces.barOwn.filter(piece => piece.id !== "island").concat(IrisPieces.extras)
        : IrisPieces.extras.filter(extra => !IrisFrame.announcements.includes(extra.id))
    property int targetZone: 4
    property string category: "all"
    readonly property bool upright: ["left", "right"].includes(String(Config.options?.iris?.bar?.position ?? "top"))
    readonly property var zones: root.barred ? IrisOptions.barZonesFor(root.screenName) : [[], [], [], [], []]
    readonly property var placed: root.barred ? [].concat(...root.zones).filter(id => id !== "|")
        : root.extras.filter(piece => root.isOn(piece.id)).map(piece => piece.id)
    readonly property var zoneNames: root.upright ? ["Top", "Upper centre", "Middle", "Lower centre", "Bottom"] : ["Left", "Centre left", "Centre", "Centre right", "Right"]
    readonly property var filtered: {
        const query = search.text.trim().toLowerCase()
        return root.extras.filter(piece => (root.category === "all" || IrisPieces.barGroupOf(piece.id).id === root.category)
            && (!query || [piece.label, Translation.tr(piece.label), piece.description, Translation.tr(piece.description ?? ""), ...(piece.keywords ?? [])]
                .some(value => String(value ?? "").toLowerCase().includes(query))))
    }
    function isOn(id: string): bool {
        if (root.barred) return root.placed.some(instance => IrisPieces.barKind(instance) === id)
        return Config.options?.iris?.bubbles?.extras?.[id]?.enable ?? false
    }
    function add(id: string): void {
        if (root.barred) {
            const next = IrisOptions.barZonesFor(root.screenName)
            if (!IrisPieces.repeatable(id) && next.some(zone => zone.includes(id))) return
            next[root.targetZone].push(IrisPieces.nextBarId(id, [].concat(...next)))
            IrisOptions.setBarZonesFor(next, root.screenName)
        } else Config.setNestedValue("iris.bubbles.extras." + id + ".enable", true)
    }
    function remove(id: string): void {
        if (id === "island") return
        if (root.barred) IrisOptions.moveBarPiece(id, -1, "", root.screenName)
        else Config.setNestedValue("iris.bubbles.extras." + id + ".enable", false)
    }
    property string pendingInspection: ""
    Timer {
        id: inspectLater
        interval: 0
        onTriggered: IrisState.editSelection = (root.barred ? "bar:" : "extra-") + root.pendingInspection
    }
    function inspect(id: string): void {
        root.pendingInspection = id
        inspectLater.restart()
    }

    spacing: Math.round(14 * root.d)
    RowLayout {
        Layout.fillWidth: true
        IrisText {
            Layout.fillWidth: true
            text: Translation.tr("Pieces")
            role: IrisText.Display
            font.pixelSize: IrisStyle.typeTitleL
        }
        IrisText {
            text: Translation.tr("On screen") + " · " + root.placed.length
            role: IrisText.Meta
        }
    }
    ColumnLayout {
        visible: root.barred || root.placed.length > 0
        Layout.fillWidth: true
        spacing: Math.round(8 * root.d)
        IrisText {
            Layout.fillWidth: true
            text: Translation.tr(root.barred ? "Placement" : "On screen")
            role: IrisText.Name
            font.weight: IrisStyle.weight(Font.DemiBold)
        }
        GridLayout {
            Layout.fillWidth: true
            columns: root.barred && width >= 360 * root.d ? 3 : 1
            columnSpacing: Math.round(6 * root.d)
            rowSpacing: Math.round(6 * root.d)
            Repeater {
                model: root.barred ? root.zoneNames : ["On screen"]
                ColumnLayout {
                    id: zone
                    required property int index
                    required property string modelData
                    readonly property var instances: root.barred ? root.zones[zone.index].filter(id => id !== "|") : root.placed
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    spacing: Math.round(6 * root.d)
                    IrisChip {
                        Layout.fillWidth: true
                        visible: root.barred
                        label: Translation.tr(zone.modelData) + " · " + zone.instances.length
                        selected: root.targetZone === zone.index
                        quiet: !selected
                        onClicked: root.targetZone = zone.index
                    }
                    Flow {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.max(Math.round(30 * root.d), implicitHeight)
                        spacing: Math.round(4 * root.d)
                        Repeater {
                            model: zone.instances
                            IrisChip {
                                required property string modelData
                                glyph: IrisPieces.listGlyph(modelData)
                                label: Translation.tr(IrisPieces.barLabel(modelData))
                                labelCap: Math.round(146 * root.d)
                                width: Math.min(implicitWidth, Math.max(0, parent.width))
                                quiet: true
                                onClicked: root.inspect(modelData)
                            }
                        }
                        IrisChip {
                            visible: root.barred && zone.instances.length === 0
                            glyph: "add"
                            label: Translation.tr("Add")
                            quiet: true
                            onClicked: { root.targetZone = zone.index; search.forceActiveFocus() }
                        }
                    }
                }
            }
        }
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: Math.round(6 * root.d)
        IrisField {
            id: search
            Layout.fillWidth: true
            implicitHeight: Math.round(38 * root.d)
            placeholderText: Translation.tr("Search")
            Accessible.name: placeholderText
            font.pixelSize: IrisStyle.typeLabel
        }
        IrisIconButton {
            visible: search.text.length > 0
            materialIcon: "close"
            Accessible.name: Translation.tr("Clear")
            onClicked: search.clear()
        }
    }
    Flow {
        Layout.fillWidth: true
        Layout.preferredHeight: implicitHeight
        spacing: Math.round(6 * root.d)
        Repeater {
            model: [{ id: "all", label: "All" }].concat(IrisPieces.barGroups)
            IrisChip {
                required property var modelData
                label: Translation.tr(modelData.label)
                selected: root.category === modelData.id
                quiet: !selected
                onClicked: root.category = modelData.id
            }
        }
    }
    GridLayout {
        id: catalog
        visible: root.filtered.length > 0
        Layout.maximumHeight: implicitHeight
        Layout.fillWidth: true
        columns: width >= 490 * root.d ? 2 : 1
        columnSpacing: Math.round(24 * root.d)
        rowSpacing: 0
        Repeater {
            model: root.filtered
            Item {
                id: tile
                required property int index
                required property var modelData
                readonly property var instances: root.placed.filter(id => IrisPieces.barKind(id) === tile.modelData.id)
                readonly property bool on: tile.instances.length > 0
                readonly property bool repeatable: root.barred && IrisPieces.repeatable(tile.modelData.id)
                readonly property bool ready: root.barred || IrisPieces.available(tile.modelData.id)
                readonly property var reason: root.barred || !tile.ready ? IrisOptions.barPieceWhy(tile.modelData.id) : { say: "", waits: false }
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.fillHeight: true
                Layout.preferredHeight: Math.max(Math.round(72 * root.d), tileContent.implicitHeight + Math.round(20 * root.d))
                IrisHairline {
                    visible: tile.index >= catalog.columns
                    x: words.x
                    width: Math.max(0, tile.width - x)
                }
                RowLayout {
                    id: tileContent
                    anchors.fill: parent
                    anchors.topMargin: Math.round(10 * root.d)
                    anchors.bottomMargin: anchors.topMargin
                    spacing: Math.round(10 * root.d)
                    MaterialSymbol {
                        Layout.preferredWidth: Math.round(30 * root.d)
                        horizontalAlignment: Text.AlignHCenter
                        text: IrisPieces.listGlyph(tile.modelData.id)
                        iconSize: Math.round(22 * root.d)
                        color: tile.on ? IrisStyle.accent : IrisStyle.subtext
                        fill: tile.on ? 1 : 0
                    }
                    ColumnLayout {
                        id: words
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: Math.round(4 * root.d)
                        IrisText {
                            Layout.fillWidth: true
                            text: Translation.tr(tile.modelData.label)
                            role: IrisText.Name
                            font.weight: IrisStyle.weight(Font.DemiBold)
                            wrapMode: Text.WordWrap
                        }
                        IrisText {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: Translation.tr(tile.reason.say || (tile.modelData.description === tile.modelData.label ? "" : tile.modelData.description) || "")
                            role: IrisText.Meta
                            wrapMode: Text.WordWrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                        }
                        IrisText {
                            Layout.fillWidth: true
                            visible: tile.on
                            text: root.barred ? root.zones.map((zone, i) => ({ name: root.zoneNames[i], count: zone.filter(id => tile.instances.includes(id)).length })).filter(zone => zone.count > 0).map(zone => Translation.tr(zone.name) + (zone.count > 1 ? " ×" + zone.count : "")).join(" · ")
                                : Translation.tr("Added")
                            color: IrisStyle.accent
                            font.pixelSize: IrisStyle.typeFootnote
                            elide: Text.ElideRight
                        }
                    }
                    ColumnLayout {
                        spacing: Math.round(6 * root.d)
                        IrisIconButton {
                            materialIcon: tile.on && !tile.repeatable ? "tune" : "add"
                            selected: tile.on && !tile.repeatable
                            enabled: tile.ready || tile.on
                            Accessible.name: tile.on && !tile.repeatable ? Translation.tr("Edit") : Translation.tr("Add %1").arg(Translation.tr(tile.modelData.label))
                            tooltip: Accessible.name
                            onClicked: tile.on && !tile.repeatable ? root.inspect(tile.instances[0]) : root.add(tile.modelData.id)
                        }
                        IrisIconButton {
                            visible: tile.on && !tile.repeatable
                            materialIcon: "remove"
                            Accessible.name: Translation.tr("Remove") + " " + Translation.tr(tile.modelData.label)
                            tooltip: Accessible.name
                            onClicked: root.remove(tile.instances[0])
                        }
                    }
                }
            }
        }
    }
    IrisEmpty {
        Layout.fillWidth: true
        Layout.topMargin: Math.round(14 * root.d)
        visible: root.filtered.length === 0
        text: Translation.tr("No results")
    }
}
