import QtQuick
import inir.modules.common.glyph
import inir.modules.iris.style

// One drawing in the light of the current desktop. The host knows which side of the glass it is on.
LitGlyph {
    paper: IrisStyle.light
    ground: "transparent"
    tint: IrisStyle.accent
    warmth: IrisStyle.secondaryAccent
    pale: IrisStyle.oklch(0.9, Math.min(0.065, IrisStyle.oklchOf(IrisStyle.wallpaperTone)[1]), IrisStyle.oklchHue(IrisStyle.wallpaperTone))
    centre: Qt.point(0.5, 0.5)
    reach: 0.86
    apart: 0.72
    interactive: true
    responsive: true
    motion: IrisStyle.motionEnabled
}
