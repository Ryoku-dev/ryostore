# Farsi Fixer

A self-contained Ryoku shell plugin (`farsifix`) for the `topbarGlyph` host built for
bilingual English (`us`) and Persian Windows (`ir(winkeys)`) workflows on Hyprland.

![Farsi Fixer Preview](assets/preview-widget.png)

## Features

- **Bar indicator** (`content/Widget.qml`): displays the active keyboard layout (`EN` / `FA`, accent-tinted when Persian is active).
- **Fixer & Input tab** (`content/Panel.qml`):
  - One-click switch between `EN` and `FA`.
  - Auto-detecting wrong-layout text converter (`sghl jhd\` ⇄ `سلام تایپ`, `اثممخ` ⇄ `hello`) for clipboard or selected text, automatically switching the keyboard layout to match.
- **Defaults & Apps tab** (`content/Panel.qml` + `bin/farsifix-daemon`):
  - Set the global default layout (`EN` / `FA`) for newly opened windows.
  - Per-app keyboard layout rules (`Init` for initial launch layout with per-window memory, or `Lock` to always force a layout on focus — pre-configured for common terminals on `EN` + `Lock`).
  - Quick-pick chips for currently running window classes.
  - Toggleable manual layout-switch alert.

## Optional Keybind

To fix highlighted/copied wrong-layout text in place with a single shortcut, add this
command to **Ryoku Hub > Keybinds** (or `~/.config/hypr/user.lua`):

```lua
hl.bind("SUPER + SHIFT + K", hl.dsp.exec_cmd("~/.local/share/ryoku/plugins/farsifix/bin/farsifix fix --primary --paste"))
```

## What it reads and writes

- Reads Hyprland devices, active window, and window list (`hyprctl devices -j`, `hyprctl activewindow -j`, `hyprctl clients -j`), plus Hyprland's event socket (`$XDG_RUNTIME_DIR/hypr/*/.socket2.sock`).
- Reads and writes Wayland clipboard/primary selection (`wl-paste`, `wl-copy`) and simulates paste (`wtype`) only when triggered via `--paste` outside locked-EN apps.
- Sends desktop notifications via `notify-send` and optional layout switch alerts via `hyprctl notify`.
- Persists plugin state only under `$XDG_STATE_HOME/ryoku/plugins/farsifix/config.json` and a single-instance lock under `$XDG_RUNTIME_DIR/farsifix-auto-layout.lock`.

## Dependencies

Declared in `manifest.json` under `dependencies.commands`:
`python3`, `hyprctl`, `wl-paste`, `wl-copy`, `wtype`, `notify-send`.

## Author

l8PY <304065210+l8PYGIT@users.noreply.github.com>: this plugin is community-made (`official` is false).
