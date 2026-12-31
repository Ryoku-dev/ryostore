import QtQuick
import QtQuick.Shapes

// A real Code 128 barcode: a scanner reads back the text. A bright line runs over it when the text changes.
Item {
    id: root
    property string text: ""
    property color ink: Look.paper
    property bool upright: false
    readonly property var table: "212222 222122 222221 121223 121322 131222 122213 122312 132212 221213 221312 231212 112232 122132 122231 113222 123122 123221 223211 221132 221231 213212 223112 312131 311222 321122 321221 312212 322112 322211 212123 212321 232121 111323 131123 131321 112313 132113 132311 211313 231113 231311 112133 112331 132131 113123 113321 133121 313121 211331 231131 213113 213311 213131 311123 311321 331121 312113 312311 332111 314111 221411 431111 111224 111422 121124 121421 141122 141221 112214 112412 122114 122411 142112 142211 241211 221114 413111 241112 134111 111242 121142 121241 114212 124112 124211 411212 421112 421211 212141 214121 412121 111143 111341 131141 114113 114311 411113 411311 113141 114131 311141 411131 211412 211214 211232 2331112".split(" ")
    readonly property var bars: {
        const codes = [104]; let sum = 104;
        for (let i = 0; i < text.length; i++) { const v = text.charCodeAt(i) - 32; if (v < 0 || v > 94) continue; codes.push(v); sum += v * codes.length - v }
        codes.push(sum % 103, 106);
        const out = []; let x = 0;
        for (const c of codes) for (let i = 0; i < root.table[c].length; i++) { const n = Number(root.table[c][i]); if (i % 2 === 0) out.push([x, n]); x += n }
        return { list: out, total: x };
    }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1; fillColor: root.ink
            PathMultiline {
                paths: {
                    const w = root.width, h = root.height, k = (root.upright ? h : w) / root.bars.total;
                    return root.bars.list.map(b => { const a = b[0] * k, z = a + b[1] * k; return root.upright ? [Qt.point(0, a), Qt.point(w, a), Qt.point(w, z), Qt.point(0, z), Qt.point(0, a)] : [Qt.point(a, 0), Qt.point(z, 0), Qt.point(z, h), Qt.point(a, h), Qt.point(a, 0)] });
                }
            }
        }
    }
    onTextChanged: if (!Look.still) scan.restart()
    Rectangle {
        id: beam
        property real k: 1
        visible: k < 1; color: Look.red
        width: root.upright ? root.width : Look.px(2); height: root.upright ? Look.px(2) : root.height
        x: root.upright ? 0 : root.width * k; y: root.upright ? root.height * k : 0
        NumberAnimation { id: scan; target: beam; property: "k"; from: 0; to: 1; duration: Look.ms(520); easing.type: Easing.InOutQuad }
    }
}
