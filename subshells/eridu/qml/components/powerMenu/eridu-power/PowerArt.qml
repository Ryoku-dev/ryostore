import QtQuick
import QtQuick.Shapes

// Eridu's five signs: fat white stickers with a black edge and a drop in the card's own shade.
Item {
    id: root
    property string kind: "lock"
    property color tone: "#444444"
    readonly property var art: ({
        lock: { fill: "M32 48 L32 36 C32 12 46 6 60 6 C74 6 88 12 88 36 L88 48 L96 48 C102 48 106 52 106 58 L106 104 C106 110 102 114 96 114 L24 114 C18 114 14 110 14 104 L14 58 C14 52 18 48 24 48 Z M46 48 L74 48 L74 36 C74 24 68 20 60 20 C52 20 46 24 46 36 Z",
                cut: "M60 66 C67 66 71 71 71 77 C71 82 68 85 66 87 L69 100 L51 100 L54 87 C52 85 49 82 49 77 C49 71 53 66 60 66 Z" },
        suspend: { fill: "M58 10 C36 16 22 34 22 60 C22 90 45 112 74 112 C90 112 104 104 112 92 C76 98 50 76 50 46 C50 32 52 20 58 10 Z",
                   cut: "M72 14 L104 14 L104 23 L86 42 L104 42 L104 53 L70 53 L70 44 L88 25 L72 25 Z" },
        logout: { fill: "M18 12 L70 12 C75 12 78 15 78 20 L78 40 L62 40 L62 26 L30 26 L30 98 L62 98 L62 82 L78 82 L78 104 C78 109 75 112 70 112 L18 112 C13 112 10 109 10 104 L10 20 C10 15 13 12 18 12 Z M46 50 L78 50 L78 32 L114 62 L78 92 L78 74 L46 74 Z", cut: "" },
        reboot: { fill: "M60 14 C84 14 104 30 109 52 L92 56 C88 41 76 31 60 31 C43 31 30 45 30 62 C30 79 43 93 60 93 C70 93 78 89 84 82 L98 93 C89 104 76 111 60 111 C33 111 12 89 12 62 C12 35 33 14 60 14 Z M112 12 L114 62 L68 52 Z", cut: "" },
        shutdown: { fill: "M50 8 L70 8 L70 62 L50 62 Z M34 20 L42 38 C34 44 30 52 30 63 C30 80 43 93 60 93 C77 93 90 80 90 63 C90 52 86 44 78 38 L86 20 C100 29 108 45 108 63 C108 90 87 112 60 112 C33 112 12 90 12 63 C12 45 20 29 34 20 Z", cut: "" }
    })
    readonly property var me: art[kind] || art.lock
    Shape {
        width: 124; height: 124
        scale: root.width / 124; transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: 9; strokeColor: Qt.darker(root.tone, 2.6); fillColor: Qt.darker(root.tone, 2.6); joinStyle: ShapePath.RoundJoin; startX: 0; startY: 0; PathSvg { path: shift(root.me.fill) } }
        ShapePath { strokeWidth: 11; strokeColor: "#0A0A0A"; fillColor: "#0A0A0A"; joinStyle: ShapePath.RoundJoin; PathSvg { path: root.me.fill } }
        ShapePath { strokeWidth: 0; strokeColor: "transparent"; fillColor: "#F7F7F7"; fillRule: ShapePath.OddEvenFill; PathSvg { path: root.me.fill } }
        ShapePath { strokeWidth: root.kind === "suspend" ? 5 : 0; strokeColor: root.kind === "suspend" ? "#0A0A0A" : "transparent"; fillColor: root.kind === "suspend" ? "#F7F7F7" : "#0A0A0A"; joinStyle: ShapePath.RoundJoin; PathSvg { path: root.me.cut || "M0 0" } }
    }
    // every number of a path moved by the drop offset
    function shift(d) { let i = 0; return d.replace(/-?\d+(\.\d+)?/g, n => Number(n) + 7) }
}
