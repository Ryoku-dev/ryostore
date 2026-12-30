import QtQml

QtObject {
    property string path
    property string relativePath
    property string name
    property string baseName
    property string parentDir
    property string suffix
    property real size
    property bool isDir
    property bool isImage
    // Upstream keeps a selected entry alive after its file left the listing.
    property int refs
    property bool gone
    // From the suffix: upstream asks the file itself, and uses it to pick an icon.
    readonly property string mimeType: {
        if (isDir)
            return "inode/directory";
        if (isImage)
            return `image/${suffix === "jpg" ? "jpeg" : suffix}`;
        const types = {
            video: ["mp4", "webm", "mkv", "avi", "mov", "wmv", "flv"],
            audio: ["mp3", "flac", "ogg", "opus", "wav", "m4a"],
            text: ["txt", "md", "log", "conf", "json", "qml", "js", "py", "sh", "c", "cpp", "rs", "go", "html", "css"]
        };
        for (const type in types) {
            if (types[type].includes(suffix))
                return `${type}/${suffix}`;
        }
        return suffix === "pdf" ? "application/pdf" : "application/octet-stream";
    }
    // Upstream asks the system's MIME database for the words; these are its common ones.
    readonly property string mimeComment: isDir ? "Folder" : mimeType === "application/pdf" ? "PDF document" : mimeType === "application/octet-stream" ? "File" : `${suffix.toUpperCase()} ${mimeType.split("/")[0]}`

    function ref(sender: QtObject): void {
        refs++;
    }

    function unref(sender: QtObject): void {
        if (--refs <= 0 && gone)
            destroy();
    }
}
