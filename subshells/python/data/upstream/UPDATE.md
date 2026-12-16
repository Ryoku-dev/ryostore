## Upstream update: python

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): [f90a9029fabe → 38c41759159e](https://github.com/ilyamiro/serpantinum/compare/f90a9029fabe2eadf272687a8b690361234e0170...38c41759159e835ac39914343722b67262b1f252)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve python <file>`.

- [ ] qml/assets/languages/de.json (src/assets/languages/de.json): overlapping upstream and local edits
- [ ] qml/assets/languages/en.json (src/assets/languages/en.json): overlapping upstream and local edits
- [ ] qml/assets/languages/es.json (src/assets/languages/es.json): overlapping upstream and local edits
- [ ] qml/assets/languages/fr.json (src/assets/languages/fr.json): overlapping upstream and local edits
- [ ] qml/assets/languages/it.json (src/assets/languages/it.json): overlapping upstream and local edits
- [ ] qml/assets/languages/nl.json (src/assets/languages/nl.json): overlapping upstream and local edits
- [ ] qml/assets/languages/pl.json (src/assets/languages/pl.json): overlapping upstream and local edits
- [ ] qml/assets/languages/pt.json (src/assets/languages/pt.json): overlapping upstream and local edits
- [ ] qml/assets/languages/ru.json (src/assets/languages/ru.json): overlapping upstream and local edits
- [ ] qml/assets/languages/ua.json (src/assets/languages/ua.json): overlapping upstream and local edits
- [ ] qml/bar/Bar.qml (src/quickshell/bar/Bar.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/bar/BarModuleRegistry.qml (src/quickshell/bar/BarModuleRegistry.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/bat/BatFace.qml (src/quickshell/bar/faces/bat/BatFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/focus/FocusFace.qml (src/quickshell/bar/faces/focus/FocusFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/info/InfoFace.qml (src/quickshell/bar/faces/info/InfoFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/kb/KbFace.qml (src/quickshell/bar/faces/kb/KbFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/media/MediaFace.qml (src/quickshell/bar/faces/media/MediaFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/vis/VisFace.qml (src/quickshell/bar/faces/vis/VisFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/vol/VolFace.qml (src/quickshell/bar/faces/vol/VolFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/wifi/WifiFace.qml (src/quickshell/bar/faces/wifi/WifiFace.qml): overlapping upstream and local edits
- [ ] qml/calendar/CalendarPopup.qml (src/quickshell/calendar/CalendarPopup.qml): overlapping upstream and local edits
- [ ] qml/dock/PythonDock.qml (src/quickshell/dock/Dock.qml): overlapping upstream and local edits
- [ ] qml/guide/AboutTab.qml (src/quickshell/guide/AboutTab.qml): overlapping upstream and local edits
- [ ] qml/guide/GuidePopup.qml (src/quickshell/guide/GuidePopup.qml): overlapping upstream and local edits
- [ ] qml/guide/OnScreenDisplayTab.qml (src/quickshell/guide/OnScreenDisplayTab.qml): overlapping upstream and local edits
- [ ] qml/guide/bar/general/BarGeneralState.qml (src/quickshell/guide/bar/general/BarGeneralState.qml): overlapping upstream and local edits
- [ ] qml/guide/bar/modules/BarModuleStyleCard.qml (src/quickshell/guide/bar/modules/BarModuleStyleCard.qml): overlapping upstream and local edits
- [ ] qml/guide/general/GeneralLocationSection.qml (src/quickshell/guide/general/GeneralLocationSection.qml): overlapping upstream and local edits
- [ ] qml/guide/general/GeneralTab.qml (src/quickshell/guide/general/GeneralTab.qml): overlapping upstream and local edits
- [ ] qml/guide/notifications/NotificationPositionRow.qml (src/quickshell/guide/notifications/NotificationPositionRow.qml): overlapping upstream and local edits
- [ ] qml/guide/theme/ThemePresetsSection.qml (src/quickshell/guide/theme/ThemePresetsSection.qml): overlapping upstream and local edits
- [ ] qml/guide/theme/ThemeTab.qml (src/quickshell/guide/theme/ThemeTab.qml): overlapping upstream and local edits
- [ ] qml/guide/theme/ThemeTabState.qml (src/quickshell/guide/theme/ThemeTabState.qml): overlapping upstream and local edits
- [ ] qml/guide/wellbeing/WellbeingBottomPanel.qml (src/quickshell/guide/wellbeing/WellbeingBottomPanel.qml): overlapping upstream and local edits
- [ ] qml/guide/wellbeing/WellbeingMidRow.qml (src/quickshell/guide/wellbeing/WellbeingMidRow.qml): overlapping upstream and local edits
- [ ] qml/guide/wellbeing/WellbeingState.qml (src/quickshell/guide/wellbeing/WellbeingState.qml): overlapping upstream and local edits
- [ ] qml/media/MusicBottomHeader.qml (src/quickshell/media/MusicBottomHeader.qml): overlapping upstream and local edits
- [ ] qml/media/MusicCover.qml (src/quickshell/media/MusicCover.qml): overlapping upstream and local edits
- [ ] qml/media/MusicEqView.qml (src/quickshell/media/MusicEqView.qml): overlapping upstream and local edits
- [ ] qml/media/MusicEqualizerState.qml (src/quickshell/media/MusicEqualizerState.qml): overlapping upstream and local edits
- [ ] qml/media/art_fetch.sh (src/quickshell/media/art_fetch.sh): overlapping upstream and local edits
- [ ] qml/media/equalizer.sh (src/quickshell/media/equalizer.sh): overlapping upstream and local edits
- [ ] qml/network/NetworkCoreLayer.qml (src/quickshell/network/NetworkCoreLayer.qml): overlapping upstream and local edits
- [ ] qml/network/NetworkPopup.qml (src/quickshell/network/NetworkPopup.qml): overlapping upstream and local edits
- [ ] qml/notifications/Notification.qml (src/quickshell/notifications/Notification.qml): overlapping upstream and local edits
- [ ] qml/notifications/NotificationManager.qml (src/quickshell/notifications/NotificationManager.qml): overlapping upstream and local edits
- [ ] qml/notifications/styles/MaterialDecor.qml (src/quickshell/notifications/styles/MaterialDecor.qml): overlapping upstream and local edits
- [ ] qml/quickactions/actions/DrawAction.qml (src/quickshell/quickactions/actions/DrawAction.qml): overlapping upstream and local edits
- [ ] qml/reusables/behavior/Draggable.qml (src/quickshell/reusables/behavior/Draggable.qml): overlapping upstream and local edits
- [ ] qml/reusables/display/FlipIcon.qml (src/quickshell/reusables/display/FlipIcon.qml): overlapping upstream and local edits
- [ ] qml/reusables/display/GlassFill.qml (src/quickshell/reusables/display/GlassFill.qml): not allowed by the store&#x27;s checks: repeating 450 ms Timer whose running (!rt.ready &amp;&amp; rt.resolveAttempts &lt; 24) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/python&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/reusables/display/GlassFill.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/reusables/display/MarqueeText.qml (src/quickshell/reusables/display/MarqueeText.qml): overlapping upstream and local edits
- [ ] qml/reusables/display/NotificationBox.qml (src/quickshell/reusables/display/NotificationBox.qml): overlapping upstream and local edits
- [ ] qml/reusables/display/WallpaperBlur.qml (src/quickshell/reusables/display/WallpaperBlur.qml): overlapping upstream and local edits
- [ ] qml/reusables/display/focustimer/FocusPomodoroPanel.qml (src/quickshell/reusables/display/focustimer/FocusPomodoroPanel.qml): overlapping upstream and local edits
- [ ] qml/reusables/guide/SettingsRow.qml (src/quickshell/reusables/guide/SettingsRow.qml): overlapping upstream and local edits
- [ ] qml/reusables/inputs/Dropdown.qml (src/quickshell/reusables/inputs/Dropdown.qml): overlapping upstream and local edits
- [ ] qml/reusables/inputs/Input.qml (src/quickshell/reusables/inputs/Input.qml): overlapping upstream and local edits
- [ ] qml/reusables/inputs/LyricsPicker.qml (src/quickshell/reusables/inputs/LyricsPicker.qml): overlapping upstream and local edits
- [ ] qml/reusables/inputs/NumberSelector.qml (src/quickshell/reusables/inputs/NumberSelector.qml): overlapping upstream and local edits
- All 86 conflicts are retained in `data/upstream/report.json`.

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/python/qml/guide/display/DisplayWidgetsState.qml:159: &#x27;Qt.resolvedUrl(&quot;../../widgets/&quot; + v.file)&#x27; may load each of qml/widgets/faces/calendar/CalendarCookie.qml, qml/widgets/faces/calendar/CalendarFace.qml, qml/widgets/faces/calendar/CalendarFaceMonth.qml and 14 more, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27;, &#x27;desktopWidgets/python&#x27;, &#x27;dock/python&#x27;, &#x27;launcher/python&#x27;, &#x27;notification/python-notifications&#x27;, &#x27;osd/python-osd&#x27;, &#x27;polkit/python-polkit&#x27;, &#x27;sidebar/python-syspanel&#x27;, &#x27;wallpaperPicker/...
- [ ] subshells/python/qml/guide/display/DisplayWidgetsState.qml:164: &#x27;Qt.resolvedUrl(&quot;../../widgets/faces/&quot; + cap + &quot;Face.qml&quot;)&#x27; may load each of qml/widgets/faces/calendar/CalendarFace.qml, qml/widgets/faces/uptime/UptimeFace.qml, qml/widgets/faces/wellbeing/WellbeingFace.qml, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27;, &#x27;desktopWidgets/python&#x27;, &#x27;dock/python&#x27;, &#x27;launcher/python&#x27;, &#x27;notification/python-notifications&#x27;, &#x27;osd/python-osd&#x27;, &#x27;polkit/python-polkit&#x27;, &#x27;sidebar/python-syspanel&#x27;, &#x27;wallpaperPicker/pytho...
- [ ] subshells/python/qml/guide/display/SavePresetPopup.qml:117: &#x27;Qt.resolvedUrl(&quot;../../widgets/&quot; + v.file)&#x27; may load each of qml/widgets/faces/calendar/CalendarCookie.qml, qml/widgets/faces/calendar/CalendarFace.qml, qml/widgets/faces/calendar/CalendarFaceMonth.qml and 14 more, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27;, &#x27;desktopWidgets/python&#x27;, &#x27;dock/python&#x27;, &#x27;launcher/python&#x27;, &#x27;notification/python-notifications&#x27;, &#x27;osd/python-osd&#x27;, &#x27;polkit/python-polkit&#x27;, &#x27;sidebar/python-syspanel&#x27;, &#x27;wallpaperPicker/pyth...
- [ ] subshells/python/qml/guide/display/SavePresetPopup.qml:122: &#x27;Qt.resolvedUrl(&quot;../../widgets/faces/&quot; + cap + &quot;Face.qml&quot;)&#x27; may load each of qml/widgets/faces/calendar/CalendarFace.qml, qml/widgets/faces/uptime/UptimeFace.qml, qml/widgets/faces/wellbeing/WellbeingFace.qml, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27;, &#x27;desktopWidgets/python&#x27;, &#x27;dock/python&#x27;, &#x27;launcher/python&#x27;, &#x27;notification/python-notifications&#x27;, &#x27;osd/python-osd&#x27;, &#x27;polkit/python-polkit&#x27;, &#x27;sidebar/python-syspanel&#x27;, &#x27;wallpaperPicker/python-wa...

### Warnings

- Upstream changed the source of Ryoku adapter qml/singletons/info/SysData.qml: src/quickshell/singletons/info/SysData.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Derive on upstream head failed: src/quickshell/widgets/WidgetRegistry.qml: types.visualizer: unrecognised key &#x27;defaultWidthRatio&#x27;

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
| README.md | outside port | shared | outside port |
| bin/serpantinum | outside port | shared | outside port |
| docs/cli/client.md | outside port | shared | outside port |
| src/assets/languages/ar.json | qml/assets/languages/ar.json | shared | merged; local changes preserved |
| src/assets/languages/az.json | qml/assets/languages/az.json | shared | merged; local changes preserved |
| src/assets/languages/bg.json | qml/assets/languages/bg.json | shared | merged; local changes preserved |
| src/assets/languages/bn.json | qml/assets/languages/bn.json | shared | merged; local changes preserved |
| src/assets/languages/de.json | qml/assets/languages/de.json | shared | conflict |
| src/assets/languages/en.json | qml/assets/languages/en.json | shared | conflict |
| src/assets/languages/es.json | qml/assets/languages/es.json | shared | conflict |
| src/assets/languages/fa.json | qml/assets/languages/fa.json | shared | merged; local changes preserved |
| src/assets/languages/fr.json | qml/assets/languages/fr.json | shared | conflict |
| src/assets/languages/hi.json | qml/assets/languages/hi.json | shared | merged; local changes preserved |
| src/assets/languages/hr.json | qml/assets/languages/hr.json | shared | merged; local changes preserved |
| src/assets/languages/hy.json | qml/assets/languages/hy.json | shared | merged; local changes preserved |
| src/assets/languages/id.json | qml/assets/languages/id.json | shared | merged; local changes preserved |
| src/assets/languages/it.json | qml/assets/languages/it.json | shared | conflict |
| src/assets/languages/ja.json | qml/assets/languages/ja.json | shared | merged; local changes preserved |
| src/assets/languages/ko.json | qml/assets/languages/ko.json | shared | merged; local changes preserved |
| src/assets/languages/nl.json | qml/assets/languages/nl.json | shared | conflict |
| src/assets/languages/pl.json | qml/assets/languages/pl.json | shared | conflict |
| src/assets/languages/pt.json | qml/assets/languages/pt.json | shared | conflict |
| src/assets/languages/ru.json | qml/assets/languages/ru.json | shared | conflict |
| src/assets/languages/sr.json | qml/assets/languages/sr.json | shared | merged; local changes preserved |
| src/assets/languages/tr.json | qml/assets/languages/tr.json | shared | merged; local changes preserved |
| src/assets/languages/ua.json | qml/assets/languages/ua.json | shared | conflict |
| src/assets/languages/vi.json | qml/assets/languages/vi.json | shared | merged; local changes preserved |
| src/assets/languages/zh.json | qml/assets/languages/zh.json | shared | merged; local changes preserved |
| src/assets/languages/zh_tw.json | qml/assets/languages/zh_tw.json | shared | merged; local changes preserved |
| src/quickshell/Shell.qml | outside port | shared | excluded: Not vendored in this baseline; see the reported diff before deciding to port it. |
| src/quickshell/guide/AboutTab.qml | qml/guide/AboutTab.qml | guide | conflict |
| src/quickshell/lock/LockScreen.qml | outside port | shared | excluded: Ryoku&#x27;s lock screen owns locking (Super+L); Serpantinum&#x27;s lock, its intro effects and its lock redactor are not ported. |
| src/quickshell/quickactions/actions/SystemUsage.qml | qml/quickactions/actions/SystemUsage.qml | shared | merged; local changes preserved |
| src/quickshell/reusables/display/focustimer/FocusTimerPanel.qml | qml/reusables/display/focustimer/FocusTimerPanel.qml | shared | merged; local changes preserved |
| src/quickshell/singletons/info/SysData.qml | qml/singletons/info/SysData.qml | shared | Ryoku adapter |
| src/quickshell/singletons/system/FocusTimer.qml | qml/singletons/system/FocusTimer.qml | shared | shortcut review |
| src/quickshell/widgets/faces/usage/UsageFaceBase.qml | qml/widgets/faces/usage/UsageFaceBase.qml | shared | conflict |
| src/quickshell/widgets/faces/usage/UsageFaceCircleBase.qml | qml/widgets/faces/usage/UsageFaceCircleBase.qml | shared | conflict |

### Changed shortcut definitions

- src/quickshell/reusables/display/focustimer/FocusTimerPanel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/info/SysData.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/system/FocusTimer.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [35ee8f4a9ef8](https://github.com/ilyamiro/serpantinum/commit/35ee8f4a9ef8b9931ab71cafa74d6393a047ab23) — ilyamiro: docs: add Trendshift and GitHub stats badges to README
- [9cb4cf849b26](https://github.com/ilyamiro/serpantinum/commit/9cb4cf849b269439e0256084cd0f0fcf41974f99) — ilyamiro: docs: move and resize README badges below banner
- [0185f6a4755f](https://github.com/ilyamiro/serpantinum/commit/0185f6a4755fda0ee3285c031dd0961a37e6631d) — ilyamiro: docs: move Ko-fi button above banner and center Trendshift badge
- [ed6be0e13e76](https://github.com/ilyamiro/serpantinum/commit/ed6be0e13e76f00a711c8155841cdafc5c5be109) — ilyamiro: docs: restore Ko-fi button to native size in README
- [842737d1f476](https://github.com/ilyamiro/serpantinum/commit/842737d1f476f3471a17669d36b09446060475a9) — ilyamiro: feat: add timer, stopwatch and pomodoro CLI commands
- [d257ed0c00f2](https://github.com/ilyamiro/serpantinum/commit/d257ed0c00f2a67cf178e89a9826e2125f9db59f) — ilyamiro: fix(sysinfo): scale disk sizes past 1 TB (#713)
- [38c41759159e](https://github.com/ilyamiro/serpantinum/commit/38c41759159e835ac39914343722b67262b1f252) — ilyamiro: refactor(lock): remove unused disk label properties

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
