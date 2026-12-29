pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.ansi.style

// A talk with the model the shell is connected to, written as a session: what was asked behind a prompt, what came back
// under it.
Pane {
    id: root
    readonly property int policy: Config.options?.policies?.ai ?? 0
    readonly property var model: Ai.models[Ai.currentModelId] ?? null
    readonly property var turns: Array.from(Ai.messageIDs ?? []).filter(id => Ai.messageByID[id]?.visibleToUser ?? false)
    // What the list shows instead of the talk: "model", "chat", or "key" while one is being written.
    property string asking: ""
    readonly property var choices: root.asking === "model"
        ? Array.from(Ai.modelList ?? []).map(id => ({ id, words: Ai.models[id]?.name ?? id, ready: Ai.modelCanRun(Ai.models[id]) })).sort((a, b) => (b.ready ? 1 : 0) - (a.ready ? 1 : 0))
        : root.asking === "chat" ? Array.from(Ai.savedChats ?? []).map(path => { const name = String(path).split("/").pop().replace(/\.json$/, ""); return { id: name, words: name, ready: true } }).reverse() : []
    readonly property var found: line.text.trim().length === 0 ? root.choices : root.choices.filter(item => item.words.toLowerCase().includes(line.text.trim().toLowerCase()))
    status: root.policy > 0 ? String(root.model?.name ?? "") : ""
    rawStatus: true
    hints: root.policy === 0 ? "" : root.asking.length > 0 ? "esc " + Translation.tr("Back")
        : (Ai.busy ? "^s " + Translation.tr("Stop") : "^n " + Translation.tr("New chat")) + "  ^o " + Translation.tr("Model") + "  ^l " + Translation.tr("Chats") + "  ^k " + Translation.tr("API key")
    drawing: "robot"
    empty: root.policy === 0 ? Translation.tr("The assistant is off") : ""
    cure: Translation.tr("Turn on")
    onCured: Config.setNestedValue("policies.ai", 1)
    onPolicyChanged: root.wake()
    Component.onCompleted: root.wake()
    function wake(): void { if (root.policy > 0) Ai.ensureInitialized() }
    onActiveChanged: if (root.active && root.policy > 0) line.input.forceActiveFocus()

    function ask(what: string): void { root.asking = root.asking === what ? "" : what; line.clear(); list.begin(); line.input.forceActiveFocus() }
    function send(): void {
        const text = line.text.trim()
        if (root.asking === "key") { Ai.setApiKey(text); root.ask(""); return }
        if (root.asking.length > 0) { root.choose(root.found[list.currentIndex]); return }
        if (text.length === 0 || Ai.busy) return
        if (Ai.sendUserMessage(text)) line.clear()
        talk.follow = true
        talk.settle()
    }
    function choose(item: var): void {
        if (!item) return
        const what = root.asking
        root.ask("")
        if (what === "chat") { Ai.loadChat(item.id); return }
        // One with no key asks for it: the line below is where it goes.
        if (!item.ready) { Ai.currentModelId = item.id; root.ask("key") }
        else Ai.setModel(item.id, false)
    }
    function key(event: var): bool {
        if (root.policy === 0) return false
        if (event.modifiers & Qt.ControlModifier) {
            switch (event.key) {
            case Qt.Key_N: Ai.newChat(); return true
            case Qt.Key_S: Ai.stopRequest(); return true
            case Qt.Key_O: root.ask("model"); return true
            case Qt.Key_L: root.ask("chat"); return true
            case Qt.Key_K: root.ask("key"); return true
            }
            return false
        }
        if (event.key === Qt.Key_Escape && root.asking.length > 0) { root.ask(""); return true }
        if (root.asking.length > 0 && [Qt.Key_Down, Qt.Key_Up, Qt.Key_PageDown, Qt.Key_PageUp].includes(event.key)) return list.key(event)
        if (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown) { talk.turn(event.key === Qt.Key_PageUp ? -1 : 1); return true }
        if (event.text.length > 0 && event.text >= " ") { line.input.forceActiveFocus(); line.input.insert(line.input.length, event.text); return true }
        return false
    }

    // What came back, as a terminal can show it: weight and colour, never another size.
    function written(text: string): string {
        const paint = (words, tone) => '<font color="' + tone + '">' + words + "</font>"
        let code = false
        return String(text ?? "").replace(/<think>[\s\S]*?(<\/think>|$)/g, "").trim().split("\n").map(raw => {
            if (/^\s*```/.test(raw)) { code = !code; return null }
            const safe = raw.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
            const kept = safe.replace(/^ +/, room => "&nbsp;".repeat(room.length)).replace(/ {2,}/g, room => "&nbsp;".repeat(room.length))
            if (code) return paint("│&nbsp;", Tui.line) + paint(kept.length > 0 ? kept : "&nbsp;", Tui.cyan)
            if (/^#{1,6}\s/.test(safe)) return "<b>" + paint(safe.replace(/^#+\s*/, "").replace(/\*\*/g, ""), Tui.accent) + "</b>"
            return kept.replace(/^((?:&nbsp;)*)[-*]\s/, "$1· ").replace(/\*\*([^*]+)\*\*/g, "<b>$1</b>").replace(/(^|[\s(])\*([^*\s][^*]*)\*/g, "$1<i>$2</i>").replace(/`([^`]+)`/g, (all, words) => paint(words, Tui.cyan))
        }).filter(part => part !== null).join("<br>")
    }

    ListView {
        id: talk
        property bool follow: true
        visible: root.policy > 0 && !list.visible
        width: parent.width
        height: Math.min(contentHeight, parent.height - Tui.ch * 2)
        y: parent.height - Tui.ch * 2 - height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        spacing: Tui.ch
        model: root.turns
        function settle(): void { if (talk.follow) talk.positionViewAtEnd() }
        function turn(way: int): void { talk.contentY = Math.max(talk.originY, Math.min(talk.originY + Math.max(0, talk.contentHeight - talk.height), talk.contentY + way * (talk.height - Tui.ch * 2))); talk.follow = talk.atYEnd }
        onMovementEnded: talk.follow = talk.atYEnd
        onContentHeightChanged: Qt.callLater(talk.settle)
        delegate: Column {
            id: turn
            required property var modelData
            readonly property var message: Ai.messageByID[turn.modelData] ?? null
            readonly property bool mine: turn.message?.role === "user"
            readonly property bool aside: turn.message?.role === Ai.interfaceRole
            readonly property bool waits: !turn.mine && !turn.aside && !(turn.message?.done ?? true)
            readonly property string words: String(turn.message?.content ?? "")
            width: talk.width - Tui.cw
            Row {
                visible: turn.mine
                TText { say: "> "; color: Tui.accent; font.bold: true }
                TText { width: turn.width - Tui.cw * 2; say: turn.words; wrapMode: Text.Wrap; font.bold: true }
            }
            TText {
                visible: !turn.mine
                width: parent.width
                textFormat: Text.StyledText
                text: root.written(turn.words)
                wrapMode: Text.Wrap
                color: turn.message?.requestFailed ? Tui.red : turn.aside ? Tui.dim : Tui.fg
            }
            TCursor { visible: turn.waits; running: turn.waits && root.live }
            // It wants to do something: that is the person's to say.
            Row {
                visible: turn.message?.functionPending ?? false
                TText { width: Math.min(implicitWidth, turn.width - allow.width - deny.width - Tui.cw); say: "$ " + String(turn.message?.functionCall?.args?.command ?? turn.message?.functionCall?.args?.action_id ?? turn.message?.functionCall?.args?.key ?? turn.message?.functionName ?? "") + " "; color: Tui.yellow }
                TButton { id: allow; label: Translation.tr("Allow"); onClicked: Ai.approveCommand(turn.message) }
                TButton { id: deny; label: Translation.tr("Reject"); danger: true; onClicked: Ai.rejectCommand(turn.message) }
            }
        }
    }
    TEmpty {
        anchors.centerIn: parent
        visible: talk.visible && root.turns.length === 0 && !Ai.currentModelReady
        cols: root.cols
        rows: root.rows - 4
        say: Translation.tr("No model is connected yet: ^o picks one, ^k takes its key")
        drawing: "robot"
    }
    // Nothing said yet: what was copied last is usually what the question is about.
    Column {
        id: start
        readonly property string copied: root.live ? String(Quickshell.clipboardText ?? "").trim() : ""
        visible: talk.visible && !root.desk && root.turns.length === 0 && Ai.currentModelReady && start.copied.length > 0
        y: parent.height - Tui.ch * 3 - height
        width: parent.width
        spacing: 0
        function about(words: string): void { if (Ai.sendUserMessage(words + "\n\n" + start.copied.slice(0, 8000))) talk.follow = true }
        TText { label: true; say: Translation.tr("About what you copied"); color: Tui.dim }
        TText { width: parent.width; say: "│ " + start.copied.replace(/\s+/g, " ").slice(0, 200); color: Tui.soft }
        Row {
            TButton { label: Translation.tr("Explain it"); onClicked: start.about(Translation.tr("Explain this:")) }
            TButton { label: Translation.tr("Translate it"); onClicked: start.about(Translation.tr("Translate this to %1:").arg(Translation.locale.nativeLanguageName)) }
            TButton { label: Translation.tr("Correct it"); onClicked: start.about(Translation.tr("Correct the writing of this, and give me only the result:")) }
        }
    }
    TList {
        id: list
        visible: root.policy > 0 && (root.asking === "model" || root.asking === "chat")
        width: parent.width
        height: parent.height - Tui.ch * 2
        active: root.active
        total: root.found.length
        onUsed: index => root.choose(root.found[index])
        delegate: TRow {
            readonly property var item: root.found[index] ?? null
            words: item?.words ?? ""
            strong: root.asking === "model" && item?.id === Ai.currentModelId
            tone: item?.ready ? Tui.fg : Tui.dim
            end: item && !item.ready ? Tui.say(Translation.tr("Needs a key")) : ""
        }
    }
    TEmpty { anchors.centerIn: list; visible: list.visible && root.found.length === 0; cols: root.cols; rows: Tui.rows(list.height); say: root.asking === "chat" ? Translation.tr("No saved chats") : Translation.tr("Nothing like that"); drawing: "ghost" }
    TField {
        id: line
        visible: root.policy > 0 && !root.desk
        anchors.bottom: parent.bottom
        width: parent.width
        secret: root.asking === "key"
        prompt: root.asking === "key" ? Tui.say(Translation.tr("API key")) + ": " : root.asking.length > 0 ? "/ " : "> "
        placeholder: root.asking === "key" ? String(root.model?.name ?? "") : root.asking.length > 0 ? Translation.tr("Search") : Ai.busy ? Translation.tr("Writing…") : Translation.tr("Ask something")
        onEntered: root.send()
        onEdited: if (root.asking.length > 0) list.begin()
        onStepped: by => { if (root.asking.length > 0) list.step(by) }
        input.Keys.onPressed: event => {
            if (event.modifiers & Qt.ControlModifier || [Qt.Key_PageDown, Qt.Key_PageUp].includes(event.key) || event.key === Qt.Key_Escape && root.asking.length > 0) event.accepted = root.key(event)
        }
    }
}
