pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import "../../config"
import "ai"

// Ryoku adapter for Ambxst's Ai service. The API the assistant sidebar, the
// model picker and the AI settings panel read is upstream's; what answers it
// is Rashin (rashind, $XDG_RUNTIME_DIR/rashin/rashin.sock, one JSON object per
// line), so 0xta sends no provider HTTP and keeps no key vault of its own:
// - models are Rashin's routes (Auto, Fast, Smart) and the models it can reach;
// - a chat is a Rashin Ask session (origin "bar"), its history is the session
//   list, and a reply streams in as session.event frames;
// - the run_shell_command tool is Rashin's own tools in "ask" mode: Rashin asks
//   before it runs or changes anything, and Approve/Reject answer it;
// - regenerate and edit fork the session before that question and ask again;
// - provider keys are Rashin's (providers.add_key / remove_key / enable).
// Rashin is opt-in: until the sidebar or the AI panel is open nothing connects,
// and when Rashin is off or not installed, `state` says so and openRashin()
// opens Rashin, or Ryoku's Add-ons page when there is no rashin command.
Singleton {
    id: root

    // ============================================
    // PROPERTIES
    // ============================================

    property list<AiModel> models: []

    property AiModel currentModel: models.length > 0 ? models[0] : null
    property bool persistenceReady: false
    property string savedModelId: ""
    property bool isRestored: false

    onCurrentModelChanged: {
        if (persistenceReady && currentModel && isRestored) {
            StateService.set("lastAiModel", currentModel.model);
        }
    }

    function restoreModel() {
        const lastModelId = StateService.get("lastAiModel", Config.ai.defaultModel || "auto");
        savedModelId = lastModelId;
        tryRestore();
        persistenceReady = true;
    }

    function tryRestore() {
        if (isRestored || models.length === 0)
            return;

        let found = false;

        for (let i = 0; i < models.length; i++) {
            if (models[i].model === savedModelId) {
                currentModel = models[i];
                found = true;
                break;
            }
        }

        if (!found && savedModelId) {
            for (let i = 0; i < models.length; i++) {
                if (models[i].model.endsWith(savedModelId) || models[i].model.endsWith("/" + savedModelId)) {
                    currentModel = models[i];
                    found = true;
                    break;
                }
            }
        }

        if (found)
            isRestored = true;
    }

    property bool _restored: false
    Connections {
        target: StateService
        function onInitializedChanged() {
            root._restore();
        }
    }

    Component.onCompleted: root._restore()

    function _restore() {
        if (StateService.initialized && !root._restored) {
            root._restored = true;
            restoreModel();
        }
    }

    // Lazy init: fetch models and history and start a new chat the first time
    // Rashin answers while the sidebar is open.
    property bool _aiInitialized: false
    function _ensureInit() {
        if (_aiInitialized)
            return;
        _aiInitialized = true;
        createNewChat();
    }

    // ============================================
    // RASHIN CONNECTION (zero cost until wanted)
    // ============================================

    // idle | connecting | ready | off | not-installed | error
    property string state: "idle"
    property string errorText: ""
    readonly property bool ready: state === "ready"
    readonly property string logPath: (Quickshell.env("XDG_STATE_HOME") || ((Quickshell.env("HOME") || "") + "/.local/state")) + "/ryoku/rashin/rashind.log"

    // The settings panel holds the connection while it shows; the sidebar
    // while it is open (GlobalStates sets sidebarOpen).
    property int holders: 0
    property bool sidebarOpen: false
    readonly property bool wanted: sidebarOpen || holders > 0
    function hold() { holders++; }
    function release() { holders = Math.max(0, holders - 1); }
    onWantedChanged: wanted ? _open() : _close()

    readonly property string statusText: {
        switch (state) {
        case "off":
            return "The assistant runs on Rashin, which is turned off. Turn it on in Rashin to chat.";
        case "not-installed":
            return "The assistant runs on Rashin, a separate app that isn't installed.";
        case "error":
            return errorText;
        case "connecting":
        case "idle":
            return "Connecting to Rashin…";
        }
        return "";
    }
    readonly property string openRashinLabel: state === "not-installed" ? "Open Add-ons" : "Open Rashin"

    // Rashin's own settings (providers, keys, turning it on), or Ryoku's
    // Add-ons page when there is no rashin command to open.
    function openRashin() {
        if (state === "not-installed")
            Quickshell.execDetached(["ryoku-shell", "hub", "open", "add-ons"]);
        else
            Quickshell.execDetached(["sh", "-c", "exec rashin open --tab settings"]);
    }

    function openChatInRashin() {
        if (currentChatId.length > 0)
            Quickshell.execDetached(["sh", "-c", "exec rashin open --session \"$1\"", "sh", currentChatId]);
        else
            openRashin();
    }

    property int _nextId: 1
    property var _callbacks: ({})
    property bool _ensureTried: false
    property bool _helloDone: false
    property bool _closingSocket: false
    property bool _socketWasConnected: false

    function _open() {
        if (state === "ready" || state === "connecting")
            return;
        _ensureTried = false;
        _connectSocket();
    }

    function _close() {
        if (ready && currentChatId.length > 0)
            _send("session.detach", { id: currentChatId }, null);
        _failPending("disconnected", "");
        _closeSocket();
        state = "idle";
        isLoading = false;
    }

    function _send(method, params, callback) {
        const id = _nextId++;
        if (callback)
            _callbacks[id] = callback;
        socket.write(JSON.stringify({ id: id, method: method, params: params || ({}) }) + "\n");
        socket.flush();
        return id;
    }

    function call(method, params, callback) {
        if (!ready) {
            if (callback)
                callback(null, { code: state, message: statusText });
            return 0;
        }
        return _send(method, params, callback);
    }

    function _failPending(code, message) {
        const pending = _callbacks;
        _callbacks = ({});
        for (const id in pending) {
            try {
                pending[id](null, { code: code, message: message });
            } catch (error) {
                // one broken consumer must not leave later requests pending
            }
        }
    }

    function _closeSocket() {
        _closingSocket = true;
        _helloDone = false;
        _socketWasConnected = false;
        socket.connected = false;
        Qt.callLater(() => root._closingSocket = false);
    }

    function _connectSocket() {
        state = "connecting";
        errorText = "";
        _helloDone = false;
        _socketWasConnected = false;
        _closingSocket = true;
        socket.connected = false;
        Qt.callLater(() => {
            root._closingSocket = false;
            if (root.state === "connecting" && root.wanted)
                socket.connected = true;
        });
    }

    function _tryEnsure() {
        if (!wanted || state === "off" || state === "not-installed" || ensureProc.running)
            return;
        if (_ensureTried) {
            state = "error";
            errorText = "Rashin could not reconnect. See " + logPath;
            return;
        }
        _ensureTried = true;
        state = "connecting";
        errorText = "";
        ensureProc.running = true;
    }

    function _connectionFailed() {
        if (_closingSocket || !wanted || state === "off" || state === "not-installed")
            return;
        const wasReady = _helloDone || state === "ready";
        _helloDone = false;
        _socketWasConnected = false;
        _failPending("disconnected", "Rashin disconnected. See " + logPath);
        if (wasReady)
            _ensureTried = false;
        isLoading = false;
        if (!ensureProc.running)
            _tryEnsure();
    }

    function _frame(line) {
        let frame;
        try {
            frame = JSON.parse(String(line));
        } catch (error) {
            return;
        }
        if (frame.event) {
            _event(String(frame.event), frame.data || ({}));
            return;
        }
        if (frame.id === undefined || frame.id === null)
            return;
        const callback = _callbacks[frame.id];
        if (!callback)
            return;
        delete _callbacks[frame.id];
        callback(frame.result || ({}), frame.error || null);
    }

    function _becameReady() {
        _ensureInit();
        fetchAvailableModels();
        fetchProviders();
        reloadHistory();
        // whatever the chat did while the sidebar was closed comes back
        if (currentChatId.length > 0)
            _attach(currentChatId, true, null);
    }

    Socket {
        id: socket
        path: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/rashin/rashin.sock"
        parser: SplitParser {
            onRead: line => root._frame(line)
        }
        onConnectionStateChanged: {
            if (!connected) {
                if (!root._closingSocket && (root._helloDone || root._socketWasConnected))
                    root._connectionFailed();
                return;
            }
            root._socketWasConnected = true;
            root._send("hello", { client: "bar", version: 1 }, (result, error) => {
                if (error) {
                    if (error.code === "disconnected")
                        return;
                    root.state = error.code === "disabled" ? "off" : "error";
                    root.errorText = String(error.message || "");
                    root._closeSocket();
                    return;
                }
                if (result.enabled === false) {
                    root.state = "off";
                    root._closeSocket();
                    return;
                }
                root._ensureTried = false;
                root._helloDone = true;
                root.state = "ready";
                root._becameReady();
            });
        }
        onError: root._connectionFailed()
    }

    // `rashin ensure` starts rashind when Rashin is on: exit 3 is off, 127 is no
    // rashin command. Runs only when the socket is not there while wanted.
    Process {
        id: ensureProc
        command: ["sh", "-c", "exec rashin ensure"]
        onExited: code => {
            if (!root.wanted) {
                root.state = "idle";
                return;
            }
            if (code === 0) {
                root._connectSocket();
            } else if (code === 3) {
                root.state = "off";
                root._closeSocket();
            } else if (code === 127) {
                root.state = "not-installed";
                root._closeSocket();
            } else {
                root.state = "error";
                root.errorText = "Rashin could not start. See " + root.logPath;
                root._closeSocket();
            }
        }
    }

    // ============================================
    // STATE
    // ============================================

    property bool isLoading: false
    property string lastError: ""

    // Current Chat
    property var currentChat: []
    property string currentChatId: ""

    // Chat History List (Rashin's Ask sessions made here)
    property var chatHistory: []

    // The chat as the events built it; currentChat is a published copy.
    property var _chat: []
    property int _lastSeq: 0
    property bool _replaying: false
    property int _attachSerial: 0
    property var _textIndex: ({})
    property var _toolIndex: ({})
    property var _permissionIndex: ({})

    // ============================================
    // TOOLS
    // ============================================

    function regenerateResponse(index) {
        _rerun(index, null);
    }

    // Rashin keeps the log, so an edit asks the question again from there.
    function updateMessage(index, newContent) {
        if (index < 0 || index >= currentChat.length || currentChat[index].role !== "user")
            return;
        _rerun(index, newContent);
    }

    // Fork the session just before the question at or above index, drop the
    // old one (upstream truncates the chat), and ask it again on the current
    // model.
    function _rerun(index, newText) {
        if (index < 0 || index >= currentChat.length || currentChatId.length === 0)
            return;
        let u = index;
        while (u >= 0 && currentChat[u].role !== "user")
            u--;
        if (u < 0)
            return;
        if (!ready) {
            pushSystemMessage(statusText);
            return;
        }
        const question = currentChat[u];
        const text = newText !== null ? newText : (question.content || "");
        const images = (question.attachments || []).map(a => ({ path: a.path, mime: a.mimeType || "" }));
        const old = currentChatId;
        isLoading = true;
        lastError = "";
        call("session.fork", { id: old, seq: Math.max(0, Number(question.seq || 1) - 1) }, (result, error) => {
            if (error) {
                root._fail(error.message);
                return;
            }
            const id = String(result.id || "");
            root.call("session.delete", { id: old }, () => root.reloadHistory());
            root._attach(id, false, () => {
                const model = root.currentModel ? root.currentModel.model : "";
                if (model.length === 0) {
                    root._prompt(id, text, images);
                    return;
                }
                root.call("session.set_model", { id: id, model: model }, () => root._prompt(id, text, images));
            });
        });
    }

    // ============================================
    // CHAT MANAGEMENT
    // ============================================

    function deleteChat(id) {
        if (id === currentChatId)
            createNewChat();

        call("session.delete", { id: id }, () => root.reloadHistory());
    }

    // ============================================
    // LOGIC
    // ============================================

    function setModel(modelName) {
        for (let i = 0; i < models.length; i++) {
            if (models[i].name === modelName) {
                currentModel = models[i];
                if (currentChatId.length > 0)
                    call("session.set_model", { id: currentChatId, model: currentModel.model }, null);
                return;
            }
        }
    }

    function processCommand(text) {
        let cmd = text.trim();
        if (!cmd.startsWith("/"))
            return false;

        let parts = cmd.split(" ");
        let command = parts[0].toLowerCase();
        let args = parts.slice(1).join(" ");

        switch (command) {
        case "/new":
            createNewChat();
            return true;
        case "/model":
            if (args) {
                let found = false;
                for (let i = 0; i < models.length; i++) {
                    if (models[i].name.toLowerCase().includes(args.toLowerCase()) || models[i].model.toLowerCase() === args.toLowerCase()) {
                        setModel(models[i].name);
                        found = true;
                        break;
                    }
                }
                if (!found) {
                    pushSystemMessage(I18n.t("ai.model_not_found").replace("%1", args));
                } else {
                    pushSystemMessage(I18n.t("ai.switched_to_model").replace("%1", currentModel.name));
                }
            } else {
                modelSelectionRequested();
            }
            return true;
        case "/help":
            pushSystemMessage(I18n.t("ai.help_message"));
            return true;
        // Ryoku: keys live in Rashin, so /key opens its settings.
        case "/key":
            openRashin();
            return true;
        // Ryoku: Rashin questions with their own answers are answered in its app.
        case "/open":
            openChatInRashin();
            return true;
        }

        return false;
    }

    function pushSystemMessage(text) {
        _push({
            role: "system",
            content: text
        });
        _publish();
    }

    // Function Call Handling: a Rashin permission request, or a command Ask
    // proposed for the user to run.
    function approveCommand(index) {
        let msg = currentChat[index];
        if (!msg || !msg.functionCall)
            return;
        _setDecision(index, true);
        if (msg.requestId) {
            call("session.permission", { id: currentChatId, request: msg.requestId, option: _option(msg, "allow") }, (result, error) => {
                if (error)
                    root.pushSystemMessage(String(error.message || ""));
            });
        } else if (msg.planCommand) {
            isLoading = true;
            call("session.prompt", { id: currentChatId, text: "", run: msg.functionCall.args.command }, (result, error) => {
                if (error)
                    root._fail(error.message);
            });
        }
    }

    function rejectCommand(index) {
        let msg = currentChat[index];
        if (!msg || !msg.functionCall)
            return;
        _setDecision(index, false);
        if (msg.requestId)
            call("session.permission", { id: currentChatId, request: msg.requestId, option: _option(msg, "reject") }, null);
    }

    function _option(msg, kind) {
        const options = msg.options || [];
        for (let i = 0; i < options.length; i++) {
            if (options[i].kind === kind + "_once")
                return options[i].id;
        }
        for (let i = 0; i < options.length; i++) {
            if (String(options[i].kind || "").startsWith(kind))
                return options[i].id;
        }
        return options.length > 0 ? options[kind === "allow" ? 0 : options.length - 1].id : "";
    }

    function _setDecision(index, approved) {
        const msg = _chat[index];
        if (!msg)
            return;
        msg.functionPending = false;
        msg.functionApproved = approved;
        _publish();
    }

    function sendMessage(text, attachments) {
        if (text.trim() === "" && (!attachments || attachments.length === 0))
            return;
        if (processCommand(text))
            return;
        if (!ready) {
            pushSystemMessage(statusText);
            return;
        }
        isLoading = true;
        lastError = "";
        const images = (attachments || []).map(a => ({ path: a.path, mime: a.mimeType || "" }));
        if (currentChatId.length > 0) {
            _prompt(currentChatId, text, images);
            return;
        }
        call("session.new", {
            kind: "ask",
            origin: "bar",
            mode: "ask",
            model: currentModel ? currentModel.model : ""
        }, (result, error) => {
            if (error) {
                root._fail(error.message);
                return;
            }
            const id = String(result.id || "");
            root._attach(id, false, () => root._prompt(id, text, images));
        });
    }

    function _prompt(id, text, images) {
        isLoading = true;
        call("session.prompt", { id: id, text: text, images: images }, (result, error) => {
            if (error)
                root._fail(error.message);
        });
    }

    function _fail(message) {
        isLoading = false;
        lastError = String(message || "");
        _push({
            role: "assistant",
            content: "Error: " + lastError,
            model: _modelLabel("")
        });
        _publish();
    }

    // ============================================
    // SESSION EVENTS -> CHAT
    // ============================================

    function _resetChat() {
        _chat = [];
        _lastSeq = 0;
        _textIndex = ({});
        _toolIndex = ({});
        _permissionIndex = ({});
    }

    function _publish() {
        currentChat = _chat.slice();
    }

    function _push(msg) {
        _chat.push(msg);
        return _chat.length - 1;
    }

    // Attach to a session and replay its log; reattaching keeps what is shown
    // and asks only for what came after it.
    function _attach(id, keep, callback) {
        if (currentChatId.length > 0 && currentChatId !== id)
            call("session.detach", { id: currentChatId }, null);
        const serial = ++_attachSerial;
        if (!keep || currentChatId !== id) {
            _resetChat();
            currentChatId = id;
            _publish();
            chatModelChanged();
        }
        _replaying = true;
        _attachPage(id, _lastSeq, serial, callback);
    }

    function _attachPage(id, since, serial, callback) {
        call("session.attach", { id: id, since: since, limit: 0 }, (result, error) => {
            if (serial !== root._attachSerial)
                return;
            if (error) {
                root._replaying = false;
                root._fail(error.message);
                return;
            }
            const events = result.events || [];
            for (let i = 0; i < events.length; i++)
                root._apply(events[i]);
            if (result.more === true && root._lastSeq > since) {
                root._attachPage(id, root._lastSeq, serial, callback);
                return;
            }
            root._replaying = false;
            const info = result.info || ({});
            root.isLoading = info.state === "working" || info.state === "waiting";
            root._publish();
            if (callback)
                callback();
        });
    }

    function _event(name, data) {
        if (name !== "session.event" || String(data.session || "") !== currentChatId)
            return;
        _apply(data);
        _publish();
    }

    function _modelLabel(id) {
        const wanted = id || (currentModel ? currentModel.model : "");
        for (let i = 0; i < models.length; i++) {
            if (models[i].model === wanted)
                return models[i].name;
        }
        return wanted || (currentModel ? currentModel.name : "Rashin");
    }

    function _attachmentsOf(images) {
        return (images || []).map(img => ({
            type: "image",
            mimeType: img.mime || "",
            path: img.path,
            name: String(img.path || "").split("/").pop()
        }));
    }

    function _apply(ev) {
        const seq = Number(ev.seq || 0);
        if (seq > 0 && seq <= _lastSeq)
            return;
        if (seq > 0)
            _lastSeq = seq;
        const d = ev.data || ({});
        switch (ev.kind) {
        case "user":
            _push({
                role: "user",
                content: d.run ? "$ " + d.run : (d.text || ""),
                attachments: _attachmentsOf(d.images),
                seq: seq
            });
            break;
        case "text": {
            const key = String(d.message || "");
            let at = _textIndex[key];
            if (at === undefined) {
                at = _push({ role: "assistant", content: "", model: _modelLabel("") });
                _textIndex[key] = at;
            }
            _chat[at].content += String(d.delta || "");
            break;
        }
        case "tool": {
            if (d.parent)
                break;
            const key = String(d.call || "");
            let at = _toolIndex[key];
            if (at === undefined) {
                at = _push({ role: "function", name: "", content: "", tool: ({}) });
                _toolIndex[key] = at;
            }
            const msg = _chat[at];
            const tool = Object.assign({}, msg.tool);
            for (const field of ["title", "kind", "status", "input", "output"]) {
                if (d[field] !== undefined && d[field] !== "")
                    tool[field] = d[field];
            }
            msg.tool = tool;
            msg.name = tool.title || tool.kind || "tool";
            msg.content = _toolText(tool);
            break;
        }
        case "terminal": {
            const key = "terminal:" + String(d.terminal || "");
            let at = _toolIndex[key];
            if (at === undefined) {
                at = _push({ role: "function", name: "terminal", content: "", tool: { title: d.command ? "$ " + d.command : "", output: "" } });
                _toolIndex[key] = at;
            }
            const msg = _chat[at];
            const tool = Object.assign({}, msg.tool);
            if (d.command)
                tool.title = "$ " + d.command;
            tool.output = String(tool.output || "") + String(d.delta || "");
            if (d.done)
                tool.status = d.exit === 0 || d.exit === undefined ? "done" : "failed";
            msg.tool = tool;
            msg.content = _toolText(tool);
            break;
        }
        case "permission": {
            const options = d.options || [];
            const answerable = options.some(o => String(o.kind || "").startsWith("allow")) && options.some(o => String(o.kind || "").startsWith("reject"));
            if (!answerable) {
                _push({ role: "system", content: (d.title || "") + "\n\nAnswer this in Rashin: type /open." });
                break;
            }
            _permissionIndex[String(d.request || "")] = _push({
                role: "assistant",
                content: d.title || "",
                model: _modelLabel(""),
                functionCall: { name: d.kind || "tool", args: { command: d.input || d.title || "" } },
                functionPending: true,
                requestId: d.request,
                options: options
            });
            break;
        }
        case "permission_resolved": {
            const at = _permissionIndex[String(d.request || "")];
            if (at === undefined)
                break;
            const msg = _chat[at];
            let approved = false;
            if (d.outcome === "selected") {
                const chosen = (msg.options || []).find(o => o.id === d.option);
                approved = !!chosen && String(chosen.kind || "").startsWith("allow");
            }
            msg.functionPending = false;
            msg.functionApproved = approved;
            break;
        }
        case "answer": {
            if (d.via) {
                for (let i = _chat.length - 1; i >= 0; i--) {
                    if (_chat[i].role === "user")
                        break;
                    if (_chat[i].role === "assistant" && !_chat[i].functionCall)
                        _chat[i].model = _modelLabel(d.via);
                }
            }
            const plan = d.plan;
            if (!plan || !plan.commands)
                break;
            for (let i = 0; i < plan.commands.length; i++) {
                const c = plan.commands[i];
                _push({
                    role: "assistant",
                    content: c.terminal ? (c.why || "") + "\n\nRun this in a terminal: it asks for a password, or what it prints must not reach the model." : (c.why || plan.summary || ""),
                    model: _modelLabel(d.via || ""),
                    functionCall: { name: "run_shell_command", args: { command: c.command } },
                    functionPending: !c.terminal,
                    planCommand: !c.terminal
                });
            }
            break;
        }
        case "turn_start":
            isLoading = true;
            break;
        case "turn_end":
            isLoading = false;
            if (!_replaying)
                reloadHistory();
            break;
        case "error":
            lastError = String(d.message || "");
            _push({ role: "assistant", content: "Error: " + lastError, model: _modelLabel("") });
            break;
        case "notice":
            if (d.text)
                _push({ role: "system", content: d.text });
            break;
        case "title":
            _retitle(currentChatId, d.title || "");
            break;
        }
    }

    function _toolText(tool) {
        let text = "**" + (tool.title || tool.kind || "tool") + "**";
        if (tool.status === "failed")
            text += " (failed)";
        const output = String(tool.output || "").trim();
        if (output.length > 0) {
            const shown = output.length > 4000 ? output.substring(output.length - 4000) : output;
            text += "\n```text\n" + shown + "\n```";
        } else if (tool.status === "done") {
            text += "\n" + I18n.t("ai.cmd_no_output");
        }
        return text;
    }

    function _retitle(id, title) {
        if (!title)
            return;
        chatHistory = chatHistory.map(h => h.id === id ? Object.assign({}, h, { title: title }) : h);
        historyModelChanged();
    }

    // ============================================
    // CHAT STORAGE (Rashin's sessions)
    // ============================================

    function createNewChat() {
        if (ready && currentChatId.length > 0)
            call("session.detach", { id: currentChatId }, null);
        _attachSerial++;
        _resetChat();
        currentChatId = "";
        isLoading = false;
        _publish();
        chatModelChanged();
    }

    function reloadHistory() {
        call("session.list", { kind: "ask", limit: 100 }, (result, error) => {
            if (error)
                return;
            const sessions = (result.sessions || []).filter(s => s.origin === "bar" && !s.temporary && !s.archived);
            root.chatHistory = sessions.map(s => ({
                id: s.id,
                title: s.title || s.preview || "",
                time: Date.parse(s.lastMessageAt || s.updated || s.created) || 0
            }));
            root.historyModelChanged();
        });
    }

    function loadChat(id) {
        if (!ready) {
            pushSystemMessage(statusText);
            return;
        }
        _attach(id, false, null);
    }

    // ============================================
    // MODELS (models.list)
    // ============================================

    property bool fetchingModels: false

    function fetchAvailableModels(fresh) {
        if (fetchingModels)
            return;
        fetchingModels = true;
        call("models.list", fresh ? { fresh: true } : ({}), (result, error) => {
            root.fetchingModels = false;
            if (error)
                return;
            let list = [];
            const routes = result.routes || [];
            for (let i = 0; i < routes.length; i++) {
                const m = aiModelFactory.createObject(root, {
                    name: routes[i].name || routes[i].id,
                    icon: "sparkles",
                    description: routes[i].description || "",
                    endpoint: "rashin",
                    model: routes[i].id,
                    provider: "rashin",
                    api_format: "rashin"
                });
                if (m)
                    list.push(m);
            }
            const found = result.models || [];
            for (let i = 0; i < found.length; i++) {
                const info = found[i];
                // a Ryoku Account's models are the Rashin app's alone
                if (!info.available || String(info.id || "").toLowerCase().startsWith("ember/"))
                    continue;
                const m = aiModelFactory.createObject(root, {
                    name: info.name || info.id,
                    // providers' brand logos are not shipped; the picker shows its font icon
                    icon: "",
                    description: info.tier || "",
                    endpoint: "rashin",
                    model: info.id,
                    provider: info.provider || "",
                    api_format: info.provider || ""
                });
                if (m)
                    list.push(m);
            }
            // keep the pick (or the saved one) across a refresh; the old
            // objects go only once nothing binds to them
            const wantedId = root.currentModel ? root.currentModel.model : root.savedModelId;
            let next = list.find(m => m.model === wantedId) || null;
            if (!next && wantedId)
                next = list.find(m => m.model.endsWith("/" + wantedId)) || null;
            if (!next && list.length > 0)
                next = list[0];
            const old = root.models;
            root.models = list;
            root.currentModel = next;
            if (next)
                root.isRestored = true;
            for (let i = 0; i < old.length; i++)
                old[i].destroy();
        });
    }

    // ============================================
    // PROVIDERS (the AI panel's key rows)
    // ============================================

    property var providers: ({})

    function fetchProviders() {
        call("providers.list", {}, (result, error) => {
            if (error)
                return;
            let map = {};
            const list = result.providers || [];
            for (let i = 0; i < list.length; i++)
                map[list[i].id] = list[i];
            root.providers = map;
        });
    }

    function providerKnown(id) {
        return providers[id] !== undefined;
    }

    // a local server needs no key: being on is what configures it
    function hasKey(id) {
        const info = providers[id];
        if (!info)
            return false;
        if (info.local || info.keyless)
            return info.enabled === true;
        return (info.keys || []).length > 0;
    }

    function setKey(id, key) {
        call("providers.add_key", { provider: id, key: key }, (result, error) => {
            if (error) {
                console.warn("Ai: could not store the key:", error.message);
                return;
            }
            root.fetchProviders();
            root.fetchAvailableModels();
        });
    }

    function deleteKey(id) {
        const keys = (providers[id] && providers[id].keys) || [];
        let left = keys.length;
        for (let i = 0; i < keys.length; i++) {
            call("providers.remove_key", { provider: id, key: keys[i].id }, () => {
                if (--left === 0) {
                    root.fetchProviders();
                    root.fetchAvailableModels();
                }
            });
        }
    }

    function enableProvider(id, enabled) {
        call("providers.enable", { provider: id, enabled: enabled }, (result, error) => {
            if (error) {
                console.warn("Ai: could not switch the provider:", error.message);
                return;
            }
            root.fetchProviders();
            root.fetchAvailableModels();
        });
    }

    // Signals
    signal chatModelChanged
    signal historyModelChanged
    signal modelSelectionRequested

    Component {
        id: aiModelFactory
        AiModel {}
    }
}
