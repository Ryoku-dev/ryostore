pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

// Ryoku adapter for upstream services/TextStore.qml. Upstream keeps the
// Dashboard Bio and the Temp Note through text_store_ctl.sh. Here the same two
// texts are plain files the item owns, written atomically:
// - Bio: ~/.local/share/ryoku/subshells/hakuspace/bio.txt. On first use an
//   upstream ~/.local/share/hakuspace/user/bio.txt is copied in, never moved;
// - Temp Note: $XDG_RUNTIME_DIR/ryoku-hakuspace/quick-note.txt, gone at logout
//   like upstream's /tmp note.
// The public API (drafts, dirty flags, debounced autosave, flush) is upstream's.
QtObject {
    id: root

    property bool ready: false
    readonly property string bioPath: Env.dataDir + "/bio.txt"
    readonly property string legacyBioPath: (Quickshell.env("XDG_DATA_HOME") || (Env.home + "/.local/share")) + "/hakuspace/user/bio.txt"
    readonly property string scratchDir: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ryoku-hakuspace"
    readonly property string scratchPath: scratchDir + "/quick-note.txt"

    property string bioDraft: ""
    property string bioSaved: ""
    readonly property bool bioDirty: bioDraft !== bioSaved
    property string scratchDraft: ""
    property string scratchSaved: ""
    readonly property bool scratchDirty: scratchDraft !== scratchSaved
    property bool bioSaving: false
    property bool scratchSaving: false
    property string bioError: ""
    property string scratchError: ""

    // Create both folders once, then read both texts.
    function prepare() {
        if (directories.running || ready) return
        directories.running = true
    }

    function setBioDraft(text) {
        var str = text !== undefined && text !== null ? String(text) : ""
        if (root.bioDraft !== str) root.bioDraft = str
    }

    function saveBio() {
        if (!root.ready || !root.bioDirty) return
        var snapshot = root.bioDraft
        root.bioSaving = true
        root.bioError = ""
        bioFile.setText(snapshot)
        root.bioSaved = snapshot
        root.bioSaving = false
    }

    function reloadBio() {
        if (!root.ready || root.bioSaving) return
        bioFile.reload()
    }

    function setScratchDraft(text) {
        var str = text !== undefined && text !== null ? String(text) : ""
        if (root.scratchDraft === str) return
        root.scratchDraft = str
        scheduleScratchSave()
    }

    function scheduleScratchSave() {
        scratchDebounceTimer.restart()
    }

    function flushScratch() {
        scratchDebounceTimer.stop()
        _performScratchSave()
    }

    function reloadScratch() {
        if (!root.ready || root.scratchSaving) return
        scratchDebounceTimer.stop()
        scratchFile.reload()
    }

    function _performScratchSave() {
        if (!root.ready || !root.scratchDirty) return
        var snapshot = root.scratchDraft
        root.scratchSaving = true
        root.scratchError = ""
        scratchFile.setText(snapshot)
        root.scratchSaved = snapshot
        root.scratchSaving = false
    }

    property Timer scratchDebounceTimer: Timer {
        interval: 350
        repeat: false
        onTriggered: root._performScratchSave()
    }

    property Process directories: Process {
        command: ["mkdir", "-p", "--", Env.dataDir, root.scratchDir]
        onExited: (code, status) => {
            if (code !== 0) {
                root.bioError = "Could not create " + Env.dataDir
                root.scratchError = root.bioError
                return
            }
            root.ready = true
            bioFile.path = root.bioPath
            scratchFile.path = root.scratchPath
        }
    }

    property FileView bioFile: FileView {
        blockLoading: true
        atomicWrites: true
        printErrors: false
        onLoaded: {
            root.bioSaved = text()
            if (!root.bioSaving) root.bioDraft = root.bioSaved
            root.bioError = ""
        }
        // No Bio yet: start from upstream's, when there is one.
        onLoadFailed: legacyBio.path = root.legacyBioPath
        onSaveFailed: root.bioError = "Failed to save bio"
    }
    property FileView legacyBio: FileView {
        blockLoading: true
        printErrors: false
        onLoaded: {
            root.bioDraft = text()
            root.bioSaved = ""
            root.saveBio()
        }
    }
    property FileView scratchFile: FileView {
        blockLoading: true
        atomicWrites: true
        printErrors: false
        onLoaded: {
            root.scratchSaved = text()
            root.scratchDraft = root.scratchSaved
            root.scratchError = ""
        }
        onSaveFailed: root.scratchError = "Failed to autosave scratch"
    }

    Component.onCompleted: prepare()
}
