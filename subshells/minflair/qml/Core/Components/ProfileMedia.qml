import QtQuick
import Quickshell
import "../Services"

PositionedImage {
    id: root

    required property string kind
    readonly property string original: kind === "avatar" ? ProfileService.avatar : ProfileService.banner
    readonly property bool customMovie: /\.(gif|webm|mp4)#\d+$/i.test(original)
    readonly property string poster: original.replace(/\.(gif|webm|mp4)(?=#\d+$)/i, ".png")
    // Round decoder requests to blocks, without jumping to twice the size.
    function tier(size) {
        return Math.max(1, Math.ceil(size * zoom / 16)) * 16;
    }

    readonly property int pixelWidth: tier(width * Screen.devicePixelRatio)
    readonly property int pixelHeight: tier(height * Screen.devicePixelRatio)
    readonly property string key: pixelWidth + "x" + pixelHeight
    property bool preloadMedia: false
    keepPlaybackLoaded: onScreen || (preloadMedia && customMovie && !stillOnly)

    stillOnly: DisplayProfileService.gameModeActive || SystemInfoService.powerProfile === "power-saver"
    preferred: !customMovie || (keepPlaybackLoaded && !stillOnly) ? original : poster
    posterSource: customMovie ? poster : ""
    sourceSize.width: pixelWidth
}
