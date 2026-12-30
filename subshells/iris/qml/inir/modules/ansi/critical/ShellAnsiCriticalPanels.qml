pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir
import inir.modules.common
import inir.modules.shared.background
import inir.modules.ansi.bar
import inir.modules.ansi.modules
import inir.modules.ansi.stage
import inir.modules.ansi.state

// ANSi's first frame: the status lines, the desktop, and the stage its surfaces open on.
Item {
    id: root

    AnsiVerbs {}

    /// ANSi's surfaces: `board`, `launcher`, `leader` (a letter for everything), `power`, and every module by its name (`clock`, `calendar`, `agenda`, `day`, `weather`, `media`, `visualizer`, `lyrics`, `audio`, `system`, `processes`, `network`, `bluetooth`, `vpn`, `battery`, `controls`, `notices`, `workspaces`, `clipboard`, `wallpapers`, `todo`, `notes`, `timer`, `news`, `world`, `screentime`, `fetch`, `sky`, `keys`, `journal`, `scene`, `assistant`, `characters`, `calculator`, `packages`, `disks`, `year`, `elements`, `version`, `snake`, and your commands as `cmd:ID`).
    ///
    /// ```kdl
    /// Mod+D { spawn "inir" "ansi" "toggle" "board"; }
    /// ```
    IpcHandler {
        target: "ansi"
        /// Open or close the board, the launcher, the keys, the power menu or one module by name
        function toggle(name: string): void { AnsiState.toggle(name) }
        /// Close whatever is open
        function close(): void { AnsiState.close() }
        /// Go to a page of the board by its number, and open it
        function page(number: int): void { AnsiState.setPage(number - 1); if (AnsiState.view !== "board") AnsiState.open("board") }
        /// Open the board ready to be arranged
        function arrange(): void { AnsiState.arrange() }
        /// Everything the other calls take, as JSON: `open` (what `toggle` opens), `pages`, `looks`, `settings`, and the look worn
        function list(): string {
            return JSON.stringify({ open: ["board", "launcher", "leader", "power"].concat(ModuleList.all.map(item => item.id)), pages: AnsiState.pages.length,
                looks: AnsiState.presets.map(item => item.id), settings: GlobalStates.settingsPageKeys, look: AnsiState.preset })
        }
        /// Wear a preset (`box`, `monitor`, `commander`, `teletype`, `tube`, `prompt`, `board`, `rain`, `blueprint`, `quiet`, `editor`, `print`, `darkroom`, `arcade`)
        function preset(id: string): string { return AnsiState.wearPreset(id) ? "ok" : "unknown preset: " + id }
    }

    LazyLoader { active: Config.ready; component: AnsiBar {} }
    LazyLoader { active: Config.ready; component: AnsiStage {} }
    LazyLoader { active: Config.ready && (Config.options?.enabledPanels ?? []).includes("aBackground"); component: Background { family: "ansi" } }
}
