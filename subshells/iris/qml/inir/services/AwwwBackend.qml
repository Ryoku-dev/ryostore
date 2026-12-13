pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.common.functions

// Upstream's external wallpaper backend (awww), in its API. Under Ryoku the external painter is Ryogami: it owns
// every wallpaper, its fill mode and its transitions, and the item's pickers hand it paths through Wallpapers
// (`ryogami wallpaper set|preview`, Ryoku's WallpaperApply route). awww is never started, so:
//  - supportsVisibleMainWallpaper says whether Ryogami is the one showing the picture, so the family's background
//    draws no second copy over it;
//  - `available` is false: the awww-only tuning (fps, dissolve and sweep steps) has nothing to drive, and
//    transitions are tuned in Ryogami's own settings (`ryogami wallpaper settings`).
Singleton {
    id: root

    readonly property string provider: "ryogami"
    readonly property bool enabled: true
    readonly property bool available: false
    readonly property bool active: false
    readonly property string transitionType: Config.options?.background?.transition?.type ?? "crossfade"

    // Ryogami paints the main wallpaper on every output, still or moving.
    function supportsMainWallpaper(path: string): bool {
        return FileUtils.trimFileProtocol(String(path ?? "")).length > 0
    }
    // Ryogami draws every fill mode itself (Wallpapers.fillMode reads its display.fillMode).
    function supportsFillMode(fillModeValue: string): bool {
        return true
    }
    // A parallax desktop draws its own moving copy, so it is the one on screen then.
    function supportsVisibleMainWallpaper(path: string, fillModeValue: string, dynamicParallax: bool, allowAnimatedEffects: bool): bool {
        return root.supportsMainWallpaper(path) && !dynamicParallax && root.supportsFillMode(fillModeValue)
    }
    function isAwwwNativeTransitionType(type): bool {
        return ["none", "simple", "fade", "left", "right", "top", "bottom", "wipe", "wave", "grow", "center", "any", "outer", "random"].includes(String(type ?? ""))
    }
    function isInternalShaderTransitionType(type): bool {
        return [
            "circlePit", "circleSelect", "magic", "Doom", "Peel", "transition",
            "pixelate", "stripes", "crt", "dissolve", "glitch", "ripple",
            "shatter", "inirMelt", "inirVeil", "inirFracture", "inirInk",
            "inirPrism", "shaderRandom"
        ].includes(String(type ?? ""))
    }
}
