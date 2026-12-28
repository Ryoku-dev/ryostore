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

// Tide: the Island holds water up to what it tells, the battery's charge (or the hour gone, or the day), the time
// over it. At rest the water lies still; when the charger goes in it rises from empty to the charge and rolls once,
// and under the pointer it sloshes and settles. Low, it turns the danger colour; charging, green
// (iris.bar.faces.tide).
IslandFace {
    id: root
    edge: true
    readonly property var options: Config.options?.iris?.bar?.faces?.tide ?? ({})

    // What the water stands at.
    readonly property string fill: {
        const asked = String(root.options.fill ?? "battery")
        return asked === "battery" && !Battery.available ? "hour" : asked
    }
    readonly property real level: Math.max(0, Math.min(1, Number(Battery.percentage)))
    readonly property real share: root.fill === "battery" ? root.level
        : root.fill === "day" ? (root.now.getHours() * 60 + root.now.getMinutes()) / 1440
        : root.now.getMinutes() / 60
    readonly property bool charging: root.fill === "battery" && Battery.isCharging
    readonly property bool low: root.fill === "battery" && !Battery.isCharging && (Battery.isLow || root.level < 0.15)
    readonly property color tone: root.nothingLook ? IrisStyle.text
        : root.low ? IrisStyle.danger : root.charging ? IrisStyle.identity.green : IrisStyle.accent

    // The charge in figures beside the time, only while charging and only when the Island has room for it.
    readonly property bool figureShown: root.charging && root.options.figure !== false
        && (root.upright || clock.implicitWidth + row.spacing + figure.implicitWidth <= root.room)
    contentWidth: row.along + Math.round((root.upright ? 22 : 12) * root.d)

    // The level rises on a spring; a slosh is a swell that dies away while the surface rolls on.
    IrisSpring { id: levelSpring; surface: "island"; intent: "move"; to: root.share; minimum: 0 }
    IrisSpring { id: swell; surface: "island"; intent: "move"; to: 0; minimum: 0 }
    property real phase: 0
    NumberAnimation {
        id: roll
        target: root
        property: "phase"
        duration: IrisStyle.duration(1600)
        easing.type: Easing.OutCubic
    }
    function slosh(fromEmpty: bool): void {
        if (!IrisStyle.motionEnabled) return
        if (fromEmpty) {
            levelSpring.value = 0
            levelSpring.kick()
        }
        swell.value = 1
        swell.kick()
        roll.from = root.phase
        roll.to = root.phase + 3 * Math.PI
        roll.restart()
    }
    onChargingChanged: if (root.charging) root.slosh(true)
    HoverHandler {
        id: hover
        onHoveredChanged: if (hovered) root.slosh(false)
    }

    // The glass the water sits in: just inside the body's edge, and up to the edge itself where the body is melted in.
    readonly property real inset: Math.round(3 * root.d)
    readonly property real glassLeft: root.weld.includes("left") ? 0 : root.inset
    readonly property real glassRight: root.width - (root.weld.includes("right") ? 0 : root.inset)
    readonly property real glassTop: root.weld.includes("top") ? 0 : root.inset
    readonly property real glassBottom: root.height - (root.weld.includes("bottom") ? 0 : root.inset)
    readonly property real r: Math.max(0, Math.min(root.corner - root.inset, (root.glassRight - root.glassLeft) / 2, (root.glassBottom - root.glassTop) / 2))
    // How far a corner lifts the glass off its floor (or its ceiling) at `x`; a corner in a weld is square.
    function bend(x: real, side: string): real {
        const left = root.glassLeft + root.r - x
        const right = x - (root.glassRight - root.r)
        const off = left > 0 && !root.weld.includes("left") ? left : right > 0 && !root.weld.includes("right") ? right : 0
        return off <= 0 || root.weld.includes(side) ? 0 : root.r - Math.sqrt(Math.max(0, root.r * root.r - off * off))
    }
    // The water's surface: still at rest (a hair of wave so it reads as water), rolling while a swell lasts.
    readonly property real waterline: root.glassBottom - levelSpring.value * (root.glassBottom - root.glassTop)
    readonly property real amplitude: (0.7 + 2.6 * swell.value) * root.d
    function surfaceAt(x: real): real {
        const span = Math.max(1, root.glassRight - root.glassLeft)
        return root.waterline + root.amplitude * Math.sin((x - root.glassLeft) / span * (root.upright ? 2 : 4) * Math.PI + root.phase)
    }
    readonly property var outline: {
        const steps = 48
        const tops = [], bottoms = [], line = []
        for (let i = 0; i <= steps; i++) {
            const x = root.glassLeft + (root.glassRight - root.glassLeft) * i / steps
            const ceiling = root.glassTop + root.bend(x, "top"), floor = root.glassBottom - root.bend(x, "bottom")
            const wave = root.surfaceAt(x)
            tops.push(Qt.point(x, Math.min(floor, Math.max(ceiling, wave))))
            bottoms.push(Qt.point(x, floor))
            if (wave > ceiling + 0.5 && wave < floor - 0.5)
                line.push(Qt.point(x, wave))
        }
        return { body: tops.concat(bottoms.reverse()), line: line }
    }

    Shape {
        anchors.fill: parent
        visible: levelSpring.value > 0.004
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 0
                y1: root.waterline
                x2: 0
                y2: root.glassBottom
                GradientStop { position: 0; color: Qt.alpha(root.tone, root.nothingLook ? 0.16 : 0.3) }
                GradientStop { position: 1; color: Qt.alpha(root.tone, root.nothingLook ? 0.26 : 0.5) }
            }
            PathPolyline { path: root.outline.body }
        }
        // The surface catches the light.
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.outline.line.length > 1 ? Qt.alpha(root.tone, 0.9) : "transparent"
            strokeWidth: Math.max(1.5, Math.round(1.5 * root.d))
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathPolyline { path: root.outline.line }
        }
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
            color: IrisStyle.text
            font.pixelSize: root.upright ? IrisStyle.typeCaption : Math.round(13 * root.d)
            font.weight: IrisStyle.weight(Font.Bold)
            font.features: ({ "tnum": 1 })
        }
    }
}
