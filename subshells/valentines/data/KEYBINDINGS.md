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
| dynamic / unnamed | qs -c shell ipc call root.primary ? &quot;valentines&quot; : &quot;&quot; &lt;method&gt; | ported | Subshell IPC handler invoked by Ryoku/bar actions; no global key registration. |
| dynamic / unnamed | qs -c shell ipc call valentines &lt;method&gt; | ported | Subshell IPC handler invoked by Ryoku/bar actions; no global key registration. |

## Upstream definitions

### qml/Scene.qml

- L139 `IpcHandler {`; keys: dynamic (c0237aaaf81f6e15)

### qml/components/bar/valentines/Main.qml

- L118 `sourceComponent: IpcHandler {`; keys: dynamic (b8b96aa0db33253e)
