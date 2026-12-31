pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../config"
import "smart.js" as Smart

// Upstream's smart flavour: after a wallpaper change, neutral, content or tonal-spot by colourfulness
// (the maker's library rule), written through Ryoku's matugen. The wallpaper is read on a 64 px canvas
// in a window that lasts only as long as that takes.
Scope {
    id: root

    property string path
    readonly property string script: Qt.resolvedUrl("../../../bin/smart-scheme").toString().replace("file://", "")
    readonly property string wallpaper: Wallpapers.currentCommitted

    // a preset keeps its own colours; videos are not read
    function read(): void {
        if (LibConfig.smartFlavour && Colours.scheme === "dynamic" && /\.(png|jpe?g|webp|bmp|gif|svg)$/i.test(wallpaper))
            path = wallpaper;
    }

    // no argument: the person's own variant comes back. A switch restarts the shell, so item.toml's
    // deactivate runs the same script.
    function restore(): void {
        Quickshell.execDetached([script]);
    }

    onWallpaperChanged: read()

    Connections {
        function onSmartFlavourChanged(): void {
            if (LibConfig.smartFlavour)
                root.read();
            else
                root.restore();
        }

        target: LibConfig
    }

    LazyLoader {
        active: root.path !== ""

        PanelWindow {
            implicitWidth: 1
            implicitHeight: 1
            color: "transparent"
            mask: Region {}
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "caelestia-smart-scheme"

            Canvas {
                id: canvas

                readonly property url source: `file://${encodeURI(root.path).replace(/#/g, "%23").replace(/\?/g, "%3F")}`

                width: 64
                height: 64
                onAvailableChanged: available && loadImage(source)
                // a second change while the first loads, or after one that failed
                onSourceChanged: available && loadImage(source)
                onImageLoaded: requestPaint()
                onPaint: {
                    if (!isImageLoaded(source))
                        return;
                    const context = getContext("2d");
                    context.drawImage(source, 0, 0, 64, 64);
                    Quickshell.execDetached([root.script, "set", `scheme-${Smart.variant(context.getImageData(0, 0, 64, 64).data)}`]);
                    root.path = "";
                }
            }
        }
    }
}
