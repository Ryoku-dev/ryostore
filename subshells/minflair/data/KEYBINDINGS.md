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
| SUPER+RETURN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+RETURN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+E | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+Q | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+M | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+L | not ported | excluded | Ryoku&#x27;s lock route (Super+L, ryoku-shell lock) shows it while minflair-lockscreen is selected. |
| SUPER+W | ryogami wallpaper ui | platform | Upstream bound a window action on this chord; it is Ryoku&#x27;s shell.wallpaper route, which reaches the selected component. |
| SUPER+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+P | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+J | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+C | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+P | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+N | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+N | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+C | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SPACE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+R | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86TOUCHPADTOGGLE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86TOUCHPADON | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86TOUCHPADOFF | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+T | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOMUTE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOMICMUTE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOPLAY | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIONEXT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOPREV | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOSTOP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+A | not ported | excluded | Ryoku&#x27;s launcher route (Super+Space, ryoku-shell launcher) opens it while minflair-launcher is selected. |
| CTRL+ALT+S | not ported | excluded | Ryoku&#x27;s control menu route (Super+Escape, ryoku-shell quicksettings) opens it while minflair-controlcenter is selected. |
| CTRL+ALT+X | not ported | excluded | Ryoku&#x27;s power route (ryoku-shell power) opens it while minflair-powermenu is selected. |
| SUPER+V | ryoku-shell clipboard | platform | Upstream opened its clipboard on this chord; it is Ryoku&#x27;s shell.clipboard route, which reaches the selected component. |
| CTRL+ALT+W | not ported | excluded | Ryoku&#x27;s wallpaper route (Super+W, ryogami wallpaper ui) opens it while minflair-wallpaperselector is selected. |
| SUPER+SHIFT+S | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. The action is the ported command minflair.screenshot. |
| dynamic / unnamed | qs -c shell ipc call minflair toggle screenshot | ported | Opens minflair&#x27;s screenshot through the bar&#x27;s &#x27;minflair&#x27; IPC target; assign a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| CTRL+ALT+D | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. The action is the ported command minflair.dashboard. |
| dynamic / unnamed | qs -c shell ipc call minflair toggle dashboard | ported | Opens minflair&#x27;s dashboard through the bar&#x27;s &#x27;minflair&#x27; IPC target; assign a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| CTRL+ALT+M | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. The action is the ported command minflair.music. |
| dynamic / unnamed | qs -c shell ipc call minflair toggle music | ported | Opens minflair&#x27;s music through the bar&#x27;s &#x27;minflair&#x27; IPC target; assign a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| CTRL+ALT+N | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. The action is the ported command minflair.notificationsCenter. |
| dynamic / unnamed | qs -c shell ipc call minflair toggle notificationsCenter | ported | Opens minflair&#x27;s notificationsCenter through the bar&#x27;s &#x27;minflair&#x27; IPC target; assign a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| CTRL+ALT+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. The action is the ported command minflair.systemUsage. |
| dynamic / unnamed | qs -c shell ipc call minflair toggle systemUsage | ported | Opens minflair&#x27;s systemUsage through the bar&#x27;s &#x27;minflair&#x27; IPC target; assign a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| CTRL+ALT+C | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. The action is the ported command minflair.calendar. |
| dynamic / unnamed | qs -c shell ipc call minflair toggle calendar | ported | Opens minflair&#x27;s calendar through the bar&#x27;s &#x27;minflair&#x27; IPC target; assign a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| SUPER+S | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. The action is the ported command minflair.minflair_settings. |
| dynamic / unnamed | qs -c shell ipc call minflair toggle minflair_settings | ported | Opens minflair&#x27;s minflair_settings through the bar&#x27;s &#x27;minflair&#x27; IPC target; assign a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| CTRL+ALT+P | not ported | excluded | The package manager module is not ported: Ryoku installs and updates software through Hub and RyoStore. |
| SUPER+K | not ported | excluded | Ryoku&#x27;s cheatsheet route (Super+K, ryoku-shell cheatsheet) opens it while minflair-keybindscheatsheet is selected. |
| CTRL+ALT+T | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. The action is the ported command minflair.pomodoro. |
| dynamic / unnamed | qs -c shell ipc call minflair toggle pomodoro | ported | Opens minflair&#x27;s pomodoro through the bar&#x27;s &#x27;minflair&#x27; IPC target; assign a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| SUPER+G | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+TAB | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+G | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+SHIFT+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+SHIFT+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+SHIFT+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+SHIFT+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+1 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+2 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+3 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+4 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+5 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+6 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+7 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+8 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+9 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+0 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+1 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+2 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+3 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+4 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+5 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+6 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+7 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+8 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+9 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+0 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MOUSE_DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MOUSE_UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MOUSE:272 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MOUSE:273 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| / | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call minflair toggle &lt;widget&gt; | ported | Upstream&#x27;s &#x27;widgets&#x27; IPC target, renamed &#x27;minflair&#x27; (item-prefixed); toggles any minflair widget while the minflair bar is loaded. |
| dynamic / unnamed | qs -c shell ipc call minflair open &lt;widget&gt; | ported | Upstream&#x27;s &#x27;widgets.open&#x27;, renamed &#x27;minflair.open&#x27;; Hub&#x27;s Settings button calls &#x27;minflair open minflair_settings&#x27;. |
| dynamic / unnamed | qs -c shell ipc call minflair close &lt;widget&gt; | ported | Upstream&#x27;s &#x27;widgets.close&#x27;, renamed &#x27;minflair.close&#x27;. |
| dynamic / unnamed | not ported | excluded | Upstream&#x27;s &#x27;osd&#x27; IPC target (showVolume, showMic, showBrightness, showMessage) was fed by its keybind scripts; Ryoku&#x27;s OSD feed drives minflair&#x27;s OSD instead, and &#x27;osd&#x27; is Ryoku&#x27;s own target. |
| dynamic / unnamed | not ported | excluded | Upstream&#x27;s &#x27;lockScreen&#x27; IPC controller ran its own PAM helper; the lock screen is the minflair-lockscreen contribution inside Ryoku&#x27;s lock process. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| / | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call minflair toggle &lt;widgetId&gt; | ported | IPC target &#x27;minflair&#x27; (toggle, open, close), live while the minflair bar is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream file outside this port; Ryoku does not ship it. |
| dynamic / unnamed | not ported | excluded | Upstream file outside this port; Ryoku does not ship it. |
| dynamic / unnamed | not ported | excluded | Upstream file outside this port; Ryoku does not ship it. |
| dynamic / unnamed | not ported | unported | New in an upstream update: record its working command, or why it is left out. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |

## Upstream definitions

### config/hypr/keybinds.lua

- L8 `hl.bind(mainMod .. &quot; + Return&quot;, hl.dsp.exec_cmd(terminal))`; keys: SUPER+RETURN (6d1d40ae344735bc)
- L10 `hl.bind(mainMod .. &quot; + SHIFT + Return&quot;, hl.dsp.exec_cmd(&quot;kitty --class kitty-floating&quot;))`; keys: SUPER+SHIFT+RETURN (5865e1615fb057ea)
- L12 `hl.bind(mainMod .. &quot; + E&quot;, hl.dsp.exec_cmd(fileManager))`; keys: SUPER+E (f0550d30465f2fa9)
- L14 `hl.bind(`; keys: dynamic (d006d88baaab206d)
- L24 `hl.bind(mainMod .. &quot; + Q&quot;, hl.dsp.window.close())`; keys: SUPER+Q (c4ec4f1ddf9859fb)
- L26 `hl.bind(mainMod .. &quot; + SHIFT + M&quot;, hl.dsp.exit())`; keys: SUPER+SHIFT+M (e747d5959a4017bb)
- L28 `hl.bind(mainMod .. &quot; + L&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_lockScreen&quot;))`; keys: SUPER+L (f9c41c87df703bde)
- L30 `hl.bind(mainMod .. &quot; + W&quot;, hl.dsp.window.float({ action = &quot;toggle&quot; }))`; keys: SUPER+W (38996411374a3c64)
- L32 `hl.bind(mainMod .. &quot; + F&quot;, hl.dsp.window.fullscreen({ mode = &quot;maximized&quot;, action = &quot;toggle&quot; }))`; keys: SUPER+F (174e4e7634de0944)
- L34 `hl.bind(mainMod .. &quot; + SHIFT + F&quot;, hl.dsp.window.fullscreen({ mode = &quot;fullscreen&quot;, action = &quot;toggle&quot; }))`; keys: SUPER+SHIFT+F (ecc6438dd6866499)
- L36 `hl.bind(mainMod .. &quot; + P&quot;, hl.dsp.window.pseudo())`; keys: SUPER+P (cfc62a457c088466)
- L38 `hl.bind(mainMod .. &quot; + J&quot;, hl.dsp.layout(&quot;togglesplit&quot;))`; keys: SUPER+J (156035b538602889)
- L40 `hl.bind(mainMod .. &quot; + C&quot;, hl.dsp.window.center())`; keys: SUPER+C (8490ccc7ac253586)
- L42 `hl.bind(mainMod .. &quot; + SHIFT + P&quot;, hl.dsp.window.pin())`; keys: SUPER+SHIFT+P (9cca48c557636fe0)
- L44 `hl.bind(mainMod .. &quot; + N&quot;, hl.dsp.window.move({ workspace = &quot;special:minimized&quot;, silent = true }))`; keys: SUPER+N (55a56563916df4e9)
- L46 `hl.bind(mainMod .. &quot; + SHIFT + N&quot;, hl.dsp.workspace.toggle_special(&quot;minimized&quot;))`; keys: SUPER+SHIFT+N (e54cf684abb231c3)
- L51 `hl.bind(mainMod .. &quot; + SHIFT + C&quot;, hl.dsp.exec_cmd(&quot;hyprpicker -a&quot;))`; keys: SUPER+SHIFT+C (6a09a12c81a84eda)
- L53 `hl.bind(mainMod .. &quot; + SPACE&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/quickshell/Scripts/system/toggle_kb_layout.sh&quot;))`; keys: SUPER+SPACE (aa4878f07e5c95ca)
- L55 `hl.bind(mainMod .. &quot; + R&quot;, hl.dsp.exec_cmd(&quot;killall qs; qs&quot;))`; keys: SUPER+R (7ae2b9316c7be066)
- L61 `hl.bind(`; keys: dynamic (a7fdf75dfa8e6a43)
- L66 `hl.bind(`; keys: dynamic (1bb62a8e9dfbb849)
- L73 `hl.bind(&quot;XF86TouchpadToggle&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/hypr/scripts/touchpad.sh toggle&quot;), { locked = true })`; keys: XF86TOUCHPADTOGGLE (4b8d8cac2323a41f)
- L74 `hl.bind(&quot;XF86TouchpadOn&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/hypr/scripts/touchpad.sh on&quot;), { locked = true })`; keys: XF86TOUCHPADON (257d620f39ea1ef4)
- L75 `hl.bind(&quot;XF86TouchpadOff&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/hypr/scripts/touchpad.sh off&quot;), { locked = true })`; keys: XF86TOUCHPADOFF (ffbee77f26845d1b)
- L76 `hl.bind(mainMod .. &quot; + CTRL + T&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/hypr/scripts/touchpad.sh toggle&quot;), { locked = true })`; keys: SUPER+CTRL+T (fe386798b7bbd23a)
- L81 `hl.bind(`; keys: dynamic (47066ff60e2b4b86)
- L87 `hl.bind(`; keys: dynamic (761d39c15972c51f)
- L93 `hl.bind(&quot;XF86AudioMute&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/hypr/scripts/volume.sh mute&quot;), { locked = true })`; keys: XF86AUDIOMUTE (ff747fcc0972a536)
- L95 `hl.bind(&quot;XF86AudioMicMute&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/hypr/scripts/volume.sh mic-mute&quot;), { locked = true })`; keys: XF86AUDIOMICMUTE (e722282ac163c1fe)
- L100 `hl.bind(`; keys: dynamic (52180fbade96b288)
- L106 `hl.bind(`; keys: dynamic (80c5a9bfdd126450)
- L115 `hl.bind(&quot;XF86AudioPlay&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/hypr/scripts/media_player.sh play-pause&quot;), { locked = true })`; keys: XF86AUDIOPLAY (fa01540349bbbf4c)
- L117 `hl.bind(&quot;XF86AudioNext&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/hypr/scripts/media_player.sh next&quot;), { locked = true })`; keys: XF86AUDIONEXT (6f8978f0c1eb36a7)
- L119 `hl.bind(&quot;XF86AudioPrev&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/hypr/scripts/media_player.sh prev&quot;), { locked = true })`; keys: XF86AUDIOPREV (4f321d83ea1da813)
- L121 `hl.bind(&quot;XF86AudioStop&quot;, hl.dsp.exec_cmd(&quot;$HOME/.config/hypr/scripts/media_player.sh stop&quot;), { locked = true })`; keys: XF86AUDIOSTOP (4e7968264767af9d)
- L126 `hl.bind(mainMod .. &quot; + A&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_launcher&quot;))`; keys: SUPER+A (f1a71b8b79431773)
- L128 `hl.bind(&quot;CTRL + ALT + S&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_controlCenter&quot;))`; keys: CTRL+ALT+S (466afab7e58d2ddc)
- L130 `hl.bind(&quot;CTRL + ALT + X&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_powerMenu&quot;))`; keys: CTRL+ALT+X (f288ec2a6f7f900d)
- L132 `hl.bind(mainMod .. &quot; + V&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_clipboard&quot;))`; keys: SUPER+V (79fe0aba3bb30a79)
- L134 `hl.bind(&quot;CTRL + ALT + W&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_wallpaper&quot;))`; keys: CTRL+ALT+W (ae0363b0d84256c8)
- L136 `hl.bind(mainMod .. &quot; + SHIFT + S&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_screenshot&quot;))`; keys: SUPER+SHIFT+S (7f69de0cf4cdfdea)
- L138 `hl.bind(&quot;CTRL + ALT + D&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_dashboard&quot;))`; keys: CTRL+ALT+D (b2ba70351631714f)
- L140 `hl.bind(&quot;CTRL + ALT + M&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_music&quot;))`; keys: CTRL+ALT+M (f097a47b91746654)
- L142 `hl.bind(&quot;CTRL + ALT + N&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_notificationsCenter&quot;))`; keys: CTRL+ALT+N (3dae25e21235b854)
- L144 `hl.bind(&quot;CTRL + ALT + F&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_systemUsage&quot;))`; keys: CTRL+ALT+F (ac4f6e4e3f78b6e1)
- L146 `hl.bind(&quot;CTRL + ALT + C&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_calendar&quot;))`; keys: CTRL+ALT+C (c811782322f995a1)
- L151 `hl.bind(mainMod .. &quot; + S&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_minflair_settings&quot;))`; keys: SUPER+S (870026f9d4b13631)
- L153 `hl.bind(&quot;CTRL + ALT + P&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_packagemanager&quot;))`; keys: CTRL+ALT+P (1d5b337747f2d704)
- L155 `hl.bind(mainMod .. &quot; + K&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_minflair_keybinds&quot;))`; keys: SUPER+K (e17fa006411ac08f)
- L157 `hl.bind(&quot;CTRL + ALT + T&quot;, hl.dsp.exec_cmd(&quot;socat - UNIX-CONNECT:/tmp/quickshell_pomodoro&quot;))`; keys: CTRL+ALT+T (8bfa26ba4695cc99)
- L162 `hl.bind(mainMod .. &quot; + G&quot;, hl.dsp.group.toggle())`; keys: SUPER+G (e061a232ab03c41f)
- L164 `hl.bind(mainMod .. &quot; + Tab&quot;, hl.dsp.group.next())`; keys: SUPER+TAB (5869d277ad540ad0)
- L166 `hl.bind(mainMod .. &quot; + SHIFT + G&quot;, hl.dsp.group.lock({ action = &quot;toggle&quot; }))`; keys: SUPER+SHIFT+G (7255776fbac41efb)
- L171 `hl.bind(mainMod .. &quot; + left&quot;, hl.dsp.focus({ direction = &quot;l&quot; }))`; keys: SUPER+LEFT (d57e6b70846470c7)
- L172 `hl.bind(mainMod .. &quot; + right&quot;, hl.dsp.focus({ direction = &quot;r&quot; }))`; keys: SUPER+RIGHT (580ea062732c5b72)
- L173 `hl.bind(mainMod .. &quot; + up&quot;, hl.dsp.focus({ direction = &quot;u&quot; }))`; keys: SUPER+UP (e9b2535a26a6475b)
- L174 `hl.bind(mainMod .. &quot; + down&quot;, hl.dsp.focus({ direction = &quot;d&quot; }))`; keys: SUPER+DOWN (d5e96ca4a15f3645)
- L177 `hl.bind(mainMod .. &quot; + SHIFT + left&quot;, hl.dsp.window.move({ direction = &quot;l&quot; }))`; keys: SUPER+SHIFT+LEFT (dbb05cc72dad2465)
- L178 `hl.bind(mainMod .. &quot; + SHIFT + right&quot;, hl.dsp.window.move({ direction = &quot;r&quot; }))`; keys: SUPER+SHIFT+RIGHT (de1062eb77b1827d)
- L179 `hl.bind(mainMod .. &quot; + SHIFT + up&quot;, hl.dsp.window.move({ direction = &quot;u&quot; }))`; keys: SUPER+SHIFT+UP (bf292ff31c98ab4a)
- L180 `hl.bind(mainMod .. &quot; + SHIFT + down&quot;, hl.dsp.window.move({ direction = &quot;d&quot; }))`; keys: SUPER+SHIFT+DOWN (25740041b5322f36)
- L183 `hl.bind(mainMod .. &quot; + ALT + right&quot;, hl.dsp.window.resize({ x = 10, y = 0 }), { repeating = true })`; keys: SUPER+ALT+RIGHT (96d1a7e50f49c530)
- L184 `hl.bind(mainMod .. &quot; + ALT + left&quot;, hl.dsp.window.resize({ x = -10, y = 0 }), { repeating = true })`; keys: SUPER+ALT+LEFT (161315463d1e1dbd)
- L185 `hl.bind(mainMod .. &quot; + ALT + up&quot;, hl.dsp.window.resize({ x = 0, y = -10 }), { repeating = true })`; keys: SUPER+ALT+UP (b90ca33a8a90d863)
- L186 `hl.bind(mainMod .. &quot; + ALT + down&quot;, hl.dsp.window.resize({ x = 0, y = 10 }), { repeating = true })`; keys: SUPER+ALT+DOWN (2cd4f0e3984e7198)
- L189 `hl.bind(mainMod .. &quot; + ALT + SHIFT + left&quot;, hl.dsp.window.swap({ direction = &quot;l&quot; }))`; keys: SUPER+ALT+SHIFT+LEFT (1377f3e6947c367a)
- L190 `hl.bind(mainMod .. &quot; + ALT + SHIFT + right&quot;, hl.dsp.window.swap({ direction = &quot;r&quot; }))`; keys: SUPER+ALT+SHIFT+RIGHT (cf5502afc7895773)
- L191 `hl.bind(mainMod .. &quot; + ALT + SHIFT + up&quot;, hl.dsp.window.swap({ direction = &quot;u&quot; }))`; keys: SUPER+ALT+SHIFT+UP (f1d34b9aa72b6083)
- L192 `hl.bind(mainMod .. &quot; + ALT + SHIFT + down&quot;, hl.dsp.window.swap({ direction = &quot;d&quot; }))`; keys: SUPER+ALT+SHIFT+DOWN (23bd4c3d706946dc)
- L197 `hl.bind(mainMod .. &quot; + 1&quot;, hl.dsp.focus({ workspace = 1 }))`; keys: SUPER+1 (ea533bc554de3c32)
- L198 `hl.bind(mainMod .. &quot; + 2&quot;, hl.dsp.focus({ workspace = 2 }))`; keys: SUPER+2 (acb1bc99ab8393a1)
- L199 `hl.bind(mainMod .. &quot; + 3&quot;, hl.dsp.focus({ workspace = 3 }))`; keys: SUPER+3 (422be5daf817db4f)
- L200 `hl.bind(mainMod .. &quot; + 4&quot;, hl.dsp.focus({ workspace = 4 }))`; keys: SUPER+4 (0e9c65a1fc83ecc1)
- L201 `hl.bind(mainMod .. &quot; + 5&quot;, hl.dsp.focus({ workspace = 5 }))`; keys: SUPER+5 (a576da447d3fc5bd)
- L202 `hl.bind(mainMod .. &quot; + 6&quot;, hl.dsp.focus({ workspace = 6 }))`; keys: SUPER+6 (2ff764a6d0b41996)
- L203 `hl.bind(mainMod .. &quot; + 7&quot;, hl.dsp.focus({ workspace = 7 }))`; keys: SUPER+7 (2e85c03e7ba84d03)
- L204 `hl.bind(mainMod .. &quot; + 8&quot;, hl.dsp.focus({ workspace = 8 }))`; keys: SUPER+8 (a7e6d95d5c2559ba)
- L205 `hl.bind(mainMod .. &quot; + 9&quot;, hl.dsp.focus({ workspace = 9 }))`; keys: SUPER+9 (0487cd724740cd41)
- L206 `hl.bind(mainMod .. &quot; + 0&quot;, hl.dsp.focus({ workspace = 10 }))`; keys: SUPER+0 (e5fef336c3aa18fe)
- L209 `hl.bind(mainMod .. &quot; + SHIFT + 1&quot;, hl.dsp.window.move({ workspace = 1 }))`; keys: SUPER+SHIFT+1 (0a21eec72f976754)
- L210 `hl.bind(mainMod .. &quot; + SHIFT + 2&quot;, hl.dsp.window.move({ workspace = 2 }))`; keys: SUPER+SHIFT+2 (f26e172eee0ff777)
- L211 `hl.bind(mainMod .. &quot; + SHIFT + 3&quot;, hl.dsp.window.move({ workspace = 3 }))`; keys: SUPER+SHIFT+3 (5ca1f9ae7cb83902)
- L212 `hl.bind(mainMod .. &quot; + SHIFT + 4&quot;, hl.dsp.window.move({ workspace = 4 }))`; keys: SUPER+SHIFT+4 (0907818c16274d0e)
- L213 `hl.bind(mainMod .. &quot; + SHIFT + 5&quot;, hl.dsp.window.move({ workspace = 5 }))`; keys: SUPER+SHIFT+5 (f4739220ed0de2c7)
- L214 `hl.bind(mainMod .. &quot; + SHIFT + 6&quot;, hl.dsp.window.move({ workspace = 6 }))`; keys: SUPER+SHIFT+6 (cceb593de4b4bcb2)
- L215 `hl.bind(mainMod .. &quot; + SHIFT + 7&quot;, hl.dsp.window.move({ workspace = 7 }))`; keys: SUPER+SHIFT+7 (f6e10aba5d41daab)
- L216 `hl.bind(mainMod .. &quot; + SHIFT + 8&quot;, hl.dsp.window.move({ workspace = 8 }))`; keys: SUPER+SHIFT+8 (dde8461b588cf5f0)
- L217 `hl.bind(mainMod .. &quot; + SHIFT + 9&quot;, hl.dsp.window.move({ workspace = 9 }))`; keys: SUPER+SHIFT+9 (9dd5b80e712a7300)
- L218 `hl.bind(mainMod .. &quot; + SHIFT + 0&quot;, hl.dsp.window.move({ workspace = 10 }))`; keys: SUPER+SHIFT+0 (966784e5b203e22f)
- L221 `hl.bind(mainMod .. &quot; + CTRL + left&quot;, hl.dsp.focus({ workspace = &quot;-1&quot; }))`; keys: SUPER+CTRL+LEFT (c56891ac5719575c)
- L222 `hl.bind(mainMod .. &quot; + CTRL + right&quot;, hl.dsp.focus({ workspace = &quot;+1&quot; }))`; keys: SUPER+CTRL+RIGHT (b895a570402f2190)
- L225 `hl.bind(mainMod .. &quot; + mouse_down&quot;, hl.dsp.focus({ workspace = &quot;e+1&quot; }))`; keys: SUPER+MOUSE_DOWN (f7acf42af51c4327)
- L226 `hl.bind(mainMod .. &quot; + mouse_up&quot;, hl.dsp.focus({ workspace = &quot;e-1&quot; }))`; keys: SUPER+MOUSE_UP (2ffd80d072e1493b)
- L236 `hl.bind(mainMod .. &quot; + mouse:272&quot;, hl.dsp.window.drag(), { mouse = true })`; keys: SUPER+MOUSE:272 (47ef90ba0a57f47b)
- L238 `hl.bind(mainMod .. &quot; + mouse:273&quot;, hl.dsp.window.resize(), { mouse = true })`; keys: SUPER+MOUSE:273 (c921854d040b96c7)

### config/quickshell/Modules/KeybindsCheatSheet/KeybindsCheatSheet.qml

- L246 `Shortcut {`; keys: dynamic (0fca8e204bab97e4)
- L247 `sequence: &quot;/&quot;`; keys: / (62cf04b84e7465ee)
- L256 `Shortcut {`; keys: dynamic (12a2c333f4b4ca2b)
- L257 `sequence: &quot;Ctrl+Tab&quot;`; keys: CTRL+TAB (4d038f9cb16a1433)
- L272 `Shortcut {`; keys: dynamic (9ece6487d9d21a5a)
- L273 `sequence: &quot;Ctrl+Shift+Tab&quot;`; keys: CTRL+SHIFT+TAB (3fc0c8499ab55146)

### config/quickshell/Modules/Settings/Settings.qml

- L145 `Shortcut {`; keys: dynamic (295b9c61bd63586d)
- L146 `sequence: &quot;Ctrl+Tab&quot;`; keys: CTRL+TAB (4d059dddafc8b963)
- L158 `Shortcut {`; keys: dynamic (ded26dc9a3e35891)
- L159 `sequence: &quot;Ctrl+Shift+Tab&quot;`; keys: CTRL+SHIFT+TAB (39060fb3f759db7c)

### config/quickshell/shell.qml

- L23 `IpcHandler {`; keys: dynamic (3c2e50f87d28c743)
- L39 `IpcHandler {`; keys: dynamic (a3faf875f09dac30)
- L47 `IpcHandler {`; keys: dynamic (595f15f4372d6fc1)

### qml/Modules/KeybindsCheatSheet/KeybindsCheatSheet.qml

- L246 `Shortcut {`; keys: dynamic (c77c8cdd89db2368)
- L247 `sequence: &quot;/&quot;`; keys: / (bd217b8a30469889)
- L256 `Shortcut {`; keys: dynamic (8bb612588bc36af4)
- L257 `sequence: &quot;Ctrl+Tab&quot;`; keys: CTRL+TAB (bb4d761564bb4ba5)
- L272 `Shortcut {`; keys: dynamic (8040dd623c0a1e6b)
- L273 `sequence: &quot;Ctrl+Shift+Tab&quot;`; keys: CTRL+SHIFT+TAB (549eb932e329906f)

### qml/Modules/Settings/Settings.qml

- L145 `Shortcut {`; keys: dynamic (ead761618864827b)
- L146 `sequence: &quot;Ctrl+Tab&quot;`; keys: CTRL+TAB (633ea19e41db7487)
- L158 `Shortcut {`; keys: dynamic (af18e07190daecd6)
- L159 `sequence: &quot;Ctrl+Shift+Tab&quot;`; keys: CTRL+SHIFT+TAB (555edaab2060e4f9)

### qml/components/bar/minflair/Main.qml

- L43 `IpcHandler {`; keys: dynamic (fc9a5e4833f41aae)

### qml/Core/Windows/DeploymentNotice.qml

- L30 `IpcHandler {`; keys: dynamic (d4a16179fc171141)

### qml/Core/Windows/DeploymentNoticeContent.qml

- L85 `Shortcut {`; keys: dynamic (9f0fcbddada510bb)
- L87 `sequence: &quot;Escape&quot;`; keys: ESCAPE (03cee79d64fffaa1)
