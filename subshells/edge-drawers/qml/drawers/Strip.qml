pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "layout.js" as Layout
import "look.js" as Look

// The visible handle of a drawer on its edge, in one of the styles below. It
// fills the item it is put in, which should be `depth` deep: everything a
// style draws lies within that. Every style grows with `thickness`, and is only
// its outline when not `filled`, with a dark rim to be readable over any window.
//
//   cyber    an armour plate with a circuit on it, and the name (CyberStrip.qml)
//   ryoku    a button in the desktop's own style, with the name
//
// A drawer can give a live `face` in place of its name, such as the time, which
// shows in every style. It is an Item with `style`, `ink` (its colour), `outlined`
// (nothing solid is behind it) and `vertical`, all set here.
Item {
    id: strip

    required property string style
    required property string edge
    required property string label
    required property bool showLabel
    property bool filled: true
    property bool calm: false            // filled with the background of the drawers, not the accent
    required property real thickness
    required property bool hovered
    required property real restOpacity   // 0..1
    property real fade: 1                // 0 once the drawer is out
    property Component face: null

    readonly property bool vertical: Layout.vertical(strip.edge)
    readonly property bool live: strip.face !== null
    readonly property bool named: strip.showLabel && !strip.live
    readonly property real length: strip.vertical ? strip.height : strip.width
    readonly property bool solid: strip.filled && !strip.calm
    // behind what is not solid, tinted under the pointer
    readonly property color ground: {
        const tint = strip.hovered ? 0.2 : 0, a = Theme.accent, c = Theme.cardTop;
        return strip.filled ? Qt.tint(c, Qt.rgba(a.r, a.g, a.b, tint)) : Qt.rgba(a.r, a.g, a.b, tint);
    }
    // what is written on it, and the rim behind what has nothing solid behind it
    readonly property color ink: strip.solid ? Theme.accentInk : Theme.accent
    readonly property color shade: Qt.rgba(Theme.cardTop.r, Theme.cardTop.g, Theme.cardTop.b, 0.6)
    // the plate itself; the name needs 12 px of its own
    readonly property real body: strip.live ? Math.max(strip.faceDepth + 2, strip.thickness + 12)
        : strip.named ? strip.thickness + 12 : strip.thickness
    readonly property real depth: strip.body + (strip.style === "ryoku" ? 0 : 6)       // the line alongside
    // a name's or face's size is along the edge and in from it
    readonly property real faceLength: !faceItem.item ? 0 : strip.vertical ? faceItem.item.implicitHeight : faceItem.item.implicitWidth
    readonly property real faceDepth: !faceItem.item ? 0 : strip.vertical ? faceItem.item.implicitWidth : faceItem.item.implicitHeight
    // the shortest it can be and still show its name or its face, in any style:
    // the name is measured in the widest one
    readonly property real content: strip.live ? strip.faceLength : strip.named ? widest.advanceWidth : 0
    readonly property real least: Layout.stripLeast(strip.content, strip.thickness)
    TextMetrics {
        id: widest
        text: strip.label
        font { family: Look.font("cyber", Theme.font); pixelSize: 11; weight: Font.Bold; letterSpacing: 2 }
    }

    property real glow: strip.hovered ? 1 : strip.restOpacity
    Behavior on glow { NumberAnimation { duration: 120 } }
    opacity: strip.glow * strip.fade

    // a point `along` the strip, `off` px in from the screen edge
    function at(along, off) {
        const p = Layout.point(strip.edge, along, off, strip.width, strip.height);
        return Qt.point(p.x, p.y);
    }
    function path(points) { return points.map(p => strip.at(p[0], p[1])); }

    component Name: Text {
        // centred on what is left of the body, not on the whole depth
        readonly property point c: strip.at(strip.length / 2, strip.body / 2)
        x: c.x - width / 2; y: c.y - height / 2
        visible: strip.named
        rotation: strip.vertical ? -90 : 0
        text: strip.label
        color: strip.ink
        style: strip.filled ? Text.Normal : Text.Outline
        styleColor: strip.shade
        font.family: Look.font(strip.style, Theme.font)
        font.pixelSize: 11
        font.weight: Font.Bold
        font.letterSpacing: 1
    }
    Loader {
        anchors.fill: parent
        sourceComponent: strip.style === "ryoku" ? ryoku : cyber
    }
    Item {
        // centred on what is left of the body, not on the whole depth
        readonly property point c: strip.at(strip.length / 2, strip.body / 2)
        x: Math.round(c.x); y: Math.round(c.y)
        Loader {
            id: faceItem
            x: -Math.round(width / 2); y: -Math.round(height / 2)
            sourceComponent: strip.face
            onLoaded: {
                const f = faceItem.item;
                f.style = Qt.binding(() => strip.style);
                f.vertical = Qt.binding(() => strip.vertical);
                f.outlined = Qt.binding(() => !strip.filled);
                f.ink = Qt.binding(() => strip.ink);
            }
        }
    }

    Component {
        id: ryoku
        Item {
            Loader { anchors.fill: parent; Component.onCompleted: setSource("kit/RyokuStrip.qml", { strip: strip }) }
            Name {}
        }
    }

    Component {
        id: cyber
        Item {
            CyberStrip { anchors.fill: parent; strip: strip.me }
            Name { font.letterSpacing: 2 }
        }
    }
    readonly property Item me: strip     // where a part's own `strip` hides the name
}
