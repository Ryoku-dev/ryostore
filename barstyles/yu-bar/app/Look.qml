import QtQuick
import Ryoku.Ui.Singletons
import "strings.js" as Strings

// The window's look: the launcher's (scheme roles, fonts, the three characters
// brutal, galdr and ink) plus what only this app draws. No colour values here.
BaseLook {
    id: skin

    catalog: Strings.CATALOG

    // ── surfaces ────────────────────────────────────────────────────────
    readonly property color card: skin.galdr ? skin.mix(skin.surface, skin.raised, 0.6) : skin.raised
    readonly property color sidebar: skin.ink ? skin.mix(skin.surface, skin.text, 0.045)
        : skin.mix(skin.surface, skin.raised, skin.galdr ? 0.45 : 0.6)
    // placeholder squares in the drawings
    readonly property color tile: skin.mix(skin.card, skin.text, 0.17)
    readonly property color alarm: Tokens.role("error", Tokens.alert)

    // ── shape ───────────────────────────────────────────────────────────
    readonly property real cardRadius: skin.style.radius
    readonly property real cardCut: skin.style.chamferSize
    function controlRadius(height) { return skin.ink ? height / 2 : skin.style.radiusSmall; }

    // ── type ────────────────────────────────────────────────────────────
    readonly property string meta: skin.ink ? skin.family : skin.mono
    readonly property int titleSize: skin.galdr ? 48 : skin.ink ? 32 : 38
    readonly property real titleTrack: skin.ink ? 8 : 0.5
    readonly property string buttonFamily: skin.galdr ? skin.display : skin.family
    readonly property int buttonSize: skin.galdr ? 14 : 13
    readonly property int buttonWeight: skin.galdr ? Font.DemiBold : skin.strongWeight
    readonly property int headWeight: skin.galdr ? Font.Bold : skin.displayWeight
    // Big Shoulders is a variable font whose outlines overlap: only the native
    // renderer draws it clean
    readonly property int headRender: skin.galdr ? Text.NativeRendering : Text.QtRendering
    function buttonText(s) { return skin.galdr ? skin.caps(s) : s; }
}
