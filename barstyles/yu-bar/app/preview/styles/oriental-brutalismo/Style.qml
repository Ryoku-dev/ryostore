import QtQuick

// Oriental Brutalismo: dark, editorial, dry. Shape, type and motion only.
// No colours here. Roles name entries of the Tokens/Theme colour scheme.
QtObject {
    readonly property string id: "oriental-brutalismo"
    readonly property string name: "Oriental Brutalismo"

    readonly property int radius: 4
    readonly property int radiusSmall: 4
    readonly property int borderWidth: 0
    readonly property int shadowLevel: 2

    readonly property int padding: 28
    readonly property int gap: 16
    readonly property real iconScale: 1.0

    readonly property string fontFamily: "Space Grotesk"
    readonly property string displayFamily: "Archivo Black"
    readonly property string monoFamily: "JetBrains Mono"
    readonly property int fontWeight: 500
    readonly property real letterSpacing: 1.3
    readonly property bool uppercaseLabels: true

    readonly property real motionScale: 0.5

    readonly property string accentRole: "primary"
    readonly property string surfaceRole: "surface"
    readonly property string indicator: "bar"

    // Shape and motion character (not colours). See docs/TASKS.md, Style contract.
    readonly property string shape: "rect"
    readonly property int chamferSize: 0
    readonly property string chamferCorners: "all"
    readonly property real edgeRoughness: 0
    readonly property string motionKind: "cut"
    readonly property real glow: 0

    // Decoration (see docs/TASKS.md, Style contract). Tokens, never colours.
    readonly property string decor: "hanko halftone marks"
    readonly property string secondaryRole: "secondary"
    readonly property string decorGlyphs: "間禅"
}
