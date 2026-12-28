pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common

// The main colour of each picture, read once from its small copy and kept. Three are read at a time, and only while
// somebody orders pictures by colour.
Item {
    id: root
    visible: false
    property bool wanted: false
    property var small: ({})        // picture → the address of its small copy
    property var known: ({})        // picture → "#rrggbb"
    property bool loaded: false
    readonly property bool reading: root.wanted && root.loaded && root._left > 0
    property int _left: 0
    property var _queue: []
    property var _fresh: ({})

    onWantedChanged: root.fill()
    onSmallChanged: root.fill()
    onLoadedChanged: root.fill()
    function fill(): void {
        if (!root.wanted || !root.loaded) return
        const busy = {}
        for (let i = 0; i < readers.count; i++) busy[readers.itemAt(i)?.path ?? ""] = true
        root._queue = Object.keys(root.small).filter(path => !root.known[path] && !root._fresh[path] && !busy[path])
        root._left = root._queue.length
        for (let i = 0; i < readers.count; i++) if (readers.itemAt(i) && readers.itemAt(i).path.length === 0) readers.itemAt(i).take()
    }
    // The one that says most of the four: strong and light enough to be seen.
    function main(colours: var): string {
        let best = colours[0], most = -1
        for (const c of colours) {
            const says = c.hsvSaturation * c.hsvValue + c.hsvValue * 0.25
            if (says > most) { most = says; best = c }
        }
        return Qt.rgba(best.r, best.g, best.b, 1).toString().slice(0, 7)
    }
    function publish(): void {
        if (Object.keys(root._fresh).length === 0) return
        root.known = Object.assign({}, root.known, root._fresh)
        root._fresh = ({})
        if (root._left === 0) file.setText(JSON.stringify(root.known))
    }
    Timer { interval: 200; repeat: true; running: root.wanted && root.loaded; onTriggered: root.publish() }
    FileView {
        id: file
        path: root.wanted || root.loaded ? Directories.stateUserPath + "/ansi-picture-colours.json" : ""
        printErrors: false
        onLoaded: { try { const read = JSON.parse(text()); if (read && typeof read === "object") root.known = read } catch (e) {} root.loaded = true }
        onLoadFailed: root.loaded = true
    }
    Repeater {
        id: readers
        model: root.wanted ? 3 : 0
        Item {
            id: reader
            property string path: ""
            function take(): void {
                root._left = root._queue.length
                reader.path = root._queue.shift() ?? ""
                if (reader.path.length > 0) limit.restart()
            }
            Component.onCompleted: Qt.callLater(root.fill)
            // One that gives no colour is passed over.
            Timer { id: limit; interval: 2000; onTriggered: { root._fresh[reader.path] = "#808080"; reader.take() } }
            ColorQuantizer {
                source: reader.path.length > 0 ? String(root.small[reader.path] ?? "").split("#")[0] : ""
                depth: 2
                rescaleSize: 32
                onColorsChanged: {
                    if (reader.path.length === 0 || colors.length === 0) return
                    limit.stop()
                    root._fresh[reader.path] = root.main(Array.from(colors))
                    Qt.callLater(reader.take)
                }
            }
        }
    }
}
