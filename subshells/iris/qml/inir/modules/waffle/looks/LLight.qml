import QtQuick
import inir.modules.common.glyph

// A Fluent glyph as a lit body of tinted glass, whole: it stands for what has no picture. Waffle blurs, it never scatters.
LitGlyph {
    property string icon: ""
    ground: "transparent"
    paper: !Lattice.dark
    tint: Lattice.accent
    warmth: Lattice.bloomFar
    motion: Lattice.motion
    centre: Qt.point(0.44, 0.54)
    reach: 0.95
    apart: 0
    art: icon.length > 0 ? vector : null
    readonly property Component vector: Component {
        LIcon { name: icon; filled: true; size: parent?.width ?? 64; color: "white" } // literal: the mask's coverage
    }
}
