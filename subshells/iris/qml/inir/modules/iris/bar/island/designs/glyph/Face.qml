pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.widgets
import inir.modules.iris.bar.island

// Glyph: lamps set into the Island's rim, as on the back of a Nothing Phone, each one a fact you read by how far it
// is lit. The foot is the battery (or the hour on a machine without one), the left side what waits in your
// notifications, the right side the next event closing in over its last hour. A lamp that has nothing to say stays
// dark glass. Plugged in, the foot counts up to the charge and the figure rides beside the time; under the pointer
// every lamp counts up again (iris.bar.faces.glyph).
IslandFace {
    id: root
    edge: true
    readonly property var options: Config.options?.iris?.bar?.faces?.glyph ?? ({})
    readonly property real line: Math.max(2, Math.round(2.5 * root.d))

    // The foot: the battery's charge, or the hour gone where there is no battery or the person asked for it.
    readonly property bool battery: String(root.options.foot ?? "battery") === "battery" && Battery.available
    readonly property real level: Math.max(0, Math.min(1, Number(Battery.percentage)))
    readonly property real footShare: root.battery ? root.level : (root.minute % 60) / 60
    readonly property bool low: root.battery && (Battery.isLow || root.level < 0.15) && !Battery.isCharging
    // The left side: up to three notifications waiting, a third of the lamp each.
    readonly property int waiting: root.options.notifications === false ? 0 : Notifications.unread
    readonly property real leftShare: Math.min(1, root.waiting / 3)
    // The right side: the next event within the hour, the lamp filling as it nears; lit whole while it runs.
    readonly property var entry: root.options.events === false ? null : IrisFaceData.nextEntry(root.minute * 60000, 60)
    readonly property real rightShare: !root.entry || root.entry.title.length === 0 ? 0
        : root.entry.running ? 1 : Math.max(0.08, 1 - root.entry.left / 60)

    readonly property color lit: IrisStyle.text
    readonly property color glass: Qt.alpha(IrisStyle.text, 0.1)

    // The charge in figures beside the time, only while charging and only when the Island has room for it.
    readonly property bool figureShown: root.battery && Battery.isCharging && root.options.figure !== false
        && (root.upright || clock.implicitWidth + row.spacing + figure.implicitWidth <= root.room)
    contentWidth: row.along + Math.round((root.upright ? 22 : 12) * root.d)

    // Each lamp counts up on a spring: the share it says, from where it stands.
    IrisSpring { id: footSpring; surface: "island"; intent: "move"; to: root.footShare; minimum: 0 }
    IrisSpring { id: leftSpring; surface: "island"; intent: "move"; to: root.leftShare; minimum: 0 }
    IrisSpring { id: rightSpring; surface: "island"; intent: "move"; to: root.rightShare; minimum: 0 }
    function countUp(springs: var): void {
        if (!IrisStyle.motionEnabled) return
        for (const spring of springs) {
            spring.value = 0
            spring.kick()
        }
    }
    readonly property bool charging: Battery.isCharging
    onChargingChanged: if (root.charging && root.battery) root.countUp([footSpring])
    HoverHandler {
        id: hover
        onHoveredChanged: if (hovered) root.countUp([footSpring, leftSpring, rightSpring])
    }

    // One lamp: its dark glass along the whole run, the lit share over it with a little halo.
    component Lamp: Shape {
        id: lamp
        property real share: 0
        property color tone: root.lit
        // Which run it lights: "foot", "left" or "right" (root.runAt).
        property string run: "foot"
        function points(upTo: real): var {
            const out = []
            const n = lamp.run === "foot" ? 1 : Math.max(1, Math.ceil(24 * upTo))
            for (let i = 0; i <= n; i++)
                out.push(root.runAt(lamp.run, upTo * i / n))
            return out
        }
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.glass
            strokeWidth: root.line
            capStyle: ShapePath.RoundCap
            PathPolyline { path: lamp.points(1) }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: lamp.share > 0.005 ? Qt.alpha(lamp.tone, 0.22) : "transparent"
            strokeWidth: root.line * 3.2
            capStyle: ShapePath.RoundCap
            PathPolyline { path: lamp.share > 0.005 ? lamp.points(lamp.share) : [] }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: lamp.share > 0.005 ? lamp.tone : "transparent"
            strokeWidth: root.line
            capStyle: ShapePath.RoundCap
            PathPolyline { path: lamp.share > 0.005 ? lamp.points(lamp.share) : [] }
        }
    }

    // The lamps sit just inside the body's edge. They are laid along a body lying down with its foot below, then turned
    // to the side this one looks to: `reach` runs along the edge, `deep` away from it.
    readonly property real inset: Math.round(4 * root.d) + root.line / 2
    readonly property real reach: root.upright ? root.height : root.width
    readonly property real deep: root.upright ? root.width : root.height
    readonly property real bend: Math.min(root.corner, root.deep / 2)
    readonly property real radius: root.bend - root.inset
    function turned(u: real, v: real): point {
        if (root.foot === "bottom") return Qt.point(u, v)
        if (root.foot === "top") return Qt.point(u, root.height - v)
        return Qt.point(root.foot === "right" ? v : root.width - v, root.height - u)
    }

    // A point `t` of the way along a run, from the end it fills from. The sides start by the foot and climb round their
    // end of the Island, up to the weld where the body has one.
    function runAt(run: string, t: real): point {
        const line = root.deep - root.inset
        if (run === "foot")
            return root.turned(root.bend + t * (root.reach - 2 * root.bend), line)
        const lead = 15 * Math.PI / 180
        const welded = root.weld.length > 0
        const arc = welded ? Math.PI / 2 - lead : 150 * Math.PI / 180
        const straight = welded ? Math.max(0, root.deep - root.bend) : 0
        const s = t * (arc * root.radius + straight)
        const a = Math.min(arc, s / root.radius)
        const across = root.bend - root.radius * Math.sin(lead + a)
        const down = root.deep - root.bend + root.radius * Math.cos(lead + a) - Math.max(0, s - arc * root.radius)
        return root.turned(run === "left" ? across : root.reach - across, down)
    }

    Lamp {
        run: "foot"
        share: footSpring.value
        tone: root.low ? IrisStyle.danger : root.lit
    }
    Lamp {
        run: "left"
        visible: root.options.notifications !== false
        share: leftSpring.value
    }
    Lamp {
        run: "right"
        visible: root.options.events !== false
        share: rightSpring.value
    }

    IslandFaceLine {
        id: row
        face: root
        spacing: Math.round((root.upright ? 4 : 8) * root.d)
        IslandFaceClock { id: clock; face: root }
        IrisText {
            id: figure
            visible: root.figureShown
            text: Math.round(root.level * 100) + "%"
            color: IrisStyle.identity.green
            font.pixelSize: root.upright ? IrisStyle.typeCaption : Math.round(13 * root.d)
            font.weight: IrisStyle.weight(Font.Bold)
            font.features: ({ "tnum": 1 })
        }
    }
}
