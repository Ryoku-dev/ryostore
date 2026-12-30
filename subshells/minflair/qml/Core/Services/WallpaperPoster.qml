// Ryoku adapter for minflair's WallpaperPoster: a video's first frame, cached by
// ffmpeg (upstream asks its Python palette tool, which Ryoku does not ship).
import QtQuick
import Quickshell
import Quickshell.Io

Process {
    id: root

    required property string path
    readonly property bool video: /\.(mp4|webm)$/i.test(path)
    readonly property string still: video ? (result.path === path ? result.frame : "") : path
    readonly property string url: still ? "file://" + still.split("/").map(encodeURIComponent).join("/") : ""
    property var result: ({})
    property string requested: ""

    function refresh() {
        if (running || !video || result.path === path)
            return ;

        requested = path;
        command = ["sh", "-c", '[ "$2" -nt "$1" ] || { mkdir -p "${2%/*}" && ffmpeg -v error -y -i "$1" -frames:v 1 -vf scale=640:-2 "$2"; } && printf %s "$2"', "sh", path, Quickshell.cachePath("minflair-posters/" + Qt.md5(path) + ".jpg")];
        running = true;
    }

    Component.onCompleted: refresh()
    onPathChanged: Qt.callLater(refresh)
    onExited: (code) => {
        result = {
            "path": requested,
            "frame": code === 0 ? output.text : ""
        };
        if (requested !== path)
            Qt.callLater(refresh);
    }

    stdout: StdioCollector {
        id: output
    }
}
