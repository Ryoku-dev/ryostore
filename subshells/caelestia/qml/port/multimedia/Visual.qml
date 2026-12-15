pragma ComponentBehavior: Bound

import QtQuick
import QtMultimedia
import Qt.labs.folderlistmodel
import "../../config"

// Upstream's Visual: a still image, or a video or GIF while it plays.
Item {
    id: root

    property string source
    property int fillMode: VisualSource.PreserveAspectCrop
    property bool playing: true
    property int unloadDelay: 0
    property bool animate: true
    readonly property alias type: vis.type
    readonly property bool ready: vis.video ? video.item?.hasFrame ?? false : image.status === Image.Ready || gif.item?.status === Image.Ready

    readonly property string path: source.replace(/^file:\/\//, "")
    readonly property url url: source.includes("://") || !source ? source : `file://${path.split("/").map(encodeURIComponent).join("/")}`
    // A profile picture is often not there, and Image warns for a file it cannot open.
    readonly property bool hidden: /\/\.[^/.]+$/.test(path)
    readonly property bool exists: !hidden || folder.count > 0

    opacity: !animate || ready ? 1 : 0
    clip: true

    Behavior on opacity {
        NumberAnimation {
            duration: Tokens.anim.durations.expressiveDefaultEffects
            easing: Tokens.anim.expressiveDefaultEffects
        }
    }

    VisualSource {
        id: vis

        source: root.source
    }

    FolderListModel {
        id: folder

        folder: root.hidden ? `file://${root.path.slice(0, root.path.lastIndexOf("/"))}` : ""
        nameFilters: [root.path.split("/").pop()]
        showHidden: true
        showDirs: false
    }

    Image {
        id: image

        // In steps, so a panel that grows while it opens does not decode again every frame.
        function step(size: real): int {
            return Math.max(1, Math.ceil(size * Screen.devicePixelRatio / 256)) * 256;
        }

        anchors.fill: parent
        source: vis.type === VisualSource.Still && root.exists ? root.url : ""
        sourceSize: Qt.size(step(width), step(height))
        asynchronous: true
        autoTransform: true
        retainWhileLoading: true
        fillMode: root.fillMode
    }

    Loader {
        id: gif

        anchors.fill: parent
        active: vis.suffix === "gif"
        sourceComponent: AnimatedImage {
            source: root.url
            fillMode: root.fillMode
            asynchronous: true
            playing: root.playing
        }
    }

    Loader {
        id: video

        property bool idle: false

        anchors.fill: parent
        active: vis.video && !idle
        sourceComponent: VideoOutput {
            id: output

            property bool hasFrame: false

            fillMode: root.fillMode
            endOfStreamPolicy: VideoOutput.KeepLastFrame

            Connections {
                function onVideoFrameChanged(): void {
                    output.hasFrame = true;
                }

                target: output.videoSink
            }

            MediaPlayer {
                // Paused media still shows its first frame.
                function sync(): void {
                    root.playing ? play() : pause();
                }

                readonly property bool wanted: root.playing

                source: root.url
                videoOutput: output
                loops: MediaPlayer.Infinite
                onSourceChanged: sync()
                onWantedChanged: sync()
                Component.onCompleted: sync()
            }
        }
    }

    Timer {
        interval: root.unloadDelay
        running: root.unloadDelay > 0 && vis.video && !root.playing && root.ready
        onTriggered: video.idle = true
    }

    onPlayingChanged: {
        if (playing)
            video.idle = false;
    }
}
