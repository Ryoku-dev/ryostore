import QtQuick
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.album.kit

// A level (`meter`): the page's rail, a thin line as long as the control with the part that is on in full ink, its glyph
// beside the foot and its figure over it. The hand and the wheel stay with the capsule that hosts it.
Item {
    id: root
    property Item host: null
    readonly property bool upright: root.host?.vertical ?? false
    readonly property bool muted: root.host?.muted ?? false
    readonly property bool alive: (root.host?.hovered ?? false) || (root.host?.held ?? false)
    readonly property real d: IrisStyle.density
    readonly property real level: Math.max(0, Math.min(1, root.host?.shownValue ?? 0))
    readonly property real side: Math.round(18 * root.d)
    readonly property real thick: Math.max(2, Math.round((root.alive ? 6 : 3) * root.d))
    readonly property real gap: Math.round(8 * root.d)
    readonly property bool figured: root.host?.readout ?? false

    // The line keeps its middle while it thickens, so nothing beside it moves.
    Rectangle {
        id: rail
        readonly property real middle: root.upright ? Math.round(3 * root.d) : Math.round(root.height - 8 * root.d)
        x: root.upright ? middle - Math.floor(width / 2) : 0
        y: root.upright ? 0 : middle - Math.floor(height / 2)
        width: root.upright ? root.thick : root.width
        height: root.upright ? root.height : root.thick
        radius: root.thick / 2
        color: Qt.alpha(IrisTone.ink, IrisTone.light ? 0.13 : 0.2) // iris-literal: a line's empty part, as a widget's Rule
        Rectangle {
            property real length: Math.round((root.upright ? rail.height : rail.width) * root.level)
            Behavior on length { enabled: !(root.host?.held ?? false); NumberAnimation { duration: IrisStyle.duration(160); easing.type: Easing.OutCubic } }
            y: root.upright ? rail.height - length : 0
            width: root.upright ? rail.width : length
            height: root.upright ? length : rail.height
            radius: rail.radius
            color: root.muted ? IrisTone.ink3 : IrisTone.ink
        }
    }
    MaterialSymbol {
        id: glyph
        x: root.upright ? rail.middle + root.gap : 0
        y: root.upright ? root.height - height : rail.middle - Math.round(7 * root.d) - height
        text: root.host?.icon ?? ""
        fill: 1
        iconSize: root.side
        color: root.muted ? IrisTone.ink3 : IrisTone.ink
    }
    AlbumWords {
        visible: root.figured
        x: root.upright ? glyph.x + Math.round((glyph.width - width) / 2) : root.width - width
        y: root.upright ? glyph.y - height - Math.round(4 * root.d) : glyph.y + Math.round((glyph.height - height) / 2)
        voice: "small"
        color: root.alive ? IrisTone.ink : IrisTone.ink3
        text: Math.round(root.level * 100)
        font.features: ({ "tnum": 1 })
    }
}
