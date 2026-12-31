# Nomarchy

Based on Omarchy by 37signals LLC and Omarchy contributors (https://github.com/basecamp/omarchy).

Nomarchy adapts the [Omarchy](https://github.com/basecamp/omarchy) quattro shell to Ryoku's compositor-neutral platform. It preserves the configurable bar, system panels, application/command menu, notifications, OSD, reminders and plugin host. Its public item ID remains `nomarchy`.

Version 1.2.0 is a modular subshell. Choosing it in Desktop > Subshells sets `subshell = "nomarchy"` and applies its independent bar and the `nomarchy-default` preset, which selects the `nomarchy` launcher, the `nomarchy-system` power menu, the `nomarchy-notifications` card and the `nomarchy-osd` OSD. Choosing its bar alone changes `barStyle`. It supplies no dock, so its preset preserves the independently selected dock. It was measured at this version in the Hyperion lab on 2026-12-01 and downloads are open to Hyperion testers.

## Components and folders

| Path | Responsibility |
|---|---|
| `qml/Scene.qml` | Full-choice notifications, OSD and the optional reminders/emoji/image-picker plugin panels. |
| `qml/components/bar/nomarchy/Main.qml` | Independent bar, its plugin widgets and system panels. It does not own full-choice notification or OSD policy. |
| `qml/components/bar/nomarchy/Settings.qml` | Explicit bar-settings menu, opened through `nomarchy settings`; it does not load the application launcher. |
| `qml/components/launcher/nomarchy/Main.qml` | Independent searchable application/command menu with `show`, `hide`, `toggle` and `stateDump`. |
| `qml/components/launcher/nomarchy/Preview.qml` | Service-free contribution preview. |
| `qml/nomarchy/Runtime.qml` | Shared, reference-counted host and app library; one host when bar and full extras are selected together. Parts chosen on their own prepare the private settings and library without the host, and it keeps the standalone OSD. |
| `qml/components/<kind>/<id>/` | Per-kind wrappers that host one Omarchy plugin unchanged: `osd/nomarchy-osd` (the OSD plugin, fed Ryoku's readings in the payload `omarchy-osd` builds), `notification/nomarchy-notifications` (the notification plugin's `Toast` card, timed by Ryoku) and `powerMenu/nomarchy-system` (the command menu at its System route). The OSD and card stand down while the complete subshell's host shows its own. |
| `qml/Host.qml` | Plugin discovery, isolated plugin APIs, native IPC and lifecycle ownership. |
| `qml/nomarchy/Commons/`, `qml/nomarchy/Ui/` | Shared item modules, imported as `nomarchy.Commons` and `nomarchy.Ui`. |
| `qml/plugins/`, `qml/services/` | First-party plugins and their service APIs. |
| `bin/` | Item-local Omarchy-compatible helpers, lifecycle hooks, safe preference migration and local command runner. |
| `data/` | Default config/menu/templates and retained legacy theme assets. |
| `tests/`, `screenshots/` | Contract, migration, packed and native tests; actual native media and provenance. |

The full entry does not instantiate a bar or application menu. The bar's menu button requests Ryoku's selected launcher; choosing another launcher changes that button's destination. The standalone launcher only acquires the app library and private data preparation. Replacing the bar leaves full-choice notifications and OSD active, and teardown destroys the host's detached plugin services.

Omarchy's image picker is not offered as a wallpaper picker yet: it lists and thumbnails folders with its own script and leaves applying the image to its caller, while a Ryoku picker applies through Ryogami. Omarchy's clipboard picker, lock screen and password card come as parts that use Ryoku's clipboard history, lock and password agent. Its dock (Hyprland floating workspaces only), desktop icons, local-models, camera, fingerprint, Shure MV7+, remote-session, voice, dictation, virtual machine, disk lock, recovery key, system update, desktop widget and menu bar plugins need Omarchy programs Ryoku does not ship and are left out too; `data/upstream/integration.json` gives each reason. The Anduril BlueChip theme is left out because Omarchy offers it only on that machine.

Colours follow `shell.services.Theme` live. Ordinary kit surfaces use the platform's `StyleRect` and canonical logical cuts, adapting to Lithic, Material, Adwaita and Fluent. The menu's Theme entry opens Omarchy's theme picker; picking an Omarchy theme applies its `nomarchy-<theme>` preset through Ryoku. Retained legacy theme files support helper compatibility; they do not select a separate desktop palette.

The shell's text comes from Omarchy's own translation catalogs (`data/default/i18n`) in the language chosen in Ryoku Settings > Time & language; a language Omarchy has no catalog for shows English.

## Omarchy themes

Each of Omarchy's 30 offered themes is a preset, `nomarchy-<theme>` (`nomarchy-tokyo-night`, `nomarchy-catppuccin-latte`, ...), that selects the same parts as `nomarchy-default` and changes the desktop the way picking the theme in Omarchy does: the theme's colour scheme (`nomarchy-<theme>`, from its `colors.toml`), light or dark from its `mode`, and the window borders. The borders come from the theme's own `hyprland.lua` when it ships one, otherwise from Omarchy's `default/themed/hyprland.lua.tpl` (`hyprland_active_border`, else the accent; `hyprland_inactive_border`, else grey `#595959`). Every preset also sets the window keys any theme changes (rounding: Solitude rounds corners; the shadow: Lumon has one) to the theme's value, else `default/hypr/looknfeel.lua`'s. Gradients keep their first colour. Kanagawa's terminal opacity rule has no Ryoku window setting and is left out. Omarchy themes set no fonts (Omarchy picks the font on its own). A preset sets no wallpaper by itself; see the next paragraph. Hub's "Restore my previous look" undoes a theme. `tools/upstream.py derive nomarchy` regenerates the presets (`omarchy-themes`) and schemes (`json-palettes`) from the mirrored `data/themes/` and `data/default/` files.

Omarchy's five retro themes (Omac OS 9, Omac OS X, Omadore 64, Omarchy 95 and Omiga Workbench) bring their colours, control borders and mouse cursors. Appearance > Theme > Get This Theme's Cursors, Icons and Sound downloads the rest from `omacom/omarchy` (MIT) at a fixed commit: app icons, lettering (ChicagoFLF is public domain, Omadore is OFL, MicroKnight is GPL with a font exception) and the startup sound, which is off until you turn it on. All of it is there only while such a theme is on: your own cursor comes back with any other theme or when you switch Nomarchy away, and the icons are added only where you have none of your own. Cursors are drawn with `rsvg-convert`; Hyprland and Umbriel show them, niri only in GTK apps. A cursor you pick in Ryoku Settings meanwhile stays until the next theme change. Their window layouts, title bars, bar arrangement and desktop icons are not ported yet.

Bound and Giants bring their colours, window borders and pictures, and Bound a solid top bar. Not ported yet: Bound's window layout, its bottom bar and the dock in it, Ristretto's window layout and fonts, the Cutout icon set, and the shortcut keys shown on screen.

The portraits in Giants' pictures keep their own licences; several are CC BY or CC BY-SA, and two (Alan Turing and Ken Thompson) are AI-made illustrations. `NOTICE` names each author, licence and source, and getting the pictures shows the names.

Theme pictures are not shipped. Appearance > Background gets the current theme's pictures, or all 107 (147 MB), from Omarchy's own `omacom/omarchy-themes-backgrounds` (MIT) at a fixed commit, each checked against `data/backgrounds.json`; pictures whose owner is someone else are not offered. Switching Nomarchy away puts your own wallpaper back, unless you picked another since.

A theme picture keeps the theme's colours: Ryogami gives Ryoku the picture's colours after every picture, so Nomarchy puts the theme's back while its own picture shows. A wallpaper you choose yourself brings its own colours and a scheme you pick by name stays; switching Nomarchy away gives back both. One limit: picking the scheme "Wallpaper" by hand within 20 seconds of switching away can be undone.

Appearance > Background > Get This Theme's Videos (or all, 129 MB) shows the size, asks, and downloads Omarchy's 14 intro and 8 loop videos that can be offered, from `omacom/omarchy-themes-intros` and `-loops` (MIT) at fixed commits, checked against `data/videos.json`. An intro plays once, in `mpv` over one screen, when its picture is newly chosen; any key or click ends it, so does switching Nomarchy away, Intro Videos Off turns them off, and none plays at login or on the lock screen. They have no sound. A loop takes its picture's place as a Ryogami video wallpaper and follows your Ryogami pause settings (pausing behind a full screen window is off by default there). Videos of others' art are left out, as with the pictures. The Vantablack intro is signed @samdape.

Dictation in the menu is Ryoku's voice typing.

Appearance > Theme > More browses Omarchy's community themes. Only a theme's colour lines and pictures are kept, at the catalogue's commit; configuration files, scripts and links in it are thrown away. They live in `~/.local/share/ryoku/community-parts/nomarchy`.

## Private files and helper compatibility

Configuration is under `$XDG_CONFIG_HOME/ryoku/subshells/nomarchy/`; state is under `$XDG_STATE_HOME/ryoku/subshells/nomarchy/`. `bin/migrate-settings` copies missing files from the legacy `omarchy/` directories in those roots, including missing children of existing directories. Canonical files always win and originals remain in place. The shipped `shell.json` is seeded only when absent. Existing daemon-owned `nomarchy.notifications` and `nomarchy.osd` switches retain their ownership keys.

`OMARCHY_PATH` remains `${XDG_DATA_HOME:-$HOME/.local/share}/ryoku/nomarchy`, a compatibility root containing links into the unpacked item:

| Compatibility path | Item source |
|---|---|
| `bin/` | `bin/` |
| `config/`, `default/`, `themes/` | Corresponding `data/` directories |
| `shell/shell.qml` | `qml/Host.qml` |
| `shell/plugins/`, `shell/services/` | `qml/plugins/`, `qml/services/` |
| `shell/Commons/`, `shell/Ui/` | Corresponding `qml/nomarchy/` modules |

Each contribution runs `activate --prepare` once before reading its private files. This creates only its compatibility data and links. The source-local `run-local` wrapper supplies the item's helper PATH for commands launched by independent panels or menu entries, without relying on globally installed aliases.

Full activation also exposes owned `omarchy` command links in `$XDG_BIN_HOME`; deactivation removes only links pointing into this item's compatibility root. No unowned executable is replaced. The legacy `palette` hook can export the wallpaper palette for command compatibility; QML reads the canonical live palette directly and does not require a generated theme to load.

Third-party plugins keep their original files. `PluginRegistry` stages `qs.Commons` / `qs.Ui` imports as `nomarchy.*` in the item cache, and the existing platform compatibility check gates those plugins. Add Plugin and Browse Plugins take only what Omarchy's plugin marketplace (plugins.omarchy.org) lists and fetch it at the commit listed there (`bin/community_parts.py`) into `~/.local/share/ryoku/community-parts/nomarchy`, which a Store update leaves alone, after saying it is made by others; one switch turns all added plugins off, and an unfinished load leaves them off. Setup > Plugins > Remove All Added Plugins deletes them: use it before removing Nomarchy, which alone still leaves them on disk. Application and notification icons use Ryoku's file-backed resolver.

## Verification and media

[tests/README.md](tests/README.md) documents independent/full/mixed/switch/unload checks and private packed installation. [screenshots/README.md](screenshots/README.md) records native bar/audio/calendar, application menu/search, full/settings, notification and OSD captures, including source and image hashes.

These checks run stock Quickshell with real compositor surfaces and keyboard input in private sessions. The window-manager state is an isolated snapshot, while system/audio buses are unavailable. Physical hardware actions, multiple real outputs, authentication, resource measurements and a complete daemon session still require owner/lab testing.

## Credit and updates

The port tracks Omarchy commit `9bc01e7c`, created by 37signals LLC and Omarchy contributors. Its shared component lineage also credits the [Noctalia Shell](https://github.com/noctalia-dev/noctalia) contributors. [NOTICE](NOTICE) and [LICENSE](LICENSE) preserve their attribution and MIT terms. Nomarchy is Ryoku's adapted work and claims no upstream endorsement. Wallpaper authorship is recorded separately in the capture ledger.

When updating, retain source-relative data paths, the window-manager/service seams, canonical private-file migration, public IDs and separate entries. Upstream `shell/Commons` and `shell/Ui` belong under `qml/nomarchy/`, configs/templates/themes under `data/`, and `qs.Commons` / `qs.Ui` imports become `nomarchy.*`. Qualify `shell.services` imports as `Ryoku`. Keep QtQuick imports at 6.11 where the item owns a `Color` singleton, avoiding the newer QtQuick name collision.

## Protected upstream maintenance

The original source revision described above is historical. Current tracking is
recorded in [data/upstream/integration.json](data/upstream/integration.json).
The [shortcut audit and announcements](data/KEYBINDINGS.md) distinguish working
ports from unported legacy definitions. Daily update PRs preserve local adapters
and contributor history; see the [maintenance guide](../../docs/upstream-maintenance.md).
