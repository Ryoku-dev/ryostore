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
| dynamic / unnamed | not ported | excluded | The upstream osd IPC service is not a standalone keyboard action in this port. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#launcher | ported | The chroma shortcut adapter listens for chroma#launcher on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#clipboard | ported | The chroma shortcut adapter listens for chroma#clipboard on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#control-center | ported | The chroma shortcut adapter listens for chroma#control-center on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#notifications | ported | The chroma shortcut adapter listens for chroma#notifications on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#themes | ported | The chroma shortcut adapter listens for chroma#themes on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#settings | ported | The chroma shortcut adapter listens for chroma#settings on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | not ported | excluded | The local chroma handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#launcher | ported | The chroma shortcut adapter listens for chroma#launcher on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#clipboard | ported | The chroma shortcut adapter listens for chroma#clipboard on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#control-center | ported | The chroma shortcut adapter listens for chroma#control-center on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#notifications | ported | The chroma shortcut adapter listens for chroma#notifications on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#themes | ported | The chroma shortcut adapter listens for chroma#themes on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active chroma#settings | ported | The chroma shortcut adapter listens for chroma#settings on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call chroma toggleSettings | ported | The loaded component exposes chroma.toggleSettings() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |

## Upstream definitions

### ChromaOsd.qml

- L90 `IpcHandler {`; keys: dynamic (b237f4c841b9bb71)

### integration/hypr/chroma-desktop-tools.lua

- L7 `hl.bind(`; keys: dynamic (654791b2db64f609)

### shell.qml

- L567 `GlobalShortcut {`; keys: dynamic (c2416ada5e98fcf0)
- L576 `GlobalShortcut {`; keys: dynamic (765a26388ef2e39b)
- L585 `GlobalShortcut {`; keys: dynamic (a1d41cbf2b5491bb)
- L594 `GlobalShortcut {`; keys: dynamic (9cb4aa1f2502320a)
- L603 `GlobalShortcut {`; keys: dynamic (30739c662a6112c2)
- L612 `GlobalShortcut {`; keys: dynamic (3839ec17d3bcd8fb)
- L621 `IpcHandler {`; keys: dynamic (7a14605bba08ce63)

### qml/chroma/settings/pages/ApplicationsPage.qml

- L1201 `+ &quot;dirs=\&quot;${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}\&quot;; &quot;`; keys: dynamic (778b491dfe6565e1)

### qml/components/bar/chroma/Main.qml

- L135 `CustomShortcut {`; keys: dynamic (3b739312a5a85b3f)
- L141 `CustomShortcut {`; keys: dynamic (b40c7e1907485578)
- L147 `CustomShortcut {`; keys: dynamic (8865cda5fb84a570)
- L153 `CustomShortcut {`; keys: dynamic (eb8d644087b30078)
- L159 `CustomShortcut {`; keys: dynamic (1d5c33297b87846f)
- L165 `CustomShortcut {`; keys: dynamic (17ca3431dc1dca15)
- L171 `IpcHandler {`; keys: dynamic (5178514d053cba11)
