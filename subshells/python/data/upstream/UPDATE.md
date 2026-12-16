## Upstream update: python

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): [38c41759159e → 179d16582f95](https://github.com/ilyamiro/serpantinum/compare/38c41759159e835ac39914343722b67262b1f252...179d16582f9554cf434f20f2e940bee7e9f132b8)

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
| install/requirements.json | outside port | shared | outside port |
| nix/audio.nix | outside port | shared | outside port |
| packaging/aur/serpantinum-git/PKGBUILD | outside port | shared | outside port |
| packaging/aur/serpantinum/PKGBUILD | outside port | shared | outside port |
| src/quickshell/bar/faces/focus/DefaultFace.qml | qml/bar/faces/focus/DefaultFace.qml | bar | merged; local changes preserved |
| src/quickshell/bar/faces/workspaces/WorkspacesFace.qml | qml/bar/faces/workspaces/WorkspacesFace.qml | bar | merged; local changes preserved |
| src/quickshell/media/equalizer.sh | qml/media/equalizer.sh | shared | conflict |

### Changed shortcut definitions

- src/quickshell/bar/faces/workspaces/WorkspacesFace.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [74971c47b6f5](https://github.com/ilyamiro/serpantinum/commit/74971c47b6f54b70704d7f9676e30e3119d54789) — ilyamiro: fix(bar): position workspaces and focus content by x/y so switching bar sides can&#x27;t freeze their size (#714)
- [2b42afd5bd96](https://github.com/ilyamiro/serpantinum/commit/2b42afd5bd96e2195909563708d1beb1069e3488) — ilyamiro: chore(aur): bundle Ski 0.7.12
- [c5153cce0b81](https://github.com/ilyamiro/serpantinum/commit/c5153cce0b817202e7d898a2d54d49a459451609) — ilyamiro: chore(install): require Ski 0.7.12
- [ebee1a0112e5](https://github.com/ilyamiro/serpantinum/commit/ebee1a0112e58d57635f2c5040cc4cb8789bc2ee) — ilyamiro: chore: pin serpantinum-audio 0.4.2
- [179d16582f95](https://github.com/ilyamiro/serpantinum/commit/179d16582f9554cf434f20f2e940bee7e9f132b8) — ilyamiro: fix(eq): stop only the channel test process the script started

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
