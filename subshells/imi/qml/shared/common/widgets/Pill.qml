import QtQuick
import shell.barkit as HyperionShape
import ".."

HyperionShape.StyleRect {
    // small tweak for no rounding mode
    radius: Config.options.appearance.sharpMode ? 0 : Math.min(width, height) / 2
}