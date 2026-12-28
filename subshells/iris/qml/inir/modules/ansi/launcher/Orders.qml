pragma Singleton

import QtQuick
import Quickshell
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.ansi.state

// Orders written in the command line: a word, then what it needs. `timer 10m`, `todo buy milk`, `volume 40`. The word is
// taken in English or in the person's language, whole or from its first letters.
Singleton {
    id: root
    readonly property var light: Brightness.getMonitorForScreen(GlobalStates.focusedScreen ?? Quickshell.screens[0]) ?? null
    readonly property var orders: [
        { word: "timer", local: Translation.tr("Timer"), sample: "10m", read: text => {
            const seconds = root.seconds(text)
            return seconds > 0 ? { name: root.clock(seconds), run: () => { TimerService.resetCountdown(); TimerService.setCountdownDuration(seconds); TimerService.toggleCountdown(); AnsiState.told(Translation.tr("Timer"), root.clock(seconds)) } } : null
        } },
        { word: "todo", local: Translation.tr("Tasks"), sample: Translation.tr("buy milk"), read: text => ({ name: text, run: () => { Todo.addTask(text); AnsiState.told(Translation.tr("Tasks"), text) } }) },
        { word: "volume", local: Translation.tr("Volume"), sample: "40", read: text => root.share(text, value => Audio.setSinkVolume(value)) },
        { word: "brightness", local: Translation.tr("Brightness"), sample: "60", read: text => root.light ? root.share(text, value => root.light.setBrightness(Math.max(0.01, value))) : null },
        { word: "ask", local: Translation.tr("Ask"), sample: Translation.tr("a question"), read: text => ({ name: text, run: () => { Ai.ensureInitialized(); Ai.sendUserMessage(text); Qt.callLater(() => AnsiState.open("assistant")) } }) }
    ]
    function share(text: string, use: var): var {
        const found = /^(\d{1,3})\s*%?$/.exec(text)
        return found ? { name: Math.min(100, Number(found[1])) + "%", run: () => use(Math.min(100, Number(found[1])) / 100) } : null
    }
    // 90s, 10m, 1h30, 1h 5m, or minutes alone.
    function seconds(text: string): int {
        const plain = /^(\d{1,4})$/.exec(text)
        if (plain) return Math.min(86400, Number(plain[1]) * 60)
        const found = /^(?:(\d{1,2})\s*h)?\s*(?:(\d{1,4})\s*(?:m(?:in)?)?)?\s*(?:(\d{1,4})\s*s)?$/i.exec(text)
        return found ? Math.min(86400, Number(found[1] ?? 0) * 3600 + Number(found[2] ?? 0) * 60 + Number(found[3] ?? 0)) : 0
    }
    function clock(seconds: int): string {
        const h = Math.floor(seconds / 3600)
        return (h > 0 ? h + ":" : "") + String(Math.floor(seconds % 3600 / 60)).padStart(2, "0") + ":" + String(seconds % 60).padStart(2, "0")
    }
    // The orders a line gives or is about to: { name, type, run }, or { name, type, fill } for a word still without its rest.
    function read(line: string): var {
        const cut = line.indexOf(" ")
        const word = (cut < 0 ? line : line.slice(0, cut)).toLowerCase()
        const rest = cut < 0 ? "" : line.slice(cut + 1).trim()
        if (word.length < 2) return []
        return root.orders.filter(order => (order.word !== "ask" || (Config.options?.policies?.ai ?? 0) > 0) && (rest.length > 0 ? order.word === word || order.local.toLowerCase() === word : order.word.startsWith(word) || order.local.toLowerCase().startsWith(word))).map(order => {
            if (rest.length === 0) return { name: (order.local.toLowerCase().startsWith(word) ? order.local.toLowerCase() : order.word) + " " + order.sample, type: Translation.tr("Action"), fill: (order.local.toLowerCase().startsWith(word) ? order.local.toLowerCase() : order.word) + " " }
            const given = order.read(rest)
            return given ? { name: given.name, type: order.local, run: given.run } : null
        }).filter(order => order)
    }
}
