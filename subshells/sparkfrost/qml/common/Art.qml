import QtQuick

// A picture that may move. It always loads as a still, scaled to the height
// it is shown at (loadHeight); when the file has several frames (a GIF, an
// animated WebP) and `play` allows, the moving version plays over the still.
// A still costs nothing once loaded; a moving one only while it plays.
Item {
    id: root

    property url source
    // Loaded instead when `source` cannot be (a missing sharp cover).
    property url fallback: ""
    property int fillMode: Image.PreserveAspectCrop
    // Pixel height to decode the still at (twice the shown height is sharp
    // on any screen).
    property real loadHeight: 512
    // Callers pass false while nothing shows it (a closed panel).
    property bool play: true

    readonly property int status: still.status === Image.Loading && early.status === Image.Ready ? Image.Ready : still.status
    // Something to look at: the picture, or its stand-in on the way to it.
    readonly property bool ready: still.status === Image.Ready || early.status === Image.Ready
    readonly property bool animated: still.status === Image.Ready && still.frameCount > 1
    // Width over height of the picture itself, whatever box it sits in.
    // Measured once for each picture and kept while it loads again at another
    // size: callers choose that size by the ratio, and would go in a circle.
    property real ratio: 1
    property bool measured: false
    function measure() {
        const from = still.status === Image.Ready ? still : early;
        if (root.measured || !root.ready || from.implicitHeight <= 0)
            return;
        // The stand-in's shape will do until the picture itself is here.
        root.measured = from === still;
        root.ratio = from.implicitWidth / from.implicitHeight;
    }

    onSourceChanged: {
        still.failed = false;
        root.measured = false;
        Qt.callLater(root.measure);
    }
    readonly property url shown: still.failed && String(root.fallback) !== "" ? root.fallback : root.source

    // The stand-in, at once, under a picture still on its way from the web.
    Image {
        id: early
        anchors.fill: parent
        visible: still.status !== Image.Ready
        source: still.status === Image.Loading && /^https?:/.test(String(still.source)) && !still.failed ? root.fallback : ""
        onStatusChanged: Qt.callLater(root.measure)
        fillMode: root.fillMode
        asynchronous: true
        smooth: true
        mipmap: true
        sourceSize.height: Math.max(1, Math.round(root.loadHeight))
    }

    Image {
        id: still
        property bool failed: false
        anchors.fill: parent
        source: still.failed && String(root.fallback) !== "" ? root.fallback : root.source
        onStatusChanged: {
            if (still.status === Image.Error && !still.failed && String(root.fallback) !== "")
                still.failed = true;
            Qt.callLater(root.measure);
        }
        fillMode: root.fillMode
        asynchronous: true
        cache: true
        smooth: true
        sourceSize.height: Math.max(1, Math.round(root.loadHeight))
    }

    Loader {
        anchors.fill: parent
        active: root.animated && root.play && Theme.live

        sourceComponent: AnimatedImage {
            id: moving
            source: root.shown
            fillMode: root.fillMode
            // Kept whole in memory only while it is short: a long one is
            // read as it plays (240 frames of a clip would take 500 MB). Its
            // frames come at the file's own size, however small it is shown,
            // and that is known only once it is open.
            cache: false
            onStatusChanged: if (moving.status === Image.Ready && !moving.cache && moving.frameCount * moving.implicitWidth * moving.implicitHeight < 8000000)
                Qt.callLater(() => moving.cache = true)
            smooth: true
            playing: true
            // Like every other motion, it follows the speed setting.
            speed: Theme.k > 0 ? 1 / Theme.k : 1
        }
    }
}
