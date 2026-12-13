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
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call karuma openSettings | ported | IPC target &#x27;karuma&#x27; (openSettings), live while the Karuma bar is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |

## Upstream definitions

### qml/components/bar/karuma/Main.qml

- L96 `IpcHandler {`; keys: dynamic (5e3270921f5c1c08)
- L735 `+ &quot;awk -F: &#x27;$1==\&quot;yes\&quot;{s=$0; sub(/^yes:[0-9]+:/,\&quot;\&quot;,s); printf \&quot;wifi\\t%s\\t%s\\n\&quot;, s, $2; f=1; exit} END{exit f?0:1}&#x27; &quot;`; keys: dynamic (b71172795e85daac)
- L736 `+ &quot;\|\| { nmcli -t -f TYPE,STATE dev 2&gt;/dev/null \| grep -q &#x27;^ethernet:connected&#x27; &amp;&amp; printf &#x27;ethernet\\tWired\\t100\\n&#x27;; }&quot;]`; keys: dynamic (a535b4745075e156)
- L759 `+ &quot;p=$(bt show \| awk -F&#x27;: &#x27; &#x27;/Powered:/{print $2; exit}&#x27;); [ -n \&quot;$p\&quot; ] \|\| exit 0; &quot;`; keys: dynamic (f5f6af57ed98f60a)
