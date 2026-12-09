import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import shell.services
import "lib/shapes.js" as Shapes

// One app: its icon, the hover effect of the style, the active-app indicator
// and the open-app marks (letters per window, or one ink drop).
Item {
    id: tile

    required property var look
    required property string edge
    required property string appId
    property bool pinned: false
    property int distance: 99   // slots from the hovered tile, 0 = hovered
    property bool magnify: true
    signal menuAsked(real globalX, real globalY, int windows, bool isPinned)

    readonly property bool horizontal: tile.look.horizontal
    readonly property bool hovered: hover.hovered
    readonly property int windows: Dock.countFor(tile.appId)
    readonly property bool active: Dock.activeClass === tile.appId

    width: tile.horizontal ? tile.look.slot : tile.look.depth
    height: tile.horizontal ? tile.look.depth : tile.look.slot

    // Hover progress and ink drop, animated at the style's pace.
    property real glide: tile.hovered ? 1 : 0
    Behavior on glide {
        NumberAnimation { duration: tile.look.hoverMs; easing.type: tile.look.appearCurve }
    }
    property real bloom: tile.active ? 1 : 0
    Behavior on bloom {
        NumberAnimation { duration: tile.look.bloomMs; easing.type: tile.look.appearCurve }
    }
    // The facet light bar crosses the tile once when the pointer arrives.
    property real sweep: 1
    NumberAnimation {
        id: sweepRun
        target: tile
        property: "sweep"
        from: 0
        to: 1
        duration: tile.look.sweepMs
        easing.type: Easing.InOutCubic
    }
    onHoveredChanged: {
        if (tile.hovered && tile.look.facet && tile.look.sweepMs > 0)
            sweepRun.restart();
    }

    // The point `fromEdge` px in from the screen edge, `along` px along the tile.
    function pointX(along, fromEdge) {
        return tile.horizontal ? along : tile.edge === "left" ? fromEdge : tile.width - fromEdge;
    }
    function pointY(along, fromEdge) {
        return !tile.horizontal ? along : tile.edge === "top" ? fromEdge : tile.height - fromEdge;
    }

    // ── the icon's box ──────────────────────────────────────────────────
    Item {
        id: box
        width: tile.look.iconSize
        height: width
        x: tile.horizontal ? Math.round((tile.width - width) / 2)
            : tile.edge === "left" ? tile.look.band : tile.look.pad
        y: !tile.horizontal ? Math.round((tile.height - height) / 2)
            : tile.edge === "top" ? tile.look.band : tile.look.pad

        // ink drop of the active app: spreads from a small spot, slowly
        Shape {
            visible: tile.look.ink && tile.bloom > 0
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            opacity: tile.bloom
            ShapePath {
                fillColor: tile.look.alpha(tile.look.accent, 0.26)
                strokeColor: "transparent"
                PathSvg {
                    path: tile.look.ink && tile.bloom > 0 ? Shapes.blob(box.width / 2, box.height / 2,
                        box.width * 0.58 * (0.25 + 0.75 * tile.bloom), box.height * 0.55 * (0.25 + 0.75 * tile.bloom),
                        Shapes.seedFrom(tile.appId), 0.74, 0.36) : "M 0 0"
                }
            }
        }

        // hover, ink style: a pale wash gathers behind the icon
        Shape {
            visible: tile.look.settle && tile.glide > 0
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            opacity: tile.glide
            ShapePath {
                fillColor: tile.look.alpha(tile.look.secondary, 0.28)
                strokeColor: "transparent"
                PathSvg {
                    path: tile.look.settle && tile.glide > 0 ? Shapes.blob(box.width * 0.52, box.height * 0.5,
                        box.width * 0.52 * (0.7 + 0.3 * tile.glide), box.height * 0.5 * (0.7 + 0.3 * tile.glide),
                        Shapes.seedFrom(tile.appId) + 17, 0.76, 0.32) : "M 0 0"
                }
            }
        }

        // hover, cut style: a flat block rises from the edge side
        Rectangle {
            visible: tile.look.cut && tile.glide > 0
            readonly property real grown: Math.round(box.width * tile.glide)
            width: tile.horizontal ? box.width : grown
            height: tile.horizontal ? grown : box.height
            x: tile.edge === "right" ? box.width - width : 0
            y: tile.edge === "bottom" ? box.height - height : 0
            radius: Math.min(tile.look.radiusSmall, grown / 2)
            color: tile.look.alpha(tile.look.accent, 0.18)
        }

        // hover, facet style: a chamfered facet, then the light bar
        Shape {
            visible: tile.look.facet && tile.glide > 0
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: tile.look.alpha(tile.look.accent, 0.14 * tile.glide)
                strokeColor: "transparent"
                PathSvg { path: Shapes.path(Shapes.chamfer(box.width, box.height, tile.look.px(8), true)) }
            }
            ShapePath {
                fillColor: tile.look.alpha(tile.look.accent, tile.sweep > 0 && tile.sweep < 1 ? 0.30 : 0)
                strokeColor: "transparent"
                PathSvg {
                    path: {
                        if (!tile.look.facet || tile.sweep <= 0 || tile.sweep >= 1)
                            return "M 0 0";
                        const bandW = tile.look.px(16);
                        const head = tile.sweep * (box.width + box.height + bandW);
                        return Shapes.path(Shapes.band(Shapes.chamfer(box.width, box.height, tile.look.px(8), true),
                            true, box.width, box.height, head - bandW, head));
                    }
                }
            }
        }

        IconImage {
            anchors.fill: parent
            anchors.margins: tile.look.px(4)
            source: Dock.iconFor(tile.appId) || Icons.path("application-x-executable")
            // grows away from the screen edge
            transformOrigin: tile.edge === "bottom" ? Item.Bottom : tile.edge === "top" ? Item.Top
                : tile.edge === "left" ? Item.Left : Item.Right
            // pressed, the icon gives a little towards the screen edge
            scale: (tap.pressed ? 0.88 : 1) * (!tile.magnify ? 1 : tile.distance === 0 ? 1 + tile.look.magnifyBy
                : tile.distance === 1 ? 1 + tile.look.magnifyNear : 1)
            Behavior on scale {
                NumberAnimation { duration: tile.look.slideMs; easing.type: tile.look.appearCurve }
            }
        }
    }

    // ── active indicator: a bar flush on the screen edge ────────────────
    Shape {
        visible: !tile.look.ink && tile.bloom > 0
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: tile.look.accent
            strokeColor: "transparent"
            PathSvg {
                path: {
                    if (tile.look.ink || tile.bloom <= 0)
                        return "M 0 0";
                    const thick = Math.max(2, tile.look.px(tile.look.shadowLevel > 0 ? 3 : 2));
                    const along = tile.horizontal ? tile.width : tile.height;
                    const len = tile.look.iconSize * 0.76 * tile.bloom;
                    const a = (along - len) / 2, b = a + len;
                    // a chamfered style slants the bar's ends at 45 degrees
                    const s = tile.look.chamfered ? thick : 0;
                    return Shapes.path([
                        [tile.pointX(a, 0), tile.pointY(a, 0)],
                        [tile.pointX(b + s, 0), tile.pointY(b + s, 0)],
                        [tile.pointX(b, thick), tile.pointY(b, thick)],
                        [tile.pointX(a - s, thick), tile.pointY(a - s, thick)]
                    ]);
                }
            }
        }
    }

    // ── open-app marks ──────────────────────────────────────────────────
    // Glyph styles: one small letter per window (runes or kana, up to four;
    // a fourth "+" means more). The first letter depends on the app.
    readonly property string markChars: tile.look.has("runes") ? "ᚠᚢᚦᚨᚱᚷᚹᚺᛈᛉᛒᛖᛗᛞᛟ" : "アイウエオカキクケコサシ"
    Repeater {
        model: tile.look.ink ? 0 : Math.min(4, tile.windows)
        delegate: Text {
            required property int index
            readonly property int shown: Math.min(4, tile.windows)
            readonly property real cell: tile.look.px(10)
            readonly property real along: ((tile.horizontal ? tile.width : tile.height) - shown * cell) / 2
                + (index + 0.5) * cell
            // distance of the letter's centre from the screen edge
            readonly property real inward: Math.max(7, tile.look.px(9))

            x: Math.round(tile.pointX(along, inward) - width / 2)
            y: Math.round(tile.pointY(along, inward) - height / 2)
            text: tile.windows > 4 && index === 3 ? "+"
                : tile.markChars.charAt((Shapes.seedFrom(tile.appId) + index) % tile.markChars.length)
            font.family: tile.look.has("runes") ? tile.look.runeFamily : tile.look.cjkSans
            font.pixelSize: tile.look.has("runes") ? Math.max(8, tile.look.px(10))
                : Math.max(7, tile.look.px(9))
            font.weight: Font.Bold
            color: tile.active ? tile.look.accent : tile.look.alpha(tile.look.text, 0.62)
        }
    }

    // Ink style: a single drop of accent ink, the same under every open app.
    Shape {
        id: drop
        visible: tile.look.ink && tile.windows > 0
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        readonly property real r: Math.max(2, tile.look.px(3))
        readonly property real inward: Math.max(r + 1, tile.look.px(6))
        readonly property real along: (tile.horizontal ? tile.width : tile.height) / 2
        ShapePath {
            fillColor: tile.look.accent
            strokeColor: "transparent"
            PathSvg {
                path: drop.visible ? Shapes.blob(tile.pointX(drop.along, drop.inward),
                    tile.pointY(drop.along, drop.inward), drop.r * 1.15, drop.r, 7, 0.74, 0.42) : "M 0 0"
            }
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tap
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onTapped: (point, button) => {
            if (button === Qt.RightButton) {
                const at = tile.mapToGlobal(tile.width / 2, tile.height / 2);
                tile.menuAsked(at.x, at.y, tile.windows, tile.pinned);
            } else if (button === Qt.MiddleButton) {
                const entry = DesktopEntries.heuristicLookup(tile.appId);
                if (entry)
                    AppLaunch.run(entry, null);
            } else {
                Dock.activate(tile.appId);
            }
        }
    }
}
