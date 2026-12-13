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
| dynamic / unnamed | qs -c shell ipc call pill settings &lt;mon&gt; | ported | IPC target &#x27;pill&#x27; (mixer, calendar, launcher, power, link, battery, settings, keybinds, recorder, screenrec, record, sysmon, system, clipboard, wallpaper, media, peek, hide, page, timer, gameMode, quickRecord, minimizeWindow, restoreWindow), live while the Ricelin bar is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | mediaToggle is a provider callback while Ricelin’s bar is active and global shortcuts are available. Leave media-key assignments to the desktop. |
| dynamic / unnamed | not ported | excluded | mediaNext is a provider callback while Ricelin’s bar is active and global shortcuts are available. Leave media-key assignments to the desktop. |
| dynamic / unnamed | not ported | excluded | mediaPrev is a provider callback while Ricelin’s bar is active and global shortcuts are available. Leave media-key assignments to the desktop. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |

## Upstream definitions

### qml/components/bar/ricelin/Main.qml

- L102 `IpcHandler {`; keys: dynamic (ba76790cc1b41699)

### qml/App/AppWindow.qml

- L105 `Shortcut { sequence: &quot;Ctrl+F&quot;; onActivated: search.focusField() }`; keys: CTRL+F (66361595478d8bb2)
- L106 `Shortcut { sequence: &quot;Alt+Left&quot;; onActivated: win.moveHistory(-1) }`; keys: ALT+LEFT (95b6fdc3ce1f6b11)
- L107 `Shortcut { sequence: &quot;Alt+Right&quot;; onActivated: win.moveHistory(1) }`; keys: ALT+RIGHT (0b0932c94f7ff237)

### qml/Singletons/MediaShortcuts.qml

- L20 `Style.CustomShortcut {`; keys: dynamic (367c7e49104f9b78)
- L25 `Style.CustomShortcut {`; keys: dynamic (6febcbf409e8f6e9)
- L30 `Style.CustomShortcut {`; keys: dynamic (8075ddba6fa48276)

### qml/WifiSurface.qml

- L477 `+ &quot;ip -4 -o addr show dev \&quot;$1\&quot; scope global \| awk &#x27;{split($4,a,\&quot;/\&quot;); print \&quot;IP \&quot; a[1]; exit}&#x27;&quot;,`; keys: dynamic (6a02c4ffe7672328)
