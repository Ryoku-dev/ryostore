import QtQuick

// The kind of media behind a path. Upstream's also owns decoding and its image cache;
// Visual leaves both to Qt.
QtObject {
    enum Type {
        Unknown,
        Still,
        Live
    }

    enum FillMode {
        Stretch,
        PreserveAspectFit,
        PreserveAspectCrop
    }

    property string source
    readonly property string suffix: source.split(/[?#]/)[0].split(".").pop().toLowerCase()
    readonly property bool video: ["mp4", "webm", "mkv", "avi", "mov", "wmv", "flv"].includes(suffix)
    readonly property int type: !source ? VisualSource.Unknown : video || suffix === "gif" ? VisualSource.Live : VisualSource.Still
}
