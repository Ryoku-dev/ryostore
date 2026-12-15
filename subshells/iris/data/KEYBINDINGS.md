# Keybindings

Ryoku owns the global defaults. This package never installs an upstream compositor keymap.
Ported commands are available actions; custom chords must be added through Ryoku Settings > Windows > Keyboard shortcuts.
Unported definitions below are audit findings, not working shortcut claims.

| Chord | Command | Disposition | Reason |
| --- | --- | --- | --- |
| SUPER+W | ryogami wallpaper ui | platform | Ryoku owns this global shortcut; the package must not replace its handler. |
| SUPER+V | ryoku-shell clipboard | platform | Ryoku owns this global shortcut; the package must not replace its handler. |
| SUPER+ESCAPE | ryoku-shell quicksettings | platform | Ryoku owns this global shortcut; the package must not replace its handler. |
| SUPER+COMMA | ryoku-shell hub open | platform | Ryoku owns this global shortcut; the package must not replace its handler. |
| SUPER+PERIOD | ryoku-shell subshell-settings | platform | Ryoku owns this global shortcut; the package must not replace its handler. |
| dynamic / unnamed | not ported | excluded | Ryoku handles numbered workspaces in its window manager provider. The imported desktop does not bind workspaceNumber. |
| SUPER+TAB | ryoku-shell overview | platform | Ryoku owns SUPER+TAB and routes it to workspace.overview. The upstream assignment is not installed. |
| SUPER+SHIFT+E | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ESCAPE | ryoku-shell quicksettings | platform | Ryoku-owned chord keeps its canonical action; the upstream definition is retained. |
| SUPER+SHIFT+O | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+G | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SPACE | ryoku-shell launcher | platform | Ryoku owns SUPER+SPACE and routes it to shell.launcher. The upstream assignment is not installed. |
| SUPER+V | ryoku-shell clipboard | platform | Ryoku-owned chord keeps its canonical action; the upstream definition is retained. |
| SUPER+ALT+L | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+SHIFT+L | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+S | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+X | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+A | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| CTRL+SHIFT+S | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| CTRL+ALT+T | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+COMMA | ryoku-shell hub open | platform | Ryoku-owned chord keeps its canonical action; the upstream definition is retained. |
| SUPER+SLASH | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+W | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Q | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| CTRL+ALT+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+T | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+RETURN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+E | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+W | ryogami wallpaper ui | platform | Ryoku-owned chord keeps its canonical action; the upstream definition is retained. |
| SUPER+Q | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+D | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+A | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+V | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+R | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+R | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+R | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+C | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MINUS | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+EQUAL | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+MINUS | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+EQUAL | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+BRACKETLEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+BRACKETRIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+H | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+J | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+K | ryoku-shell cheatsheet | platform | Ryoku owns SUPER+K and routes it to shell.cheatsheet. The upstream assignment is not installed. |
| SUPER+L | ryoku-shell lock | platform | Ryoku owns SUPER+L and routes it to shell.lock. The upstream assignment is not installed. |
| SUPER+HOME | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+END | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+H | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+J | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+K | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+L | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+HOME | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+END | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+SHIFT+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+SHIFT+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+SHIFT+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+SHIFT+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+1 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+2 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+3 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+4 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+5 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+6 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+7 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+8 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+9 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+1 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+2 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+3 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+4 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+5 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+6 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+7 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+8 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+9 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+PAGE_DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+PAGE_UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+PAGE_DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+PAGE_UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+WHEELSCROLLDOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+WHEELSCROLLUP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+WHEELSCROLLDOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+WHEELSCROLLUP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+WHEELSCROLLRIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+WHEELSCROLLLEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| CTRL+PRINT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+PRINT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+PRINT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+SPACE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+N | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+P | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+M | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+P | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+N | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+B | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+TAB | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+SHIFT+TAB | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT+DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+E | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+Z | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call brightness increment | ported | The loaded component exposes brightness.increment() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call brightness decrement | ported | The loaded component exposes brightness.decrement() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call mpris playPause | ported | IPC target &#x27;mpris&#x27; (pauseAll, playPause, previous, next, select), live while a Shima part that shows media is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call iris toggle | ported | IPC target &#x27;iris&#x27; (open, page, close, toggle, card, theme, settings, wallpaper, bubble), live while the iRiS bar is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call region screenshot | ported | IPC target &#x27;region&#x27; (screenshot, search, googleLens, ocr, record, recordWithSound, menu, dismiss, current), live while Shima&#x27;s full panels are loaded; every verb opens ryoshot with the matching tool. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Hyprland global shortcut for iNiR&#x27;s in-shell region selector. Ryoku delegates region capture to ryoshot, whose chords Ryoku&#x27;s provider catalogue owns; the port keeps only the &#x27;region&#x27; IPC router and registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Hyprland global shortcut for iNiR&#x27;s in-shell region selector. Ryoku delegates region capture to ryoshot, whose chords Ryoku&#x27;s provider catalogue owns; the port keeps only the &#x27;region&#x27; IPC router and registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Hyprland global shortcut for iNiR&#x27;s in-shell region selector. Ryoku delegates region capture to ryoshot, whose chords Ryoku&#x27;s provider catalogue owns; the port keeps only the &#x27;region&#x27; IPC router and registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Hyprland global shortcut for iNiR&#x27;s in-shell region selector. Ryoku delegates region capture to ryoshot, whose chords Ryoku&#x27;s provider catalogue owns; the port keeps only the &#x27;region&#x27; IPC router and registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Hyprland global shortcut for iNiR&#x27;s in-shell region selector. Ryoku delegates region capture to ryoshot, whose chords Ryoku&#x27;s provider catalogue owns; the port keeps only the &#x27;region&#x27; IPC router and registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Hyprland global shortcut for iNiR&#x27;s in-shell region selector. Ryoku delegates region capture to ryoshot, whose chords Ryoku&#x27;s provider catalogue owns; the port keeps only the &#x27;region&#x27; IPC router and registers no global shortcut. |
| dynamic / unnamed | qs -c shell ipc call region screenshot | ported | IPC target &#x27;region&#x27; (screenshot, search, googleLens, ocr, record, recordWithSound, menu, dismiss, current), live while Shima&#x27;s full panels are loaded; every verb opens ryoshot with the matching tool. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | The local zoom handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local background handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local iris handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local bluetooth handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local brightness handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local widgetStacks handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local gamemode handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local globalActions handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local mpris handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The upstream notifications IPC service is not a standalone keyboard action in this port. |
| dynamic / unnamed | not ported | excluded | The local widgetpower handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local packageSearch handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | clipboard IPC. Ryoku routes clipboard requests to the selected provider with Super+V. |
| dynamic / unnamed | not ported | excluded | cheatsheet IPC. Ryoku routes its shortcuts panel to the selected component with Super+K. |
| dynamic / unnamed | qs -c shell ipc call overlay toggle | ported | The loaded component exposes overlay.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call zoom zoomIn | ported | The loaded component exposes zoom.zoomIn() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call background toggleEditMode | ported | The loaded component exposes background.toggleEditMode() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | closeConfirm IPC. Closing a particular client needs the focus and confirmation context from the UI. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | irisDev IPC. Developer simulations and test calls stay out of the keyboard shortcuts list. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+Y | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT+DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+Z | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+Z | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+Z | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+Z | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+E | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+Z | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call audio mute | ported | The loaded component exposes audio.mute() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | autostart IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | battery IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | bluetooth IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call brightness increment | ported | The loaded component exposes brightness.increment() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | widgetStacks IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | connections IPC. Connection monitoring exposes sampling and state controls, with no new default key. |
| dynamic / unnamed | qs -c shell ipc call gamemode toggle | ported | The loaded component exposes gamemode.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | globalActions IPC. The action name and arguments are chosen by the caller at runtime. |
| dynamic / unnamed | not ported | excluded | iris-hub IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | iris-livepins IPC. Pinning and moving a surface depend on the selected window. |
| dynamic / unnamed | qs -c shell ipc call minimize minimize | ported | The loaded component exposes minimize.minimize() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | network IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | privacy IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | qs -c shell ipc call iris-undo undo | ported | The loaded component exposes iris-undo.undo() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | vpn IPC. Users select a VPN profile in network settings before changing its state. |
| dynamic / unnamed | not ported | excluded | widgetpower IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | qs -c shell ipc call ytmusic playPause | ported | The loaded component exposes ytmusic.playPause() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | packageSearch IPC. The search provider needs a query and returns data to the launcher. |

## Upstream definitions

### defaults/niri/config.d/70-binds.kdl

- L21 `Mod+Tab repeat=false { toggle-overview; }`; keys: SUPER+TAB (77a69547c38a6e25)
- L24 `Mod+Shift+E { quit; }`; keys: SUPER+SHIFT+E (8c74bfc1ae41348d)
- L27 `Mod+Escape allow-inhibiting=false { toggle-keyboard-shortcuts-inhibit; }`; keys: SUPER+ESCAPE (42ef61c09fa4dc95)
- L30 `Mod+Shift+O { power-off-monitors; }`; keys: SUPER+SHIFT+O (92d1688fa2220828)
- L37 `Super+G { spawn &quot;inir&quot; &quot;overlay&quot; &quot;toggle&quot;; }`; keys: SUPER+G (b9438399798510b5)
- L40 `Mod+Space repeat=false { spawn &quot;inir&quot; &quot;overview&quot; &quot;toggle&quot;; }`; keys: SUPER+SPACE (433cddea9dc6e5a1)
- L43 `Mod+V { spawn &quot;inir&quot; &quot;clipboard&quot; &quot;toggle&quot;; }`; keys: SUPER+V (1c5d906c28317634)
- L46 `Mod+Alt+L allow-when-locked=true { spawn &quot;inir&quot; &quot;lock&quot; &quot;activate&quot;; }`; keys: SUPER+ALT+L (1998eae8a98ab439)
- L48 `Mod+Ctrl+Shift+L allow-when-locked=true { spawn &quot;inir&quot; &quot;lock&quot; &quot;focus&quot;; }`; keys: SUPER+CTRL+SHIFT+L (c5ef5d7b552d582a)
- L51 `Mod+Shift+S { spawn &quot;inir&quot; &quot;region&quot; &quot;menu&quot;; }`; keys: SUPER+SHIFT+S (8db5300b23e5a22e)
- L52 `Mod+Shift+X { spawn &quot;inir&quot; &quot;region&quot; &quot;ocr&quot;; }`; keys: SUPER+SHIFT+X (edafd0c6be34def7)
- L53 `Mod+Shift+A { spawn &quot;inir&quot; &quot;region&quot; &quot;search&quot;; }`; keys: SUPER+SHIFT+A (5062dd4b82ed0d19)
- L55 `Ctrl+Shift+S { spawn &quot;inir&quot; &quot;region&quot; &quot;menu&quot;; }`; keys: CTRL+SHIFT+S (95e7008d002d395f)
- L58 `Ctrl+Alt+T { spawn &quot;inir&quot; &quot;wallpaperSelector&quot; &quot;toggle&quot;; }`; keys: CTRL+ALT+T (de1c71608caf0b35)
- L59 `Mod+Comma { spawn &quot;inir&quot; &quot;settings&quot;; }`; keys: SUPER+COMMA (e5789927f30ac078)
- L60 `Mod+Slash { spawn &quot;inir&quot; &quot;cheatsheet&quot; &quot;toggle&quot;; }`; keys: SUPER+SLASH (0c015f018a26ba5a)
- L61 `Mod+Shift+W { spawn &quot;inir&quot; &quot;panelFamily&quot; &quot;cycle&quot;; }`; keys: SUPER+SHIFT+W (f8993a42a5bd769b)
- L64 `Mod+Shift+Q { spawn &quot;inir&quot; &quot;session&quot; &quot;toggle&quot;; }`; keys: SUPER+SHIFT+Q (9afc9809a706ddb1)
- L68 `Ctrl+Alt+F { spawn &quot;inir&quot; &quot;equalizer&quot; &quot;toggle&quot;; }`; keys: CTRL+ALT+F (279500427d7ce0bb)
- L74 `Mod+T { spawn &quot;inir&quot; &quot;terminal&quot;; }`; keys: SUPER+T (e1b453c9c0c05548)
- L75 `Mod+Return { spawn &quot;inir&quot; &quot;terminal&quot;; }`; keys: SUPER+RETURN (8a5d4370aa6f37f8)
- L76 `Super+E { spawn &quot;nautilus&quot;; }`; keys: SUPER+E (0860c87369d97a4a)
- L77 `Super+W { spawn &quot;inir&quot; &quot;browser&quot;; }`; keys: SUPER+W (485c3ab133ea68f3)
- L84 `Mod+Q repeat=false allow-inhibiting=false { spawn &quot;inir&quot; &quot;close-window&quot;; }`; keys: SUPER+Q (7c1daf317ca65a5f)
- L87 `Mod+D { maximize-column; }`; keys: SUPER+D (1b5c9b86c0d0ee39)
- L93 `Mod+F { fullscreen-window; }`; keys: SUPER+F (471acb7858f00589)
- L96 `Mod+A { toggle-window-floating; }`; keys: SUPER+A (ed80b5d137ecbcbf)
- L99 `Mod+Shift+V { switch-focus-between-floating-and-tiling; }`; keys: SUPER+SHIFT+V (6ac2848502e6fbd3)
- L106 `Mod+R { switch-preset-column-width; }`; keys: SUPER+R (389700e4ce58a318)
- L109 `Mod+Shift+R { spawn &quot;inir&quot; &quot;region&quot; &quot;recordWithSound&quot;; }`; keys: SUPER+SHIFT+R (ed80ae005138950d)
- L112 `Mod+Ctrl+R { reset-window-height; }`; keys: SUPER+CTRL+R (c684c78053fe1277)
- L115 `Mod+C { center-column; }`; keys: SUPER+C (2c760b2214246f01)
- L124 `Mod+Minus { set-column-width &quot;-10%&quot;; }`; keys: SUPER+MINUS (0cb057c3e5844f67)
- L125 `Mod+Equal { set-column-width &quot;+10%&quot;; }`; keys: SUPER+EQUAL (f1cd02d24bfd0e06)
- L126 `Mod+Shift+Minus { set-window-height &quot;-10%&quot;; }`; keys: SUPER+SHIFT+MINUS (5fd7f4da6fd3bed2)
- L127 `Mod+Shift+Equal { set-window-height &quot;+10%&quot;; }`; keys: SUPER+SHIFT+EQUAL (ec6218d4edc9cf78)
- L131 `Mod+BracketLeft  { consume-or-expel-window-left; }`; keys: SUPER+BRACKETLEFT (14b5bdb8cf8e9267)
- L132 `Mod+BracketRight { consume-or-expel-window-right; }`; keys: SUPER+BRACKETRIGHT (4cd43b0872911da2)
- L143 `Mod+Left  { focus-column-left; }`; keys: SUPER+LEFT (ea54c4fc584d3083)
- L144 `Mod+Right { focus-column-right; }`; keys: SUPER+RIGHT (a0a4ed69dc9a31b5)
- L145 `Mod+Up    { focus-window-up; }`; keys: SUPER+UP (3a1f291b1f3fb111)
- L146 `Mod+Down  { focus-window-down; }`; keys: SUPER+DOWN (60821d54ca683999)
- L147 `Mod+H     { focus-column-left; }`; keys: SUPER+H (a95b58f80d397ad1)
- L148 `Mod+J     { focus-window-down; }`; keys: SUPER+J (dce6456157871afa)
- L149 `Mod+K     { focus-window-up; }`; keys: SUPER+K (44cb7ceacea43f65)
- L150 `Mod+L     { focus-column-right; }`; keys: SUPER+L (b05cec4336f6c696)
- L153 `Mod+Home { focus-column-first; }`; keys: SUPER+HOME (a80622daeac4a068)
- L154 `Mod+End  { focus-column-last; }`; keys: SUPER+END (9c13282f6edfd8c6)
- L160 `Mod+Shift+Left  { move-column-left; }`; keys: SUPER+SHIFT+LEFT (34eb0e86bd01533b)
- L161 `Mod+Shift+Right { move-column-right; }`; keys: SUPER+SHIFT+RIGHT (6791890fc08a99cd)
- L162 `Mod+Shift+Up    { move-window-up; }`; keys: SUPER+SHIFT+UP (e1d7d7020b99ef5e)
- L163 `Mod+Shift+Down  { move-window-down; }`; keys: SUPER+SHIFT+DOWN (0bba2a327c39e48a)
- L164 `Mod+Shift+H     { move-column-left; }`; keys: SUPER+SHIFT+H (d73581662d30d8b4)
- L165 `Mod+Shift+J     { move-window-down; }`; keys: SUPER+SHIFT+J (331b52e6a0d268f3)
- L166 `Mod+Shift+K     { move-window-up; }`; keys: SUPER+SHIFT+K (20050417ad34dd6a)
- L167 `Mod+Shift+L     { move-column-right; }`; keys: SUPER+SHIFT+L (dff87ad490030b41)
- L170 `Mod+Ctrl+Home { move-column-to-first; }`; keys: SUPER+CTRL+HOME (e8554735b55fb892)
- L171 `Mod+Ctrl+End  { move-column-to-last; }`; keys: SUPER+CTRL+END (eb80a32b9ac569e0)
- L177 `Mod+Ctrl+Left  { focus-monitor-left; }`; keys: SUPER+CTRL+LEFT (284730c6c15906ba)
- L178 `Mod+Ctrl+Right { focus-monitor-right; }`; keys: SUPER+CTRL+RIGHT (e095813fb3cf02e5)
- L179 `Mod+Ctrl+Up    { focus-monitor-up; }`; keys: SUPER+CTRL+UP (09512d40fdad7a32)
- L180 `Mod+Ctrl+Down  { focus-monitor-down; }`; keys: SUPER+CTRL+DOWN (b54c58cc31e617a3)
- L183 `Mod+Ctrl+Shift+Left  { move-column-to-monitor-left; }`; keys: SUPER+CTRL+SHIFT+LEFT (1736bc2e1a731e64)
- L184 `Mod+Ctrl+Shift+Right { move-column-to-monitor-right; }`; keys: SUPER+CTRL+SHIFT+RIGHT (394b427ca062d845)
- L185 `Mod+Ctrl+Shift+Up    { move-column-to-monitor-up; }`; keys: SUPER+CTRL+SHIFT+UP (90ac2b451994f1fb)
- L186 `Mod+Ctrl+Shift+Down  { move-column-to-monitor-down; }`; keys: SUPER+CTRL+SHIFT+DOWN (3de43ba38c6cb759)
- L196 `Mod+1 { focus-workspace 1; }`; keys: SUPER+1 (b3677848a1faf930)
- L197 `Mod+2 { focus-workspace 2; }`; keys: SUPER+2 (8227a45ba246331b)
- L198 `Mod+3 { focus-workspace 3; }`; keys: SUPER+3 (cb44ae3f44b46534)
- L199 `Mod+4 { focus-workspace 4; }`; keys: SUPER+4 (d56058ea8b9714ef)
- L200 `Mod+5 { focus-workspace 5; }`; keys: SUPER+5 (3a6f8175df1fbfbf)
- L201 `Mod+6 { focus-workspace 6; }`; keys: SUPER+6 (3e404618c1482393)
- L202 `Mod+7 { focus-workspace 7; }`; keys: SUPER+7 (c9fdf883b57b31cd)
- L203 `Mod+8 { focus-workspace 8; }`; keys: SUPER+8 (a41659cc69032214)
- L204 `Mod+9 { focus-workspace 9; }`; keys: SUPER+9 (1ca5d00cc5e139c6)
- L207 `Mod+Ctrl+1 { move-column-to-workspace 1; }`; keys: SUPER+CTRL+1 (dcb8e3e317b167cf)
- L208 `Mod+Ctrl+2 { move-column-to-workspace 2; }`; keys: SUPER+CTRL+2 (2b671a0b2e27fec4)
- L209 `Mod+Ctrl+3 { move-column-to-workspace 3; }`; keys: SUPER+CTRL+3 (2da052c870248a0c)
- L210 `Mod+Ctrl+4 { move-column-to-workspace 4; }`; keys: SUPER+CTRL+4 (341f32d02c3581d1)
- L211 `Mod+Ctrl+5 { move-column-to-workspace 5; }`; keys: SUPER+CTRL+5 (f508059c85e02887)
- L212 `Mod+Ctrl+6 { move-column-to-workspace 6; }`; keys: SUPER+CTRL+6 (1d569e81c9fba3dc)
- L213 `Mod+Ctrl+7 { move-column-to-workspace 7; }`; keys: SUPER+CTRL+7 (306b70990b08287b)
- L214 `Mod+Ctrl+8 { move-column-to-workspace 8; }`; keys: SUPER+CTRL+8 (06c8cda714036e94)
- L215 `Mod+Ctrl+9 { move-column-to-workspace 9; }`; keys: SUPER+CTRL+9 (f075dc9844b1fbd3)
- L218 `Mod+Page_Down { focus-workspace-down; }`; keys: SUPER+PAGE_DOWN (142bdc8b088df4dd)
- L219 `Mod+Page_Up   { focus-workspace-up; }`; keys: SUPER+PAGE_UP (a29207dd911c6436)
- L220 `Mod+Ctrl+Page_Down { move-column-to-workspace-down; }`; keys: SUPER+CTRL+PAGE_DOWN (0721f383e88da22d)
- L221 `Mod+Ctrl+Page_Up   { move-column-to-workspace-up; }`; keys: SUPER+CTRL+PAGE_UP (bde72ca0402cdbe7)
- L228 `Mod+WheelScrollDown      cooldown-ms=150 { focus-workspace-down; }`; keys: SUPER+WHEELSCROLLDOWN (350c01586c587586)
- L229 `Mod+WheelScrollUp        cooldown-ms=150 { focus-workspace-up; }`; keys: SUPER+WHEELSCROLLUP (9a3485cc3b876557)
- L230 `Mod+Ctrl+WheelScrollDown cooldown-ms=150 { move-column-to-workspace-down; }`; keys: SUPER+CTRL+WHEELSCROLLDOWN (de94e5391886c500)
- L231 `Mod+Ctrl+WheelScrollUp   cooldown-ms=150 { move-column-to-workspace-up; }`; keys: SUPER+CTRL+WHEELSCROLLUP (11655fbad57aaa6b)
- L234 `Mod+WheelScrollRight { focus-column-right; }`; keys: SUPER+WHEELSCROLLRIGHT (10f4e527944a5ae0)
- L235 `Mod+WheelScrollLeft  { focus-column-left; }`; keys: SUPER+WHEELSCROLLLEFT (d80c191e8fbf8928)
- L241 `Print      { screenshot; }`; keys: dynamic (3e2d11b5ed05c354)
- L242 `Ctrl+Print { screenshot-screen; }`; keys: CTRL+PRINT (5ea701de01cab134)
- L243 `Mod+Print  { screenshot-screen; }`; keys: SUPER+PRINT (28cbfed7ddd0e27c)
- L244 `Alt+Print  { screenshot-window; }`; keys: ALT+PRINT (ed0396573c43faa2)
- L251 `XF86AudioRaiseVolume allow-when-locked=true { spawn &quot;inir&quot; &quot;audio&quot; &quot;volumeUp&quot;; }`; keys: dynamic (3fd72f768d387db2)
- L252 `XF86AudioLowerVolume allow-when-locked=true { spawn &quot;inir&quot; &quot;audio&quot; &quot;volumeDown&quot;; }`; keys: dynamic (45a7bd0395e8725a)
- L253 `XF86AudioMute        allow-when-locked=true { spawn &quot;inir&quot; &quot;audio&quot; &quot;mute&quot;; }`; keys: dynamic (924b76b533cd1a84)
- L254 `XF86AudioMicMute     allow-when-locked=true { spawn &quot;inir&quot; &quot;audio&quot; &quot;micMute&quot;; }`; keys: dynamic (ff1b95a331b5bac3)
- L257 `XF86MonBrightnessUp   allow-when-locked=true { spawn &quot;inir&quot; &quot;brightness&quot; &quot;increment&quot;; }`; keys: dynamic (dcb3d46676c9fa3e)
- L258 `XF86MonBrightnessDown allow-when-locked=true { spawn &quot;inir&quot; &quot;brightness&quot; &quot;decrement&quot;; }`; keys: dynamic (7791ec7e45b3db5f)
- L261 `XF86AudioPlay  { spawn &quot;inir&quot; &quot;mpris&quot; &quot;playPause&quot;; }`; keys: dynamic (d05ec56a7157998b)
- L262 `XF86AudioPause { spawn &quot;inir&quot; &quot;mpris&quot; &quot;playPause&quot;; }`; keys: dynamic (3f7a0420d4f773c8)
- L263 `XF86AudioNext  { spawn &quot;inir&quot; &quot;mpris&quot; &quot;next&quot;; }`; keys: dynamic (efb86bc6351042c7)
- L264 `XF86AudioPrev  { spawn &quot;inir&quot; &quot;mpris&quot; &quot;previous&quot;; }`; keys: dynamic (b3d88b3f8a8797ad)
- L267 `Ctrl+Mod+Space { spawn &quot;inir&quot; &quot;mpris&quot; &quot;playPause&quot;; }`; keys: SUPER+CTRL+SPACE (96fc853d79ecf7bc)
- L268 `Mod+Alt+N      { spawn &quot;inir&quot; &quot;mpris&quot; &quot;next&quot;; }`; keys: SUPER+ALT+N (0f4382d70f39d283)
- L269 `Mod+Alt+P      { spawn &quot;inir&quot; &quot;mpris&quot; &quot;previous&quot;; }`; keys: SUPER+ALT+P (9a5a50564ad8b4bb)
- L270 `Mod+Shift+M    { spawn &quot;inir&quot; &quot;audio&quot; &quot;mute&quot;; }`; keys: SUPER+SHIFT+M (cb2c8a4db050122d)
- L271 `Mod+Shift+P    { spawn &quot;inir&quot; &quot;mpris&quot; &quot;playPause&quot;; }`; keys: SUPER+SHIFT+P (ef5e9e9376b6274a)
- L272 `Mod+Shift+N    { spawn &quot;inir&quot; &quot;mpris&quot; &quot;next&quot;; }`; keys: SUPER+SHIFT+N (8908ad45879e8ab6)
- L273 `Mod+Shift+B    { spawn &quot;inir&quot; &quot;mpris&quot; &quot;previous&quot;; }`; keys: SUPER+SHIFT+B (04e0f3e9ed4c5e18)
- L278 `Alt+Tab { next-window; }`; keys: ALT+TAB (bb7cc350b3f176d5)
- L279 `Alt+Shift+Tab { previous-window; }`; keys: ALT+SHIFT+TAB (0145ca339206eea4)

### modules/background/Background.qml

- L97 `IpcHandler {`; keys: dynamic (3c2ebfad873921d0)

### modules/background/widgets/AbstractBackgroundWidget.qml


### modules/background/widgets/CustomImageWidget.qml


### modules/background/widgets/WidgetManagerPanel.qml


### modules/background/widgets/calendar/CalendarUpcomingWidget.qml


### modules/background/widgets/calendar/MonthCalendarWidget.qml


### modules/background/widgets/clock/ClockWidget.qml


### modules/background/widgets/clock/CookieClock.qml


### modules/background/widgets/imageConverter/ImageConverterWidget.qml


### modules/background/widgets/japaneseTypography/VerticalJapaneseText.qml


### modules/cheatsheet/CheatsheetKeybinds.qml

- L80 `Shortcut {`; keys: dynamic (259a7227cd88226b)
- L81 `sequences: [StandardKey.Find]`; keys: dynamic (df55a93f40c46986)

### modules/common/widgets/CavaWavyLine.qml


### modules/common/widgets/DotGridCanvas.qml


### modules/common/widgets/Graph.qml


### modules/common/widgets/OrganicAudioMotion.qml


### modules/common/widgets/SineCookie.qml


### modules/common/widgets/ToolbarTabBar.qml


### modules/common/widgets/VerticalButtonGroup.qml


### modules/common/widgets/WaveVisualizer.qml


### modules/common/widgets/WavyLine.qml


### modules/ii/overlay/Overlay.qml


### modules/ii/overlay/crosshair/CrosshairContent.qml


### modules/iris/bar/IrisBar.qml

- L65 `IpcHandler {`; keys: dynamic (54acd7ed65eb2d3a)
- L569 `+ AnimeWatch.subtitles.map((t, i) =&gt; &#x27;${t.id}\t${AnimeWatch.subtitleLabel(t, i)}&#x27;).join(&quot;\n&quot;)`; keys: dynamic (9b43d19222b35d54)
- L959 `Shortcut {`; keys: dynamic (2feab4411502c32f)
- L960 `sequence: &quot;Escape&quot;`; keys: ESCAPE (f51b30d995b492cd)
- L965 `Shortcut {`; keys: dynamic (aabbc4a141e71fa5)
- L966 `sequence: &quot;Escape&quot;`; keys: ESCAPE (5970d3cf60042e22)

### modules/iris/bar/IrisIsland.qml


### modules/iris/bar/IrisTools.qml


### modules/iris/components/IrisMotionMeter.qml


### modules/iris/components/IrisVisualizer.qml


### modules/iris/control/IrisControlCenter.qml

- L90 `Shortcut { sequence: &quot;Escape&quot;; onActivated: GlobalStates.controlPanelOpen = false }`; keys: ESCAPE (3fb50c67a9aabedd)

### modules/iris/control/IrisControlGrid.qml


### modules/iris/control/IrisControlOptions.qml


### modules/iris/dock/IrisDock.qml

- L378 `Shortcut { sequence: &quot;Escape&quot;; enabled: window.menuOpen; onActivated: window.menuApp = null }`; keys: ESCAPE (5918911c39f8ca62)

### modules/iris/dock/IrisDockOrder.qml


### modules/iris/edit/IrisWidgetBar.qml

- L30 `Shortcut { sequence: &quot;Ctrl+F&quot;; enabled: root.holdsKeyboard &amp;&amp; !toolbar.searching; onActivated: toolbar.openSearch() }`; keys: CTRL+F (8916037c729d47a4)
- L31 `Shortcut {`; keys: dynamic (ede24d5fdcd841fe)
- L32 `sequence: &quot;Escape&quot;`; keys: ESCAPE (faff9a5f26149e4c)
- L41 `Shortcut { sequence: &quot;Left&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(-1, 0) }`; keys: LEFT (10cf764719a9a92b)
- L42 `Shortcut { sequence: &quot;Right&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(1, 0) }`; keys: RIGHT (062dd7c1c383803a)
- L43 `Shortcut { sequence: &quot;Up&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, -1) }`; keys: UP (214b3ad029a426f7)
- L44 `Shortcut { sequence: &quot;Down&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, 1) }`; keys: DOWN (e1f710e72835f5d4)
- L45 `Shortcut { sequence: &quot;Shift+Left&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(-10, 0) }`; keys: SHIFT+LEFT (e8ae7d7ea163e847)
- L46 `Shortcut { sequence: &quot;Shift+Right&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(10, 0) }`; keys: SHIFT+RIGHT (a439264ea1a4b3cf)
- L47 `Shortcut { sequence: &quot;Shift+Up&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, -10) }`; keys: SHIFT+UP (a2870e029d1e5016)
- L48 `Shortcut { sequence: &quot;Shift+Down&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, 10) }`; keys: SHIFT+DOWN (85c1236ba241c82e)

### modules/iris/field/IrisBlurRegion.qml


### modules/iris/palette/IrisPalette.qml

- L283 `Shortcut {`; keys: dynamic (6547e55ffdddfef1)
- L284 `sequence: &quot;Escape&quot;`; keys: ESCAPE (d07fd33de4bd40da)

### modules/iris/session/IrisSessionScreen.qml

- L71 `Shortcut {`; keys: dynamic (51b93554d15ce49d)
- L73 `sequences: [StandardKey.Cancel]`; keys: dynamic (6dbf6991efd2f44d)

### modules/iris/settings/IrisOptions.qml


### modules/iris/settings/IrisSearch.qml


### modules/iris/settings/IrisSettings.qml

- L355 `Shortcut {`; keys: dynamic (def7fdbd42f02153)
- L356 `sequence: &quot;Escape&quot;`; keys: ESCAPE (de8dc5c5b7822116)
- L365 `Shortcut { sequence: &quot;Ctrl+F&quot;; enabled: GlobalStates.settingsOverlayOpen; onActivated: searchField.forceActiveFocus() }`; keys: CTRL+F (20ff035d879e02da)
- L381 `Shortcut { sequence: &quot;Ctrl+Down&quot;; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.stepSection(1) }`; keys: CTRL+DOWN (fc046130197f7cf0)
- L382 `Shortcut { sequence: &quot;Ctrl+Up&quot;; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.stepSection(-1) }`; keys: CTRL+UP (0d577675e1676731)
- L383 `Shortcut { sequences: [&quot;Alt+Left&quot;, &quot;Ctrl+[&quot;]; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.goBack() }`; keys: ALT+LEFT / CTRL+[ (0fb4f7c89721336e)
- L384 `Shortcut { sequences: [&quot;Alt+Right&quot;, &quot;Ctrl+]&quot;]; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.goForward() }`; keys: ALT+RIGHT (21c853ec6e6dded2)

### modules/iris/sidebar/IrisSidebar.qml

- L151 `Shortcut {`; keys: dynamic (b2c4abc0c0e70204)
- L152 `sequence: &quot;Escape&quot;`; keys: ESCAPE (c5f1bc3eb1886a56)
- L156 `Shortcut { sequence: &quot;Ctrl+E&quot;; enabled: root.open; onActivated: root.editing = !root.editing }`; keys: CTRL+E (d95d160089d1393d)

### modules/iris/stage/IrisStage.qml

- L1403 `Shortcut { sequence: &quot;Escape&quot;; enabled: root.cardOpen; onActivated: root.closeCard() }`; keys: ESCAPE (0deb36a90aa3ba66)

### modules/iris/studio/IrisStudio.qml

- L116 `Shortcut {`; keys: dynamic (28531d9af9bd215a)
- L117 `sequence: &quot;Escape&quot;`; keys: ESCAPE (2c3364fc5d335ce8)
- L124 `Shortcut { sequences: [StandardKey.Undo]; enabled: GlobalStates.irisStudioOpen; onActivated: IrisEditHistory.undo() }`; keys: dynamic (c06931d474f74568)
- L125 `Shortcut { sequences: [StandardKey.Redo, &quot;Ctrl+Shift+Z&quot;]; enabled: GlobalStates.irisStudioOpen; onActivated: IrisEditHistory.redo() }`; keys: CTRL+SHIFT+Z (40c71eca8b16c5b0)
- L126 `Shortcut { sequence: &quot;Ctrl+F&quot;; enabled: GlobalStates.irisStudioOpen; onActivated: searchField.forceActiveFocus() }`; keys: CTRL+F (642cae7af9b0117b)

### modules/iris/style/IrisStyle.qml


### modules/iris/wallpaper/IrisWallpaperPicker.qml

- L629 `+ &#x27;echo &quot;total $(curl -sIL -A &quot;$4&quot; &quot;$3&quot; \| tr -d &quot;\\r&quot; \| awk \&#x27;tolower($1)==&quot;content-length:&quot; { n = $2 } END { print n + 0 }\&#x27;)&quot;; &#x27;`; keys: dynamic (ed1712c188af634e)
- L682 `Shortcut {`; keys: dynamic (0ab1cb5a5af9e7ff)
- L683 `sequence: &quot;Escape&quot;`; keys: ESCAPE (6c7db7f947c852c1)
- L690 `Shortcut { sequence: &quot;Alt+Left&quot;; enabled: root.morphOpen &amp;&amp; !root.online &amp;&amp; root.canGoBack; onActivated: Wallpapers.navigateBack() }`; keys: ALT+LEFT (f8d991d9153ac386)
- L691 `Shortcut { sequence: &quot;Alt+Right&quot;; enabled: root.morphOpen &amp;&amp; !root.online &amp;&amp; root.canGoForward; onActivated: Wallpapers.navigateForward() }`; keys: ALT+RIGHT (634f7015a7d56001)
- L692 `Shortcut { sequence: &quot;Alt+Up&quot;; enabled: root.morphOpen &amp;&amp; !root.online; onActivated: Wallpapers.navigateUp() }`; keys: ALT+UP (d387f126a81eff07)

### modules/iris/widgets/IrisAgendaFace.qml


### modules/mediaControls/BarMediaPopup.qml


### qml/inir/services/MprisController.qml

- L1579 `IpcHandler {`; keys: dynamic (2b163cd768d629fe)

### services/BluetoothStatus.qml

- L28 `IpcHandler {`; keys: dynamic (6a482c7a10e62f49)

### services/DateTime.qml


### services/Events.qml


### services/LyricsService.qml


### services/TimerService.qml


### services/Todo.qml


### services/deferred/AnimeWatch.qml


### services/deferred/NewsService.qml


### qml/inir/modules/iris/bar/IrisBar.qml

- L79 `IpcHandler {`; keys: dynamic (2030edad9c3c0170)
- L803 `+ AnimeWatch.subtitles.map((t, i) =&gt; &#x27;${t.id}\t${AnimeWatch.subtitleLabel(t, i)}&#x27;).join(&quot;\n&quot;)`; keys: dynamic (f043d0bda1f3d476)
- L1233 `Shortcut {`; keys: dynamic (46fdc37b55e905f0)
- L1234 `sequence: &quot;Escape&quot;`; keys: ESCAPE (87099719a355960c)
- L1239 `Shortcut {`; keys: dynamic (a4f108ef3c2ef403)
- L1240 `sequence: &quot;Escape&quot;`; keys: ESCAPE (7ca5ed63ce637444)

### qml/inir/modules/regionSelector/RegionSelectorRouter.qml

- L33 `IpcHandler {`; keys: dynamic (74f8fd44b14413f3)

### qml/components/launcher/spotlight/Main.qml

- L47 `IpcHandler {`; keys: dynamic (9ed9094ff65f2699)

### qml/inir/FullPanels.qml

- L22 `IpcHandler {`; keys: dynamic (ec79026ad1b00ce1)
- L28 `IpcHandler {`; keys: dynamic (6b1dfda1c91dd7e0)

### qml/inir/GlobalStates.qml

- L633 `IpcHandler {`; keys: dynamic (cc768d4f936a7553)

### qml/inir/modules/background/Background.qml

- L88 `IpcHandler {`; keys: dynamic (66a1c5c95cf670aa)

### qml/inir/modules/cheatsheet/Cheatsheet.qml

- L33 `Shortcut {`; keys: dynamic (0d1b7d451e9ac9ef)
- L34 `sequence: StandardKey.Cancel`; keys: dynamic (db28d2ef2216da1c)

### qml/inir/modules/closeConfirm/CloseConfirm.qml

- L52 `IpcHandler {`; keys: dynamic (2d23d89cb53b25f1)

### qml/inir/modules/iris/bar/island/FaceMark.qml

- L33 `+ &#x27;M ${w - k} 0 L ${w - r} 0 Q ${w} 0 ${w} ${r} L ${w} ${k} &#x27;`; keys: dynamic (e5cac783813207c9)
- L34 `+ &#x27;M ${w} ${w - k} L ${w} ${w - r} Q ${w} ${w} ${w - r} ${w} L ${w - k} ${w} &#x27;`; keys: dynamic (5e28f28fe5d53236)
- L35 `+ &#x27;M ${k} ${w} L ${r} ${w} Q 0 ${w} 0 ${w - r} L 0 ${w - k} &#x27;`; keys: dynamic (46091f0053c84e0f)
- L36 `+ &#x27;M ${w * 0.36} ${w * 0.34} L ${w * 0.36} ${w * 0.44} &#x27;`; keys: dynamic (10c0d20dbc02a4b3)
- L37 `+ &#x27;M ${w * 0.64} ${w * 0.34} L ${w * 0.64} ${w * 0.44} &#x27;`; keys: dynamic (1e975f97c7585b29)
- L38 `+ &#x27;M ${w * 0.5} ${w * 0.36} L ${w * 0.5} ${w * 0.56} L ${w * 0.45} ${w * 0.56} &#x27;`; keys: dynamic (9b9bd633f0ad8f3f)
- L39 `+ &#x27;M ${w * 0.34} ${w * 0.68} Q ${w * 0.5} ${w * 0.8} ${w * 0.66} ${w * 0.68}&#x27;`; keys: dynamic (5c6d48ce7e5a1cf3)

### qml/inir/modules/iris/control/IrisControlCenter.qml

- L81 `Shortcut { sequence: &quot;Escape&quot;; onActivated: GlobalStates.controlPanelOpen = false }`; keys: ESCAPE (83e9e1e475f60562)

### qml/inir/modules/iris/critical/IrisDevSims.qml

- L36 `IpcHandler {`; keys: dynamic (5ff8226bcff0f80b)

### qml/inir/modules/iris/dock/IrisDock.qml

- L427 `Shortcut { sequence: &quot;Escape&quot;; enabled: window.menuOpen; onActivated: window.menuApp = null }`; keys: ESCAPE (cc6d6907a95455cd)

### qml/inir/modules/iris/edit/IrisWidgetBar.qml

- L32 `Shortcut { sequence: &quot;Ctrl+F&quot;; enabled: root.holdsKeyboard &amp;&amp; !shelf.searching; onActivated: shelf.openSearch() }`; keys: CTRL+F (d1c221bc104c2a60)
- L33 `Shortcut {`; keys: dynamic (13bc04550cad36ef)
- L34 `sequence: &quot;Escape&quot;`; keys: ESCAPE (45c88a63022ab2ce)
- L42 `Shortcut { sequences: [StandardKey.Undo]; enabled: root.holdsKeyboard &amp;&amp; !shelf.searching; onActivated: DesktopEditHistory.undo() }`; keys: dynamic (ef851ed77266c9ec)
- L43 `Shortcut { sequences: [StandardKey.Redo, &quot;Ctrl+Y&quot;]; enabled: root.holdsKeyboard &amp;&amp; !shelf.searching; onActivated: DesktopEditHistory.redo() }`; keys: CTRL+Y (d8b3694ab733f2a2)
- L45 `Shortcut { sequence: &quot;Left&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(-1, 0) }`; keys: LEFT (28d7f459a1d196b5)
- L46 `Shortcut { sequence: &quot;Right&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(1, 0) }`; keys: RIGHT (5d9af60e39f89a74)
- L47 `Shortcut { sequence: &quot;Up&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, -1) }`; keys: UP (ac38d5da39cadc2c)
- L48 `Shortcut { sequence: &quot;Down&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, 1) }`; keys: DOWN (abb182f2815990bf)
- L49 `Shortcut { sequence: &quot;Shift+Left&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(-10, 0) }`; keys: SHIFT+LEFT (371889a482f6d35b)
- L50 `Shortcut { sequence: &quot;Shift+Right&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(10, 0) }`; keys: SHIFT+RIGHT (cc353e5ee030ac2c)
- L51 `Shortcut { sequence: &quot;Shift+Up&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, -10) }`; keys: SHIFT+UP (41d9522ac8888542)
- L52 `Shortcut { sequence: &quot;Shift+Down&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, 10) }`; keys: SHIFT+DOWN (eb76d4a1a9d60967)

### qml/inir/modules/iris/equalizer/IrisEqualizerPanel.qml

- L56 `Shortcut {`; keys: dynamic (753a8c736cb3220b)
- L57 `sequence: &quot;Escape&quot;`; keys: ESCAPE (de562dfb7b3a29e0)

### qml/inir/modules/iris/lock/IrisLockRehearsal.qml

- L50 `Shortcut {`; keys: dynamic (816ece73b85796f3)
- L51 `sequence: &quot;Escape&quot;`; keys: ESCAPE (657c801b4035ca66)

### qml/inir/modules/iris/orbit/IrisOrbit.qml

- L285 `Shortcut {`; keys: dynamic (2f4b3e53784f4d36)
- L286 `sequence: &quot;Escape&quot;`; keys: ESCAPE (c7056d58f94e8b65)

### qml/inir/modules/iris/palette/IrisPalette.qml

- L324 `Shortcut {`; keys: dynamic (b8328fb2bf6b9f54)
- L325 `sequence: &quot;Escape&quot;`; keys: ESCAPE (1d6a3f778784a177)

### qml/inir/modules/iris/preview/scenes/TextureScene.qml

- L31 `+ &quot; · &quot; + Translation.tr(({ lens: &quot;Lens&quot;, burn: &quot;Burn&quot;, orbs: &quot;Orbs&quot;, beam: &quot;Beam&quot; })[IrisStyle.leakShapeName] ?? &quot;Lens&quot;)`; keys: dynamic (acbbf3bff08fbca4)

### qml/inir/modules/iris/prism/PrismPanel.qml

- L52 `Shortcut { sequences: [&quot;Ctrl+Z&quot;]; enabled: root.active &amp;&amp; IrisOptions.canUndo; onActivated: IrisOptions.undo() }`; keys: CTRL+Z (4f41d0b4f0f57e55)
- L53 `Shortcut { sequences: [&quot;Ctrl+Shift+Z&quot;, &quot;Ctrl+Y&quot;]; enabled: root.active &amp;&amp; IrisOptions.canRedo; onActivated: IrisOptions.redo() }`; keys: CTRL+SHIFT+Z / CTRL+Y (cfa21b39bc181050)

### qml/inir/modules/iris/session/IrisSessionScreen.qml

- L72 `Shortcut {`; keys: dynamic (36cef806055845ac)
- L74 `sequences: [StandardKey.Cancel]`; keys: dynamic (f0d6fa3c6efedefb)

### qml/inir/modules/iris/settings/IrisSettings.qml

- L699 `Shortcut {`; keys: dynamic (0f18e7af43f1abe2)
- L700 `sequence: &quot;Escape&quot;`; keys: ESCAPE (94293e7e01bcbe78)
- L713 `Shortcut { sequence: &quot;Ctrl+F&quot;; enabled: GlobalStates.settingsOverlayOpen; onActivated: searchField.forceActiveFocus() }`; keys: CTRL+F (1ea66530a561e863)
- L715 `Shortcut { sequences: [&quot;Ctrl+Z&quot;]; enabled: GlobalStates.settingsOverlayOpen &amp;&amp; IrisOptions.canUndo; onActivated: IrisOptions.undo() }`; keys: CTRL+Z (c35d9b69c9c22c57)
- L716 `Shortcut { sequences: [&quot;Ctrl+Shift+Z&quot;, &quot;Ctrl+Y&quot;]; enabled: GlobalStates.settingsOverlayOpen &amp;&amp; IrisOptions.canRedo; onActivated: IrisOptions.redo() }`; keys: CTRL+SHIFT+Z / CTRL+Y (40983ad3e0548c18)
- L770 `Shortcut { sequence: &quot;Ctrl+Down&quot;; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.stepSection(1) }`; keys: CTRL+DOWN (54b1b8e836945818)
- L771 `Shortcut { sequence: &quot;Ctrl+Up&quot;; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.stepSection(-1) }`; keys: CTRL+UP (4bb6eb6a81a3b1a9)
- L772 `Shortcut { sequences: [&quot;Alt+Left&quot;, &quot;Ctrl+[&quot;]; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.goBack() }`; keys: ALT+LEFT / CTRL+[ (51e313500ca617bc)
- L773 `Shortcut { sequences: [&quot;Alt+Right&quot;, &quot;Ctrl+]&quot;]; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.goForward() }`; keys: ALT+RIGHT (95cb0613606046f9)

### qml/inir/modules/iris/sidebar/IrisSidebar.qml

- L151 `Shortcut {`; keys: dynamic (8217c1b5314d2d1e)
- L152 `sequence: &quot;Escape&quot;`; keys: ESCAPE (d4dc6fa465cc94d3)
- L156 `Shortcut { sequence: &quot;Ctrl+E&quot;; enabled: root.open; onActivated: root.editing = !root.editing }`; keys: CTRL+E (dbb8f9ac2ded577d)

### qml/inir/modules/iris/stage/IrisStage.qml

- L1879 `Shortcut { sequence: &quot;Escape&quot;; enabled: root.cardOpen; onActivated: root.closeCard() }`; keys: ESCAPE (1f7bd1491f374e8c)

### qml/inir/modules/iris/studio/IrisStudio.qml

- L118 `Shortcut {`; keys: dynamic (54f62b76dc3a6733)
- L119 `sequence: &quot;Escape&quot;`; keys: ESCAPE (773577b9994abc14)
- L126 `Shortcut { sequences: [StandardKey.Undo]; enabled: IrisState.studioOpen; onActivated: IrisEditHistory.undo() }`; keys: dynamic (311c26392719165c)
- L127 `Shortcut { sequences: [StandardKey.Redo, &quot;Ctrl+Shift+Z&quot;]; enabled: IrisState.studioOpen; onActivated: IrisEditHistory.redo() }`; keys: CTRL+SHIFT+Z (c249492a2c31f6dd)
- L128 `Shortcut { sequence: &quot;Ctrl+F&quot;; enabled: IrisState.studioOpen; onActivated: searchField.forceActiveFocus() }`; keys: CTRL+F (eb2d67a713ed426e)

### qml/inir/modules/iris/wallpaper/IrisWallpaperPicker.qml

- L86 `Shortcut {`; keys: dynamic (50cab1605d96ec4a)
- L87 `sequence: &quot;Escape&quot;`; keys: ESCAPE (9dcd578fd9cfd820)
- L91 `Shortcut { sequence: &quot;Alt+Left&quot;; enabled: root.morphOpen &amp;&amp; engine.source === &quot;library&quot; &amp;&amp; engine.canGoBack; onActivated: engine.goBack() }`; keys: ALT+LEFT (96e5075f2ad8a166)
- L92 `Shortcut { sequence: &quot;Alt+Right&quot;; enabled: root.morphOpen &amp;&amp; engine.source === &quot;library&quot; &amp;&amp; engine.canGoForward; onActivated: engine.goForward() }`; keys: ALT+RIGHT (3681acf017fe7d9b)
- L93 `Shortcut { sequence: &quot;Alt+Up&quot;; enabled: root.morphOpen &amp;&amp; engine.source === &quot;library&quot;; onActivated: engine.goUp() }`; keys: ALT+UP (b14273ab208ec7c5)

### qml/inir/modules/iris/wallpaper/WallpaperEngine.qml

- L817 `+ &#x27;echo &quot;total $(curl -sIL -A &quot;$4&quot; &quot;$3&quot; \| tr -d &quot;\\r&quot; \| awk \&#x27;tolower($1)==&quot;content-length:&quot; { n = $2 } END { print n + 0 }\&#x27;)&quot;; &#x27;`; keys: dynamic (665702de48b9ddaf)

### qml/inir/modules/livePins/LivePinFramer.qml

- L66 `Shortcut { sequence: &quot;Escape&quot;; onActivated: framer.close() }`; keys: ESCAPE (548cf167bce3db66)
- L67 `Shortcut { sequences: [&quot;Return&quot;, &quot;Enter&quot;]; onActivated: framer.pin() }`; keys: RETURN / ENTER (65cff00c54190d2a)

### qml/inir/services/Audio.qml

- L493 `IpcHandler {`; keys: dynamic (d98b87e3eaf6a1ae)

### qml/inir/services/Autostart.qml

- L178 `IpcHandler {`; keys: dynamic (775e191005e897ba)

### qml/inir/services/Battery.qml

- L53 `IpcHandler {`; keys: dynamic (255152fe322af8a6)

### qml/inir/services/BluetoothStatus.qml

- L33 `IpcHandler {`; keys: dynamic (0e4af366f96d3e35)

### qml/inir/services/Brightness.qml

- L703 `+ &#x27; &amp;&amp; grim -o &#x27;${StringUtils.shellSingleQuoteEscape(screenScope.screenName)}&#x27; -&#x27;`; keys: dynamic (bea1dba9649b43b5)
- L721 `IpcHandler {`; keys: dynamic (2bfa4257f07eda2e)

### qml/inir/services/DesktopWidgetStacks.qml

- L527 `IpcHandler {`; keys: dynamic (dd88cec9aae1bc0b)

### qml/inir/services/DeviceEvents.qml

- L349 `IpcHandler {`; keys: dynamic (2717c3bea9d36dbd)

### qml/inir/services/GameMode.qml

- L117 `IpcHandler {`; keys: dynamic (9da3b4808763c275)

### qml/inir/services/GlobalActions.qml

- L114 `IpcHandler {`; keys: dynamic (271e4146e5340de0)

### qml/inir/services/Hub.qml

- L489 `IpcHandler {`; keys: dynamic (292ffa186e7258a3)

### qml/inir/services/LivePins.qml

- L150 `IpcHandler {`; keys: dynamic (584417ec29290ec3)

### qml/inir/services/MinimizedWindows.qml

- L294 `IpcHandler {`; keys: dynamic (015cbffb2e5f4fac)

### qml/inir/services/Network.qml

- L321 `IpcHandler {`; keys: dynamic (d4505ec08f9d0873)

### qml/inir/services/Privacy.qml

- L104 `IpcHandler {`; keys: dynamic (9c712e497abbcf96)

### qml/inir/services/Undo.qml

- L77 `IpcHandler {`; keys: dynamic (30c6910123b9fc8b)

### qml/inir/services/Vpn.qml

- L371 `IpcHandler {`; keys: dynamic (9d72bf6e5d7610e7)

### qml/inir/services/WidgetPowerManager.qml

- L112 `IpcHandler {`; keys: dynamic (21ad65d02103d7c6)

### qml/inir/services/YtMusic.qml

- L2262 `IpcHandler {`; keys: dynamic (6618d3ce9fe34136)

### qml/inir/services/deferred/PackageSearch.qml

- L359 `IpcHandler {`; keys: dynamic (68ab05ba53204dce)

### GlobalStates.qml

- L674 `IpcHandler {`; keys: dynamic (0dda5385f9225e8c)

### modules/common/Config.qml


### modules/common/Directories.qml


### modules/common/functions/ColorUtils.qml


### modules/common/functions/StringUtils.qml


### modules/common/widgets/CavaSpectrum.qml


### modules/common/widgets/SettingsSearchRegistry.qml


### modules/common/widgets/WallpaperCrossfader.qml


### modules/shared/cheatsheet/CheatsheetKeybinds.qml

- L82 `Shortcut {`; keys: dynamic (77e82498b993368d)
- L83 `sequences: [StandardKey.Find]`; keys: dynamic (28ef3df61f8f3a25)

### modules/shared/regionSelector/RegionSelectorRouter.qml

- L54 `IpcHandler {`; keys: dynamic (132f5fa545e02f7f)

### services/AppSearch.qml


### services/Booru.qml


### services/Brightness.qml

- L736 `+ &#x27; &amp;&amp; grim -o &#x27;${StringUtils.shellSingleQuoteEscape(screenScope.screenName)}&#x27; -&#x27;`; keys: dynamic (196a8c3e0fe5e644)
- L753 `IpcHandler {`; keys: dynamic (06f64b9a525db150)

### services/CavaTheme.qml


### services/CompositorService.qml


### services/CustomWidgets.qml


### services/DesktopWidgetLayout.qml


### services/DesktopWidgetStacks.qml

- L546 `IpcHandler {`; keys: dynamic (e0d61c437a8ddf28)

### services/GameMode.qml

- L175 `IpcHandler {`; keys: dynamic (87d92a13eced93a1)

### services/GlobalActions.qml

- L117 `IpcHandler {`; keys: dynamic (2cd7e07ce87a5ab6)

### services/HyprlandModel.js

- L5 `+ &quot;local o = {} for _, w in ipairs(hl.get_windows()) do local l = w.layout &quot;`; keys: dynamic (00993e7a0f241d90)

### services/Lume.qml


### services/MprisController.qml

- L1627 `IpcHandler {`; keys: dynamic (1858c03d62277fd8)

### services/Notifications.qml

- L805 `IpcHandler {`; keys: dynamic (c1dfd6f597c334ea)

### services/ScreenTime.qml


### services/Wallhaven.qml


### services/WallpaperLuma.qml


### services/Wallpapers.qml


### services/Weather.qml


### services/WidgetPowerManager.qml

- L114 `IpcHandler {`; keys: dynamic (077f65ba3b0732fd)

### services/WorldClock.qml


### services/deferred/CavaService.qml


### services/deferred/EasyEffects.qml


### services/deferred/LauncherSearch.qml


### services/deferred/PackageSearch.qml

- L260 `IpcHandler {`; keys: dynamic (f8309af97d5419af)

### snowarch/inir-hub:families/iris/edit/IrisEditBar.qml

- L146 `Shortcut { sequences: [&quot;Ctrl+Z&quot;]; enabled: root.present; onActivated: IrisEditHistory.undo() }`; keys: CTRL+Z (285f3f16fdb770ed)
- L147 `Shortcut { sequences: [&quot;Ctrl+Shift+Z&quot;, &quot;Ctrl+Y&quot;]; enabled: root.present; onActivated: IrisEditHistory.redo() }`; keys: CTRL+SHIFT+Z / CTRL+Y (e652188db1b88446)

### snowarch/inir-hub:families/iris/edit/IrisEditStage.qml

- L135 `+ &#x27; L ${x + w} ${y + h - c} A ${c} ${c} 0 0 1 ${x + w - c} ${y + h}&#x27;`; keys: dynamic (6a3cbccc1e155eba)
- L136 `+ &#x27; L ${x + c} ${y + h} A ${c} ${c} 0 0 1 ${x} ${y + h - c}&#x27;`; keys: dynamic (3ca9c5528defdee4)
- L137 `+ &#x27; L ${x} ${y + c} A ${c} ${c} 0 0 1 ${x + c} ${y} Z&#x27;`; keys: dynamic (86e5fa6b8c3b26fa)
- L142 `+ &#x27; C ${x + w - q + s} ${y} ${x + w} ${y + q - s} ${x + w} ${y + q}&#x27;`; keys: dynamic (c61555d5ccac5ead)
- L143 `+ &#x27; L ${x + w} ${y + h - q}&#x27;`; keys: dynamic (0fbf40e55fb7f4ce)
- L144 `+ &#x27; C ${x + w} ${y + h - q + s} ${x + w - q + s} ${y + h} ${x + w - q} ${y + h}&#x27;`; keys: dynamic (dc2fa400e4f77bc6)
- L145 `+ &#x27; L ${x + q} ${y + h}&#x27;`; keys: dynamic (5b12dfd1b6ae150c)
- L146 `+ &#x27; C ${x + q - s} ${y + h} ${x} ${y + h - q + s} ${x} ${y + h - q}&#x27;`; keys: dynamic (306361d526a1da15)
- L147 `+ &#x27; L ${x} ${y + q}&#x27;`; keys: dynamic (6feaf4fd746c068a)
- L148 `+ &#x27; C ${x} ${y + q - s} ${x + q - s} ${y} ${x + q} ${y} Z&#x27;`; keys: dynamic (d5924987d749934c)

### snowarch/inir-hub:families/iris/edit/IrisWidgetBar.qml

- L97 `Shortcut {`; keys: dynamic (988c9f66c73ef16c)
- L98 `sequence: &quot;Ctrl+F&quot;`; keys: CTRL+F (8e71dc1bebaa2fac)
- L106 `Shortcut {`; keys: dynamic (0a75df5dba707775)
- L107 `sequence: &quot;Escape&quot;`; keys: ESCAPE (e57de7f548c0dd50)
- L122 `Shortcut { sequences: [StandardKey.Undo]; enabled: root.holdsKeyboard &amp;&amp; !root.typing; onActivated: DesktopEditHistory.undo() }`; keys: dynamic (ef66354102f4531d)
- L123 `Shortcut { sequences: [StandardKey.Redo, &quot;Ctrl+Y&quot;]; enabled: root.holdsKeyboard &amp;&amp; !root.typing; onActivated: DesktopEditHistory.redo() }`; keys: CTRL+Y (bd1c6c6cdad18a8b)
- L125 `Shortcut { sequence: &quot;Left&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(-1, 0) }`; keys: LEFT (a78659b8f046a9c1)
- L126 `Shortcut { sequence: &quot;Right&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(1, 0) }`; keys: RIGHT (ef1aa82c2fc422fa)
- L127 `Shortcut { sequence: &quot;Up&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, -1) }`; keys: UP (d96df7f33e38d2e0)
- L128 `Shortcut { sequence: &quot;Down&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, 1) }`; keys: DOWN (c33c054e12468fca)
- L129 `Shortcut { sequence: &quot;Shift+Left&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(-10, 0) }`; keys: SHIFT+LEFT (ebb1307aec7af042)
- L130 `Shortcut { sequence: &quot;Shift+Right&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(10, 0) }`; keys: SHIFT+RIGHT (b1652802314ee606)
- L131 `Shortcut { sequence: &quot;Shift+Up&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, -10) }`; keys: SHIFT+UP (8da359041fd154e2)
- L132 `Shortcut { sequence: &quot;Shift+Down&quot;; enabled: root.nudging; onActivated: GlobalStates.desktopWidgetNudge(0, 10) }`; keys: SHIFT+DOWN (362278e6dd8f0f53)
- L133 `Shortcut {`; keys: dynamic (2a084dc22488b716)
- L134 `sequences: [StandardKey.Delete, &quot;Backspace&quot;]`; keys: BACKSPACE (a3bf40b982330997)

### snowarch/inir-hub:families/iris/lock/IrisLockRehearsal.qml

- L52 `Shortcut {`; keys: dynamic (81a94478a7638850)
- L53 `sequence: &quot;Escape&quot;`; keys: ESCAPE (adfdd57116a72961)

### snowarch/inir-hub:families/iris/prism/PrismPanel.qml

- L68 `Shortcut { sequences: [&quot;Ctrl+Z&quot;]; enabled: root.active &amp;&amp; IrisOptions.canUndo; onActivated: IrisOptions.undo() }`; keys: CTRL+Z (dd0aee546127a729)
- L69 `Shortcut { sequences: [&quot;Ctrl+Shift+Z&quot;, &quot;Ctrl+Y&quot;]; enabled: root.active &amp;&amp; IrisOptions.canRedo; onActivated: IrisOptions.redo() }`; keys: CTRL+SHIFT+Z / CTRL+Y (48be3d7251e68ebe)

### snowarch/inir-hub:families/iris/session/IrisSessionScreen.qml

- L73 `Shortcut {`; keys: dynamic (0f4fa359b73b51fc)
- L75 `sequences: [StandardKey.Cancel]`; keys: dynamic (6ed493c4b2464a92)

### snowarch/inir-hub:families/iris/settings/IrisSettings.qml

- L710 `Shortcut {`; keys: dynamic (554f69dd1843f9a9)
- L711 `sequence: &quot;Escape&quot;`; keys: ESCAPE (f8416227bd1f3759)
- L724 `Shortcut { sequence: &quot;Ctrl+F&quot;; enabled: GlobalStates.settingsOverlayOpen; onActivated: searchField.forceActiveFocus() }`; keys: CTRL+F (c748cbf470878d73)
- L726 `Shortcut { sequences: [&quot;Ctrl+Z&quot;]; enabled: GlobalStates.settingsOverlayOpen &amp;&amp; IrisOptions.canUndo; onActivated: IrisOptions.undo() }`; keys: CTRL+Z (0854379538dc10f6)
- L727 `Shortcut { sequences: [&quot;Ctrl+Shift+Z&quot;, &quot;Ctrl+Y&quot;]; enabled: GlobalStates.settingsOverlayOpen &amp;&amp; IrisOptions.canRedo; onActivated: IrisOptions.redo() }`; keys: CTRL+SHIFT+Z / CTRL+Y (6b787bbaa9780341)
- L781 `Shortcut { sequence: &quot;Ctrl+Down&quot;; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.stepSection(1) }`; keys: CTRL+DOWN (abdb321dec4b6b81)
- L782 `Shortcut { sequence: &quot;Ctrl+Up&quot;; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.stepSection(-1) }`; keys: CTRL+UP (956a2a75c9d14b72)
- L783 `Shortcut { sequences: [&quot;Alt+Left&quot;, &quot;Ctrl+[&quot;]; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.goBack() }`; keys: ALT+LEFT / CTRL+[ (dfcc213599483ed3)
- L784 `Shortcut { sequences: [&quot;Alt+Right&quot;, &quot;Ctrl+]&quot;]; enabled: GlobalStates.settingsOverlayOpen; onActivated: root.goForward() }`; keys: ALT+RIGHT (331bc133bbd51e3f)

### snowarch/inir-hub:families/iris/sidebar/IrisSidebar.qml

- L151 `Shortcut {`; keys: dynamic (d0ff5c50f5cd5162)
- L152 `sequence: &quot;Escape&quot;`; keys: ESCAPE (3e5545d5d3c09573)
- L156 `Shortcut { sequence: &quot;Ctrl+E&quot;; enabled: root.open; onActivated: root.editing = !root.editing }`; keys: CTRL+E (c86fd7719b21bfb5)

### snowarch/inir-hub:families/iris/studio/IrisStudio.qml

- L117 `Shortcut {`; keys: dynamic (5cb6f734cf1b1caa)
- L118 `sequence: &quot;Escape&quot;`; keys: ESCAPE (a97d3f703dd57da6)
- L125 `Shortcut { sequences: [StandardKey.Undo]; enabled: IrisState.studioOpen; onActivated: IrisEditHistory.undo() }`; keys: dynamic (f0472a9b74fe9bcf)
- L126 `Shortcut { sequences: [StandardKey.Redo, &quot;Ctrl+Shift+Z&quot;]; enabled: IrisState.studioOpen; onActivated: IrisEditHistory.redo() }`; keys: CTRL+SHIFT+Z (ff68031aafc4525a)
- L127 `Shortcut { sequence: &quot;Ctrl+F&quot;; enabled: IrisState.studioOpen; onActivated: searchField.forceActiveFocus() }`; keys: CTRL+F (a152846fa6c007e1)

### snowarch/inir-hub:families/iris/wallpaper/IrisWallpaperPicker.qml

- L101 `Shortcut { sequence: &quot;Alt+Left&quot;; enabled: root.morphOpen &amp;&amp; engine.source === &quot;library&quot; &amp;&amp; engine.canGoBack; onActivated: engine.goBack() }`; keys: ALT+LEFT (7b881c784dc08698)
- L102 `Shortcut { sequence: &quot;Alt+Right&quot;; enabled: root.morphOpen &amp;&amp; engine.source === &quot;library&quot; &amp;&amp; engine.canGoForward; onActivated: engine.goForward() }`; keys: ALT+RIGHT (cec5c33652b69592)
- L103 `Shortcut { sequence: &quot;Alt+Up&quot;; enabled: root.morphOpen &amp;&amp; engine.source === &quot;library&quot;; onActivated: engine.goUp() }`; keys: ALT+UP (f32ba21f09aaad4b)
