pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common.widgets
import inir.modules.iris.pieces
import inir.services
import inir.modules.iris.style
import inir.modules.iris.frame
import inir.modules.iris.components
import inir.modules.iris.settings
import inir.modules.iris.preview.parts

PreviewScene {
    id: zonesRoot
    subject: Qt.rect(bar.x, bar.y, bar.width, bar.height)
    readonly property real naturalWidth: Math.round(680 * zonesRoot.d)
    readonly property real naturalHeight: Math.round(220 * zonesRoot.d)
    narrowest: Math.round(360 * zonesRoot.d)
    lowest: Math.round(150 * zonesRoot.d)
    readonly property bool upright: ["left", "right"].includes(opt("iris.bar.position", "top"))
    readonly property string layoutMode: opt("iris.bar.layout", "island")
    readonly property string plates: opt("iris.bar.plates", "zones")
    readonly property bool shelf: ["full", "capsule"].includes(layoutMode)
    readonly property bool tonal: opt("iris.bar.tonal", false) && (shelf && plates !== "none" || layoutMode === "pods" && !upright)
    readonly property var sides: (upright ? ["Top", "Upper centre", "Middle", "Lower centre", "Bottom"] : ["Left", "Centre left", "Centre", "Centre right", "Right"]).map(label => Translation.tr(label))
    readonly property var zones: { zonesRoot.rev; return IrisOptions.barZones() }
    readonly property real thick: IrisFrame.islandBand
    property real t: 0
    NumberAnimation on t { running: zonesRoot.playing && IrisStyle.motionEnabled; alwaysRunToEnd: true; from: 0; to: 5; duration: IrisStyle.duration(9000); loops: Animation.Infinite }
    readonly property int lit: Math.min(4, Math.floor(zonesRoot.t))
    Rectangle {
        id: bar
        anchors.centerIn: parent
        width: zonesRoot.upright ? zonesRoot.thick : zonesRoot.width - 32 * zonesRoot.d
        height: zonesRoot.upright ? zonesRoot.height - 68 * zonesRoot.d : zonesRoot.thick
        radius: IrisStyle.radiusChip
        color: IrisStyle.bodySurface
        border.width: IrisStyle.rim.a > 0 ? 1 : 0
        border.color: IrisStyle.rim
        IrisGlassEdge { anchors.fill: parent; z: 10; visible: IrisStyle.edgeLit && shown; radius: parent.radius }
        Repeater {
            model: 5
            Item {
                id: zone
                required property int index
                readonly property var kinds: zonesRoot.zones[zone.index]
                readonly property real slot: Math.min(26 * zonesRoot.d, ((zonesRoot.upright ? bar.height : bar.width) / 5 - 8 * zonesRoot.d) / Math.max(1, kinds.length))
                readonly property real across: zonesRoot.thick - 8 * zonesRoot.d
                readonly property real along: kinds.length * slot
                readonly property real offset: 4 * zonesRoot.d + ((zonesRoot.upright ? bar.height : bar.width) - along - 8 * zonesRoot.d) * index / 4
                width: zonesRoot.upright ? across : along
                height: zonesRoot.upright ? along : across
                x: zonesRoot.upright ? (bar.width - width) / 2 : offset
                y: zonesRoot.upright ? offset : (bar.height - height) / 2
                Rectangle {
                    anchors.fill: parent
                    radius: Math.min(width, height) / 2
                    visible: zonesRoot.shelf && zonesRoot.plates === "zones" && zone.index !== 2
                    color: IrisStyle.fillQuiet
                }
                Repeater {
                    model: zone.kinds
                    Rectangle {
                        id: seat
                        required property string modelData
                        required property int index
                        x: zonesRoot.upright ? 0 : index * zone.slot
                        y: zonesRoot.upright ? index * zone.slot : 0
                        width: zonesRoot.upright ? zone.across : zone.slot
                        height: zonesRoot.upright ? zone.slot : zone.across
                        radius: Math.min(width, height) / 2
                        color: modelData === "|" || modelData === "island" || IrisPieces.barKind(modelData) === "divider" ? "transparent" : zonesRoot.tonal ? IrisPieces.barTone(modelData)
                            : zonesRoot.shelf && zonesRoot.plates === "pieces" ? IrisStyle.fillQuiet : "transparent"
                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: seat.modelData === "|" ? (zonesRoot.upright ? "remove" : "more_vert") : IrisPieces.listGlyph(seat.modelData)
                            iconSize: Math.min(18 * zonesRoot.d, seat.width, seat.height)
                            color: zonesRoot.lit === zone.index ? IrisStyle.text : IrisStyle.subtext
                        }
                    }
                }
            }
        }
    }
    Caption {
        glyph: zonesRoot.upright ? ["vertical_align_top", "north", "vertical_align_center", "south", "vertical_align_bottom"][zonesRoot.lit] : ["align_horizontal_left", "west", "align_horizontal_center", "east", "align_horizontal_right"][zonesRoot.lit]
        text: zonesRoot.sides[zonesRoot.lit] + ": "
            + (zonesRoot.zones[zonesRoot.lit].length > 0 ? zonesRoot.zones[zonesRoot.lit].map(kind => kind === "|" ? "·" : Translation.tr(IrisPieces.barLabel(kind))).join(", ") : Translation.tr("empty"))
    }
}
