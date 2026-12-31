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
| SUPER+Q | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+C | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+E | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SPACE | ryoku-shell launcher | platform | Ryoku-owned chord keeps its canonical action; it opens HakuMenu while hakuspace-hakumenu is the selected launcher. |
| SUPER+B | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SLASH | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+R | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+I | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+N | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+SHIFT+ESCAPE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+V | ryoku-shell clipboard | platform | Ryoku-owned chord keeps its canonical action; it opens HakuSpace&#x27;s clipboard layer while hakuspace-clipboard is selected. |
| SUPER+SHIFT+V | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+K | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+O | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+O | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+TAB | ryoku-shell overview | platform | Ryoku-owned chord keeps its canonical action (the overview); upstream opened HakuMenu here, which Super+Space now opens while hakuspace-hakumenu is selected. |
| SUPER+GRAVE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+Y | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Y | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+E | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Q | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+T | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+T | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+P | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+P | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Z | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+Z | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+Z | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+TAB | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+SHIFT+TAB | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+ALT_L | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+ALT_R | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+W | ryogami wallpaper ui | platform | Ryoku-owned chord keeps its canonical action (the wallpaper picker, HakuSpace&#x27;s while hakuspace-wallpaper is selected); upstream toggled floating here, which stays in Ryoku&#x27;s window bindings. |
| SUPER+SHIFT+W | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+D | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+D | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+A | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+S | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Z | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+A | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+S | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+X | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+GRAVE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MOUSE_DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MOUSE_UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MOUSE:272 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MOUSE:273 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIORAISEVOLUME | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOLOWERVOLUME | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOMUTE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOMICMUTE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86MONBRIGHTNESSUP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86MONBRIGHTNESSDOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIONEXT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOPAUSE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOPLAY | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOPREV | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+F1 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+L | ryoku-shell lock | platform | Ryoku-owned chord keeps its canonical action; the hakuspace-lock contribution draws inside Ryoku&#x27;s lock when selected. |
| SUPER+U | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+EQUAL | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MINUS | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+MOUSE:274 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+MOUSE:274 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+SLASH | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+Q | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+C | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+E | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SPACE | ryoku-shell launcher | platform | Ryoku-owned chord keeps its canonical action; it opens HakuMenu while hakuspace-hakumenu is the selected launcher. |
| SUPER+B | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SLASH | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+R | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+I | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+N | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+SHIFT+ESCAPE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+V | ryoku-shell clipboard | platform | Ryoku-owned chord keeps its canonical action; it opens HakuSpace&#x27;s clipboard layer while hakuspace-clipboard is selected. |
| SUPER+SHIFT+V | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+K | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+O | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+O | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+TAB | ryoku-shell overview | platform | Ryoku-owned chord keeps its canonical action (the overview); upstream opened HakuMenu here, which Super+Space now opens while hakuspace-hakumenu is selected. |
| SUPER+GRAVE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+Y | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Y | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+E | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Q | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+T | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+T | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+P | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+P | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Z | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+Z | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+Z | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+W | ryogami wallpaper ui | platform | Ryoku-owned chord keeps its canonical action (the wallpaper picker, HakuSpace&#x27;s while hakuspace-wallpaper is selected); upstream toggled floating here, which stays in Ryoku&#x27;s window bindings. |
| SUPER+G | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+D | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+D | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+M | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+A | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+S | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+A | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+S | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+WHEELSCROLLDOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+WHEELSCROLLUP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+WHEELSCROLLDOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+WHEELSCROLLUP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+WHEELSCROLLRIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+WHEELSCROLLLEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+WHEELSCROLLRIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+WHEELSCROLLLEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+WHEELSCROLLDOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+WHEELSCROLLUP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+SHIFT+WHEELSCROLLDOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+SHIFT+WHEELSCROLLUP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+1 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+2 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+3 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+4 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+5 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+6 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+7 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+8 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+9 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+1 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+2 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+3 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+4 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+5 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+6 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+7 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+8 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+9 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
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
| dynamic / unnamed | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+TAB | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+SHIFT+TAB | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+R | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| CTRL+ALT+DELETE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+Q | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+C | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+E | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SPACE | ryoku-shell launcher | platform | Ryoku-owned chord keeps its canonical action; it opens HakuMenu while hakuspace-hakumenu is the selected launcher. |
| SUPER+B | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SLASH | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+R | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+I | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+N | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+V | ryoku-shell clipboard | platform | Ryoku-owned chord keeps its canonical action; it opens HakuSpace&#x27;s clipboard layer while hakuspace-clipboard is selected. |
| SUPER+SHIFT+V | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+K | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+O | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+O | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+TAB | ryoku-shell overview | platform | Ryoku-owned chord keeps its canonical action (the overview); upstream opened HakuMenu here, which Super+Space now opens while hakuspace-hakumenu is selected. |
| SUPER+GRAVE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+Y | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Y | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+E | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Q | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+T | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+T | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+P | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+P | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+Z | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+Z | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+CTRL+Z | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+TAB | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+SHIFT+TAB | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+G | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+W | ryogami wallpaper ui | platform | Ryoku-owned chord keeps its canonical action (the wallpaper picker, HakuSpace&#x27;s while hakuspace-wallpaper is selected); upstream toggled floating here, which stays in Ryoku&#x27;s window bindings. |
| SUPER+D | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| ALT+SHIFT+F | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+A | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+S | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+A | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+S | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+1 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+2 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+3 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+4 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+5 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+6 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+7 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+8 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+9 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+1 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+2 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+3 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+4 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+5 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+6 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+7 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+8 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+9 | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+SHIFT+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+LEFT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+RIGHT | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+UP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+ALT+DOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIORAISEVOLUME | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOLOWERVOLUME | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOMUTE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86AUDIOMICMUTE | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86MONBRIGHTNESSUP | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| XF86MONBRIGHTNESSDOWN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| SUPER+RETURN | not ported | excluded | Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku&#x27;s provider catalogue. |
| dynamic / unnamed | not ported | excluded | Upstream&#x27;s image editor needs its ImageMagick backend (image_edit_ctl.py) and is not ported; Ryoshot edits captures. |
| dynamic / unnamed | ryogami wallpaper ui | ported | The quick overlay is the hakuspace-wallpaper picker: Super+W opens it through Ryoku&#x27;s route while it is selected. The workspace view opens from the bar&#x27;s drawer. Ryogami applies, pauses and resumes wallpapers. |
| dynamic / unnamed | not ported | excluded | The Cava underbar is not ported; Ryoku&#x27;s visualizer draws the screen-edge spectrum. |
| dynamic / unnamed | not ported | excluded | The navigation panel and dashboard open from the bar&#x27;s logo (hover or click, per the item&#x27;s Logo trigger setting); Ryoku binds no chord to them. |
| dynamic / unnamed | ryoku-shell launcher | ported | HakuMenu is the hakuspace-hakumenu launcher: Super+Space opens it through Ryoku&#x27;s route while it is selected. |
| dynamic / unnamed | ryoku-shell power | ported | The action layer&#x27;s power flow is the hakuspace-power menu (&#x27;ryoku-shell power&#x27;) and its clipboard flow the hakuspace-clipboard controller (Super+V), each through Ryoku&#x27;s route while selected; its other flows open from the bar. |
| dynamic / unnamed | ryoku-shell launcher | ported | Opens HakuMenu in a mode; Super+Space opens the hakuspace-hakumenu launcher through Ryoku&#x27;s route while it is selected. |
| dynamic / unnamed | not ported | excluded | Ryoku owns idle, lock and suspend on every init system; upstream&#x27;s idle service is not ported. |
| dynamic / unnamed | not ported | excluded | Diagnostics for upstream&#x27;s own Quickshell process; the ShellHealth adapter watches the item without an IPC surface. |
| dynamic / unnamed | not ported | excluded | Upstream&#x27;s Classic/Hikai backend switch, which is not ported. |
| dynamic / unnamed | ryoku-shell overview | ported | The overview is the hakuspace-windows controller: Super+Tab opens it through Ryoku&#x27;s route while it is selected. The switcher steps are the item verbs &#x27;hakuspace windowNext\|windowPrevious\|windowCommit&#x27;. |
| dynamic / unnamed | not ported | excluded | FIFO picker for upstream&#x27;s Rofi-replacement scripts (modules/), which are not ported. |
| dynamic / unnamed | not ported | excluded | &#x27;shell&#x27; is Ryoku&#x27;s own IPC target; reloading and quitting the shell are Ryoku&#x27;s. |
| dynamic / unnamed | ryoku-shell lock | ported | Locking is Ryoku&#x27;s (Super+L); the hakuspace-lock contribution draws inside Ryoku&#x27;s lock process when selected. |
| dynamic / unnamed | not ported | excluded | Volume and brightness keys are Ryoku&#x27;s; the hakuspace-osd contribution shows the level when selected. |
| dynamic / unnamed | not ported | excluded | Upstream file outside this port; Ryoku does not ship it. |
| dynamic / unnamed | qs -c shell ipc call hakuspace taskManager | ported | Item verb &#x27;hakuspace taskManager&#x27; toggles the task manager on the focused screen; bind a chord in Ryoku Settings › Keyboard shortcuts. |
| dynamic / unnamed | ryoku-shell hub open subshell-settings | ported | Upstream&#x27;s Settings panel is replaced by Hub&#x27;s Subshell settings page, rendered from data/settings/hakuspace-settings.json. |
| dynamic / unnamed | qs -c shell ipc call hakuspace tempNote | ported | Item verb &#x27;hakuspace tempNote&#x27; toggles the temporary note on the focused screen; bind a chord in Ryoku Settings › Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call hakuspace notifications | ported | Item verb &#x27;hakuspace notifications&#x27; toggles the notification centre; Do Not Disturb and Clear all are Ryoku&#x27;s notification controls. |
| dynamic / unnamed | not ported | excluded | Upstream file outside this port; Ryoku does not ship it. |
| dynamic / unnamed | qs -c shell ipc call hakuspace windowNext | ported | Hyprland-only global shortcut (Quickshell.Hyprland); ported as the item verb &#x27;hakuspace windowNext&#x27;, which works on every compositor. |
| dynamic / unnamed | qs -c shell ipc call hakuspace windowPrevious | ported | Hyprland-only global shortcut (Quickshell.Hyprland); ported as the item verb &#x27;hakuspace windowPrevious&#x27;. |
| dynamic / unnamed | qs -c shell ipc call hakuspace windowCommit | ported | Hyprland-only global shortcut (Quickshell.Hyprland), committed on key release; ported as the item verb &#x27;hakuspace windowCommit&#x27;. |
| dynamic / unnamed | not ported | excluded | Hikai&#x27;s memory supervisor recycles its own Quickshell process; the item runs inside Ryoku&#x27;s shell and is not ported. |
| dynamic / unnamed | qs -c shell ipc call hakuspace | ported | The item&#x27;s own IPC target (present while a HakuSpace part is loaded): tempNote, taskManager, notifications, windowNext, windowPrevious and windowCommit. Bind chords to them in Ryoku Settings › Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |

## Upstream definitions

### qml/components/shared/Utilities.qml

- L75 `IpcHandler {`; keys: dynamic (2b8cedef56e27cfb)

### qml/hakuspace/components/NavigationPanel.qml

- L1347 `Shortcut {`; keys: dynamic (feec8b91a67360e9)
- L1348 `sequences: [StandardKey.Cancel]`; keys: dynamic (c785612f04a6a429)

### qml/hakuspace/components/hakumenu/HakuMenuRoot.qml

- L115 `Shortcut {`; keys: dynamic (3ff43f9773cfc36c)
- L116 `sequences: [&quot;Ctrl+Left&quot;, &quot;Alt+Left&quot;]`; keys: CTRL+LEFT / ALT+LEFT (acb163d419b5aed6)
- L124 `Shortcut {`; keys: dynamic (d97dc1f29d7262ee)
- L125 `sequences: [&quot;Ctrl+Right&quot;, &quot;Alt+Right&quot;]`; keys: CTRL+RIGHT / ALT+RIGHT (3b6e7c1568a14944)

### qml/hakuspace/components/settings/WallpaperCachePanel.qml

- L108 `+ ((cacheRow.modelData.render \|\| {}).width ? &quot; · &quot; + cacheRow.modelData.render.width + (&quot; &quot; + UiCatalog.icons.close + &quot; &quot;) + cacheRow.modelData.render.height : &quot;&quot;)`; keys: dynamic (bdaa70b94cbb2b85)
- L109 `+ ((cacheRow.modelData.render \|\| {}).fps &gt; 0 ? &quot; · &quot; + Number(Number(cacheRow.modelData.render.fps).toFixed(2)) + &quot; FPS&quot; : &quot;&quot;)`; keys: dynamic (cc9c0a949595fb08)

### qml/hakuspace/components/wallpaper/WallpaperBrowser.qml

- L232 `Shortcut {`; keys: dynamic (3a5f1ab4e2904e3c)
- L233 `sequence: &quot;Tab&quot;`; keys: TAB (4c1fd7730ad937bb)

### src/home/.config/hypr/config/keybinding.lua

- L17 `hl.bind(mainMod .. &quot; + Q&quot;, hl.dsp.exec_cmd(&quot;kitty&quot;))`; keys: SUPER+Q (0b5820ff396816b8)
- L18 `hl.bind(mainMod .. &quot; + C&quot;, hl.dsp.window.close())`; keys: SUPER+C (746388d35d7d8d5c)
- L19 `hl.bind(mainMod .. &quot; + E&quot;, hl.dsp.exec_cmd(&quot;xdg-open $HOME&quot;))`; keys: SUPER+E (dd222aeecec9d237)
- L20 `hl.bind(mainMod .. &quot; + Space&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/launcher.sh drun&quot;))`; keys: SUPER+SPACE (54d98bc9f17e4506)
- L21 `hl.bind(mainMod .. &quot; + B&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/open_browser.sh&quot;))`; keys: SUPER+B (40afb01d7ea98eef)
- L22 `hl.bind(mainMod .. &quot; + SLASH&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/launcher.sh emoji&quot;))`; keys: SUPER+SLASH (942fa597d23a770f)
- L23 `hl.bind(mainMod .. &quot; + R&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/temp_note.sh&quot;))`; keys: SUPER+R (413e8ac7cb32f0af)
- L24 `hl.bind(mainMod .. &quot; + I&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/settings_manager.sh&quot;))`; keys: SUPER+I (88222d1185d5d551)
- L25 `hl.bind(mainMod .. &quot; + N&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/notif.sh toggle&quot;))`; keys: SUPER+N (89eb83008b93036b)
- L26 `hl.bind(mainMod .. &quot; + SHIFT + CTRL + ESCAPE&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/haku_backend.sh --recover-if-hikai&quot;),`; keys: SUPER+CTRL+SHIFT+ESCAPE (171fd61a4fcf5167)
- L29 `hl.bind(mainMod .. &quot; + V&quot;,    hl.dsp.exec_cmd(&quot;$HOME/.local/bin/clipboard_menu.sh&quot;))`; keys: SUPER+V (d2f889f262ac35e3)
- L30 `hl.bind(mainMod .. &quot; + SHIFT + V&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/clipboard_menu.sh --wipe&quot;))`; keys: SUPER+SHIFT+V (5c1aeb3bd6fb950c)
- L31 `hl.bind(mainMod .. &quot; + K&quot;,         hl.dsp.exec_cmd(&quot;$HOME/.local/bin/display_share.sh&quot;))`; keys: SUPER+K (a1d1f83ac4da4f4c)
- L32 `hl.bind(mainMod .. &quot; + O&quot;,         hl.dsp.exec_cmd(&quot;$HOME/.local/bin/record.sh&quot;))`; keys: SUPER+O (9a1d004810e5c299)
- L33 `hl.bind(mainMod .. &quot; + SHIFT + O&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/record.sh --select&quot;))`; keys: SUPER+SHIFT+O (496e1422aaeb8d68)
- L34 `hl.bind(mainMod .. &quot; + TAB&quot;,   hl.dsp.exec_cmd(&quot;$HOME/.local/bin/hakumenu.sh&quot;))`; keys: SUPER+TAB (2b7a663bc8171a0f)
- L35 `hl.bind(mainMod .. &quot; + GRAVE&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/navigation.sh toggle&quot;))`; keys: SUPER+GRAVE (cbbaaa3c1c8032bb)
- L36 `hl.bind(mainMod .. &quot; + Y&quot;,     hl.dsp.exec_cmd(&quot;$HOME/.local/bin/wallpaper_select.sh --simple&quot;))`; keys: SUPER+Y (3064021085b754c9)
- L37 `hl.bind(mainMod .. &quot; + SHIFT + Y&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/wallpaper_select.sh --shell&quot;))`; keys: SUPER+SHIFT+Y (56464e1889c6733e)
- L38 `hl.bind(mainMod .. &quot; + SHIFT + E&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/exit.sh&quot;))`; keys: SUPER+SHIFT+E (9459745ad4e2c83b)
- L39 `hl.bind(mainMod .. &quot; + SHIFT + Q&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/shutdown.sh&quot;))`; keys: SUPER+SHIFT+Q (b5ab024e914dc6d3)
- L41 `hl.bind(mainMod .. &quot; + T&quot;,     hl.dsp.exec_cmd(&quot;$HOME/.local/bin/cava_manager.sh&quot;))`; keys: SUPER+T (46d74d67426f1cd3)
- L42 `hl.bind(mainMod .. &quot; + SHIFT + T&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/cava_manager.sh --position&quot;))`; keys: SUPER+SHIFT+T (822a3ba56ce75b38)
- L43 `hl.bind(mainMod .. &quot; + P&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/screenshot.sh&quot;))`; keys: SUPER+P (fe765120517704e8)
- L44 `hl.bind(mainMod .. &quot; + SHIFT + P&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/screenshot.sh --fullscreen&quot;))`; keys: SUPER+SHIFT+P (8a5978425121aefa)
- L46 `hl.bind(mainMod .. &quot; + SHIFT + Z&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/statusbar_manager.sh --cycle&quot;))`; keys: SUPER+SHIFT+Z (6a23f143d16a1e1d)
- L47 `hl.bind(mainMod .. &quot; + Z&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/taskbar_manager.sh --toggle&quot;))`; keys: SUPER+Z (ac4d2642e6d0e634)
- L48 `hl.bind(mainMod .. &quot; + CTRL + Z&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/statusbar_manager.sh --toggle&quot;))`; keys: SUPER+CTRL+Z (42ecb49f7afeeeba)
- L86 `hl.bind(&quot;ALT + TAB&quot;, function() windowNavigator(&quot;next&quot;) end)`; keys: ALT+TAB (b2553839aee84a87)
- L87 `hl.bind(&quot;ALT + SHIFT + TAB&quot;, function() windowNavigator(&quot;previous&quot;) end)`; keys: ALT+SHIFT+TAB (20d3125fe27a5745)
- L89 `hl.bind(&quot;ALT + ALT_L&quot;, function() windowNavigator(&quot;commit&quot;) end, { release = true, transparent = true, ignore_mods = true, non_consuming = true })`; keys: ALT+ALT_L (d25dbe9ce67558be)
- L90 `hl.bind(&quot;ALT + ALT_R&quot;, function() windowNavigator(&quot;commit&quot;) end, { release = true, transparent = true, ignore_mods = true, non_consuming = true })`; keys: ALT+ALT_R (64588f1c4fdc6d32)
- L93 `hl.bind(mainMod .. &quot; + W&quot;, hl.dsp.window.float({ action = &quot;toggle&quot; }))`; keys: SUPER+W (59c49d20968f2f5e)
- L94 `hl.bind(mainMod .. &quot; + SHIFT + W&quot;, function()`; keys: SUPER+SHIFT+W (10ebc4f7219c22bf)
- L102 `hl.bind(mainMod .. &quot; + F&quot;, hl.dsp.window.fullscreen({ mode = &quot;maximized&quot;, action = &quot;toggle&quot; }))`; keys: SUPER+F (f543095ada9f61e8)
- L103 `hl.bind(mainMod .. &quot; + SHIFT + F&quot;, hl.dsp.window.fullscreen({ mode = &quot;fullscreen&quot;, action = &quot;toggle&quot; }))`; keys: SUPER+SHIFT+F (3d1b27541626b5e1)
- L106 `hl.bind(mainMod .. &quot; + D&quot;, hl.dsp.layout(&quot;colresize +0.1&quot;))`; keys: SUPER+D (40eef5e85669a79d)
- L107 `hl.bind(mainMod .. &quot; + SHIFT + D&quot;, hl.dsp.layout(&quot;colresize -0.1&quot;))`; keys: SUPER+SHIFT+D (c5f9797d6214cec9)
- L109 `hl.bind(mainMod .. &quot; + SHIFT + A&quot;, hl.dsp.layout(&quot;swapcol l&quot;))`; keys: SUPER+SHIFT+A (8ae5765ace5bf696)
- L110 `hl.bind(mainMod .. &quot; + SHIFT + left&quot;, hl.dsp.layout(&quot;swapcol l&quot;))`; keys: SUPER+SHIFT+LEFT (9a06fa4c20b39777)
- L111 `hl.bind(mainMod .. &quot; + SHIFT + S&quot;, hl.dsp.layout(&quot;swapcol r&quot;))`; keys: SUPER+SHIFT+S (f23b64ed7bbc7991)
- L112 `hl.bind(mainMod .. &quot; + SHIFT + right&quot;, hl.dsp.layout(&quot;swapcol r&quot;))`; keys: SUPER+SHIFT+RIGHT (c2eb99a66b7c0c97)
- L113 `hl.bind(mainMod .. &quot; + SHIFT + Z&quot;, hl.dsp.layout(&quot;consume&quot;))`; keys: SUPER+SHIFT+Z (4c8246dd434a4fc2)
- L116 `hl.bind(mainMod .. &quot; + left&quot;,  hl.dsp.focus({ direction = &quot;left&quot; }))`; keys: SUPER+LEFT (26ab518f1e145681)
- L117 `hl.bind(mainMod .. &quot; + right&quot;, hl.dsp.focus({ direction = &quot;right&quot; }))`; keys: SUPER+RIGHT (4b1a7c68764469a7)
- L118 `hl.bind(mainMod .. &quot; + up&quot;,    hl.dsp.focus({ direction = &quot;up&quot; }))`; keys: SUPER+UP (2fc618942c25901c)
- L119 `hl.bind(mainMod .. &quot; + down&quot;,  hl.dsp.focus({ direction = &quot;down&quot; }))`; keys: SUPER+DOWN (66b119004d0128f6)
- L121 `hl.bind(mainMod .. &quot; + A&quot;,     hl.dsp.focus({ direction = &quot;left&quot; }))`; keys: SUPER+A (ac5c47b5d78f5f33)
- L122 `hl.bind(mainMod .. &quot; + S&quot;,     hl.dsp.focus({ direction = &quot;right&quot; }))`; keys: SUPER+S (07d63466bba551cc)
- L128 `hl.bind(mainMod .. &quot; + &quot; .. key,             hl.dsp.focus({ workspace = i}))`; keys: SUPER (bad0ea48464dbc19)
- L129 `hl.bind(mainMod .. &quot; + SHIFT + &quot; .. key,     hl.dsp.window.move({ workspace = i }))`; keys: SUPER+SHIFT (f9699102e8e3ea47)
- L133 `hl.bind(mainMod .. &quot; + X&quot;,             hl.dsp.workspace.toggle_special(&quot;magic&quot;))`; keys: SUPER+X (a05d389e73f10397)
- L134 `hl.bind(mainMod .. &quot; + SHIFT + GRAVE&quot;, hl.dsp.window.move({ workspace = &quot;special:magic&quot; }))`; keys: SUPER+SHIFT+GRAVE (822f346971faaebb)
- L137 `hl.bind(mainMod .. &quot; + mouse_down&quot;, hl.dsp.focus({ workspace = &quot;r+1&quot; }))`; keys: SUPER+MOUSE_DOWN (343228906246eae1)
- L138 `hl.bind(mainMod .. &quot; + mouse_up&quot;,   hl.dsp.focus({ workspace = &quot;r-1&quot; }))`; keys: SUPER+MOUSE_UP (b91456c2a5b0f024)
- L141 `hl.bind(mainMod .. &quot; + mouse:272&quot;, hl.dsp.window.drag(),   { mouse = true })`; keys: SUPER+MOUSE:272 (a74d4875f5cf1498)
- L142 `hl.bind(mainMod .. &quot; + mouse:273&quot;, hl.dsp.window.resize(), { mouse = true })`; keys: SUPER+MOUSE:273 (a03ac5abb02a984c)
- L145 `hl.bind(&quot;XF86AudioRaiseVolume&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/level_control.sh volume-up&quot;),       { locked = true, repeating = true })`; keys: XF86AUDIORAISEVOLUME (384302ef11bb5f2f)
- L146 `hl.bind(&quot;XF86AudioLowerVolume&quot;, hl.dsp.exec_cmd(&quot;$HOME/.local/bin/level_control.sh volume-down&quot;),     { locked = true, repeating = true })`; keys: XF86AUDIOLOWERVOLUME (0e3b8928bdcaa38e)
- L147 `hl.bind(&quot;XF86AudioMute&quot;,        hl.dsp.exec_cmd(&quot;$HOME/.local/bin/level_control.sh volume-mute&quot;),     { locked = true, repeating = true })`; keys: XF86AUDIOMUTE (49bbcb0db420debb)
- L148 `hl.bind(&quot;XF86AudioMicMute&quot;,     hl.dsp.exec_cmd(&quot;$HOME/.local/bin/level_control.sh mic-mute&quot;),        { locked = true, repeating = true })`; keys: XF86AUDIOMICMUTE (a6a34945161e2694)
- L149 `hl.bind(&quot;XF86MonBrightnessUp&quot;,  hl.dsp.exec_cmd(&quot;$HOME/.local/bin/level_control.sh brightness-up&quot;),   { locked = true, repeating = true })`; keys: XF86MONBRIGHTNESSUP (4d9cdff7201c885c)
- L150 `hl.bind(&quot;XF86MonBrightnessDown&quot;,hl.dsp.exec_cmd(&quot;$HOME/.local/bin/level_control.sh brightness-down&quot;), { locked = true, repeating = true })`; keys: XF86MONBRIGHTNESSDOWN (f268118a9aa1bde9)
- L153 `hl.bind(&quot;XF86AudioNext&quot;,  hl.dsp.exec_cmd(&quot;playerctl next&quot;),       { locked = true })`; keys: XF86AUDIONEXT (9a3e1741cf68bf27)
- L154 `hl.bind(&quot;XF86AudioPause&quot;, hl.dsp.exec_cmd(&quot;playerctl play-pause&quot;), { locked = true })`; keys: XF86AUDIOPAUSE (dad782a29e3951bf)
- L155 `hl.bind(&quot;XF86AudioPlay&quot;,  hl.dsp.exec_cmd(&quot;playerctl play-pause&quot;), { locked = true })`; keys: XF86AUDIOPLAY (114b970ed5fc2ba3)
- L156 `hl.bind(&quot;XF86AudioPrev&quot;,  hl.dsp.exec_cmd(&quot;playerctl previous&quot;),   { locked = true })`; keys: XF86AUDIOPREV (8e8b810e90e87758)
- L160 `hl.bind(mainMod .. &quot; + F1&quot;, function ()`; keys: SUPER+F1 (345e80706a2131b8)
- L179 `hl.bind(mainMod .. &quot; + L&quot;, function ()`; keys: SUPER+L (9ec65258814c06fc)
- L230 `hl.bind(mainMod .. &quot; + U&quot;, zoom)`; keys: SUPER+U (1698785701072407)
- L231 `hl.bind(mainMod .. &quot; + equal&quot;, function() zoom(0.5) end)`; keys: SUPER+EQUAL (8ae706bf9f8421e6)
- L232 `hl.bind(mainMod .. &quot; + minus&quot;, function() zoom(-0.5) end)`; keys: SUPER+MINUS (61031d96f728f776)
- L233 `hl.bind(mainMod .. &quot; + mouse:274&quot;, function() zoom(-0.5) end)`; keys: SUPER+MOUSE:274 (998d2ef17a8e73bc)
- L234 `hl.bind(mainMod .. &quot; + SHIFT + mouse:274&quot;, function() zoom(0.5) end)`; keys: SUPER+SHIFT+MOUSE:274 (96fe9144e9db5ca4)

### src/home/.config/mango/bind.conf

- L11 `bind=SUPER+ALT,R,reload_config`; keys: SUPER+ALT+R (2c354dbe4d42e7f9)
- L12 `bind=CTRL+ALT,Delete,quit`; keys: CTRL+ALT+DELETE (05df2fb625de1646)
- L15 `bind=SUPER,Q,spawn,kitty`; keys: SUPER+Q (1c3404152d63fca4)
- L16 `bind=SUPER,C,killclient`; keys: SUPER+C (effb8e1a3bc1d0a1)
- L17 `bind=SUPER,E,spawn,xdg-open $HOME`; keys: SUPER+E (9196a405b69c9c52)
- L18 `bind=SUPER,Space,spawn,$HOME/.local/bin/launcher.sh drun`; keys: SUPER+SPACE (c4151f015d9584bc)
- L19 `bind=SUPER,B,spawn,$HOME/.local/bin/open_browser.sh`; keys: SUPER+B (0bab3a5c7f205216)
- L20 `bind=SUPER,SLASH,spawn,$HOME/.local/bin/launcher.sh emoji`; keys: SUPER+SLASH (34455957a494492b)
- L21 `bind=SUPER,R,spawn,$HOME/.local/bin/temp_note.sh`; keys: SUPER+R (a156555c71008280)
- L22 `bind=SUPER,I,spawn,$HOME/.local/bin/settings_manager.sh`; keys: SUPER+I (12b7bf9e3f04293f)
- L23 `bind=SUPER,N,spawn,$HOME/.local/bin/notif.sh toggle`; keys: SUPER+N (8f980368fef94e40)
- L26 `bind=SUPER,V,spawn,$HOME/.local/bin/clipboard_menu.sh`; keys: SUPER+V (210d44d8610fb716)
- L27 `bind=SUPER+SHIFT,V,spawn,$HOME/.local/bin/clipboard_menu.sh --wipe`; keys: SUPER+SHIFT+V (b6d9f3f14ffaa3fa)
- L28 `bind=SUPER,K,spawn,$HOME/.local/bin/display_share.sh`; keys: SUPER+K (428fcb79e93d3097)
- L29 `bind=SUPER,O,spawn,$HOME/.local/bin/record.sh`; keys: SUPER+O (baf113f4dc71481a)
- L30 `bind=SUPER+SHIFT,O,spawn,$HOME/.local/bin/record.sh --select`; keys: SUPER+SHIFT+O (6e6b1d855ec260b7)
- L31 `bind=SUPER,TAB,spawn,$HOME/.local/bin/hakumenu.sh`; keys: SUPER+TAB (5f9f5edd1a750d69)
- L32 `bind=SUPER,GRAVE,spawn,$HOME/.local/bin/navigation.sh toggle`; keys: SUPER+GRAVE (80a67630d6387aca)
- L33 `bind=SUPER,Y,spawn,$HOME/.local/bin/wallpaper_select.sh --simple`; keys: SUPER+Y (bb98fbe6de499a0f)
- L34 `bind=SUPER+SHIFT,Y,spawn,$HOME/.local/bin/wallpaper_select.sh --shell`; keys: SUPER+SHIFT+Y (7b1a58fb621995d0)
- L35 `bind=SUPER+SHIFT,E,spawn,$HOME/.local/bin/exit.sh`; keys: SUPER+SHIFT+E (cae75de81d775565)
- L36 `bind=SUPER+SHIFT,Q,spawn,$HOME/.local/bin/shutdown.sh`; keys: SUPER+SHIFT+Q (01c19150fb029939)
- L38 `bind=SUPER,T,spawn,$HOME/.local/bin/cava_manager.sh`; keys: SUPER+T (1f6917f27cb18d4a)
- L39 `bind=SUPER+SHIFT,T,spawn,$HOME/.local/bin/cava_manager.sh --position`; keys: SUPER+SHIFT+T (f0b4a15043fb8b47)
- L40 `bind=SUPER,P,spawn,$HOME/.local/bin/screenshot.sh`; keys: SUPER+P (187190c66995e7a8)
- L41 `bind=SUPER+SHIFT,P,spawn,$HOME/.local/bin/screenshot.sh --fullscreen`; keys: SUPER+SHIFT+P (4084afbe59d3885b)
- L43 `bind=SUPER+SHIFT,Z,spawn,$HOME/.local/bin/statusbar_manager.sh --cycle`; keys: SUPER+SHIFT+Z (f345006c6d11d2f1)
- L44 `bind=SUPER,Z,spawn,$HOME/.local/bin/taskbar_manager.sh --toggle`; keys: SUPER+Z (e953d8d53642c740)
- L45 `bind=SUPER+CTRL,Z,spawn,$HOME/.local/bin/statusbar_manager.sh --toggle`; keys: SUPER+CTRL+Z (91fc4f2d3f644a23)
- L48 `bind=ALT,TAB,switcher,all_next`; keys: ALT+TAB (bd4e3341100a59e4)
- L49 `bind=ALT+SHIFT,TAB,switcher,all_prev`; keys: ALT+SHIFT+TAB (d5935f91548e5024)
- L50 `bind=SUPER,G,toggleoverview,1`; keys: SUPER+G (9540b0815660d0e9)
- L52 `bind=SUPER,W,togglefloating`; keys: SUPER+W (16b4bbdcfcd8ace6)
- L54 `bind=SUPER,D,switch_proportion_preset,`; keys: SUPER+D (f05e1f068d6ebbeb)
- L56 `bind=SUPER,F,togglemaximizescreen,`; keys: SUPER+F (5cbad194be268ffe)
- L57 `bind=SUPER+SHIFT,F,togglefullscreen,`; keys: SUPER+SHIFT+F (dbeb641d23d93f0c)
- L58 `bind=ALT+SHIFT,F,togglefakefullscreen,`; keys: ALT+SHIFT+F (99dfe14935021a9a)
- L60 `bind=SUPER,Left,focusdir,left`; keys: SUPER+LEFT (319fafb8eaf57f67)
- L61 `bind=SUPER,Right,focusdir,right`; keys: SUPER+RIGHT (4a020b7d510a7bf0)
- L62 `bind=SUPER,Up,focusdir,up`; keys: SUPER+UP (7978be82706e7126)
- L63 `bind=SUPER,Down,focusdir,down`; keys: SUPER+DOWN (ad72e587d813569c)
- L64 `bind=SUPER,A,focusdir,left`; keys: SUPER+A (e71b6ce86f2a6677)
- L65 `bind=SUPER,S,focusdir,right`; keys: SUPER+S (712f9461765f7ed1)
- L67 `bind=SUPER+SHIFT,A,exchange_client,left`; keys: SUPER+SHIFT+A (d833140c91cfa3cb)
- L68 `bind=SUPER+SHIFT,S,exchange_client,right`; keys: SUPER+SHIFT+S (107ece003230bb17)
- L70 `bind=SUPER,1,view,1,0`; keys: SUPER+1 (4e78d7656c0700c5)
- L71 `bind=SUPER,2,view,2,0`; keys: SUPER+2 (ad3a65ea03275ebd)
- L72 `bind=SUPER,3,view,3,0`; keys: SUPER+3 (1a9faee37198bdad)
- L73 `bind=SUPER,4,view,4,0`; keys: SUPER+4 (f6d0cb45bd7a3b09)
- L74 `bind=SUPER,5,view,5,0`; keys: SUPER+5 (11c771b52d821a8b)
- L75 `bind=SUPER,6,view,6,0`; keys: SUPER+6 (55112ee4de4a1674)
- L76 `bind=SUPER,7,view,7,0`; keys: SUPER+7 (5b4472260492439f)
- L77 `bind=SUPER,8,view,8,0`; keys: SUPER+8 (5c8018fd50741edb)
- L78 `bind=SUPER,9,view,9,0`; keys: SUPER+9 (2978b05eb6f21493)
- L80 `bind=SUPER+SHIFT,1,tag,1,0`; keys: SUPER+SHIFT+1 (759f7c69dba17d6e)
- L81 `bind=SUPER+SHIFT,2,tag,2,0`; keys: SUPER+SHIFT+2 (2a3bc9b557d99e47)
- L82 `bind=SUPER+SHIFT,3,tag,3,0`; keys: SUPER+SHIFT+3 (d6bcd8210bd8dc1e)
- L83 `bind=SUPER+SHIFT,4,tag,4,0`; keys: SUPER+SHIFT+4 (59d45027a950f67f)
- L84 `bind=SUPER+SHIFT,5,tag,5,0`; keys: SUPER+SHIFT+5 (c086e07ad3069a98)
- L85 `bind=SUPER+SHIFT,6,tag,6,0`; keys: SUPER+SHIFT+6 (63c05e038a5f8456)
- L86 `bind=SUPER+SHIFT,7,tag,7,0`; keys: SUPER+SHIFT+7 (5766b00509ecb567)
- L87 `bind=SUPER+SHIFT,8,tag,8,0`; keys: SUPER+SHIFT+8 (f059de9fccd0f346)
- L88 `bind=SUPER+SHIFT,9,tag,9,0`; keys: SUPER+SHIFT+9 (e004098427f30a2b)
- L91 `bind=SUPER+SHIFT,Left,focusmon,left`; keys: SUPER+SHIFT+LEFT (d36ecafd5054be50)
- L92 `bind=SUPER+SHIFT,Right,focusmon,right`; keys: SUPER+SHIFT+RIGHT (801ddde488b0558d)
- L93 `bind=SUPER+SHIFT,Up,focusmon,up`; keys: SUPER+SHIFT+UP (d264cf294e5ba9c7)
- L94 `bind=SUPER+SHIFT,Down,focusmon,down`; keys: SUPER+SHIFT+DOWN (b02b2550906307c3)
- L95 `bind=SUPER+ALT,Left,tagmon,left`; keys: SUPER+ALT+LEFT (d349b6ccb1ff1959)
- L96 `bind=SUPER+ALT,Right,tagmon,right`; keys: SUPER+ALT+RIGHT (2e2d2bd065820ded)
- L97 `bind=SUPER+ALT,Up,tagmon,up`; keys: SUPER+ALT+UP (90e750270a28ba7e)
- L98 `bind=SUPER+ALT,Down,tagmon,down`; keys: SUPER+ALT+DOWN (56edb460a8583415)
- L124 `bind=none,XF86AudioRaiseVolume,spawn,$HOME/.local/bin/level_control.sh volume-up`; keys: XF86AUDIORAISEVOLUME (ea23ae40d3ab7859)
- L125 `bind=none,XF86AudioLowerVolume,spawn,$HOME/.local/bin/level_control.sh volume-down`; keys: XF86AUDIOLOWERVOLUME (41a7152f82af7c24)
- L126 `bind=none,XF86AudioMute,spawn,$HOME/.local/bin/level_control.sh volume-mute`; keys: XF86AUDIOMUTE (f43767a454d2f7af)
- L127 `bind=none,XF86AudioMicMute,spawn,$HOME/.local/bin/level_control.sh mic-mute`; keys: XF86AUDIOMICMUTE (88266d738f143828)
- L128 `bind=none,XF86MonBrightnessUp,spawn,$HOME/.local/bin/level_control.sh brightness-up`; keys: XF86MONBRIGHTNESSUP (7601d2d6e86833bf)
- L129 `bind=none,XF86MonBrightnessDown,spawn,$HOME/.local/bin/level_control.sh brightness-down`; keys: XF86MONBRIGHTNESSDOWN (1707e3d0b5574af9)

### src/home/.config/niri/keybinds.kdl

- L11 `Mod+Shift+Slash { show-hotkey-overlay; }`; keys: SUPER+SHIFT+SLASH (7bbd7973e6f7e3ae)
- L14 `Mod+Q            hotkey-overlay-title=&quot;Open a Terminal: kitty&quot; { spawn &quot;kitty&quot;; }`; keys: SUPER+Q (0ba2f5335ed0ff83)
- L15 `Mod+C            repeat=false { close-window; }`; keys: SUPER+C (e5c6bd3f674d333e)
- L16 `Mod+E            hotkey-overlay-title=&quot;Open File Manager&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;xdg-open \&quot;$HOME\&quot;&quot;; }`; keys: SUPER+E (bbb01c5b620c59dd)
- L17 `Mod+Space        hotkey-overlay-title=&quot;Run Application Menu&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/launcher.sh drun&quot;; }`; keys: SUPER+SPACE (4f51b6e63a3816da)
- L18 `Mod+B            hotkey-overlay-title=&quot;Open Browser&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/open_browser.sh&quot;; }`; keys: SUPER+B (ee0c20c40adc3227)
- L19 `Mod+Slash        hotkey-overlay-title=&quot;Open Emoji Menu&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/launcher.sh emoji&quot;; }`; keys: SUPER+SLASH (c7adec491a3301de)
- L20 `Mod+R            repeat=false hotkey-overlay-title=&quot;Toggle Temp Note&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/temp_note.sh&quot;; }`; keys: SUPER+R (79f95f84c0d53d3f)
- L21 `Mod+I            hotkey-overlay-title=&quot;Settings&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/settings_manager.sh&quot;; }`; keys: SUPER+I (cd100238dd4a94ed)
- L22 `Mod+N            hotkey-overlay-title=&quot;Open Notification Center&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/notif.sh toggle&quot;; }`; keys: SUPER+N (ceba6d176ea82ecf)
- L23 `Super+Shift+Ctrl+Escape repeat=false allow-inhibiting=false hotkey-overlay-title=&quot;Emergency fallback to Classic&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/haku_backend.sh --recover-if-hikai&quot;; }`; keys: SUPER+CTRL+SHIFT+ESCAPE (7560e0ace632c3f2)
- L25 `Mod+V            hotkey-overlay-title=&quot;Clipboard Menu&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/clipboard_menu.sh&quot;; }`; keys: SUPER+V (23b124bee82c6898)
- L26 `Mod+Shift+V      hotkey-overlay-title=&quot;Wipe Clipboard&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/clipboard_menu.sh --wipe&quot;; }`; keys: SUPER+SHIFT+V (b4a3083819f64c28)
- L27 `Mod+K            hotkey-overlay-title=&quot;Screen Share&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/display_share.sh&quot;; }`; keys: SUPER+K (253d557e6895301c)
- L28 `Mod+O            hotkey-overlay-title=&quot;Record Screen&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/record.sh&quot;; }`; keys: SUPER+O (e77f16c91c2683f3)
- L29 `Mod+Shift+O      hotkey-overlay-title=&quot;Record Screen (Select)&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/record.sh --select&quot;; }`; keys: SUPER+SHIFT+O (9bccfb4050082ee5)
- L30 `Mod+Tab          hotkey-overlay-title=&quot;Haku Menu&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/hakumenu.sh&quot;; }`; keys: SUPER+TAB (f3e9fb9cd380c24a)
- L31 `Mod+Grave        hotkey-overlay-title=&quot;Hikai Navigation&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/navigation.sh toggle&quot;; }`; keys: SUPER+GRAVE (6d0d9d3d54de384a)
- L32 `Mod+Y            hotkey-overlay-title=&quot;Wallpaper Simple&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/wallpaper_select.sh --simple&quot;; }`; keys: SUPER+Y (30dd198d1fe04ed8)
- L33 `Mod+Shift+Y      hotkey-overlay-title=&quot;Wallpaper Shell&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/wallpaper_select.sh --shell&quot;; }`; keys: SUPER+SHIFT+Y (e37af55e83a1bdd2)
- L34 `Mod+Shift+E      hotkey-overlay-title=&quot;Exit Session&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/exit.sh&quot;; }`; keys: SUPER+SHIFT+E (59612f0066a93b7a)
- L35 `Mod+Shift+Q      hotkey-overlay-title=&quot;Power Menu&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/shutdown.sh&quot;; }`; keys: SUPER+SHIFT+Q (909b668bcc2aeb4b)
- L37 `Mod+T            hotkey-overlay-title=&quot;Cava Underbar&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/cava_manager.sh&quot;; }`; keys: SUPER+T (4d9c224f13a7cae1)
- L38 `Mod+Shift+T      hotkey-overlay-title=&quot;Toggle Cava Position&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/cava_manager.sh --position&quot;; }`; keys: SUPER+SHIFT+T (ab66c8c1b7d537a5)
- L39 `Mod+P            repeat=false hotkey-overlay-title=&quot;Screenshot Region&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/screenshot.sh&quot;; }`; keys: SUPER+P (d8bfac2510a37408)
- L40 `Mod+Shift+P      repeat=false hotkey-overlay-title=&quot;Screenshot Fullscreen&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/screenshot.sh --fullscreen&quot;; }`; keys: SUPER+SHIFT+P (ac2e44b10379dfd9)
- L42 `Mod+Shift+Z      hotkey-overlay-title=&quot;Cycle Statusbar Mode&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/statusbar_manager.sh --cycle&quot;; }`; keys: SUPER+SHIFT+Z (f6ead235b0e81366)
- L43 `Mod+Z            hotkey-overlay-title=&quot;Toggle Taskbar&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/taskbar_manager.sh --toggle&quot;; }`; keys: SUPER+Z (7088a9ad1999b186)
- L44 `Mod+Ctrl+Z       hotkey-overlay-title=&quot;Toggle Statusbar&quot; { spawn &quot;sh&quot; &quot;-c&quot; &quot;$HOME/.local/bin/statusbar_manager.sh --toggle&quot;; }`; keys: SUPER+CTRL+Z (5a9b27dcf2d6c224)
- L47 `Mod+W            { toggle-window-floating; }`; keys: SUPER+W (d6f83ef89732c5f1)
- L48 `Mod+G            repeat=false { toggle-overview; }`; keys: SUPER+G (3dd3c1134abf5a22)
- L50 `Mod+D            { set-column-width &quot;+10%&quot;; }`; keys: SUPER+D (92607a48b54ba3cc)
- L51 `Mod+Shift+D      { set-column-width &quot;-10%&quot;; }`; keys: SUPER+SHIFT+D (c44f9ebd332ea953)
- L53 `Mod+F            { maximize-column; }`; keys: SUPER+F (66b042c7f879213a)
- L54 `Mod+Shift+F      { fullscreen-window; }`; keys: SUPER+SHIFT+F (3a33830ce5e5912d)
- L55 `Mod+Alt+F        { maximize-window-to-edges; }`; keys: SUPER+ALT+F (74dd6ac1db253ab9)
- L56 `Mod+M            { maximize-window-to-edges; }`; keys: SUPER+M (e9ec4317f14afab8)
- L58 `Mod+Left  { focus-column-left; }`; keys: SUPER+LEFT (19c081a4228943e6)
- L59 `Mod+A     { focus-column-left; }`; keys: SUPER+A (56152821fe727446)
- L60 `Mod+Down  { focus-window-down; }`; keys: SUPER+DOWN (04d033fb36a416d9)
- L61 `Mod+Up    { focus-window-up; }`; keys: SUPER+UP (4be31f01961cc097)
- L62 `Mod+Right { focus-column-right; }`; keys: SUPER+RIGHT (a97838b431e62e99)
- L63 `Mod+S     { focus-column-right; }`; keys: SUPER+S (1d2192e501f1823a)
- L65 `Mod+Shift+A     { move-column-left; }`; keys: SUPER+SHIFT+A (80a2d85043ee4d93)
- L66 `Mod+Shift+S     { move-column-right; }`; keys: SUPER+SHIFT+S (8132cfd16f2ff994)
- L67 `Mod+Shift+Left  { move-column-left; }`; keys: SUPER+SHIFT+LEFT (1389c835ef6599d4)
- L68 `Mod+Shift+Down  { move-window-down; }`; keys: SUPER+SHIFT+DOWN (5ece292a3ce8d6a3)
- L69 `Mod+Shift+Up    { move-window-up; }`; keys: SUPER+SHIFT+UP (3abc3fe9b5792c2f)
- L70 `Mod+Shift+Right { move-column-right; }`; keys: SUPER+SHIFT+RIGHT (9f5b4ca898027865)
- L73 `Mod+WheelScrollDown      cooldown-ms=150 { focus-workspace-down; }`; keys: SUPER+WHEELSCROLLDOWN (ddba3532c176e85a)
- L74 `Mod+WheelScrollUp        cooldown-ms=150 { focus-workspace-up; }`; keys: SUPER+WHEELSCROLLUP (31a2af04b0613b81)
- L75 `Mod+Ctrl+WheelScrollDown cooldown-ms=150 { move-column-to-workspace-down; }`; keys: SUPER+CTRL+WHEELSCROLLDOWN (0751fefa3cf44fc8)
- L76 `Mod+Ctrl+WheelScrollUp   cooldown-ms=150 { move-column-to-workspace-up; }`; keys: SUPER+CTRL+WHEELSCROLLUP (25a63ff3ad5bf80a)
- L78 `Mod+WheelScrollRight      { focus-column-right; }`; keys: SUPER+WHEELSCROLLRIGHT (235284aad8361cc0)
- L79 `Mod+WheelScrollLeft       { focus-column-left; }`; keys: SUPER+WHEELSCROLLLEFT (a1a8af0e1a30a404)
- L80 `Mod+Ctrl+WheelScrollRight { move-column-right; }`; keys: SUPER+CTRL+WHEELSCROLLRIGHT (04361f8ed5def3c0)
- L81 `Mod+Ctrl+WheelScrollLeft  { move-column-left; }`; keys: SUPER+CTRL+WHEELSCROLLLEFT (5c818cacd4ea08f1)
- L83 `Mod+Shift+WheelScrollDown      { focus-column-right; }`; keys: SUPER+SHIFT+WHEELSCROLLDOWN (a38631ec49b25d06)
- L84 `Mod+Shift+WheelScrollUp        { focus-column-left; }`; keys: SUPER+SHIFT+WHEELSCROLLUP (b3a9c5f647049530)
- L85 `Mod+Ctrl+Shift+WheelScrollDown { move-column-right; }`; keys: SUPER+CTRL+SHIFT+WHEELSCROLLDOWN (2e8815a11b5dcf4a)
- L86 `Mod+Ctrl+Shift+WheelScrollUp   { move-column-left; }`; keys: SUPER+CTRL+SHIFT+WHEELSCROLLUP (160069d9ccdbc6bb)
- L89 `Mod+1 { focus-workspace 1; }`; keys: SUPER+1 (653e452f786bd058)
- L90 `Mod+2 { focus-workspace 2; }`; keys: SUPER+2 (d60b24e814f54d8d)
- L91 `Mod+3 { focus-workspace 3; }`; keys: SUPER+3 (192ef2e614d34e5e)
- L92 `Mod+4 { focus-workspace 4; }`; keys: SUPER+4 (d720e6561c431bff)
- L93 `Mod+5 { focus-workspace 5; }`; keys: SUPER+5 (f88f8f5e420bf9c5)
- L94 `Mod+6 { focus-workspace 6; }`; keys: SUPER+6 (3c88ac7dbefa2220)
- L95 `Mod+7 { focus-workspace 7; }`; keys: SUPER+7 (6241996f9f4f8ff5)
- L96 `Mod+8 { focus-workspace 8; }`; keys: SUPER+8 (b73402c35be1dd4b)
- L97 `Mod+9 { focus-workspace 9; }`; keys: SUPER+9 (74d20acece9fe095)
- L98 `Mod+Shift+1 { move-column-to-workspace 1; }`; keys: SUPER+SHIFT+1 (c5561d0c31be39b2)
- L99 `Mod+Shift+2 { move-column-to-workspace 2; }`; keys: SUPER+SHIFT+2 (73babc5c40635e1d)
- L100 `Mod+Shift+3 { move-column-to-workspace 3; }`; keys: SUPER+SHIFT+3 (78aa7d938657c19e)
- L101 `Mod+Shift+4 { move-column-to-workspace 4; }`; keys: SUPER+SHIFT+4 (acb172d146f6f360)
- L102 `Mod+Shift+5 { move-column-to-workspace 5; }`; keys: SUPER+SHIFT+5 (1c9c28b632ced23b)
- L103 `Mod+Shift+6 { move-column-to-workspace 6; }`; keys: SUPER+SHIFT+6 (3f704bc383fbfe48)
- L104 `Mod+Shift+7 { move-column-to-workspace 7; }`; keys: SUPER+SHIFT+7 (8c7491127883f50d)
- L105 `Mod+Shift+8 { move-column-to-workspace 8; }`; keys: SUPER+SHIFT+8 (76aad6fe091bd528)
- L106 `Mod+Shift+9 { move-column-to-workspace 9; }`; keys: SUPER+SHIFT+9 (98f7ab0d6df6e16b)
- L109 `XF86AudioRaiseVolume allow-when-locked=true { spawn-sh &quot;$HOME/.local/bin/level_control.sh volume-up&quot;; }`; keys: dynamic (abfc143ea04e7e2c)
- L110 `XF86AudioLowerVolume allow-when-locked=true { spawn-sh &quot;$HOME/.local/bin/level_control.sh volume-down&quot;; }`; keys: dynamic (375b9827f7e615ec)
- L111 `XF86AudioMute        allow-when-locked=true { spawn-sh &quot;$HOME/.local/bin/level_control.sh volume-mute&quot;; }`; keys: dynamic (c8f7402aae80a552)
- L112 `XF86AudioMicMute     allow-when-locked=true { spawn-sh &quot;$HOME/.local/bin/level_control.sh mic-mute&quot;; }`; keys: dynamic (f09567a03506cc03)
- L114 `XF86AudioPlay        allow-when-locked=true { spawn-sh &quot;playerctl play-pause&quot;; }`; keys: dynamic (a0aba97985d3853a)
- L115 `XF86AudioPause       allow-when-locked=true { spawn-sh &quot;playerctl play-pause&quot;; }`; keys: dynamic (9ede19d72cceafee)
- L116 `XF86AudioStop        allow-when-locked=true { spawn-sh &quot;playerctl stop&quot;; }`; keys: dynamic (c5bea543810e61f6)
- L117 `XF86AudioPrev        allow-when-locked=true { spawn-sh &quot;playerctl previous&quot;; }`; keys: dynamic (5694351f981f57c8)
- L118 `XF86AudioNext        allow-when-locked=true { spawn-sh &quot;playerctl next&quot;; }`; keys: dynamic (dfaa029c1a6f59e6)
- L120 `XF86MonBrightnessUp allow-when-locked=true { spawn-sh &quot;$HOME/.local/bin/level_control.sh brightness-up&quot;; }`; keys: dynamic (f15ed3214d709a9d)
- L121 `XF86MonBrightnessDown allow-when-locked=true { spawn-sh &quot;$HOME/.local/bin/level_control.sh brightness-down&quot;; }`; keys: dynamic (a859f96ed30476b2)
- L126 `Alt+Tab { next-window scope=&quot;all&quot;; }`; keys: ALT+TAB (9632af1aa1a86530)
- L127 `Alt+Shift+Tab { previous-window scope=&quot;all&quot;; }`; keys: ALT+SHIFT+TAB (1e1ada7af6a89b8a)

### src/home/.config/quickshell/hakuspace/components/MemoryMaintenanceHost.qml

- L36 `IpcHandler {`; keys: dynamic (4cded0008f2d8cb5)

### src/home/.config/quickshell/hakuspace/ipc/MediaIpc.qml

- L10 `IpcHandler {`; keys: dynamic (279c7edc61f12ce6)
- L18 `IpcHandler {`; keys: dynamic (70173e6533d5508f)
- L46 `IpcHandler {`; keys: dynamic (0f264b651e641101)

### src/home/.config/quickshell/hakuspace/ipc/NavigationIpc.qml

- L9 `IpcHandler {`; keys: dynamic (1799f09433c6bdfa)
- L76 `IpcHandler {`; keys: dynamic (c28eb8e6ae3b4f4e)
- L95 `IpcHandler {`; keys: dynamic (dc056889ba11ae48)
- L128 `IpcHandler {`; keys: dynamic (9f4d86a389e3eb4f)

### src/home/.config/quickshell/hakuspace/ipc/SystemIpc.qml

- L17 `IpcHandler {`; keys: dynamic (149de784ba5b4a1f)
- L27 `IpcHandler {`; keys: dynamic (6a79834b5d443351)
- L34 `IpcHandler {`; keys: dynamic (df4f2054b696de8e)
- L46 `IpcHandler {`; keys: dynamic (1f6815e476b2f4a2)
- L59 `IpcHandler {`; keys: dynamic (67b13123fc52a118)
- L72 `IpcHandler {`; keys: dynamic (230c7b0da2846e6b)
- L90 `IpcHandler {`; keys: dynamic (ce0b202e2cc61431)
- L98 `IpcHandler {`; keys: dynamic (64d7682804ba494d)

### src/home/.config/quickshell/hakuspace/ipc/UtilityIpc.qml

- L14 `IpcHandler {`; keys: dynamic (a2ef7940a3ff01a5)
- L28 `IpcHandler {`; keys: dynamic (ebbda9bed9adbc85)
- L53 `IpcHandler {`; keys: dynamic (95e53a60097301f5)
- L76 `IpcHandler {`; keys: dynamic (050ed709c769ffad)
- L85 `IpcHandler {`; keys: dynamic (d1af9af1cac146c9)
- L101 `IpcHandler {`; keys: dynamic (7e1f418fa4d9910b)

### src/home/.config/quickshell/hakuspace/services/WindowNavigator.qml

- L49 `GlobalShortcut {`; keys: dynamic (3b433c6a2fe80108)
- L54 `GlobalShortcut {`; keys: dynamic (1661cd54a14c5aa2)
- L59 `GlobalShortcut {`; keys: dynamic (2880a19f75170803)

### src/home/hakucfg/wm/niri-custom.kdl

- L20 `Mod+Return { spawn &quot;kitty&quot;; }`; keys: SUPER+RETURN (384a2d0d1a88318c)
