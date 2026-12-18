import QtQuick
import shell.services as Ryoku
import gokko

Item {
    // glass, with upstream's defaults and its prebuilt shader
    property string glassState: "ready"
    readonly property string glassShaderOut: decodeURIComponent(String(Qt.resolvedUrl("../../macshell/liquidglass.frag.qsb")).replace(/^file:\/\//, ""))
    readonly property real glassOpacity: 0.42
    readonly property real glassBlur: 16
    readonly property real glassLiquid: 1.0
    readonly property real glassRim: 0.45
    readonly property real glassGrain: 0.03
    readonly property color borderTint: Ryoku.Theme.outlineVariant
    readonly property bool darkGlass: Ryoku.Theme.dark
    readonly property string liveWallVideo: ""
    readonly property bool liveWallPaused: true
    function wallpaperFor(screenName) {
        return Runtime.hostWallpaper;
    }
    function fileUrl(p) {
        if (!p)
            return "";
        if (String(p).indexOf("file://") === 0)
            return p;
        return "file://" + encodeURI(p).replace(/#/g, "%23").replace(/\?/g, "%3F");
    }
}
