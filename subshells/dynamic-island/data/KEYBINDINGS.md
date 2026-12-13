# Keybindings

Ryoku owns the global defaults. This package never installs an upstream compositor keymap.
Ported commands are available actions; custom chords must be added through Ryoku Settings > Windows > Keyboard shortcuts.
Unported definitions below are audit findings, not working shortcut claims.

| Chord | Command | Disposition | Reason |
| --- | --- | --- | --- |
| SUPER+W | ryogami wallpaper ui | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+V | ryoku-shell clipboard | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+ESCAPE | ryoku-shell quicksettings | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+COMMA | ryoku-shell hub open | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+PERIOD | ryoku-shell subshell-settings | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| dynamic / unnamed | qs -c shell ipc call island toggle | ported | IPC target &#x27;island&#x27; (toggle, open, close, settings, center, tray, trayMenu, brightness, osd, dnd, timer, launcher, playPause, pause, next, previous), live while the Dynamic Island bar is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| CTRL+W | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call island launcher | ported | Wrapper for the island&#x27;s named global shortcuts islandLauncher, islandToggle, islandCenter, islandTray and islandSettings (Hub.qml), registered through Ryoku&#x27;s CustomShortcut with no default chord while the bar is loaded. Each has an IPC equivalent on target &#x27;island&#x27; (launcher, toggle, center, tray, settings). Add a chord for them in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |

## Upstream definitions

### qml/Island.qml


### qml/components/launcher/dynamic-island/Content.qml


### qml/Hub.qml

- L1092 `sourceComponent: IpcHandler {`; keys: dynamic (9b5f947e5044cffe)

### qml/SettingsWindow.qml

- L31 `Shortcut { sequences: [&quot;Ctrl+W&quot;, &quot;Escape&quot;]; onActivated: Hub.settingsOpen = false }`; keys: CTRL+W / ESCAPE (d46d7a9756fa4b40)
- L32 `Shortcut { sequence: &quot;Ctrl+Tab&quot;; onActivated: win.page = (win.page + 1) % win.pages.length }`; keys: CTRL+TAB (602a4ff9a0c96d38)

### qml/ShellShortcut.qml

- L11 `sourceComponent: Bar.CustomShortcut {`; keys: dynamic (0c30f79b6b1a8792)
