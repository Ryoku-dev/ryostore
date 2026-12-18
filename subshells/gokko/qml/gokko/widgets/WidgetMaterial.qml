import QtQuick
import "../../macshell"

CardWidget {
    id: card
    property string output: ""
    property bool effectsEnabled: true
    WidgetAppearance { id: appearance }

    glassReady: effectsEnabled && appearance.glassState === "ready"
    shaderUrl: "file://" + appearance.glassShaderOut
    wallUrl: appearance.fileUrl(appearance.wallpaperFor(output))
    wallVideo: appearance.liveWallVideo
    wallPaused: appearance.liveWallPaused
    glassOpacity: appearance.glassOpacity
    glassBlur: appearance.glassBlur
    glassLiquid: appearance.glassLiquid
    glassRim: appearance.glassRim
    glassGrain: appearance.glassGrain
    borderTint: appearance.borderTint
    darkGlass: appearance.darkGlass
    onGlassFailed: appearance.glassState = "failed"
}
