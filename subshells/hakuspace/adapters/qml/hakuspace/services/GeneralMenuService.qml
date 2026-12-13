pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

// Ryoku adapter for upstream services/GeneralMenuService.qml. Upstream keeps
// HakuMenu's editable General actions in ~/hakucfg/config/hakumenu-general.json
// through general_menu_ctl.py. Here the same document and rules (schema 1, at
// most 128 rows, stable ids, argv vectors, revision checks) live in
// ~/.config/ryoku/subshells/hakuspace/hakumenu-general.json, written
// atomically. The first read copies an upstream file in (never moves it), else
// upstream's default list. Rows naming upstream's scripts reach Ryoku instead:
// launcher.sh opens the selected launcher, record.sh records, shutdown.sh and
// exit.sh open the selected power menu and open_browser.sh opens the browser
// chosen in Ryoku Settings. Every other row runs its argv as written.
QtObject {
    id: root

    property var items: []
    property string revision: ""
    property string error: ""
    readonly property bool busy: false
    property string operation: "list"
    signal mutationFinished(string operation, bool success)
    onErrorChanged: if (error) console.warn("General menu: " + error)

    readonly property string path: Env.configDir + "/hakumenu-general.json"
    readonly property string legacyPath: Env.home + "/hakucfg/config/hakumenu-general.json"
    // Upstream's src/home/hakucfg/config/hakumenu-general.json.
    readonly property var defaultDocument: ({schemaVersion: 1, items: [
        {id: "app-menu", icon: "\uf0c9", label: "App Menu", argv: ["launcher.sh", "drun"]},
        {id: "code-editor", icon: "\uf121", label: "Code Editor", argv: ["code"]},
        {id: "browser", icon: "\uee47", label: "Browser", argv: ["open_browser.sh"]},
        {id: "screen-record", icon: "\uf03d", label: "Screen Record", argv: ["record.sh"]},
        {id: "localsend", icon: "\uf1d8", label: "Local Send", argv: ["localsend"]},
        {id: "file-manager", icon: "\uf07b", label: "File Manager", argv: ["xdg-open", "~"]},
        {id: "quit", icon: "\uef5a", label: "Quit", argv: ["shutdown.sh"]}
    ]})

    function validText(value, limit, required) {
        return typeof value === "string" && value.length <= limit && (!required || value.trim().length > 0)
            && !/[\u0000-\u001f\u007f]/.test(value)
    }
    function validRow(row) {
        if (!row || typeof row !== "object" || Object.keys(row).some(key => ["id", "label", "icon", "argv", "enabled"].indexOf(key) < 0)) return false
        if (typeof row.id !== "string" || !/^[A-Za-z0-9][A-Za-z0-9_-]{0,95}$/.test(row.id) || /^(static-|builtin-)/.test(row.id)) return false
        if (!validText(row.label, 96, true) || !validText(row.icon === undefined ? "" : row.icon, 16, false)) return false
        if (!Array.isArray(row.argv) || row.argv.length < 1 || row.argv.length > 128
                || row.argv.some(arg => typeof arg !== "string" || arg.length > 4096 || arg.indexOf("\u0000") >= 0)
                || !row.argv[0].trim()) return false
        return row.enabled === undefined || typeof row.enabled === "boolean"
    }
    function validate(document) {
        if (!document || document.schemaVersion !== 1 || !Array.isArray(document.items) || document.items.length > 128
                || Object.keys(document).length !== 2) throw new Error("unsupported General menu schema")
        if (!document.items.every(validRow)) throw new Error("invalid General menu row")
        var ids = document.items.map(row => row.id)
        if (new Set(ids).size !== ids.length) throw new Error("duplicate item id")
        return {schemaVersion: 1, items: document.items.map(row => Object.assign({}, row, {icon: row.icon || "", enabled: row.enabled !== false}))}
    }
    function quote(arg) {
        return /^[A-Za-z0-9_@%+=:,./~-]+$/.test(arg) ? arg : "'" + arg.replace(/'/g, "'\"'\"'") + "'"
    }
    // shlex.split for the editor's command field: words, quotes and escapes, no expansion.
    function split(text) {
        var words = [], word = "", quote = "", started = false
        for (var i = 0; i < text.length; ++i) {
            var c = text[i]
            if (quote) {
                if (c === quote) quote = ""
                else if (c === "\\" && quote === "\"" && i + 1 < text.length && "\"\\$`\n".indexOf(text[i + 1]) >= 0) word += text[++i]
                else word += c
            } else if (c === "'" || c === "\"") { quote = c; started = true }
            else if (c === "\\" && i + 1 < text.length) { word += text[++i]; started = true }
            else if (/\s/.test(c)) { if (started) { words.push(word); word = ""; started = false } }
            else { word += c; started = true }
        }
        if (quote) throw new Error("No closing quotation")
        if (started) words.push(word)
        return words
    }
    function snapshot(document) {
        items = document.items.map(row => Object.assign({}, row, {origin: "user", mutable: true,
            systemAction: row.id === "app-menu" ? "app-menu" : "", commandText: row.argv.map(quote).join(" ")}))
        revision = "sha256:" + Qt.md5(JSON.stringify(document))
    }
    function load() {
        var text = file.text()
        var document = validate(JSON.parse(text))
        snapshot(document)
        error = ""
        return document
    }

    function refresh() {
        operation = "list"
        if (!file.path) { directory.running = true; return }
        file.reload()
    }

    // Launch an explicit argument vector; upstream's own scripts go to Ryoku.
    function run(id) {
        operation = "run"
        var row = items.find(entry => entry.id === id)
        if (!row) { error = "unknown item id"; return false }
        if (!row.enabled) { error = "item is disabled"; return false }
        var argv = row.argv.map(arg => arg === "~" ? Env.home : arg.indexOf("~/") === 0 ? Env.home + arg.slice(1) : arg)
        var script = argv[0].slice(argv[0].lastIndexOf("/") + 1)
        var screenName = UiState.hakuMenuScreenName
        if (script === "launcher.sh") RyokuBridge.route("launcher", screenName)
        else if (script === "record.sh") RyokuBridge.recordToggle(screenName)
        else if (script === "shutdown.sh" || script === "exit.sh") RyokuBridge.route("power", screenName)
        else if (script === "open_browser.sh") Quickshell.execDetached(["ryoku-app", "browser"])
        else Quickshell.execDetached(argv)
        error = ""
        return true
    }

    function mutate(action, change) {
        operation = action
        if (!revision) { error = "Refresh General menu before editing"; return false }
        var success = false
        try {
            var document = load()
            change(document.items)
            document = validate(document)
            file.setText(JSON.stringify(document, null, 2) + "\n")
            snapshot(document)
            error = ""
            success = true
        } catch (failure) {
            error = String(failure.message || failure)
        }
        Qt.callLater(() => root.mutationFinished(action, success))
        return true
    }
    function fields(payload) {
        var value = Object.assign({}, payload)
        delete value.afterId
        delete value.expectedRevision
        if (value.commandText !== undefined) {
            if (value.argv !== undefined || typeof value.commandText !== "string") throw new Error("provide either argv or commandText")
            value.argv = split(value.commandText)
            delete value.commandText
        }
        return value
    }
    // Insert a custom row after another user row or append it to the list.
    function add(payload, afterId) {
        return mutate("add", rows => {
            var row = fields(payload)
            if (row.id === undefined) row.id = "user-" + Qt.md5(String(Date.now()) + Math.random()).slice(0, 32)
            if (!validRow(row)) throw new Error("invalid General menu row")
            var position = rows.length
            if (afterId !== undefined && afterId !== "") {
                position = rows.findIndex(entry => entry.id === afterId) + 1
                if (position === 0) throw new Error("unknown afterId")
            }
            rows.splice(position, 0, row)
        })
    }
    function update(id, payload) {
        return mutate("update", rows => {
            var position = rows.findIndex(entry => entry.id === id)
            if (position < 0) throw new Error("unknown item id")
            var change = fields(payload)
            if (change.id !== undefined && change.id !== id) throw new Error("item id is immutable")
            rows[position] = Object.assign({}, rows[position], change)
        })
    }
    function remove(id) {
        return mutate("remove", rows => {
            var position = rows.findIndex(entry => entry.id === id)
            if (position < 0) throw new Error("unknown item id")
            rows.splice(position, 1)
        })
    }
    function move(id, index) {
        return mutate("move", rows => {
            var position = rows.findIndex(entry => entry.id === id)
            if (position < 0) throw new Error("unknown item id")
            if (index < 0 || index >= rows.length) throw new Error("index out of range")
            rows.splice(index, 0, rows.splice(position, 1)[0])
        })
    }

    property Process directory: Process {
        command: ["mkdir", "-p", "--", Env.configDir]
        onExited: file.path = root.path
    }
    property FileView file: FileView {
        blockLoading: true
        atomicWrites: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { root.load() }
            catch (failure) { root.error = "Invalid General menu: " + failure.message }
        }
        // First run: upstream's file when there is one, else its default list.
        onLoadFailed: legacy.path = root.legacyPath
    }
    property FileView legacy: FileView {
        blockLoading: true
        printErrors: false
        onLoaded: root.seed(text())
        onLoadFailed: root.seed(JSON.stringify(root.defaultDocument))
    }
    function seed(text) {
        try {
            var document = validate(JSON.parse(text))
            file.setText(JSON.stringify(document, null, 2) + "\n")
            snapshot(document)
            error = ""
        } catch (failure) {
            error = "Invalid General menu: " + failure.message
        }
    }
}
