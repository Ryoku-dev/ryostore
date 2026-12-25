import QtQuick
import inir.modules.common.widgets
import inir.modules.iris.style

// A preview body's liquid glass: the lens over a copy of the scene (a mipmapped ShaderEffectSource), as the shell's
// own bodies wear it. screenX and screenY are the body's place in that copy.
LiquidGlass {
    id: root
    visible: root.backdrop !== null
    screenWidth: Math.max(1, root.backdrop?.width ?? 1)
    screenHeight: Math.max(1, root.backdrop?.height ?? 1)
    light: IrisStyle.light
    tint: IrisStyle.surfaceOpaque
    tintOpacity: IrisStyle.glassTint
    readable: false
    rimStrength: 0
}
