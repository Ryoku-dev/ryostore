import QtQuick

// Galdr: primitive Nordic cyberpunk, minimal. Thin lines, angular corners,
// no shadow; glow is expressed only through accent use. No colours here:
// accentRole and surfaceRole name roles on the Tokens singleton.
QtObject {
    readonly property string id: "galdr"
    readonly property string name: "Galdr"
    readonly property int radius: 0
    readonly property int radiusSmall: 0
    readonly property int borderWidth: 0
    readonly property int shadowLevel: 0
    readonly property int padding: 28
    readonly property int gap: 16
    readonly property real iconScale: 1.0
    readonly property string fontFamily: "Inter"
    readonly property string displayFamily: "Big Shoulders Display"
    readonly property string monoFamily: "IBM Plex Mono"
    readonly property int fontWeight: 500
    readonly property real letterSpacing: 2.0
    readonly property bool uppercaseLabels: true
    readonly property real motionScale: 1.0
    readonly property string accentRole: "primary"
    readonly property string surfaceRole: "surface"
    readonly property string indicator: "bar"

    // Shape and motion character (not colours). See docs/TASKS.md, Style contract.
    readonly property string shape: "chamfer"
    readonly property int chamferSize: 14
    readonly property string chamferCorners: "diagonal"
    readonly property real edgeRoughness: 0
    readonly property string motionKind: "facet"
    readonly property real glow: 0

    // Decoration (see docs/TASKS.md, Style contract). Tokens, never colours.
    readonly property string decor: "brackets ruler runes"
    readonly property string secondaryRole: "secondary"
    readonly property string decorGlyphs: "ᚷᚨᛚᛞᚱ"
}
