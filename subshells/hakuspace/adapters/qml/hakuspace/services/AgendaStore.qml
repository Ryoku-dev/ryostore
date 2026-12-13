pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

// Ryoku adapter for upstream services/AgendaStore.qml. Upstream reads and writes
// the Dashboard agenda through agenda_store_ctl.py
// (~/.local/share/hakuspace/user/agenda.json). Here the same document
// ({schema: 1, items}) is a file the item owns,
// ~/.local/share/ryoku/subshells/hakuspace/agenda.json, written atomically. On
// first use an upstream agenda is copied in, never moved. Everything else is
// upstream's code.
QtObject {
    id: root

    property bool ready: false
    property bool loading: false
    property bool saving: false
    property string error: ""
    property var items: []
    property string selectedDateKey: ""
    property string filterMode: "day" // "day" | "all"

    // Reactive lookup map of YYYY-MM-DD keys with at least one unfinished task.
    readonly property var markedDateKeys: {
        var map = {}
        for (var i = 0; i < items.length; ++i) {
            var item = items[i]
            if (item && !item.done && item.date && item.date.length > 0) {
                map[item.date] = true
            }
        }
        return map
    }

    property bool _loadedOnce: false
    property bool _readFailed: false
    property int _draftGen: 0
    property int _writingGen: 0
    property bool _pendingSave: false
    property int _idSeq: 0

    function _pad2(n) {
        return n < 10 ? ("0" + n) : String(n)
    }

    function formatDateKey(dateObj) {
        var d = dateObj || new Date()
        return d.getFullYear() + "-" + _pad2(d.getMonth() + 1) + "-" + _pad2(d.getDate())
    }

    function todayKey() {
        return formatDateKey(Clock.date || new Date())
    }

    function ensureLoaded() {
        if (_loadedOnce || loading) return
        _loadedOnce = true
        reload()
    }

    function reload() {
        if (loading) return
        loading = true
        error = ""
        if (!agendaFile.path) directories.running = true
        else agendaFile.reload()
    }
    readonly property string path: Env.dataDir + "/agenda.json"
    readonly property string legacyPath: (Quickshell.env("XDG_DATA_HOME") || (Env.home + "/.local/share")) + "/hakuspace/user/agenda.json"
    function accept(text) {
        loading = false
        try {
            var parsed = JSON.parse(String(text || "").trim() || '{"schema":1,"items":[]}')
            if (parsed && parsed.schema === 1 && Array.isArray(parsed.items)) {
                items = parsed.items
                _readFailed = false
                error = ""
                ready = true
                return
            }
            throw new Error("Invalid agenda payload")
        } catch (e) {
            _readFailed = true
            ready = false
            error = "Invalid agenda data: " + e.message
        }
    }

    function selectDate(dateKey) {
        if (!dateKey || typeof dateKey !== "string") return
        selectedDateKey = dateKey
    }

    function selectToday() {
        selectedDateKey = todayKey()
    }

    function setFilterMode(mode) {
        if (mode !== "day" && mode !== "all") return
        filterMode = mode
    }

    function addItem(title, dateKey) {
        if (_readFailed) return false
        var trimmed = title !== undefined && title !== null ? String(title).trim() : ""
        if (trimmed.length === 0) return false
        if (trimmed.length > 300) trimmed = trimmed.slice(0, 300)

        var resolvedDate = ""
        if (dateKey !== undefined && dateKey !== null) {
            resolvedDate = String(dateKey)
        } else if (filterMode === "day") {
            resolvedDate = selectedDateKey || todayKey()
        }

        _idSeq++
        var newItem = {
            id: "ag_" + Date.now() + "_" + _idSeq,
            title: trimmed,
            date: resolvedDate,
            done: false,
            createdAt: Date.now()
        }

        items = items.concat([newItem])
        _scheduleSave()
        return true
    }

    function toggleItem(id) {
        if (_readFailed || !id) return
        var changed = false
        var next = []
        for (var i = 0; i < items.length; ++i) {
            var item = items[i]
            if (item.id === id) {
                changed = true
                next.push({
                    id: item.id,
                    title: item.title,
                    date: item.date || "",
                    done: !item.done,
                    createdAt: item.createdAt
                })
            } else {
                next.push(item)
            }
        }
        if (changed) {
            items = next
            _scheduleSave()
        }
    }

    function removeItem(id) {
        if (_readFailed || !id) return
        var next = items.filter(function(item) { return item.id !== id })
        if (next.length !== items.length) {
            items = next
            _scheduleSave()
        }
    }

    function clearCompleted(dateKey) {
        if (_readFailed) return
        var hasScope = dateKey !== undefined && dateKey !== null
        var targetDate = hasScope ? String(dateKey) : ""
        var next = items.filter(function(item) {
            if (!item.done) return true
            if (hasScope) return (item.date || "") !== targetDate
            return false
        })
        if (next.length !== items.length) {
            items = next
            _scheduleSave()
        }
    }

    function visibleItems() {
        var list = []
        if (filterMode === "day") {
            var key = selectedDateKey || todayKey()
            for (var i = 0; i < items.length; ++i) {
                if ((items[i].date || "") === key) list.push(items[i])
            }
            list.sort(function(a, b) {
                if (!!a.done !== !!b.done) return a.done ? 1 : -1
                return (a.createdAt || 0) - (b.createdAt || 0)
            })
            return list
        }

        list = items.slice()
        list.sort(function(a, b) {
            if (!!a.done !== !!b.done) return a.done ? 1 : -1
            var da = a.date || ""
            var db = b.date || ""
            if (da !== db) {
                if (!da) return 1
                if (!db) return -1
                return da < db ? -1 : 1
            }
            return (a.createdAt || 0) - (b.createdAt || 0)
        })
        return list
    }

    function _scheduleSave() {
        if (_readFailed) return
        _draftGen++
        saveDebounceTimer.restart()
    }

    function _performSave() {
        if (!ready || _readFailed) return
        if (saving) {
            _pendingSave = true
            return
        }

        _writingGen = _draftGen
        saving = true
        _pendingSave = false

        agendaFile.setText(JSON.stringify({
            schema: 1,
            items: items
        }, null, 2) + "\n")
    }

    property Timer saveDebounceTimer: Timer {
        id: saveDebounceTimer
        interval: 250
        repeat: false
        onTriggered: root._performSave()
    }

    property Process directories: Process {
        command: ["mkdir", "-p", "--", Env.dataDir]
        onExited: code => {
            if (code !== 0) { root.loading = false; root._readFailed = true; root.error = "Could not create " + Env.dataDir; return }
            agendaFile.path = root.path
        }
    }
    property FileView agendaFile: FileView {
        blockLoading: true
        atomicWrites: true
        printErrors: false
        onLoaded: root.accept(text())
        // No agenda yet: start from upstream's, when there is one.
        onLoadFailed: {
            if (legacyFile.path) { root.accept(""); return }
            legacyFile.path = root.legacyPath
        }
        onSaved: root._finishSave(true)
        onSaveFailed: root._finishSave(false)
    }
    property FileView legacyFile: FileView {
        blockLoading: true
        printErrors: false
        onLoaded: {
            root.accept(text())
            if (root.ready) root._scheduleSave()
        }
        onLoadFailed: root.accept("")
    }
    function _finishSave(ok) {
        saving = false
        error = ok ? "" : "Failed to save agenda"
        if (_pendingSave || _draftGen > _writingGen) {
            _pendingSave = false
            saveDebounceTimer.restart()
        }
    }

    Component.onCompleted: {
        if (!selectedDateKey) {
            selectedDateKey = todayKey()
        }
    }
}
