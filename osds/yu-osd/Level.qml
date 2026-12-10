import QtQuick
import "shared/parts"
import "shared/lib/draw.js" as Draw

// The level, in the style's own matter, from left to right; the standing pill
// turns it on its end. `full` is where the scale ends: above 1 when the volume
// can be boosted, and what lies past 100% takes another colour.
Item {
    id: root

    property var look
    property real value: 0
    property real full: 1
    property bool muted: false

    readonly property real at: Math.max(0, Math.min(1, root.value / root.full)) * root.width
    readonly property real unity: root.width / root.full
    readonly property bool over: root.value > 1.005
    readonly property color tone: root.muted ? root.look.muted : root.look.ink ? root.look.text : root.look.accent
    readonly property color boost: root.look.brutal ? root.look.text : root.look.ink ? root.look.accent : root.look.hot

    implicitHeight: 40

    // ── blocks and a marker ─────────────────────────────────────────────
    Item {
        anchors.fill: parent
        visible: root.look.brutal
        Mark {
            d: root.look.brutal ? Draw.segments(root.width, 0, root.at, 12, 16, 7, 4, 0) : ""
            fill: root.tone
        }
        Mark {
            d: root.look.brutal && root.over ? Draw.segments(root.width, root.unity, root.at, 12, 16, 7, 4, 0) : ""
            fill: root.boost
        }
        Mark {
            d: root.look.brutal ? Draw.segments(root.width, root.at, root.width, 12, 16, 7, 4, 0) : ""
            fill: root.look.faint
        }
        Rectangle {
            visible: !root.muted
            x: root.at - width / 2; y: 8
            width: 5; height: 24
            color: root.look.text
        }
    }

    // ── shards and a crystal ────────────────────────────────────────────
    Item {
        id: shards
        anchors.fill: parent
        visible: root.look.galdr
        readonly property var gem: Draw.crystal(root.at, 20, 17, 29)
        Mark {
            d: root.look.galdr ? Draw.segments(root.width - 5, 0, root.at, 13, 14, 7, 4, 5) : ""
            fill: root.muted ? root.look.alpha(root.look.text, 0.35) : root.look.alpha(root.look.accent, 0.75)
        }
        Mark {
            d: root.look.galdr && root.over ? Draw.segments(root.width - 5, root.unity, root.at, 13, 14, 7, 4, 5) : ""
            fill: root.boost
        }
        Mark {
            d: root.look.galdr ? Draw.segments(root.width - 5, root.at, root.width - 5, 13, 14, 7, 4, 5) : ""
            fill: root.look.alpha(root.look.text, 0.12)
        }
        Mark { visible: !root.muted; d: root.look.galdr ? shards.gem.body : ""; fill: root.look.accent }
        Mark {
            visible: !root.muted
            d: root.look.galdr ? shards.gem.facets : ""
            stroke: root.look.surface
            line: 1.1
        }
    }

    // ── one brush stroke ────────────────────────────────────────────────
    Item {
        anchors.fill: parent
        visible: root.look.ink
        Mark {
            d: root.look.ink ? Draw.stroke(0, root.width, 20, 2.4, 0.8, 7) : ""
            fill: root.look.alpha(root.look.text, 0.2)
        }
        Mark {
            d: root.look.ink && root.at > 6 ? Draw.stroke(3, root.at - 2, 20, 10, 3.6, 2) : ""
            fill: root.tone
        }
        Mark {
            d: root.look.ink && root.over ? Draw.stroke(root.unity, root.at - 2, 20, 6, 3, 5) : ""
            fill: root.boost
        }
        Mark {
            d: root.look.ink ? Draw.blob(Math.max(6, root.at), 20, 15, 5, 0.3) : ""
            fill: root.look.alpha(root.over ? root.boost : root.tone, 0.14)
        }
        Mark {
            d: root.look.ink ? Draw.blob(Math.max(6, root.at), 20, 8.5, 3, 0.34) : ""
            fill: root.over ? root.boost : root.tone
        }
    }

    // where 100% sits on a boosted scale
    Rectangle {
        visible: root.full > 1
        x: root.unity; y: 1
        width: 1.6; height: 7
        color: root.look.muted
    }
}
