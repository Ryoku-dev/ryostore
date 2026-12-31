# Imi

Based on ii-p3drovfx by P3DROVFX (https://github.com/P3DROVFX/ii-p3drovfx).

Imi 2.3.0 is an installable subshell whose bar, dock, notification card,
volume and brightness pill, password prompt, session screen and recording card
are each selectable on their own. Its optional implementation lives in this item; Ryoku
supplies the platform, loaders, shared state and desktop services. Kairos
remains part of Ryoku. The faithful ii-p3drovfx port is a separate item; Imi
keeps its own derivation.

## Live desktop appearance

Common and dock appearance adapters forward the same shared roles/cuts. Private palette editing pages and an unused swatch picker are removed. The ResourceUsage compatibility adapter forwards the platform sampler and demand. Shape masks, media art, clocks and device hue/temperature inputs keep their data geometry.

Style, colour source, contrast, tint and light/dark mode follow Ryoku Settings
live. Layout and content options remain item-specific. See
[the Hyperion validation record](tests/validation.md) and
[all current images](screenshots/README.md).

## Choose the whole desktop or individual parts

| Kind | Id | Entry |
|---|---|---|
| bar | `imi` | `qml/components/bar/imi/Main.qml` |
| dock | `ii` (Imi) | `qml/components/dock/ii/Main.qml` |
| notification | `imi-notification` (Imi Card) | `qml/components/notification/imi-notification/Main.qml` |
| osd | `imi-osd` (Imi Pill) | `qml/components/osd/imi-osd/Main.qml` |
| polkit | `imi-polkit` (Imi Prompt) | `qml/components/polkit/imi-polkit/Main.qml` |
| powerMenu | `imi-session` (Imi Session) | `qml/components/powerMenu/imi-session/Main.qml` |
| recording | `imi-recording` (Imi Recording Card) | `qml/components/recording/imi-recording/Main.qml` |
| preset | `imi-default` | `data/presets/imi-default.json` |

- Desktop > Subshells > Imi applies `imi-default`: Imi's bar, sidebars and
  supporting surfaces (the extras Scene), plus its dock, notification card,
  pill, password prompt and session screen.
- Appearance > Bar selects only Imi's bar. Replacing it later keeps the selected
  full subshell's extras.
- Appearance > Dock selects only Imi's dock, labelled Imi with the existing `ii`
  contribution id. Dock placement, pins and design preferences keep their values.
- The notification card and the pill draw in Ryoku's notification column and
  OSD window from the values Ryoku passes in, following Imi's notification zoom
  and OSD style settings. While Imi's bar is loaded and nothing or Imi's own
  design is selected for that kind, the bar draws its full popups and OSD (the
  expanded volume panel, device switcher and island pills included) and these
  parts stay empty. When another item's design is selected, the bar leaves that
  surface to it (`Runtime.barDraws`).
- The session screen answers `ryoku-shell power` and Imi's own session buttons.
  Without it, those buttons open the power menu chosen in Hub, unless Imi's
  island draws the session menu itself.
- The password prompt is loaded by Ryoku only while a request is open; the
  daemon stays the PolicyKit agent.
- Imi contains no separate app launcher. Search opens the user's selected
  launcher; the workspace button opens Ryoku's overview. Applying Imi preserves
  the launcher selection.

The bundle identity is `shell.json` `subshell`; the independent bar uses
`barStyle`. The dock uses `dock.design`, the others `designs.<kind>`. They do
not infer each other's state.

## Folder map

```text
imi/
├── item.toml                # Entries, preset, requirements and preview groups
├── manifest.json            # Generated file hashes
├── bin/migrate-settings     # Preserve legacy settings on first use
├── qml/
│   ├── Scene.qml            # Full-bundle extras only, hosted once
│   ├── components/          # Parts selectable on their own, one folder each
│   ├── GlobalStates.qml     # Cross-surface state and compatibility actions
│   ├── bar/
│   │   ├── Main.qml         # Independent bar and feedback lifecycle
│   │   ├── Bar.qml          # Horizontal bar
│   │   ├── vertical/        # Vertical bar
│   │   ├── widgets/         # Bar controls
│   │   ├── island/          # Dynamic island
│   │   └── feedback/        # OSD and notification banners
│   ├── dock/
│   │   ├── Main.qml         # One output host, publishes its surface
│   │   ├── Runtime.qml      # One actions/auxiliary host across outputs
│   │   ├── Auxiliaries.qml  # Drawing, media, alarm and dismissal hosts
│   │   ├── bridge/          # Shared Ryoku dock store/theme/state adapters
│   │   ├── settings/        # Optional design settings and utility controls
│   │   ├── widgets/         # Dock controls, app menus and stacks
│   │   └── utilities/       # Dock utility catalogue and tiles
│   ├── extras/              # Sidebars, session screen, password prompt and full-desktop tools
│   ├── shared/
│   │   ├── Runtime.qml      # Role counts, one IPC target and lazy settings
│   │   ├── Routes.qml       # Public Ryoku surface handoff
│   │   ├── common/          # Imi configuration, theme and widget kit
│   │   ├── services/        # Shared models and platform adapters
│   │   ├── editor/          # Imi's bar editor
│   │   ├── clock/           # Reusable clock controls
│   │   ├── dashboard/       # Shared dashboard cards
│   │   ├── menus/           # Common menu controls
│   │   └── shortcuts/       # Common shortcut menus
│   ├── settings/            # Imi's settings window and pages
│   ├── defaults/            # Item default dependency declarations
│   ├── assets/              # Item-owned fonts, images and icons
│   └── scripts/             # Item-owned helpers
├── screenshots/             # Real native previews, grouped by component
├── tests/                   # Migration, install, lifecycle and capture checks
└── PROVENANCE.txt           # Source and licence credits
```

A component entry loads only its own surfaces. Shared runtime counts keep IPC,
settings and dock actions singular across output hosts, then release them after
last use. `dock/qmldir` aliases shared helper implementations instead of copying
source; `tests/deduplicated.json` records the initial consolidation. Generic
phone images, calendar sync and LocalSend helpers remain in Ryoku because the
platform uses them without Imi installed.

## Configuration

Imi settings live in `~/.config/ryoku/subshells/imi/`. First use copies the old
`~/.config/ryoku/barstyle-imi/` folder, including presets, only if the new folder
is absent. The original stays intact; an existing canonical folder wins.
Private UI state lives in that folder's `states.json`, safely snapshotted from
the old shared state on first use. Imi never writes the platform's state adapter.
Dock preferences remain in Ryoku's shared `shell.json` `dock` and `dock.ii`
sections. Its utility preferences, shared alarm/timer engines and sound settings
retain the platform's existing owner. Existing platform values win if old Imi
and platform alarm/timer or sound preferences differ; the old private settings
remain preserved. Imi-specific formatting and world-clock preferences stay
private. Choosing another design preserves the platform preferences.

Double-click the bar for its layout editor. The Imi settings action opens its
settings window on demand. Ryoku's dock editor loads `dock/settings/Options.qml`
through the optional contribution contract; no Imi settings page is imported
statically by Ryoku.

Edit Mode (bar, dock and the Style page's Themes grid) opens with
`qs -c shell ipc call editMode toggle` (or `open`/`close`) or the
`ryoku:editModeToggle` global shortcut, which ii binds to Super+Shift+E.
Ryoku installs no chord for it; add one in Ryoku Settings > Windows > Keyboard
shortcuts. The Imi desktop creates the chrome when the mode opens and destroys
it once the mode has closed. Ryoku's Stage Editor (Super+Shift+D) is a separate
surface: whichever of the two is opened last takes the screen and the other
closes.

## Dependencies and limits

Imi retains its existing Hyprland requirement: several legacy controls still use
that compositor directly. Its requirements also declare KDE syntax highlighting.
Tests use the actual native compositor and Quickshell with an isolated HOME and
bus; hardware devices and live account/network integrations are not certified.

Bluetooth, battery and phone widgets draw plain icons. The maker's product
pictures are of other companies' devices, so they are not in the item: **Get the
maker's device pictures** in Imi's Bluetooth settings fetches them from the
maker's repository, and nothing is fetched before that.

The old private AI backend is absent from current Ryoku. Its sidebar entry opens
Ryoku's command bar. Imi's old search-tool intents are not a launcher contract;
which tools appear is determined by the selected launcher. Some legacy optional
settings still refer to pages absent in the original item; see the test guide.

Downloads are open to Hyperion testers: Imi was measured at its current version
on nested Hyprland in the Hyperion lab on 2026-12-01. Automated tests do not
provide owner acceptance.

## Develop and verify

Read [the modular subshell guide](../../docs/modular-subshells.md), then start with
`item.toml` and the entries above. Add a feature under its owning component,
reuse shared helpers, and keep its settings beside it. See [tests/README.md](tests/README.md)
for reproducible checks and [screenshots/README.md](screenshots/README.md) for capture provenance.

GPL-3.0-only; see PROVENANCE.txt and the included asset licences.

The optional keyring JSON now uses `$XDG_STATE_HOME/ryoku/subshells/imi/keyring.json`.
The migration copies an older category-state file atomically with private permissions
only when the canonical file is absent, retaining the original.
