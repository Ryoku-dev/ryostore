import QtQuick

// Shizuka: aged paper, ink, calm and strange.
// Shape, type and motion only. No colours: roles are named, never valued.
QtObject {
    readonly property string id: "shizuka"
    readonly property string name: "Shizuka"

    readonly property int radius: 20
    readonly property int radiusSmall: 24
    readonly property int borderWidth: 0
    readonly property int shadowLevel: 0

    readonly property int padding: 32
    readonly property int gap: 20
    readonly property real iconScale: 1.0

    readonly property string fontFamily: "Inter"
    readonly property string displayFamily: "Inter Tight"
    readonly property string monoFamily: "IBM Plex Mono"
    readonly property int fontWeight: 300
    readonly property real letterSpacing: 3.0
    readonly property bool uppercaseLabels: true

    readonly property real motionScale: 2.5

    readonly property string accentRole: "primary"
    readonly property string surfaceRole: "surface"
    readonly property string indicator: "ink"

    // Shape and motion character (not colours). See docs/TASKS.md, Style contract.
    readonly property string shape: "rect"
    readonly property int chamferSize: 0
    readonly property string chamferCorners: "all"
    readonly property real edgeRoughness: 0
    readonly property string motionKind: "settle"
    readonly property real glow: 0

    // Decoration (see docs/TASKS.md, Style contract). Tokens, never colours.
    readonly property string decor: "ink"
    readonly property string secondaryRole: "secondary"
    readonly property string decorGlyphs: "静墨"
}
