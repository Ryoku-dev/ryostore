import QtQuick
import inir.modules.iris.style

// Nothing OS's figures (his 11-06, "esto para nothing os mode"): text set as a 5x7 matrix of round dots, lit dots in
// the ink and, with `ghost`, the unlit ones faint. Painted once per text, size or colour, never per frame. It spells
// digits, ":", "%", "°", "+", "-", ".", "/" and A-Z; `covers(text)` says whether a text fits, so a caller falls back to
// the figure face for anything else (another script, lowercase).
Canvas {
    id: root

    property string text: ""
    property real pixelSize: IrisStyle.typeDotM
    property color color: IrisStyle.text
    property color ghost: "transparent"
    // A dot's share of its cell: Nothing's dots nearly touch.
    property real fill: 0.8

    readonly property real pitch: Math.max(2, root.pixelSize / 7)
    readonly property var glyphs: ({
        "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"],
        "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
        "2": ["01110", "10001", "00001", "00010", "00100", "01000", "11111"],
        "3": ["11111", "00010", "00100", "00010", "00001", "10001", "01110"],
        "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
        "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
        "6": ["00110", "01000", "10000", "11110", "10001", "10001", "01110"],
        "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
        "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
        "9": ["01110", "10001", "10001", "01111", "00001", "00010", "01100"],
        ":": ["0", "0", "1", "0", "1", "0", "0"],
        ".": ["0", "0", "0", "0", "0", "0", "1"],
        "%": ["11000", "11001", "00010", "00100", "01000", "10011", "00011"],
        "°": ["010", "101", "010", "000", "000", "000", "000"],
        "+": ["000", "000", "010", "111", "010", "000", "000"],
        "-": ["000", "000", "000", "111", "000", "000", "000"],
        "/": ["00001", "00001", "00010", "00100", "01000", "10000", "10000"],
        " ": ["00", "00", "00", "00", "00", "00", "00"],
        "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
        "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
        "C": ["01110", "10001", "10000", "10000", "10000", "10001", "01110"],
        "D": ["11100", "10010", "10001", "10001", "10001", "10010", "11100"],
        "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
        "F": ["11111", "10000", "10000", "11110", "10000", "10000", "10000"],
        "G": ["01110", "10001", "10000", "10111", "10001", "10001", "01111"],
        "H": ["10001", "10001", "10001", "11111", "10001", "10001", "10001"],
        "I": ["111", "010", "010", "010", "010", "010", "111"],
        "J": ["00111", "00010", "00010", "00010", "00010", "10010", "01100"],
        "K": ["10001", "10010", "10100", "11000", "10100", "10010", "10001"],
        "L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
        "M": ["10001", "11011", "10101", "10101", "10001", "10001", "10001"],
        "N": ["10001", "10001", "11001", "10101", "10011", "10001", "10001"],
        "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
        "P": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
        "Q": ["01110", "10001", "10001", "10001", "10101", "10010", "01101"],
        "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
        "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
        "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
        "U": ["10001", "10001", "10001", "10001", "10001", "10001", "01110"],
        "V": ["10001", "10001", "10001", "10001", "10001", "01010", "00100"],
        "W": ["10001", "10001", "10001", "10101", "10101", "10101", "01010"],
        "X": ["10001", "10001", "01010", "00100", "01010", "10001", "10001"],
        "Y": ["10001", "10001", "10001", "01010", "00100", "00100", "00100"],
        "Z": ["11111", "00001", "00010", "00100", "01000", "10000", "11111"]
    })
    function covers(text: string): bool {
        const value = String(text ?? "")
        if (value.length === 0) return false
        for (const ch of value) if (root.glyphs[ch] === undefined) return false
        return true
    }
    // Columns the text takes, one empty column between glyphs.
    readonly property int columns: {
        let total = 0
        let count = 0
        for (const ch of String(root.text)) {
            const glyph = root.glyphs[ch]
            if (!glyph) continue
            total += glyph[0].length
            count++
        }
        return total + Math.max(0, count - 1)
    }

    implicitWidth: Math.ceil(root.columns * root.pitch)
    implicitHeight: Math.ceil(7 * root.pitch)
    renderStrategy: Canvas.Cooperative
    onTextChanged: requestPaint()
    onPitchChanged: requestPaint()
    onColorChanged: requestPaint()
    onGhostChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        const p = root.pitch
        const r = p * root.fill / 2
        let x = 0
        for (const ch of String(root.text)) {
            const glyph = root.glyphs[ch]
            if (!glyph) continue
            const w = glyph[0].length
            for (let row = 0; row < 7; row++) {
                for (let col = 0; col < w; col++) {
                    const lit = glyph[row][col] === "1"
                    if (!lit && root.ghost.a <= 0) continue
                    ctx.fillStyle = lit ? root.color : root.ghost
                    ctx.beginPath()
                    ctx.arc((x + col + 0.5) * p, (row + 0.5) * p, r, 0, 2 * Math.PI)
                    ctx.fill()
                }
            }
            x += w + 1
        }
    }
    Accessible.role: Accessible.StaticText
    Accessible.name: root.text
}
