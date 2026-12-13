import QtQuick

GlassControl {
    flat: !Config.s.liquidGlass
    strength: Config.s.glassStrength
    base: Theme.window
}
