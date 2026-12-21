## Upstream update: tansu

- [Blapples/SekaiPop](https://github.com/Blapples/SekaiPop): [5234432ba51d → eb0b04b73c57](https://github.com/Blapples/SekaiPop/compare/5234432ba51d054a8505fe3516b316bdecf2494e...eb0b04b73c57ebe7717b941855e791ef2413421c)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve tansu <file>`.

- [ ] qml/modules/tansu/bar/TrayPopups.qml (sekaipop/modules/sekai/bar/TrayPopups.qml): overlapping upstream and local edits
- [ ] qml/modules/tansu/quickPanel/QuickPanel.qml (sekaipop/modules/sekai/quickPanel/QuickPanel.qml): 6 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/services/HyprmonService.qml (sekaipop/services/HyprmonService.qml): not allowed by the store&#x27;s checks: calls hyprland directly (hyprctl); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/tansu&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/services/HyprmonService.qml&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/services/ThemeService.qml (sekaipop/services/ThemeService.qml): the Ryoku adapter lacks what merged files now use: customIdFor (used by qml/services/PaletteService.qml); customList (used by qml/services/PaletteService.qml); customName (used by qml/services/PaletteService.qml); deleteCustom (used by qml/services/PaletteService.qml); isCustom (used by qml/services/PaletteService.qml); nextCustomName (used by qml/services/PaletteService.qml); renameCustom (used by qml/services/PaletteService.qml)

### Warnings

- Upstream changed the source of Ryoku adapter qml/modules/tansu/settings/SettingsPageDesktop.qml: sekaipop/modules/sekai/settings/SettingsPageDesktop.qml (System, app, icon, cursor and font theming hand off to Ryoku Settings; wallpaper library to Ryogami.)
- Upstream changed the source of Ryoku adapter qml/modules/tansu/settings/SettingsPageGeneral.qml: sekaipop/modules/sekai/settings/SettingsPageGeneral.qml (Screen region, idle and shell reload are Ryoku&#x27;s.)
- Upstream changed the source of Ryoku adapter qml/scripts/state/google-agenda-state.sh: sekaipop/scripts/state/google-agenda-state.sh (State helpers write under ~/.local/state and ~/.config ryoku/subshells/tansu instead of sekaipop/.)
- Upstream changed the source of Ryoku adapter qml/services/DesktopPresetService.qml: sekaipop/services/DesktopPresetService.qml (Presets never save, check or apply the wallpaper (Ryogami&#x27;s) and never touch palette, light/dark or theme keys.)
- Upstream changed the source of Ryoku adapter qml/services/QuickSource.qml: sekaipop/services/QuickSource.qml (Quick controls from Ryoku&#x27;s Network, Bluetooth, Audio, Devices, Nightlight, PowerProfiles and SessionActions.)
- Upstream changed the source of Ryoku adapter qml/services/SettingsService.qml: sekaipop/services/SettingsService.qml (Keeps upstream&#x27;s defaults and API; persists ~/.config/ryoku/subshells/tansu/settings.json (nested keys Hub writes) after bin/migrate-settings.)
- Upstream changed the source of Ryoku adapter qml/services/ThemeService.qml: sekaipop/services/ThemeService.qml (Maps Ryoku&#x27;s Theme roles onto upstream&#x27;s palette keys; theme and mode changes hand off to Ryoku Settings.)
- Upstream changed the source of Ryoku adapter qml/services/WeatherSource.qml: sekaipop/services/WeatherSource.qml (Reads Ryoku&#x27;s Weather service instead of calling Open-Meteo.)

### Adopted upstream files

- qml/modules/common/functions/AqiMath.js
- qml/modules/common/functions/CustomPalettes.js
- qml/modules/common/functions/HyprmonMath.js
- qml/modules/common/functions/ShellFont.js
- qml/modules/tansu/bar/AqiPanel.qml
- qml/modules/tansu/bar/BtDevices.js
- qml/services/GoogleCalendarService.qml

### Review and acceptance

- [ ] Verify independent/full/mixed entry loading and complete unload.
- [ ] Verify Settings palette and Ryoku/authored design modes.
- [ ] Review keybinding ports and announce remaps/exclusions.
- [ ] Capture changed UI and run version-matched resource measurements.
- [ ] Owner review; downloads stay paused until accepted.

### Ryoku platform shortcuts

Items never bind these chords; Ryoku routes them to the selected component.

| Shortcut | Ryoku command |
| --- | --- |
| SUPER+W | `ryogami wallpaper ui` |
| SUPER+V | `ryoku-shell clipboard` |
| SUPER+ESCAPE | `ryoku-shell quicksettings` |
| SUPER+COMMA | `ryoku-shell hub open` |
| SUPER+PERIOD | `ryoku-shell subshell-settings` |
| SUPER+SPACE | `ryoku-shell launcher` |
| SUPER+K | `ryoku-shell cheatsheet` |
| SUPER+TAB | `ryoku-shell overview` |
| SUPER+L | `ryoku-shell lock` |

The item’s `data/KEYBINDINGS.md` records each port, remap, exclusion and outstanding definition. Compositor keymaps are excluded automatically; only global shortcut and IPC definitions need a decision.

### Affected files and components

| Source | Port | Components | Result |
| --- | --- | --- | --- |
| README.md | outside port | shared | excluded: Upstream project documentation; the item ships its own README with the credit. |
| docs/AIR-QUALITY.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/APP-FONTS.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/BATTERY-BT-DEVICES.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/CALENDAR-CARD-DISC.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/CUSTOM-PALETTES.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/DEVLOG.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/DISPLAYS.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/GOOGLE-CALENDAR.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/PLUGINS.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/SETTINGS-EARLY-CHANGES.md | outside port | settings | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/SHELL-FONT.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| docs/TESTS.md | outside port | shared | excluded: Upstream developer notes; behaviour is documented in the item README and NOTICE. |
| install.sh | outside port | shared | excluded: Upstream installer; the store installs the item. |
| sekaipop/CHANGELOG.md | outside port | shared | excluded: Upstream changelog; credits.json keeps the upstream history. |
| sekaipop/modules/common/ThemeSet.qml | qml/modules/common/ThemeSet.qml | shared | merged; local changes preserved |
| sekaipop/modules/common/functions/AqiMath.js | qml/modules/common/functions/AqiMath.js | shared | adopted |
| sekaipop/modules/common/functions/CustomPalettes.js | qml/modules/common/functions/CustomPalettes.js | shared | adopted |
| sekaipop/modules/common/functions/HyprmonMath.js | qml/modules/common/functions/HyprmonMath.js | shared | adopted |
| sekaipop/modules/common/functions/ShellFont.js | qml/modules/common/functions/ShellFont.js | shared | adopted |
| sekaipop/modules/sekai/bar/AqiPanel.qml | qml/modules/tansu/bar/AqiPanel.qml | bar | adopted |
| sekaipop/modules/sekai/bar/Bar.qml | qml/modules/tansu/bar/Bar.qml | bar | merged; local changes preserved |
| sekaipop/modules/sekai/bar/BatteryPopup.qml | qml/modules/tansu/bar/BatteryPopup.qml | bar | merged; local changes preserved |
| sekaipop/modules/sekai/bar/BtDevices.js | qml/modules/tansu/bar/BtDevices.js | bar | adopted |
| sekaipop/modules/sekai/bar/CalendarMath.js | qml/modules/tansu/bar/CalendarMath.js | bar | merged; local changes preserved |
| sekaipop/modules/sekai/bar/CalendarPopup.qml | qml/modules/tansu/bar/CalendarPopup.qml | bar | merged; local changes preserved |
| sekaipop/modules/sekai/bar/TrayPopups.qml | qml/modules/tansu/bar/TrayPopups.qml | bar | conflict |
| sekaipop/modules/sekai/bar/WeatherPopup.qml | qml/modules/tansu/bar/WeatherPopup.qml | bar | merged; local changes preserved |
| sekaipop/modules/sekai/desktopWidgets/CalendarCardWidget.qml | qml/modules/tansu/desktopWidgets/CalendarCardWidget.qml | desktop | merged; local changes preserved |
| sekaipop/modules/sekai/desktopWidgets/CalendarEventCard.qml | qml/modules/tansu/desktopWidgets/CalendarEventCard.qml | desktop | merged; local changes preserved |
| sekaipop/modules/sekai/desktopWidgets/WeatherCardWidget.qml | qml/modules/tansu/desktopWidgets/WeatherCardWidget.qml | desktop | merged; local changes preserved |
| sekaipop/modules/sekai/editMode/EditPresetBoard.qml | outside port | shared | excluded: Edit Desktop; Ryoku&#x27;s Stage Editor arranges the desktop. Only the stage wrappers the widgets, dock and bar draw through are kept. |
| sekaipop/modules/sekai/editMode/EditThemeBoard.qml | outside port | shared | excluded: Edit Desktop; Ryoku&#x27;s Stage Editor arranges the desktop. Only the stage wrappers the widgets, dock and bar draw through are kept. |
| sekaipop/modules/sekai/equalizer/PadScreen.qml | qml/modules/tansu/equalizer/PadScreen.qml | shared | merged; local changes preserved |
| sekaipop/modules/sekai/keybinds/KeybindsList.qml | outside port | shared | excluded: Compositor keymap editor; Ryoku Settings owns keyboard shortcuts. |
| sekaipop/modules/sekai/palette/PaletteSaved.qml | outside port | shared | excluded: Palette tool driving matugen; Ryoku&#x27;s palette owns colours. |
| sekaipop/modules/sekai/palette/PaletteTool.qml | outside port | shared | excluded: Palette tool driving matugen; Ryoku&#x27;s palette owns colours. |
| sekaipop/modules/sekai/quickPanel/QuickPanel.qml | qml/modules/tansu/quickPanel/QuickPanel.qml | shared | shortcut review |
| sekaipop/modules/sekai/quickPanel/QuickPanelFace.qml | qml/modules/tansu/quickPanel/QuickPanelFace.qml | shared | merged; local changes preserved |
| sekaipop/modules/sekai/settings/DisplayLayout.qml | outside port | settings | excluded: Display arrangement of the compositor settings page; Ryoku Settings owns displays. |
| sekaipop/modules/sekai/settings/SettingsPageDesktop.qml | qml/modules/tansu/settings/SettingsPageDesktop.qml | desktop, settings | Ryoku adapter |
| sekaipop/modules/sekai/settings/SettingsPageGeneral.qml | qml/modules/tansu/settings/SettingsPageGeneral.qml | settings | Ryoku adapter |
| sekaipop/modules/sekai/settings/SettingsPageHyprland.qml | outside port | settings | excluded: Compositor settings page; Ryoku Settings owns windows, displays, input and keybinds. |
| sekaipop/scripts/hyprland/display-handler.sh | outside port | shared | excluded: Compositor helper scripts; Ryoku&#x27;s Wm facade owns the compositor. |
| sekaipop/scripts/hyprland/displays.sh | outside port | shared | excluded: Compositor helper scripts; Ryoku&#x27;s Wm facade owns the compositor. |

All 106 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- sekaipop/modules/sekai/quickPanel/QuickPanel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- sekaipop/services/DesktopPresetService.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- sekaipop/services/SettingsService.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- sekaipop/services/ThemeService.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [d82164a9de2b](https://github.com/Blapples/SekaiPop/commit/d82164a9de2bdfa8ff059b1c5f0821a73bddd4b3) — Ostrogoth: displays: HyprmonMath.js, pure helpers for a hyprmon display handler (matching, choosing, saving profiles) + tests
- [4aec3dd75ad7](https://github.com/Blapples/SekaiPop/commit/4aec3dd75ad78b9c98759761dadb9c0cdcf8acb6) — Ostrogoth: displays: scripts/hyprland/hyprmon.sh, hyprmon profiles (list, save, rename, delete, order, apply) + test
- [225d0b1e08da](https://github.com/Blapples/SekaiPop/commit/225d0b1e08da7e8cc55ce07780b93b8a238f6d22) — Ostrogoth: displays.sh apply: optional 7th field (transform, vrr, bitdepth, cm, sdr levels, mirror), each checked + tests
- [f82ae125814c](https://github.com/Blapples/SekaiPop/commit/f82ae125814cc63cea9f9c4e5e8eb11a67bd7880) — Ostrogoth: displays: HyprmonService (profiles, auto-switch on hotplug, no-screen guard), DisplayService hyprmon mode (extras, mirror, save to profile), settings keys + tests
- [1d787b7ca733](https://github.com/Blapples/SekaiPop/commit/1d787b7ca7333acf18d66eb8dd9f323867f41f12) — Ostrogoth: Settings &gt; Hyprland &gt; Displays: Display handler (SekaiPop \| hyprmon), hyprmon profiles (apply, order, rename, delete, save as, auto-switch, keep target), per-screen mirror / rotation / VRR / colour depth / colour mode / SDR levels
- [453d21133a11](https://github.com/Blapples/SekaiPop/commit/453d21133a11fa8f3971e8ea4e7892a0ae34eb7d) — Ostrogoth: Displays card: one screen at a time (Screen tabs, or click it in the layout; the picked one is outlined)
- [1e7c9b99a04b](https://github.com/Blapples/SekaiPop/commit/1e7c9b99a04bdc0778924784654d993694d3ab4c) — Ostrogoth: Displays card: the picked profile and Keep&#x27;s target follow the profile that is on after a switch
- [5f1fc6bd043f](https://github.com/Blapples/SekaiPop/commit/5f1fc6bd043f2266a7eedd25c76af3bb49f4dbc0) — Ostrogoth: hyprmon auto-switch: only when the screens plugged in change (turning one off/on is not a plug), never during the Apply countdown
- [1dc6d86de90b](https://github.com/Blapples/SekaiPop/commit/1dc6d86de90bb7c6f1044967988732661de141cb) — Ostrogoth: hyprmon: the card&#x27;s &quot;on now&quot; falls back to the profile applied last when hyprmon finds no exact match (an off screen&#x27;s position)
- [0e68ff56f793](https://github.com/Blapples/SekaiPop/commit/0e68ff56f7936318008d18437616baf1e8f754eb) — Ostrogoth: displays (hyprmon): Apply and Go back send every setting, defaults included (Hyprland keeps an earlier transform / mirror / vrr / colour until given again, so Go back did not undo a rotation)
- [4fb88a78f95b](https://github.com/Blapples/SekaiPop/commit/4fb88a78f95b089ebe83fa627acc53dde76a673d) — Ostrogoth: Displays: workspaces of a screen that is turned off or mirrors are moved back to it when it is its own screen again (Hyprland does not)
- [a5eee72f233c](https://github.com/Blapples/SekaiPop/commit/a5eee72f233cccba81bb07caaa93ab52309600bd) — Ostrogoth: Displays: the main screen stays where it is when another one mirrors or goes off (normalizing moved it, and the rules going out one by one made Hyprland warn about overlapping screens)
- [b0e703ed7854](https://github.com/Blapples/SekaiPop/commit/b0e703ed78547d0093ab73a62a62078ae251eece) — Ostrogoth: Phone: when its screen goes away (unplugged, off, mirroring), it moves to the focused screen, so Settings and their countdown are seen and SUPER+I opens instead of closing an unseen phone
- [7ef3ceb7805c](https://github.com/Blapples/SekaiPop/commit/7ef3ceb7805c8df5aac1d43390c603ec35099913) — Ostrogoth: Phone: rebuild the window on the new screen (Qt had already moved it, so a screen change alone left it without a surface)
- [158ec0a23ede](https://github.com/Blapples/SekaiPop/commit/158ec0a23ede1768bc67d3860e9a8c42d25f16c4) — Ostrogoth: Phone: the click-away grab is let go while the window is rebuilt on a new screen, and the release that causes is not taken as a click away
- [ae3ec39b75bc](https://github.com/Blapples/SekaiPop/commit/ae3ec39b75bc87c734168d9bdca42f362cf57eb4) — Ostrogoth: hyprmon.sh apply: pass hyprmon&#x27;s failure on (it exited 0 whatever hyprmon did, so a failed apply was reported and remembered as applied)
- [daf15cf48851](https://github.com/Blapples/SekaiPop/commit/daf15cf48851742d72a113dd399a7403b95cca9a) — Ostrogoth: hyprmon.sh: use hyprmon&#x27;s own default folder, ~/.config/hyprmon (it ignores XDG_CONFIG_HOME; with it set, the card and hyprmon read different folders)
- [d113d3f1d743](https://github.com/Blapples/SekaiPop/commit/d113d3f1d743a4f5a8a82c7f4ddd4c82efa99a32) — Ostrogoth: shell.qml: start HyprmonService with the shell (it only existed once Settings &gt; Hyprland was opened, so no switching on plug / unplug and no no-screen check until then)
- [a8343a143eb8](https://github.com/Blapples/SekaiPop/commit/a8343a143eb81d3fd5e5eff83c973090466ec559) — Ostrogoth: displays.sh apply: check every spec before the first is sent (a bad one after a good one left the good screen changed) + test
- [ed32751aa9aa](https://github.com/Blapples/SekaiPop/commit/ed32751aa9aaeb46bd5063455adbe83dde9bd9ff) — Ostrogoth: Displays (hyprmon): Go back keeps VRR &quot;fullscreen only&quot; (the snapshot read Hyprland&#x27;s on / off and sent 1); one vrrPolicy() for the draft and the snapshot + test
- [dfd86a119632](https://github.com/Blapples/SekaiPop/commit/dfd86a119632767a45aa66347ef47460e4ee806b) — Ostrogoth: hyprmon auto-switch: a plug during the Apply countdown is kept and chosen when it ends; &quot;never no screen&quot; still runs meanwhile; a guard-only read no longer marks the screens as handled (HyprmonMath.topologyStep + tests)
- [c9f065e4127c](https://github.com/Blapples/SekaiPop/commit/c9f065e4127c0fa3874529b256b6a49f91cee0cc) — Ostrogoth: hyprmon auto-switch: monitor events in the quiet time after an apply are checked once it ends instead of dropped (a real unplug could be lost)
- [06ecb8b2c172](https://github.com/Blapples/SekaiPop/commit/06ecb8b2c1721443bad9ccdf7384308d0ba46293) — Ostrogoth: Display handler: switching sets the other tool&#x27;s monitor rules aside (hyprmon.lua / monitors.lua), so a reload loads only the chosen one&#x27;s; SekaiPop with no monitors.lua saves the screens as they are (display-handler.sh + test); displays.sh takes HYPR_DIR
- [467e81eb1dfd](https://github.com/Blapples/SekaiPop/commit/467e81eb1dfd1809baaa36bee9e313ec98cd8077) — Ostrogoth: hyprmon.sh list: keep the ordered names in a variable instead of a PID-named file in /tmp (predictable, and &#x27;&gt;&#x27; follows a symlink planted there)
- [48109ba69a34](https://github.com/Blapples/SekaiPop/commit/48109ba69a34d95c4dd72c9f6b8a78741227c718) — Ostrogoth: HyprmonService.saveProfile: the profile goes through a mktemp file (0600, fresh name) removed by a trap, not a guessable /tmp path written with &#x27;&gt;&#x27;
- [0199180feec6](https://github.com/Blapples/SekaiPop/commit/0199180feec641fb8e47356ebfb88345c729e345) — Ostrogoth: HyprmonService.apply: run the no-screen check after a failed apply too (an undock with the panel off and a failing hyprmon left no screen on)
- [0c0c35d12fa2](https://github.com/Blapples/SekaiPop/commit/0c0c35d12fa2cb97627b91dc3d9c014b35ffc097) — Ostrogoth: Displays: a mirroring screen is never the main one (picker, setMain, the read-time and turn-off fallbacks): it has no place in the layout, so Placed did nothing
- [c40a1342b54b](https://github.com/Blapples/SekaiPop/commit/c40a1342b54b4bb6552650546aad11c096016c30) — Ostrogoth: Displays (hyprmon): Keep follows a rename of its target profile, forgets a deleted one, and never makes a profile that is no longer there
- [86490694f182](https://github.com/Blapples/SekaiPop/commit/86490694f182d2a1d8893059713aa7b77e20f5a4) — Ostrogoth: HyprmonService: commands wait their turn in a queue instead of being refused while one runs (a Keep or an automatic switch during a rename was lost) + queue test
- [4d3b4ebc9a29](https://github.com/Blapples/SekaiPop/commit/4d3b4ebc9a29d24c7abe3930f6aa5a32c74974da) — Ostrogoth: Displays: a screen read started before an Apply no longer moves back the workspaces that Apply just noted (reads remember the Apply they started in) + test
- [e1575c1b0170](https://github.com/Blapples/SekaiPop/commit/e1575c1b0170708b5ab45595a13019db1753dda6) — Ostrogoth: hyprmon.sh apply: rename a mirror&#x27;s source to the connector its screen is on now (hyprmon matches screens by hardware id but sends the saved name), via a private copy of the profile + tests
- [977022c942d8](https://github.com/Blapples/SekaiPop/commit/977022c942d8afb700d58930e0699ae7d63256fd) — Ostrogoth: Displays (hyprmon): Save screens as empties its field once the save is taken (Enter, then the focus change, submitted twice: saved and applied the profile twice)
- [ded25e1e1f5a](https://github.com/Blapples/SekaiPop/commit/ded25e1e1f5af6ab2df732391a9d1b2aa2882a3a) — Ostrogoth: HyprmonService: hyprmon commands still waiting when the handler is switched to SekaiPop are dropped (a save&#x27;s apply could run after the switch and bring hyprmon&#x27;s rules back) + queue test
- [75444e2b30d5](https://github.com/Blapples/SekaiPop/commit/75444e2b30d573bfdccd818e901d0f996d35eb94) — Ostrogoth: HyprmonService: a waiting save / apply follows a rename of its profile and is dropped on its delete (a Keep queued during a rename saved under the old name) + queue test
- [ca3b72fe7bdb](https://github.com/Blapples/SekaiPop/commit/ca3b72fe7bdb92f38196208079f95ef50e4c8ba6) — Ostrogoth: HyprmonService: a command&#x27;s completion handler that throws no longer stalls the queue (every later command waited for ever) + test
- [92aecfc3b511](https://github.com/Blapples/SekaiPop/commit/92aecfc3b511bec933324696d0a8f7d11bca8fcc) — Ostrogoth: Displays (hyprmon): after a delete the picked profile moves to the one on now, or the first in the order, instead of none
- [e33f5dda185e](https://github.com/Blapples/SekaiPop/commit/e33f5dda185e3796b123552d611ac0118db9487e) — Ostrogoth: Display handler: say &quot;Switching to … once the current change is done&quot; when the switch has to wait for a running command
- [1d52c744d46d](https://github.com/Blapples/SekaiPop/commit/1d52c744d46dc995dcd3359ee279bd20ddbc6438) — pipikatze: Keep ancestor tray menus open during submenu navigation
- [1b7cece362c6](https://github.com/Blapples/SekaiPop/commit/1b7cece362c6b394a61ccfc9ad11797c7b44000e) — pipikatze: Test tray submenu navigation and ancestor handle lifetime
- [c59dc58ad122](https://github.com/Blapples/SekaiPop/commit/c59dc58ad122ed9fcd5f806d7ea8a5d26a0cb85d) — Masshiro: Merge pull request #179 from pipikatze/fix/tray-submenu-lifecycle
- [452d38954081](https://github.com/Blapples/SekaiPop/commit/452d389540813e1b30d5eb668dd14d5d14816d02) — Masshiro: Merge pull request #167 from Raekh/display-handler
- [6266536adbfd](https://github.com/Blapples/SekaiPop/commit/6266536adbfdcd31d2d315f9b7aa37596f4b526f) — masshirodev: Shell font: pick the font the shell itself uses (issue #162)
- [e1e937d41551](https://github.com/Blapples/SekaiPop/commit/e1e937d415511d7477d76208f74ee481687fec7e) — Masshiro: Merge pull request #180 from masshirodev/feature/shell-font
- [25a6d84863d2](https://github.com/Blapples/SekaiPop/commit/25a6d84863d27bbb133e32e930480c6da70a729f) — masshirodev: Displays (hyprmon): profiles named in hyprmon&#x27;s own app work, hyprmon in ~/go/bin is found, and a new profile goes last
- [2b32aa247e41](https://github.com/Blapples/SekaiPop/commit/2b32aa247e4133a045e616028fcae296f67886a1) — masshirodev: Displays (hyprmon): re-running install.sh keeps hyprmon.lua and its line in hyprland.lua, and makes no monitors.lua beside them
- [b058fc46d3ff](https://github.com/Blapples/SekaiPop/commit/b058fc46d3ff05c0106f93b74f65980a19739242) — masshirodev: Displays (hyprmon): the monitor files follow the display handler however it changes, and the card says when hyprmon is missing
- [f0f22c8fcb6b](https://github.com/Blapples/SekaiPop/commit/f0f22c8fcb6b2a5bfb51c12199adc5809e843748) — masshirodev: Displays: workspaces coming back to a screen are moved in one ordered hyprctl batch, and Keep writes no monitors.lua while hyprmon is the handler but missing
- [7b6fc906ae21](https://github.com/Blapples/SekaiPop/commit/7b6fc906ae21b689f7cd2042140d4882e10e5e37) — masshirodev: Displays (hyprmon): changelog lines for the hyprmon handler (#167), its follow-ups and the tray submenus (#179); DISPLAYS.md and DEVLOG
- [d4de2f3ea5c9](https://github.com/Blapples/SekaiPop/commit/d4de2f3ea5c9765fd48eeb9aaf6b8a2e343284ab) — Masshiro: Merge pull request #181 from masshirodev/fix/hyprmon-followups
- [cbb705b70732](https://github.com/Blapples/SekaiPop/commit/cbb705b7073210510880453f4df8e99de1683239) — masshirodev: Tests: one runner for the whole suite (sekaipop/tests/run-all.sh), and docs/TESTS.md
- [a3ad81d1b275](https://github.com/Blapples/SekaiPop/commit/a3ad81d1b275a751b0d7651a1d2aa07d4f716bd6) — masshirodev: Tests: the analyzer test writes only into a folder of its own, and leaves the checkout alone
- [3261dd62f3b6](https://github.com/Blapples/SekaiPop/commit/3261dd62f3b6e119731222b2a93c4eff7e13466c) — masshirodev: Tests: the capsule dots are coloured by workspace number (d9a7d0c)
- [18f195a17739](https://github.com/Blapples/SekaiPop/commit/18f195a1773953abc494fca64850f95d4b56eb4e) — masshirodev: Tests: the dock takes the keyboard for the timer card too; the Files stack is still one (5734799)
- [231935e0d641](https://github.com/Blapples/SekaiPop/commit/231935e0d641eb0a7e5f5d3b09232f9629716914) — masshirodev: Tests: the lockscreen&#x27;s sleep also stops the fingerprint reader (5757f32)
- [2d6b30642f5f](https://github.com/Blapples/SekaiPop/commit/2d6b30642f5f55a1fa380e8fb7dfab728e210c6c) — masshirodev: Tests: wallpaper changes run the shell hooks (646d24f)
- [9675251485f0](https://github.com/Blapples/SekaiPop/commit/9675251485f07de0bf52e3ac1f13dfdb43658674) — masshirodev: Tests: the lyrics source test follows the widget&#x27;s later, deliberate changes
- [9e55e129f23f](https://github.com/Blapples/SekaiPop/commit/9e55e129f23f7f8daed41d66aab04281e594503d) — masshirodev: Tests: the power-press test reads only the lower button&#x27;s own stack
- [dbfd9c1c3cc0](https://github.com/Blapples/SekaiPop/commit/dbfd9c1c3cc0cda711fa85c9df42ecbd5f0c856e) — masshirodev: Tests: a centred popup keeps its bleed on every side
- [d77907356468](https://github.com/Blapples/SekaiPop/commit/d77907356468c40aa1c3a2f76f181672565da55f) — masshirodev: Tests: a FINAL Item name is free in a Scope (KeybindsPanel&#x27;s layer)
- [405b48a5fba4](https://github.com/Blapples/SekaiPop/commit/405b48a5fba45bb676e32f283d39d68827139081) — masshirodev: Tests: the hourly labels follow the clock&#x27;s 12 / 24-hour setting (42a3f49)
- [31e39d5b7b06](https://github.com/Blapples/SekaiPop/commit/31e39d5b7b06100a62aec64390cd9db55b3f9f46) — masshirodev: Keybinds: the List view scrolls by the shell&#x27;s wheel step, like every other list
- [ed27649f754e](https://github.com/Blapples/SekaiPop/commit/ed27649f754ea22a488c647a10024a1157a457bf) — masshirodev: Tests: the wheel test reads mt. as Theme., and lists the two areas with a wheel of their own
- [b38414ee908a](https://github.com/Blapples/SekaiPop/commit/b38414ee908a705606d7aad754f503dc9c08cf09) — masshirodev: Plugins: an install shows its progress when git isn&#x27;t in English
- [7ac33acf1bf5](https://github.com/Blapples/SekaiPop/commit/7ac33acf1bf57041eddb948c858f2a26729ddc4f) — masshirodev: Docs: DEVLOG for the red tests: each failure, its cause and its fix
- [adb83bba6d11](https://github.com/Blapples/SekaiPop/commit/adb83bba6d11daf9b2f53f87679633f76d1984b9) — Masshiro: Merge pull request #182 from masshirodev/fix/red-tests
- [b8a9e181c378](https://github.com/Blapples/SekaiPop/commit/b8a9e181c378ed341c05bb71cd856a8757b53067) — masshirodev: Themes: keep several named custom palettes (issue #164)
- [6714ecfd0c7f](https://github.com/Blapples/SekaiPop/commit/6714ecfd0c7fc11728f4859be1ce463f9a47edb5) — masshirodev: Tests: the Palette tool&#x27;s saved-palettes row is a sideways row with its own wheel handler, like favourites (issue #164)
- [8e91281657d2](https://github.com/Blapples/SekaiPop/commit/8e91281657d224d82870edba8c7db171487d30d7) — Masshiro: Merge pull request #183 from masshirodev/feature/custom-palettes
- [fdee25df4897](https://github.com/Blapples/SekaiPop/commit/fdee25df48976d5db533773fb0cd1887728db2ff) — masshirodev: Settings: a change made while the shell starts no longer resets every other option
- [da9f4f598d9b](https://github.com/Blapples/SekaiPop/commit/da9f4f598d9b28cd3156513c1828feb65e48f1a3) — Masshiro: Merge pull request #184 from masshirodev/fix/settings-lost-on-startup
- [73a4e7a8def0](https://github.com/Blapples/SekaiPop/commit/73a4e7a8def0304c344baef38b684ba03b227645) — Masshiro: Calendar card: a disc size, reached from Edit Desktop, Settings and ipc (#189)
- [b96f58b69470](https://github.com/Blapples/SekaiPop/commit/b96f58b694704789362869b8ae5a613d8f4e9e26) — Masshiro: Weather: air quality, with an off switch (#190)
- [043d0c4a38fb](https://github.com/Blapples/SekaiPop/commit/043d0c4a38fbf84f0966caba66e68fbf509f4a09) — Masshiro: Calendar: Google Calendar events, read-only, through gcalcli (#191)
- [eb0b04b73c57](https://github.com/Blapples/SekaiPop/commit/eb0b04b73c57ebe7717b941855e791ef2413421c) — Masshiro: Battery popup: connected Bluetooth devices and their levels (#192)

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
