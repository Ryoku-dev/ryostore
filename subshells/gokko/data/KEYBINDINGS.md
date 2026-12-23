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
| SUPER+SPACE | ryoku-shell launcher | platform | Ryoku&#x27;s launcher route; it opens Gokko Spotlight while gokko-spotlight is the selected launcher. |
| SUPER+TAB | ryoku-shell overview | platform | Ryoku&#x27;s overview route; it opens the Gokko window switcher while gokko-switcher is the selected overview. |
| SUPER+L | ryoku-shell lock | platform | Ryoku&#x27;s lock route; Ryoku&#x27;s lock draws MacLock&#x27;s lock screen while gokko-lock is the selected lock screen. |
| dynamic / unnamed | qs -c shell ipc call macshell-settings open | ported | shell.qml&#x27;s settings target (open, toggle, pane), now in Gokko&#x27;s Runtime, prefixed. Hub&#x27;s Subshell settings action calls it. |
| dynamic / unnamed | qs -c shell ipc call macshell-clock open | ported | shell.qml&#x27;s Clock app target (open, tab, stop, snooze), prefixed. |
| dynamic / unnamed | qs -c shell ipc call macshell-about toggle | ported | shell.qml&#x27;s About window target, prefixed. |
| dynamic / unnamed | qs -c shell ipc call macshell-notifications open | ported | shell.qml&#x27;s notification centre target (open, close, clear, dismiss), prefixed. |
| dynamic / unnamed | qs -c shell ipc call macshell-gaming toggle | ported | shell.qml&#x27;s Game Mode target (toggle, on, off), prefixed. |
| dynamic / unnamed | qs -c shell ipc call macshell-glass captures true | ported | shell.qml&#x27;s window-capture switch, prefixed. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | qs -c shell ipc call macshell-controlcenter toggle | ported | MacBar&#x27;s Control Center target (toggle, open, close), prefixed. Super+Escape reaches it while gokko-control-center is the selected control menu. |
| dynamic / unnamed | qs -c shell ipc call macshell-hardware volumeUp | ported | MacBar&#x27;s hardware-key target, prefixed. No default chord: Ryoku&#x27;s own keys change volume and brightness. |
| dynamic / unnamed | qs -c shell ipc call macshell-spotlight toggle | ported | MacBar&#x27;s Spotlight target (toggle, clipboard, emoji, apps), prefixed so it never meets another item&#x27;s. Ryoku routes Super+Space and Super+V to it while Gokko&#x27;s launcher and clipboard are selected. |
| dynamic / unnamed | qs -c shell ipc call macshell-screenshot region | ported | MacBar&#x27;s screenshot picker (region, screen, window), prefixed. No default chord; Print stays Ryoku&#x27;s. |
| dynamic / unnamed | qs -c shell ipc call macshell-wallpapers toggle | ported | MacBar&#x27;s wallpaper picker target, prefixed. Super+W reaches it through Ryogami while gokko-wallpapers is selected. |
| dynamic / unnamed | qs -c shell ipc call macshell-switcher next | ported | MacBar&#x27;s window switcher target (next, prev, commit, cancel), prefixed. Super+Tab reaches it while gokko-switcher is selected. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | qs -c shell ipc call macshell-widgets refresh | ported | MacWidgets&#x27; target, prefixed. Gokko does not load MacWidgets (Ryoku hosts the widget faces), so it never registers. |
| SUPER+Z | not ported | excluded | Upstream opened MacShell Settings. Hub&#x27;s Subshell settings action (&#x27;qs -c shell ipc call macshell-settings open&#x27;) does it; Ryoku never installs this keymap. |
| SUPER+V | ryoku-shell clipboard | platform | Ryoku-owned chord keeps its canonical action; it opens Gokko Clipboard while gokko-clipboard is selected. |
| SUPER+PERIOD | ryoku-shell subshell-settings | platform | Ryoku-owned chord keeps its canonical action (the active subshell&#x27;s settings); upstream opened its emoji picker here. Bind &#x27;qs -c shell ipc call macshell-spotlight emoji&#x27; in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts if wanted. |
| SUPER+SPACE | not ported | excluded | Platform chord: Ryoku&#x27;s launcher route opens Gokko Spotlight while it is the selected launcher. |
| ALT+TAB | not ported | excluded | Upstream&#x27;s switcher bind. Ryoku&#x27;s overview route (Super+Tab) opens the Gokko switcher while it is selected; Alt+Tab stays the window manager&#x27;s. |
| CTRL+ALT+W | not ported | excluded | Upstream&#x27;s wallpaper picker bind. Super+W reaches Gokko Wallpapers through Ryogami while it is selected. |
| PRINT | not ported | excluded | Upstream&#x27;s screenshot bind. Print stays Ryoku&#x27;s screenshot; MacShell&#x27;s picker is &#x27;qs -c shell ipc call macshell-screenshot region&#x27; for a custom shortcut. |
| dynamic / unnamed | not ported | excluded | Upstream&#x27;s hardware-key table (volume, mute, brightness). Ryoku&#x27;s own keys drive them, and Ryoku&#x27;s OSD feeds Gokko&#x27;s popup while gokko-osd is selected. |
| SUPER+L | not ported | excluded | Platform chord: Ryoku&#x27;s lock route draws MacLock&#x27;s lock screen while gokko-lock is selected. |
| SUPER+L | not ported | excluded | Platform chord: Ryoku&#x27;s lock route draws MacLock&#x27;s lock screen while gokko-lock is selected. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SPACE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+G | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+COMMA | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |

## Upstream definitions

### qml/maclock/LockScreen.qml


### MacLock/hyprland.lua

- L4 `hl.bind(&quot;SUPER + L&quot;, hl.dsp.exec_cmd(&quot;sh ~/.config/quickshell/MacLock/lock-via-ipc.sh&quot;))`; keys: SUPER+L (8b598a8087492e37)

### MacShell/macshell.lua

- L15 `hl.bind(&quot;SUPER + Z&quot;,          hl.dsp.exec_cmd(qs .. &quot;settings toggle&quot;))`; keys: SUPER+Z (c657d97bce05e5db)
- L16 `hl.bind(&quot;SUPER + V&quot;,          hl.dsp.exec_cmd(qs .. &quot;spotlight clipboard&quot;))`; keys: SUPER+V (4f7880df7a43e967)
- L17 `hl.bind(&quot;SUPER + period&quot;,     hl.dsp.exec_cmd(qs .. &quot;spotlight emoji&quot;))`; keys: SUPER+PERIOD (84fb49d5dca7dbc5)
- L18 `hl.bind(&quot;SUPER + Space&quot;,      hl.dsp.exec_cmd(qs .. &quot;spotlight toggle&quot;))`; keys: SUPER+SPACE (e565e07c63c170b1)
- L19 `hl.bind(&quot;ALT + TAB&quot;,          hl.dsp.exec_cmd(qs .. &quot;switcher next&quot;))`; keys: ALT+TAB (6ac6fee71a5d3d02)
- L20 `hl.bind(&quot;CTRL + ALT + W&quot;,     hl.dsp.exec_cmd(qs .. &quot;wallpapers toggle&quot;))`; keys: CTRL+ALT+W (b83796ca359da425)
- L21 `hl.bind(&quot;PRINT&quot;,              hl.dsp.exec_cmd(qs .. &quot;screenshot region&quot;))`; keys: PRINT (253053078d33c471)
- L45 `hl.bind(k[1], hl.dsp.exec_cmd(k[2]), { locked = true, repeating = k[3] })`; keys: dynamic (05ad169323c01548)
- L49 `hl.bind(&quot;SUPER + L&quot;,          hl.dsp.exec_cmd(&quot;sh ~/.config/quickshell/MacLock/lock-via-ipc.sh&quot;))`; keys: SUPER+L (88ebc50406694e1d)

### qml/gokko/runtime/Runtime.qml

- L529 `IpcHandler {`; keys: dynamic (551f7514529f5471)
- L539 `IpcHandler {`; keys: dynamic (c0259e5897bad061)
- L546 `IpcHandler {`; keys: dynamic (460d68f395429a3b)
- L552 `IpcHandler {`; keys: dynamic (cbbeafedd7604d30)
- L564 `IpcHandler {`; keys: dynamic (08b6a037f8e12ce2)
- L575 `IpcHandler {`; keys: dynamic (4b1df2b71e528eba)

### qml/macshell/AboutApp.qml

- L129 `Shortcut { sequences: [&quot;Escape&quot;, &quot;Ctrl+W&quot;]; onActivated: win.visible = false }`; keys: ESCAPE / CTRL+W (6337514cd3af9d25)

### qml/macshell/Desktop.qml

- L346 `+ &quot;if [ -d \&quot;$1\&quot; ]; then ls -A -- \&quot;$1\&quot; 2&gt;/dev/null \| wc -l; else { file -b --mime-type -- \&quot;$1\&quot; 2&gt;/dev/null \|\| echo; }; fi; &quot;`; keys: dynamic (b39fde0f93b069c4)
- L391 `+ &quot;[ \&quot;$p\&quot; != / ] &amp;&amp; p=\&quot;${p%/}\&quot;; [ -e \&quot;$p\&quot; ] \|\| exit 1; mkdir -p \&quot;$d\&quot;; &quot;`; keys: dynamic (91859e6cc4309bbd)
- L491 `+ &quot;exec_line=$(awk -F= &#x27;$0 == \&quot;[Desktop Entry]\&quot; { active=1; next } active &amp;&amp; /^\\[/ { exit } active &amp;&amp; $1 == \&quot;Exec\&quot; { sub(/^[^=]*=/, \&quot;\&quot;); print; exit }&#x27; \&quot;$1\&quot;); &quot;`; keys: dynamic (352f529ac7bcfd5d)
- L492 `+ &quot;terminal=$(awk -F= &#x27;$0 == \&quot;[Desktop Entry]\&quot; { active=1; next } active &amp;&amp; /^\\[/ { exit } active &amp;&amp; $1 == \&quot;Terminal\&quot; { print tolower($2); exit }&#x27; \&quot;$1\&quot;); &quot;`; keys: dynamic (a52c33c4e0287fa7)

### qml/macshell/ExtraWidgets.qml

- L38 `+ &quot;\| jq -c --arg s \&quot;$s\&quot; &#x27;{s: $s, name: (.chart.result[0].meta.shortName // $s), p: .chart.result[0].meta.regularMarketPrice, pc: .chart.result[0].meta.chartPreviousClose, c: [.chart.result[0].indicators.quote[0].close[] \| select(. != null)]}&#x27; 2&gt;/dev/null; sleep 0.3; done&quot;, &quot;sh&quot;].concat(root.stockSymbols)`; keys: dynamic (74f33f4ede87b466)

### qml/macshell/MacBar.qml

- L173 `+ &quot;, touchpad = { natural_scroll = &quot; + b(tpNatural) + &quot;, tap_to_click = &quot; + b(tpTap) + &quot;, disable_while_typing = &quot; + b(tpDwt)`; keys: dynamic (2ea9f24516c72d9c)
- L2637 `+ &quot;fail() { m=$(printf &#x27;%s\\n&#x27; \&quot;$1\&quot; \| grep -iE &#x27;fail\|error\|not available\|timeout\|rejected\|canceled&#x27; \| tail -n1); &quot;`; keys: dynamic (775a5199a35fa8d3)
- L3107 `IpcHandler {`; keys: dynamic (1909b6d4ea3cf927)
- L3116 `IpcHandler {`; keys: dynamic (fcd52d020ee44026)
- L3125 `IpcHandler {`; keys: dynamic (49144ca487375c0b)
- L3793 `IpcHandler {`; keys: dynamic (ba54983b872c0de7)
- L4738 `IpcHandler {`; keys: dynamic (be135260d8545e0a)
- L4893 `IpcHandler {`; keys: dynamic (9166e5d65072e0ff)

### qml/macshell/MacDock.qml

- L745 `Shortcut { sequences: [&quot;Escape&quot;, &quot;Ctrl+W&quot;]; onActivated: prefsWindow.visible = false }`; keys: ESCAPE / CTRL+W (ea8399142f8dd6b0)
- L4455 `+ &quot;d=\&quot;${XDG_DATA_HOME:-$HOME/.local/share}/Trash\&quot;; &quot;`; keys: dynamic (b8a4ed6cb7cf93b4)

### qml/macshell/MacWidgets.qml

- L283 `+ &quot;d=\&quot;$1/images\&quot;; mkdir -p \&quot;$d\&quot; \|\| { echo &#x27;ERR:cannot create the images folder&#x27;; exit 0; }; &quot;`; keys: dynamic (fb6dd2a6d9a01c51)
- L461 `+ &quot;if [ -n \&quot;$gp\&quot; ]; then jq -nc --arg p \&quot;$gp\&quot; &#x27;{plainLyrics:$p}&#x27;; &quot;`; keys: dynamic (2a37de494fe09919)
- L462 `+ &quot;elif [ -n \&quot;$r\&quot; ]; then printf &#x27;%s&#x27; \&quot;$r\&quot;; else printf &#x27;{}&#x27;; fi&quot;,`; keys: dynamic (11b8a96f439a57a9)
- L883 `IpcHandler {`; keys: dynamic (0c50c630b05b112b)

### qml/gokko/enhanced/AppFolderTile.qml

- L112 `Shortcut {sequence:&quot;Escape&quot;;onActivated:root.close()}`; keys: ESCAPE (174b97b2bf3d88c3)

### qml/gokko/enhanced/Desktop.qml

- L186 `Shortcut {`; keys: dynamic (618954db20aef292)
- L187 `sequence: &quot;Ctrl+Space&quot;`; keys: CTRL+SPACE (3a5f8757d1185992)
- L191 `Shortcut {`; keys: dynamic (8d6f9733b592953e)
- L192 `sequence: &quot;Ctrl+G&quot;`; keys: CTRL+G (c605c6fac4c0c9db)
- L196 `Shortcut {`; keys: dynamic (ffa8f52a876d7833)
- L197 `sequence: &quot;Escape&quot;`; keys: ESCAPE (78b821e99c7318ce)
- L200 `Shortcut {`; keys: dynamic (1efa4ee4939772b4)
- L201 `sequence: &quot;Ctrl+,&quot;`; keys: CTRL+COMMA (17db6b2fdce6c8a1)
- L204 `Shortcut {`; keys: dynamic (b50de9c46f0cabf6)
- L205 `sequence: Preferences.get(&quot;keys&quot;) ? &quot;Alt+M&quot; : &quot;Ctrl+M&quot;`; keys: dynamic (56f46c82592769e9)
- L208 `Shortcut {`; keys: dynamic (b10a7477a1be259c)
- L209 `sequence: Preferences.get(&quot;keys&quot;) ? &quot;Alt+S&quot; : &quot;Ctrl+Tab&quot;`; keys: dynamic (c551bb716208884b)
- L212 `Shortcut {`; keys: dynamic (d405d7851f8aa066)
- L213 `sequence: Preferences.get(&quot;keys&quot;) ? &quot;Alt+Return&quot; : &quot;Ctrl+Return&quot;`; keys: dynamic (b45672e915087ad7)

### qml/gokko/enhanced/Player.qml

- L22 `Component.onDestruction:{Music.hold(owner,false);AudioBars.setActive(owner+&quot;-beats&quot;,false)}`; keys: COMPONENT.ONDESTRUCTION:{MUSIC.HOLD(OWNER,FALSE);AUDIOBARS.SETACTIVE(OWNER+&quot;-BEATS&quot;,FALSE)} (aaef3043e9f488e5)

### qml/gokko/enhanced/Scene.qml

- L105 `Shortcut {`; keys: dynamic (8118368d9f571771)
- L106 `sequence: &quot;Escape&quot;`; keys: ESCAPE (4b8de8039528c4c3)
