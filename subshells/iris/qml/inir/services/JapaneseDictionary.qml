pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common

// The Japanese lookup's dictionaries and study decks (Settings › Capture › Japanese lookup). Everything stays in the
// person's own folders: the item's scripts download Jitendex into its dictionary index under XDG_DATA_HOME and a
// study deck into ~/Downloads, then hand the deck to its default app. Nothing runs until a row asks, and the index
// is read once when this loads and again after each change.
Singleton {
    id: root

    readonly property string backend: Directories.payloadPath("scripts/japanese-dictionary.py")
    readonly property string installer: Directories.payloadPath("scripts/install-japanese-dictionary.sh")
    readonly property string decks: Directories.payloadPath("scripts/study-decks.py")
    property int dictionaryCount: 0
    property var dictionaries: []
    readonly property bool jitendexInstalled: root.dictionaries.some(d => String(d.title ?? "").toLowerCase().includes("jitendex"))
    property string status: ""
    property string studyDeckStatus: ""
    readonly property bool deckBusy: deckProc.running
    readonly property bool busy: importProc.running || installProc.running || listProc.running || deckProc.running

    function refresh(): void {
        if (listProc.running) return
        listProc.command = ["python3", root.backend, "list"]
        listProc.running = true
    }
    function installRecommended(): void {
        if (installProc.running) return
        root.status = root.jitendexInstalled ? Translation.tr("Updating Jitendex…") : Translation.tr("Downloading Jitendex…")
        installProc.command = [root.installer]
        installProc.running = true
    }
    function importArchive(path: string): void {
        const clean = String(path ?? "").trim()
        if (!clean || importProc.running) return
        root.status = Translation.tr("Importing Japanese dictionary…")
        importProc.command = ["python3", root.backend, "import", clean]
        importProc.running = true
    }
    function downloadStudyDeck(deckId: string): void {
        if (deckProc.running) return
        root.studyDeckStatus = Translation.tr("Downloading study deck…")
        deckProc.command = ["python3", root.decks, "download", String(deckId)]
        deckProc.running = true
    }
    function _tell(ok: bool): void {
        Quickshell.execDetached(["notify-send", ok ? "Japanese dictionary" : "Japanese dictionary error", root.status, "-a", "Shima"])
    }

    Component.onCompleted: root.refresh()

    Process {
        id: listProc
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.dictionaries = JSON.parse(text || "{}").dictionaries ?? []
                } catch (e) {
                    root.dictionaries = []
                }
                root.dictionaryCount = root.dictionaries.length
            }
        }
    }
    Process {
        id: installProc
        stdout: StdioCollector {
            id: installOut
            onStreamFinished: {
                try {
                    const data = JSON.parse(installOut.text || "{}")
                    root.status = data.ok ? Translation.tr("Jitendex is ready") : (data.error ?? Translation.tr("Jitendex installation failed"))
                } catch (e) { root.status = Translation.tr("Jitendex installation failed") }
            }
        }
        onExited: code => {
            root.refresh()
            root._tell(code === 0)
        }
    }
    Process {
        id: importProc
        stdout: StdioCollector {
            id: importOut
            onStreamFinished: {
                try {
                    const data = JSON.parse(importOut.text || "{}")
                    root.status = data.ok ? Translation.tr("Dictionary imported") : (data.error ?? Translation.tr("Dictionary import failed"))
                } catch (e) { root.status = Translation.tr("Dictionary import failed") }
            }
        }
        onExited: code => {
            root.refresh()
            root._tell(code === 0)
        }
    }
    Process {
        id: deckProc
        stdout: StdioCollector {
            id: deckOut
            onStreamFinished: {
                try {
                    const data = JSON.parse(deckOut.text || "{}")
                    root.studyDeckStatus = data.ok
                        ? Translation.tr("Deck downloaded; opening with the default app")
                        : (data.error ?? Translation.tr("Deck download failed"))
                    if (!data.ok && data.sourceUrl)
                        Qt.openUrlExternally(data.sourceUrl)
                } catch (e) {
                    root.studyDeckStatus = Translation.tr("Deck download failed")
                }
            }
        }
    }
}
