import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.ansi.style

// A picture of the person's, written in cells; it clears into the real one under the pointer. The widget keeps the media
// and draws it in `host`, so a video and a folder that turns are written in cells too.
AnsiFace {
    id: root
    readonly property string path: String(root.widget.currentPath ?? "")
    readonly property bool failed: root.path.length > 0 && Boolean(root.widget.activeFailed)
    readonly property bool shows: root.path.length > 0 && !root.failed
    padX: 0
    raw: root.path.length > 0
    title: root.path.length > 0 ? FileUtils.fileNameForPath(root.path) : Translation.tr("Image")
    status: root.widget.sourceMode === "folder" && root.widget.mediaCount > 1 ? String(root.widget.mediaCount) : ""

    Item { id: host; anchors.fill: parent }
    Component.onCompleted: root.widget.irisPhotoHost = host
    Component.onDestruction: if (root.widget.irisPhotoHost === host) root.widget.irisPhotoHost = null
    TPicture {
        anchors.fill: parent
        visible: root.shows
        from: root.shows ? host : null
        grain: 0.5
    }
    TButton {
        anchors { right: parent.right; bottom: parent.bottom }
        visible: root.shows && root.widget.sourceMode === "folder" && root.widget.mediaCount > 1
        focusable: false
        plain: true
        raw: true
        on: true
        label: ">"
        name: Translation.tr("Next picture")
        onClicked: root.widget.advance(1, false)
    }
    Column {
        anchors.centerIn: parent
        visible: !root.shows
        width: parent.width
        TText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            label: true
            say: root.widget.dropHover ? Translation.tr("Drop to show it") : root.failed ? Translation.tr("This picture won't open") : Translation.tr("Add a photo")
            color: root.failed ? Tui.red : Tui.accent
            font.bold: true
        }
        TText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            label: true
            say: Translation.tr("Drop a picture or a folder here")
            color: Tui.dim
        }
    }
}
