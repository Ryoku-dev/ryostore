pragma ComponentBehavior: Bound
import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.widgets
import inir.modules.iris.bar.island
import "../../BodyEdge.js" as BodyEdge

// Comet: one light runs round the Island's rim with its tail fading behind it, and where its head stands counts the
// hour, the day or the battery, read clockwise from the top. Track lights the whole way gone instead of a tail. The
// head moves once a minute and runs a lap while the pointer is over the Island (iris.bar.faces.comet).
IslandFace {
    id: root
    edge: true
    contentWidth: root.upright ? clock.implicitHeight + Math.round(18 * root.d) : clock.implicitWidth + Math.round(16 * root.d)
    readonly property real line: Math.max(1.5, Math.round(2 * root.d))
    readonly property var options: Config.options?.iris?.bar?.faces?.comet ?? ({})
    readonly property string counts: {
        const asked = String(root.options.counts ?? "hour")
        return asked === "battery" && !Battery.available ? "hour" : ["hour", "day", "battery"].includes(asked) ? asked : "hour"
    }
    readonly property real share: root.counts === "battery" ? Math.max(0, Math.min(1, Number(Battery.percentage)))
        : root.counts === "day" ? (root.now.getHours() * 60 + root.now.getMinutes()) / 1440
        : root.now.getMinutes() / 60
    readonly property bool track: String(root.options.trail ?? "tail") === "track"
    readonly property var palette: IrisStyle.islandLight(String(root.options.colours ?? "spectrum"), root.now.getHours())
    // A low battery counts in the warning colour, whatever the palette.
    readonly property bool low: root.counts === "battery" && Battery.isLow && !Battery.isCharging
    readonly property color head: root.low ? IrisStyle.danger : root.palette[0]
    property real lap: 0
    readonly property real at: (root.share + root.lap) % 1

    // The way it runs: the body's free contour, just inside its edge.
    readonly property real inset: Math.round(2 * root.d) + Math.round(1.5 * root.d) + root.line / 2
    readonly property real fromLeft: root.weld.includes("left") ? 0 : root.inset
    readonly property real fromTop: root.weld.includes("top") ? 0 : root.inset
    readonly property var way: BodyEdge.outline(root.width - root.fromLeft - (root.weld.includes("right") ? 0 : root.inset),
        root.height - root.fromTop - (root.weld.includes("bottom") ? 0 : root.inset), root.corner - root.inset, root.weld)
    function pointAt(t: real): point {
        const p = BodyEdge.pointOn(root.way, t)
        return Qt.point(root.fromLeft + p.x, root.fromTop + p.y)
    }
    // The angle a point stands at, seen from the middle: counter-clockwise from three o'clock, as a gradient turns.
    function angleOf(p: point): real {
        return (Math.atan2(root.height / 2 - p.y, p.x - root.width / 2) * 180 / Math.PI + 360) % 360
    }

    HoverHandler { id: hover }
    SequentialAnimation {
        running: hover.hovered && !root.track && IrisStyle.motionEnabled && root.options.laps !== false
        NumberAnimation { target: root; property: "lap"; from: 0; to: 1; duration: 1800; easing.type: Easing.InOutCubic }
        PropertyAction { target: root; property: "lap"; value: 0 }
    }

    // Where the head stands, and how far round the light reaches behind it: a fifth of the rim, or back to its start.
    readonly property point spot: root.pointAt(root.at)
    readonly property real headAngle: root.angleOf(root.spot)
    readonly property real reach: {
        const back = root.track ? root.pointAt(0) : root.pointAt(root.at - 0.2)
        const span = (root.angleOf(back) - root.headAngle + 360) % 360 / 360
        return Math.max(0.004, Math.min(0.996, span))
    }
    readonly property color dim: root.track ? Qt.alpha(IrisStyle.text, 0.12) : "transparent"

    IslandRim {
        anchors.fill: parent
        corner: root.corner
        weld: root.weld
        line: root.line
        angle: root.headAngle
        stops: [[0, root.head],
            [root.track ? root.reach - 0.002 : root.reach * 0.4, root.track ? root.palette[2] : Qt.alpha(root.palette[1], 0.75)],
            [root.reach, root.track ? root.dim : Qt.alpha(root.palette[2], 0)],
            [1, root.dim]]
    }
    // The head: a bead of light on the rim, with its glow.
    Item {
        x: root.spot.x
        y: root.spot.y
        Rectangle {
            anchors.centerIn: parent
            width: root.line * 4.5
            height: width
            radius: width / 2
            color: Qt.alpha(root.head, 0.28)
        }
        Rectangle {
            anchors.centerIn: parent
            width: root.line * 2.2
            height: width
            radius: width / 2
            color: root.head
        }
    }
    IslandFaceClock { id: clock; anchors.centerIn: parent; face: root }
}
