import QtQuick
import inir.modules.iris.widgets

// A figure in Album's hand: the person's own weight, two steps bolder and set tight, in a box that is its digits' own, so it
// lines up with what stands beside it and under it. `parts` are figures with a unit each ("15 h 26 min"). In a `room` it does
// not fit it is set smaller, whole, by its widest digits, so it holds its size while they change.
Item {
    id: root
    required property var leaf
    property var parts: []
    property string text: ""
    property real size: 46
    property real room: 0
    property color tone: root.leaf.ink
    property bool rolls: true
    readonly property var shown: root.parts.length > 0 ? root.parts : [{ value: root.text, unit: "" }]
    // Digits of one width only where they tick: standing still, "31" and "14" read as two loose figures.
    readonly property bool ticks: !root.rolls || root.shown.some(part => String(part.value).includes(":"))
    readonly property real fitted: {
        if (!(root.room > 0)) return root.size
        const asked = root.leaf.face.px(root.size)
        let taken = 0
        root.shown.forEach((part, i) => {
            const value = String(part.value).replace(/[0-9]/g, "0"), unit = String(part.unit ?? "")
            taken += (i > 0 ? asked * 0.16 : 0) + ruler.advanceWidth(value) - asked * 0.03 * value.length
                + (unit.length > 0 ? asked * 0.05 + unitRuler.advanceWidth(unit) : 0)
        })
        return taken <= root.room ? root.size : Math.max(14, root.size * root.room / taken)
    }
    readonly property real pixel: root.leaf.face.px(root.fitted)
    implicitWidth: row.width
    implicitHeight: Math.round(metrics.capitalHeight)
    FontMetrics { id: metrics; font.family: root.leaf.face.fontNumbers; font.pixelSize: root.pixel; font.weight: Math.min(700, root.leaf.face.figureWeight + 200) }
    // Where its first digit is drawn: that is what stands on the margin. A ticking one goes by a nought, so it does not sway.
    TextMetrics {
        id: first
        font: metrics.font
        text: root.ticks ? "0" : String(root.shown[0]?.value ?? "").charAt(0)
    }
    FontMetrics { id: ruler; font.family: metrics.font.family; font.weight: metrics.font.weight; font.pixelSize: root.leaf.face.px(root.size) }
    FontMetrics { id: unitRuler; font.family: root.leaf.face.fontMain; font.weight: Font.DemiBold; font.pixelSize: root.leaf.face.px(Math.max(12, root.size * 0.36)) }
    Row {
        id: row
        x: -Math.round(first.tightBoundingRect.x)
        spacing: Math.round(root.pixel * 0.16)
        Repeater {
            model: root.shown.length
            Row {
                id: part
                required property int index
                readonly property var entry: root.shown[part.index] ?? ({ value: "", unit: "" })
                spacing: Math.round(root.pixel * 0.05)
                FaceFigure {
                    id: figure
                    face: root.leaf.face
                    y: root.implicitHeight - Math.round(baselineOffset)
                    text: String(part.entry.value)
                    size: root.fitted
                    tone: root.tone
                    rolls: root.rolls
                    font.weight: metrics.font.weight
                    font.features: ({ "tnum": root.ticks ? 1 : 0 })
                }
                FaceText {
                    face: root.leaf.face
                    visible: text.length > 0
                    y: root.implicitHeight - Math.round(baselineOffset)
                    text: String(part.entry.unit ?? "")
                    size: Math.max(12, root.fitted * 0.36)
                    weight: Font.DemiBold
                    color: root.leaf.ink2
                }
            }
        }
    }
}
