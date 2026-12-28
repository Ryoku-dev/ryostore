import QtQuick
import inir.modules.common.functions
import inir.modules.common.glyph

// A glyph as a body of light on the glass, in NiHiL's one accent: it stands for what has no picture of its own.
LitGlyph {
    property string icon: ""
    ground: "transparent"
    // The white accent is silver over the dark glass and graphite on the light one.
    tint: !NihilStyle.monochrome ? NihilStyle.accent : paper ? "#626367" : "#D9DADD" // literal: silver, graphite
    warmth: !NihilStyle.monochrome ? NihilStyle.highlightTint : paper ? "#7C7B7A" : "#F2F1EE" // literal: their rim
    pale: !NihilStyle.monochrome || !paper ? ColorUtils.atTone(tint, 90) : "#909093" // literal: their middle
    motion: NihilStyle.motion > 0
    art: icon.length > 0 ? vector : null
    readonly property Component vector: Component {
        NIcon { text: icon; size: parent?.width ?? 64; weight: 2.25; color: "white" } // literal: the mask's coverage
    }
}
