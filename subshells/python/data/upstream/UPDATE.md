## Upstream update: python

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): [492ed93fbf57 → 98d5178f0efb](https://github.com/ilyamiro/serpantinum/compare/492ed93fbf57f8d4d0cf8a30ff07c51e97010511...98d5178f0efb9a4007ee8ef970572de144919ce6)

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
- [ ] qml/assets/themes/Nightfox.json (src/assets/themes/Nightfox.json): Ryoku&#x27;s themes and widgets can no longer be read from it: src/quickshell/widgets/WidgetRegistry.qml: types.visualizer: unrecognised key &#x27;defaultWidthRatio&#x27;
- [ ] qml/bar/Bar.qml (src/quickshell/bar/Bar.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/bar/BarModuleRegistry.qml (src/quickshell/bar/BarModuleRegistry.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/bat/BatFace.qml (src/quickshell/bar/faces/bat/BatFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/focus/FocusFace.qml (src/quickshell/bar/faces/focus/FocusFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/info/InfoFace.qml (src/quickshell/bar/faces/info/InfoFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/kb/KbFace.qml (src/quickshell/bar/faces/kb/KbFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/media/MediaFace.qml (src/quickshell/bar/faces/media/MediaFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/timedate/MaterialFace.qml (src/quickshell/bar/faces/timedate/MaterialFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/vis/VisFace.qml (src/quickshell/bar/faces/vis/VisFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/vol/VolFace.qml (src/quickshell/bar/faces/vol/VolFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/wifi/WifiFace.qml (src/quickshell/bar/faces/wifi/WifiFace.qml): overlapping upstream and local edits
- [ ] qml/calendar/CalendarPopup.qml (src/quickshell/calendar/CalendarPopup.qml): overlapping upstream and local edits
- [ ] qml/dock/PythonDock.qml (src/quickshell/dock/Dock.qml): overlapping upstream and local edits
- [ ] qml/guide/AboutTab.qml (src/quickshell/guide/AboutTab.qml): overlapping upstream and local edits
- [ ] qml/guide/GuidePopup.qml (src/quickshell/guide/GuidePopup.qml): overlapping upstream and local edits
- [ ] qml/guide/OnScreenDisplayTab.qml (src/quickshell/guide/OnScreenDisplayTab.qml): overlapping upstream and local edits
- [ ] qml/guide/WelcomeTab.qml (src/quickshell/guide/WelcomeTab.qml): overlapping upstream and local edits
- [ ] qml/guide/bar/general/BarGeneralState.qml (src/quickshell/guide/bar/general/BarGeneralState.qml): overlapping upstream and local edits
- [ ] qml/guide/bar/modules/BarModuleStyleCard.qml (src/quickshell/guide/bar/modules/BarModuleStyleCard.qml): overlapping upstream and local edits
- [ ] qml/guide/general/GeneralLocationSection.qml (src/quickshell/guide/general/GeneralLocationSection.qml): overlapping upstream and local edits
- [ ] qml/guide/general/GeneralTab.qml (src/quickshell/guide/general/GeneralTab.qml): overlapping upstream and local edits
- [ ] qml/guide/notifications/NotificationPositionRow.qml (src/quickshell/guide/notifications/NotificationPositionRow.qml): overlapping upstream and local edits
- [ ] qml/guide/notifications/SoundPicker.qml (src/quickshell/guide/notifications/SoundPicker.qml): overlapping upstream and local edits
- [ ] qml/guide/theme/ThemeAppearanceSection.qml (src/quickshell/guide/theme/ThemeAppearanceSection.qml): overlapping upstream and local edits
- [ ] qml/guide/theme/ThemePresetsSection.qml (src/quickshell/guide/theme/ThemePresetsSection.qml): overlapping upstream and local edits
- [ ] qml/guide/theme/ThemeTab.qml (src/quickshell/guide/theme/ThemeTab.qml): overlapping upstream and local edits
- [ ] qml/guide/theme/ThemeTabState.qml (src/quickshell/guide/theme/ThemeTabState.qml): overlapping upstream and local edits
- [ ] qml/guide/wellbeing/WellbeingBottomPanel.qml (src/quickshell/guide/wellbeing/WellbeingBottomPanel.qml): overlapping upstream and local edits
- [ ] qml/guide/wellbeing/WellbeingMidRow.qml (src/quickshell/guide/wellbeing/WellbeingMidRow.qml): overlapping upstream and local edits
- [ ] qml/guide/wellbeing/WellbeingState.qml (src/quickshell/guide/wellbeing/WellbeingState.qml): overlapping upstream and local edits
- [ ] qml/media/MusicAudioView.qml (src/quickshell/media/MusicAudioView.qml): overlapping upstream and local edits
- [ ] qml/media/MusicBottomHeader.qml (src/quickshell/media/MusicBottomHeader.qml): overlapping upstream and local edits
- [ ] qml/media/MusicCover.qml (src/quickshell/media/MusicCover.qml): overlapping upstream and local edits
- [ ] qml/media/MusicEqView.qml (src/quickshell/media/MusicEqView.qml): overlapping upstream and local edits
- [ ] qml/media/MusicEqualizerState.qml (src/quickshell/media/MusicEqualizerState.qml): overlapping upstream and local edits
- [ ] qml/media/MusicPlayerState.qml (src/quickshell/media/MusicPlayerState.qml): overlapping upstream and local edits
- [ ] qml/media/art_fetch.sh (src/quickshell/media/art_fetch.sh): overlapping upstream and local edits
- [ ] qml/media/equalizer.sh (src/quickshell/media/equalizer.sh): overlapping upstream and local edits
- [ ] qml/network/NetworkCardLayer.qml (src/quickshell/network/NetworkCardLayer.qml): overlapping upstream and local edits
- [ ] qml/network/NetworkCoreLayer.qml (src/quickshell/network/NetworkCoreLayer.qml): overlapping upstream and local edits
- [ ] qml/network/NetworkPopup.qml (src/quickshell/network/NetworkPopup.qml): overlapping upstream and local edits
- [ ] qml/notifications/Notification.qml (src/quickshell/notifications/Notification.qml): overlapping upstream and local edits
- [ ] qml/notifications/NotificationManager.qml (src/quickshell/notifications/NotificationManager.qml): overlapping upstream and local edits
- [ ] qml/notifications/styles/MaterialDecor.qml (src/quickshell/notifications/styles/MaterialDecor.qml): overlapping upstream and local edits
- [ ] qml/quickactions/Floating.qml (src/quickshell/quickactions/Floating.qml): overlapping upstream and local edits
- [ ] qml/quickactions/actions/DrawAction.qml (src/quickshell/quickactions/actions/DrawAction.qml): overlapping upstream and local edits
- [ ] qml/reusables/behavior/Draggable.qml (src/quickshell/reusables/behavior/Draggable.qml): overlapping upstream and local edits
- [ ] qml/reusables/display/FlipIcon.qml (src/quickshell/reusables/display/FlipIcon.qml): overlapping upstream and local edits
- [ ] qml/reusables/display/GlassFill.qml (src/quickshell/reusables/display/GlassFill.qml): not allowed by the store&#x27;s checks: repeating 450 ms Timer whose running (!rt.ready &amp;&amp; rt.resolveAttempts &lt; 24) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/python&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/reusables/display/GlassFill.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- All 102 conflicts are retained in `data/upstream/report.json`.

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/python/qml/guide/display/DisplayWidgetsState.qml:159: &#x27;Qt.resolvedUrl(&quot;../../widgets/&quot; + v.file)&#x27; may load each of qml/widgets/faces/calendar/CalendarCookie.qml, qml/widgets/faces/calendar/CalendarFace.qml, qml/widgets/faces/calendar/CalendarFaceMonth.qml and 14 more, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27;, &#x27;desktopWidgets/python&#x27;, &#x27;dock/python&#x27;, &#x27;launcher/python&#x27;, &#x27;notification/python-notifications&#x27;, &#x27;osd/python-osd&#x27;, &#x27;polkit/python-polkit&#x27;, &#x27;sidebar/python-syspanel&#x27;, &#x27;wallpaperPicker/...
- [ ] subshells/python/qml/guide/display/DisplayWidgetsState.qml:164: &#x27;Qt.resolvedUrl(&quot;../../widgets/faces/&quot; + cap + &quot;Face.qml&quot;)&#x27; may load each of qml/widgets/faces/calendar/CalendarFace.qml, qml/widgets/faces/uptime/UptimeFace.qml, qml/widgets/faces/wellbeing/WellbeingFace.qml, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27;, &#x27;desktopWidgets/python&#x27;, &#x27;dock/python&#x27;, &#x27;launcher/python&#x27;, &#x27;notification/python-notifications&#x27;, &#x27;osd/python-osd&#x27;, &#x27;polkit/python-polkit&#x27;, &#x27;sidebar/python-syspanel&#x27;, &#x27;wallpaperPicker/pytho...
- [ ] subshells/python/qml/guide/display/SavePresetPopup.qml:117: &#x27;Qt.resolvedUrl(&quot;../../widgets/&quot; + v.file)&#x27; may load each of qml/widgets/faces/calendar/CalendarCookie.qml, qml/widgets/faces/calendar/CalendarFace.qml, qml/widgets/faces/calendar/CalendarFaceMonth.qml and 14 more, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27;, &#x27;desktopWidgets/python&#x27;, &#x27;dock/python&#x27;, &#x27;launcher/python&#x27;, &#x27;notification/python-notifications&#x27;, &#x27;osd/python-osd&#x27;, &#x27;polkit/python-polkit&#x27;, &#x27;sidebar/python-syspanel&#x27;, &#x27;wallpaperPicker/pyth...
- [ ] subshells/python/qml/guide/display/SavePresetPopup.qml:122: &#x27;Qt.resolvedUrl(&quot;../../widgets/faces/&quot; + cap + &quot;Face.qml&quot;)&#x27; may load each of qml/widgets/faces/calendar/CalendarFace.qml, qml/widgets/faces/uptime/UptimeFace.qml, qml/widgets/faces/wellbeing/WellbeingFace.qml, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27;, &#x27;desktopWidgets/python&#x27;, &#x27;dock/python&#x27;, &#x27;launcher/python&#x27;, &#x27;notification/python-notifications&#x27;, &#x27;osd/python-osd&#x27;, &#x27;polkit/python-polkit&#x27;, &#x27;sidebar/python-syspanel&#x27;, &#x27;wallpaperPicker/python-wa...

### Warnings

- Upstream changed the source of Ryoku adapter qml/panels/Host.qml: src/quickshell/Main.qml (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/dock/qmldir: src/quickshell/bar/faces/dock/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/focus/qmldir: src/quickshell/bar/faces/focus/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/vol/qmldir: src/quickshell/bar/faces/vol/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/workspaces/qmldir: src/quickshell/bar/faces/workspaces/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/guide/bar/modules/qmldir: src/quickshell/guide/bar/modules/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/qmldir: src/quickshell/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/reusables/qmldir: src/quickshell/reusables/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/singletons/audio/Spectrum.qml: src/quickshell/singletons/audio/Spectrum.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/environment/Gamma.qml: src/quickshell/singletons/environment/Gamma.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/environment/Location.qml: src/quickshell/singletons/environment/Location.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/environment/Weather.qml: src/quickshell/singletons/environment/Weather.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/info/SysData.qml: src/quickshell/singletons/info/SysData.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Brightness.qml: src/quickshell/singletons/system/Brightness.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Caching.qml: src/quickshell/singletons/system/Caching.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Compositor.qml: src/quickshell/singletons/system/Compositor.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Config.qml: src/quickshell/singletons/system/Config.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Updater.qml: src/quickshell/singletons/system/Updater.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/theme/ThemeBackend.qml: src/quickshell/singletons/theme/ThemeBackend.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/calendar/qmldir: src/quickshell/widgets/faces/calendar/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/christmas/qmldir: src/quickshell/widgets/faces/christmas/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/github/qmldir: src/quickshell/widgets/faces/github/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/music/qmldir: src/quickshell/widgets/faces/music/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/qmldir: src/quickshell/widgets/faces/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/uptime/qmldir: src/quickshell/widgets/faces/uptime/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/video/qmldir: src/quickshell/widgets/faces/video/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/weather/qmldir: src/quickshell/widgets/faces/weather/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/wellbeing/qmldir: src/quickshell/widgets/faces/wellbeing/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/caching.sh: src/scripts/caching.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/cli_help.sh: src/scripts/cli_help.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/config.sh: src/scripts/config.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/gamma.sh: src/scripts/gamma.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/i18n.sh: src/scripts/i18n.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/migrate_cliphist.sh: src/scripts/migrate_cliphist.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/migrate_easyeffects.sh: src/scripts/migrate_easyeffects.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/migrate_niri_overview.sh: src/scripts/migrate_niri_overview.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/qs_manager.sh: src/scripts/qs_manager.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/system/power.sh: src/scripts/system/power.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/update/CONTRACT.md: src/scripts/update/CONTRACT.md (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/update/activation.py: src/scripts/update/activation.py (Ryoku adapter (protected in schema 1).)
- All 58 warnings are retained in `data/upstream/report.json`.

### Adopted upstream files

- qml/assets/languages/bn.json
- qml/assets/shaders/widgets/focus_prism.frag
- qml/assets/shaders/widgets/focus_prism.frag.qsb
- qml/bar/faces/dock/BarDockButton.qml
- qml/bar/faces/dock/BarDockFace.qml
- qml/bar/faces/focus/DefaultFace.qml
- qml/bar/faces/focus/PrismFace.qml
- qml/bar/faces/mic/MicFace.qml
- qml/bar/faces/wellbeing/WellbeingFace.qml
- qml/bar/faces/workspaces/SteppedMotion.qml
- qml/guide/bar/modules/BarDockAppPicker.qml
- qml/guide/bar/modules/BarDockAppsEditor.qml
- qml/guide/bar/modules/BarDockCard.qml
- qml/guide/bar/modules/BarWellbeingCard.qml
- qml/notifications/types/Bluetooth.qml
- qml/reusables/display/WallpaperLayerProvider.qml
- qml/reusables/inputs/AccentSelector.qml
- qml/reusables/inputs/ColorPicker.qml
- qml/reusables/inputs/ColorPickerPopup.qml
- qml/singletons/info/ScreenTime.qml
- qml/singletons/system/DirState.js
- qml/widgets/faces/calendar/CalendarCookie.qml
- qml/widgets/faces/calendar/CalendarFace.qml
- qml/widgets/faces/calendar/CalendarFaceMonth.qml
- qml/widgets/faces/christmas/WidgetCardDecor.qml
- qml/widgets/faces/github/GithubData.qml
- qml/widgets/faces/github/GithubFaceCompact.qml
- qml/widgets/faces/music/MusicFaceCover.qml
- qml/widgets/faces/uptime/UptimeFace.qml
- qml/widgets/faces/video/VideoFaceBase.qml
- qml/widgets/faces/video/VideoFaceRect.qml
- qml/widgets/faces/video/VideoFaceRound.qml
- qml/widgets/faces/video/VideoFaceRounded.qml
- qml/widgets/faces/weather/WeatherFaceMaterial.qml
- qml/widgets/faces/wellbeing/WellbeingFace.qml
- qml/widgets/faces/wellbeing/WellbeingFaceCircle.qml
- qml/widgets/faces/wellbeing/WellbeingFaceCompact.qml
- qml/widgets/faces/wellbeing/WellbeingFaceWeek.qml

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
| .github/ISSUE_TEMPLATE/bug_report.yml | outside port | shared | outside port |
| .github/ISSUE_TEMPLATE/config.yml | outside port | shared | outside port |
| .github/workflows/deploy-site.yml | outside port | shared | outside port |
| .github/workflows/release-manifest.yml | outside port | shared | outside port |
| CHANGELOG.md | outside port | shared | outside port |
| README.md | outside port | shared | outside port |
| bin/serpantinum | outside port | shared | outside port |
| bin/serpantinumd | outside port | shared | outside port |
| compositors/umbriel/config/keybinds.toml | outside port | shared | outside port |
| config/serpantinum/settings.json | outside port | settings | outside port |
| docs/FAQ.md | outside port | shared | outside port |
| docs/cli/client.md | outside port | shared | outside port |
| docs/components/serpantinum-audio.md | outside port | shared | outside port |
| docs/components/serpantinum-core.md | outside port | shared | outside port |
| docs/components/serpantinum-gamma.md | outside port | shared | outside port |
| docs/configure/Configure.md | outside port | shared | outside port |
| docs/configure/compositors/umbriel.md | outside port | shared | outside port |
| docs/installation/installation.md | outside port | shared | outside port |
| docs/telemetry.md | outside port | shared | outside port |
| flake.lock | outside port | shared | outside port |
| install/install.sh | outside port | shared | outside port |
| install/modules/audio.sh | outside port | shared | outside port |
| install/modules/config.sh | outside port | shared | outside port |
| install/modules/core.sh | outside port | shared | outside port |
| install/modules/daemons.sh | outside port | shared | outside port |
| install/modules/deploy.sh | outside port | shared | outside port |
| install/modules/deps.sh | outside port | shared | outside port |
| install/modules/gamma.sh | outside port | shared | outside port |
| install/modules/pm/pacman.sh | outside port | shared | outside port |
| install/modules/pm/portage.sh | outside port | shared | outside port |
| install/modules/pm/void.sh | outside port | shared | outside port |
| install/modules/prefetch.sh | outside port | shared | outside port |
| install/modules/service.sh | outside port | shared | outside port |
| install/modules/ski.sh | outside port | shared | outside port |
| install/modules/step_runner.sh | outside port | shared | outside port |
| install/modules/telemetry.sh | outside port | shared | outside port |
| install/modules/ui.sh | outside port | shared | outside port |
| install/modules/uninstall.sh | outside port | shared | outside port |
| install/modules/version.sh | outside port | shared | outside port |
| install/release_manifest.py | outside port | shared | outside port |
| install/requirements.json | outside port | shared | outside port |
| install/tests/apptheme_test.py | outside port | shared | outside port |
| install/tests/deploy_config_test.sh | outside port | shared | outside port |
| install/tests/migrate_easyeffects_test.sh | outside port | shared | outside port |
| install/tests/portage_pm_test.sh | outside port | shared | outside port |

All 625 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- src/quickshell/Main.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/ShellOverlayWindow.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/bar/Bar.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/bar/faces/bt/BtFace.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/bar/faces/media/MediaFace.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/bar/faces/timedate/BadgeFace.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/bar/faces/wifi/WifiFace.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/bar/faces/workspaces/WorkspacesFace.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/calendar/CalendarPopup.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/guide/DockTab.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/guide/GuidePopup.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/guide/bar/general/BarGeneralState.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/guide/bar/modules/BarModulesSettings.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/guide/general/LocationInfo.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/guide/notifications/NotificationsSoundSection.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/guide/notifications/NotificationsTab.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/guide/wellbeing/WellbeingState.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/media/MusicEqView.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/media/MusicEqualizerState.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/media/MusicPlayerState.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/media/MusicPopup.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/network/NetworkCardLayer.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/network/NetworkCoreLayer.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/network/NetworkPopup.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/notifications/Notification.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/notifications/NotificationManager.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/notifications/NotificationPopups.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/notifications/types/Screenshot.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/popouts/SideMusicPopout.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/popouts/TrayBase.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/quickactions/Floating.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/quickactions/actions/Calculator.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/quickactions/actions/DrawAction.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/quickactions/actions/Notes.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/behavior/ScreenPositionSelector.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/display/GlassFill.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/display/NotificationBox.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/display/focustimer/FocusPomodoroPanel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/display/focustimer/FocusTimerPanel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/guide/SettingsRow.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/inputs/Dropdown.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/inputs/FilePicker.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/inputs/Input.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/inputs/NumberSelector.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/inputs/Switch.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/reusables/inputs/TimeSelector.qml: 4 added/changed, 4 removed/changed definitions, listed in the report.
- src/quickshell/reusables/media/Visualizer.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/audio/Lyrics.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/audio/MprisController.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/audio/Sounds.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/environment/Gamma.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/info/SysData.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/info/SystemInfo.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/system/AppMatcher.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/system/Caching.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/system/Config.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/system/FocusTimer.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/system/I18n.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/system/Updater.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- src/quickshell/singletons/theme/ThemeBackend.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [decff4a8f1a7](https://github.com/ilyamiro/serpantinum/commit/decff4a8f1a75095ed26449d7cc7ea2a9aeaa86a) — ilyamiro: feat(widgets): opacity slider fades only the widget background
- [e1a1776fa254](https://github.com/ilyamiro/serpantinum/commit/e1a1776fa254bd8b578341f3a13c84ae894dd86f) — ilyamiro: feat(bar): microphone module, circle volume style and ring thickness setting
- [755e159602b3](https://github.com/ilyamiro/serpantinum/commit/755e159602b3b0cd30a7639841d5b58cfacdfcb5) — Goutham Krishna: fix(network): respect the selected tab when opening popup (#656)
- [486675652260](https://github.com/ilyamiro/serpantinum/commit/486675652260c9ea86056f23303b3092657fc3af) — ilyamiro: feat(bar): wave style for the volume and microphone modules
- [34dff0ffad42](https://github.com/ilyamiro/serpantinum/commit/34dff0ffad425eeef6fb5289ba8c8e26173cd68d) — ilyamiro: feat(media): add mini bar style with accent pill, album art and playback time
- [f24267b60052](https://github.com/ilyamiro/serpantinum/commit/f24267b60052690926173c6ee879568f0569f294) — ilyamiro: feat(bar): wellbeing screen time module with pill, text, circle and wave styles
- [f6bfee59ba48](https://github.com/ilyamiro/serpantinum/commit/f6bfee59ba483aa66a7a6bc8d3650028fb3dcbb9) — ilyamiro: feat(bar): ring thickness setting for the wellbeing module
- [c3b15af7a9ef](https://github.com/ilyamiro/serpantinum/commit/c3b15af7a9ef1d528a32fdc8e045891a4293352b) — ilyamiro: feat(bar): custom accent colors with a reusable color picker supporting hex, RGB and HSL
- [d677af94639b](https://github.com/ilyamiro/serpantinum/commit/d677af94639baebf778a7c1d88bfe271d6f257bc) — ilyamiro: perf(wallpaper): load cached thumbnails in grid and gallery cards and sharpen the selected gallery card
- [39664d3a6e97](https://github.com/ilyamiro/serpantinum/commit/39664d3a6e974c60466c3d4b39320ea105cc8d0f) — ilyamiro: fix(wallpaper): focus the first item when the current wallpaper is not in the wallpaper folder
- [f300b79bd44e](https://github.com/ilyamiro/serpantinum/commit/f300b79bd44e6f58ff4ac008c74778e48d12b75f) — ilyamiro: feat(update): add update engine foundation with object store and versioned trees
- [fd9197b36316](https://github.com/ilyamiro/serpantinum/commit/fd9197b363167566c5daed8bcb1828e9d3ee05ed) — ilyamiro: feat(release): build and attach an update manifest to each release
- [5fbbecea65c0](https://github.com/ilyamiro/serpantinum/commit/5fbbecea65c03a3db8fab6a2abb471cae6b3575f) — ilyamiro: feat(update): stage releases in the background with per-file downloads and tier detection
- [ac33d38efcd4](https://github.com/ilyamiro/serpantinum/commit/ac33d38efcd40a442fb45a50e7286ece2fc71d98) — ilyamiro: feat(update): activate updates at shell start with migrations, rollback and telemetry
- [b7194b564a24](https://github.com/ilyamiro/serpantinum/commit/b7194b564a242ee7f13ce7fba9e536c496b1f076) — ilyamiro: feat(install): deploy into versioned trees shared with the self-updater
- [ca16ba7495ea](https://github.com/ilyamiro/serpantinum/commit/ca16ba7495ea01e999a7ef6bc88e633a4bfad502) — ilyamiro: feat(cli): add serpantinum update with check, status and rollback
- [3966073b826c](https://github.com/ilyamiro/serpantinum/commit/3966073b826c030d8eaf0329cf1632113be3e5ad) — ilyamiro: feat(updater): show background update progress and restart to update in the shell
- [e21dd9133ad3](https://github.com/ilyamiro/serpantinum/commit/e21dd9133ad3d4feb5a9a4ccb030e8492d49f54f) — ilyamiro: docs: describe automatic updates and serpantinum update
- [f9832361b48b](https://github.com/ilyamiro/serpantinum/commit/f9832361b48b0d3b87e36da7bb05fe62b54cf3c3) — ilyamiro: fix(update): detect external install kind from running tree before user base
- [370dec0c0402](https://github.com/ilyamiro/serpantinum/commit/370dec0c040210de3662579a7a8b8a3eef09f9d9) — ilyamiro: fix(update): preserve rollback versions in check output and notification
- [6811a4e8e518](https://github.com/ilyamiro/serpantinum/commit/6811a4e8e518e6f169962075a11d64770f22a022) — ilyamiro: fix(install): remove plain-file daemons on uninstall and report failed command links
- [3aca33b1be3a](https://github.com/ilyamiro/serpantinum/commit/3aca33b1be3aa4fa09dd68e552e5be23ad49e79b) — ilyamiro: fix(update): skip the crash rollback when the session is ending
- [5dd591f1f109](https://github.com/ilyamiro/serpantinum/commit/5dd591f1f109e6387e02517ac856c5deec95f136) — ilyamiro: fix(updater): repair command links, find a terminal for password prompts and shorten the download label
- [17205a690ca7](https://github.com/ilyamiro/serpantinum/commit/17205a690ca755541793ec5bfc43abeef27d5299) — ilyamiro: ci: attach the update manifest to each release
- [74f0a01c8ea3](https://github.com/ilyamiro/serpantinum/commit/74f0a01c8ea3855f46683442eb07ee541182b51d) — ilyamiro: docs: describe command link repair, terminal fallback and logout handling
- [9b0bea29a673](https://github.com/ilyamiro/serpantinum/commit/9b0bea29a673c8e367aa0b052a76075a440ee54c) — ilyamiro: fix(updater): close settings when repair opens the terminal
- [9dafd49158fa](https://github.com/ilyamiro/serpantinum/commit/9dafd49158fa301cedbae40d58b4ebba91d83f60) — ilyamiro: fix(presets): render liquid glass correctly in captured widget previews
- [811f4da460d3](https://github.com/ilyamiro/serpantinum/commit/811f4da460d3c9738827070f9bcf8ead0d798cfe) — ilyamiro: docs(telemetry): describe the update report and its method field
- [039227833f3b](https://github.com/ilyamiro/serpantinum/commit/039227833f3b1197b5929486e2a9c0f5d655ca3d) — ilyamiro: feat(presets): growth-aware trending score and a fresh picks sidebar for new presets with traction
- [5f669090484c](https://github.com/ilyamiro/serpantinum/commit/5f669090484c2732f3cee8480ec8e1422d0d39fb) — ilyamiro: feat(presets): suggest newer and smaller growing presets outside the trending page
- [c36e58b74606](https://github.com/ilyamiro/serpantinum/commit/c36e58b7460696c59dccbad878b92a9619717b7e) — ilyamiro: style(presets): wider gallery with five columns and full names and stats in suggestions
- [e44809eb75e6](https://github.com/ilyamiro/serpantinum/commit/e44809eb75e6a3b07d877280c442e39c6c3a87b6) — ilyamiro: style(presets): keep the suggestions panel pinned beside the whole page and show 8 entries
- [5649794a1fe9](https://github.com/ilyamiro/serpantinum/commit/5649794a1fe9143a03a5bcd30f38a1ed4b639852) — ilyamiro: fix(presets): put the suggestions panel back beside the preset rows and keep it in view while scrolling
- [2482396b12e5](https://github.com/ilyamiro/serpantinum/commit/2482396b12e5cb180762619d47d813dce8676f9f) — ilyamiro: fix(presets): let the suggestions panel scroll with the preset list
- [d694e2b0d8f4](https://github.com/ilyamiro/serpantinum/commit/d694e2b0d8f49df26a0c8720bd72fe99c9d7091a) — ilyamiro: style(presets): show 10 suggestions
- [95b5f805b036](https://github.com/ilyamiro/serpantinum/commit/95b5f805b0360bf1c79bb8a3733b61266c1f9af8) — ilyamiro: feat(presets): allow up to 10 images in shared presets and refuse sharing presets with more
- [fe972efd3844](https://github.com/ilyamiro/serpantinum/commit/fe972efd384432cb50333ff12896c9aa452afc70) — ilyamiro: feat(presets): rank suggestions by a steeply decaying recent activity score
- [0463e82c5c64](https://github.com/ilyamiro/serpantinum/commit/0463e82c5c6407d7ca47ca321ab37ef9e2b44435) — ilyamiro: feat(widgets): uptime and calendar widgets and a cover variant for the music widget
- [13bbb0d3fa57](https://github.com/ilyamiro/serpantinum/commit/13bbb0d3fa575ea28a6bd85fbb688647ae42c177) — ilyamiro: feat(widgets): duplicate button in the widget redactor
- [999cedd99709](https://github.com/ilyamiro/serpantinum/commit/999cedd99709fd5f78a1d9549d5bca27eddb1bf8) — ilyamiro: feat(widgets): show visualizer toggle for the full and cover music widgets
- [29c7c01f283a](https://github.com/ilyamiro/serpantinum/commit/29c7c01f283a7383df9682011ad2911553386798) — ilyamiro: feat(widgets): month variant for the calendar widget, restyled date header and week number
- [4795a40b26ce](https://github.com/ilyamiro/serpantinum/commit/4795a40b26cee7186565d63733c6641cac706753) — ilyamiro: fix(i18n): add missing launcher layout, Gentoo and wallpaper pack translations
- [d0b676a31fa5](https://github.com/ilyamiro/serpantinum/commit/d0b676a31fa56df1a23af243859731bee0fbfed8) — ilyamiro: fix(update): restart into the active tree after rollback from the CLI
- [d38524202ea7](https://github.com/ilyamiro/serpantinum/commit/d38524202ea7d2dded3f1d37300b60d7a1b5d83c) — ilyamiro: fix(update): report up to date when the latest release has no manifest
- [ae8ebb2dcca7](https://github.com/ilyamiro/serpantinum/commit/ae8ebb2dcca75a52c1ddf28e002f72e4bccb8926) — ilyamiro: fix(config): turn do not disturb off by default
- [e4141c8707e0](https://github.com/ilyamiro/serpantinum/commit/e4141c8707e00920bf4fa32c620924cf98da79d0) — ilyamiro: fix(whatsnew): skip the popup after rolling back to an older release
- [2d6d6fd22c06](https://github.com/ilyamiro/serpantinum/commit/2d6d6fd22c061903972d18f4f44f0f2ef041bd81) — ilyamiro: feat(updater): leave updates to serpantinum update when automatic updates are off and restyle the rollback banner
- [2b5bc7877f51](https://github.com/ilyamiro/serpantinum/commit/2b5bc7877f5125b62e483c28eb68eb0a7c3c2e04) — Illia Miroshnichenko: Merge pull request #662 from ilyamiro/feat/self-update
- [4fcf722721cc](https://github.com/ilyamiro/serpantinum/commit/4fcf722721cc5d7240f518fa531c5bbb77c5df72) — ilyamiro: feat(whatsnew): add 2.7.0 release notes
- [2a1613165bc0](https://github.com/ilyamiro/serpantinum/commit/2a1613165bc09193a363442b43a0f94990af6246) — ilyamiro: chore: release 2.7.0
- [638e3e90ece4](https://github.com/ilyamiro/serpantinum/commit/638e3e90ece4ba6fad2096d79909debc7def7f50) — ilyamiro: fix(updater): stop warning about missing status and last notified files
- [f1b495758f07](https://github.com/ilyamiro/serpantinum/commit/f1b495758f071094994f606423def9e2180b8d3f) — ilyamiro: feat(widgets): restyle the full weather widget and fix the calendar wind unit
- [a933ec34165a](https://github.com/ilyamiro/serpantinum/commit/a933ec34165a0e7b2dc13eebcd434773133da5ba) — ilyamiro: chore: update flake.lock
- [c98862a68778](https://github.com/ilyamiro/serpantinum/commit/c98862a6877810f755b1a9efbfa4f96248cfcdba) — ilyamiro: fix(cli): ignore inherited SERPANTINUM_DIR from old or pruned install trees
- [25d71ca5ec26](https://github.com/ilyamiro/serpantinum/commit/25d71ca5ec26303122e090216eb64b390f8717b0) — ilyamiro: feat(widgets): add material weather face and restore the original full face
- [c66e1dce8f19](https://github.com/ilyamiro/serpantinum/commit/c66e1dce8f19ba6f97ec223414e0cc45179a06fb) — ilyamiro: style(widgets): give calendar week days the weather hour tile look
- [c795653f1398](https://github.com/ilyamiro/serpantinum/commit/c795653f1398832fc288ff614add74d166346796) — ilyamiro: fix(update): keep install trees the running shell still uses until it restarts
- [907bd8843953](https://github.com/ilyamiro/serpantinum/commit/907bd884395352a0e2f4af675d8fdb8e2dee2b23) — ilyamiro: style(widgets): enlarge and rebalance the calendar face header
- [c50d4bff8fb3](https://github.com/ilyamiro/serpantinum/commit/c50d4bff8fb335fc8661f138345870ac97692317) — ilyamiro: style(widgets): rebalance the cover music face seek bar and visualizer
- [e50340b83dc7](https://github.com/ilyamiro/serpantinum/commit/e50340b83dc7d6e1347c1ba6fc51049f242f7640) — ilyamiro: feat(widgets): add christmas decorations to calendar, uptime and cover music faces
- [da8319d5c555](https://github.com/ilyamiro/serpantinum/commit/da8319d5c555602557283b402fb9a3301827e6b1) — ilyamiro: style(widgets): give the material user face fuller christmas decorations
- [d87c37dcacbb](https://github.com/ilyamiro/serpantinum/commit/d87c37dcacbb2df054404a6f4d35b502f9eb82f0) — ilyamiro: fix(bar): default the mic accent to mauve to match volume
- [504e786d86d6](https://github.com/ilyamiro/serpantinum/commit/504e786d86d614f267985121bdbdebe403ff41b1) — ilyamiro: fix(guide): take bar layout editor module colors from their default accents
- [feac3a769519](https://github.com/ilyamiro/serpantinum/commit/feac3a769519ee4e8d95143da3c63b3fbe937c5e) — ilyamiro: fix(marquee): keep multi-line titles on a single line
- [f80e29a93a8e](https://github.com/ilyamiro/serpantinum/commit/f80e29a93a8e7688c1b988b9a0c3230f9ac393da) — ilyamiro: style(bar): give the wellbeing pill more horizontal padding
- [372c30cbf85f](https://github.com/ilyamiro/serpantinum/commit/372c30cbf85f2275d70d66ac2782d357375de234) — ilyamiro: fix(bar): stop tray style previews from opening the real tray menu
- [825782c9b63f](https://github.com/ilyamiro/serpantinum/commit/825782c9b63fc77b5d6a1157a84d031b5c261a7b) — ilyamiro: perf(wallpaper): drop thumbnail generation and load original images in grid and gallery cards
- [2d3cd9cce11f](https://github.com/ilyamiro/serpantinum/commit/2d3cd9cce11f4e52631519af253f962f1fb86b92) — ilyamiro: chore(wallpaper): remove the leftover thumbnail cache when the picker opens
- [e55983fc21c5](https://github.com/ilyamiro/serpantinum/commit/e55983fc21c56b34bfb6a3d8d62409cb09f2be63) — ilyamiro: feat(lock): duplicate, background-only opacity and arrow key nudging in the lockscreen editor
- [b35401cd0f03](https://github.com/ilyamiro/serpantinum/commit/b35401cd0f031a49639e32254b2f0312897b9165) — ilyamiro: fix(widgets): hide the weather location in preset previews
- [944531d718ae](https://github.com/ilyamiro/serpantinum/commit/944531d718ae2cca4b2d4eab1527b375a2d31518) — ilyamiro: feat(presets): ship the preset&#x27;s font when it isn&#x27;t bundled with Serpantinum
- [c54105d1088a](https://github.com/ilyamiro/serpantinum/commit/c54105d1088ad1d4cba3f6ffebcde1843d937bef) — ilyamiro: feat(widgets): add wellbeing desktop widget with default, compact, circle and week variants
- [347df05ac4ca](https://github.com/ilyamiro/serpantinum/commit/347df05ac4cabe38642606eb3a6f0911be3c9e30) — ilyamiro: fix(widgets): Pixel-style overlapping digits with equal row widths in the Material clock
- [aad5da611c9b](https://github.com/ilyamiro/serpantinum/commit/aad5da611c9b9ceb37f158330f566fa2cbecdfc3) — ilyamiro: feat(whatsnew): add 2.7.1 release notes
- [dd2d9529ba0c](https://github.com/ilyamiro/serpantinum/commit/dd2d9529ba0cd284124b58240cdc83bb2df9533f) — ilyamiro: chore: release 2.7.1
- [c40b5458811a](https://github.com/ilyamiro/serpantinum/commit/c40b5458811a005368c56277a3731ef1e830ca5c) — ilyamiro: fix(presets): bake the quickshell path into the preset link handler so it works outside the wrapper&#x27;s PATH
- [1ba6ec1a32ef](https://github.com/ilyamiro/serpantinum/commit/1ba6ec1a32ef7349f0fd9ee79b88f546a22565e7) — ilyamiro: feat(widgets): add compact variant for the GitHub widget
- [2a10edabc6e2](https://github.com/ilyamiro/serpantinum/commit/2a10edabc6e21bf3767e798c121d71d4de2d591d) — ilyamiro: fix(widgets): refresh the Material clock cut-out when a 1 appears in a row
- [070e618abc97](https://github.com/ilyamiro/serpantinum/commit/070e618abc9741930fc3ba22ae85f44298286a8c) — ilyamiro: fix(widgets): use the theme accent instead of the weather color in the Material weather face
- [433541b3d82b](https://github.com/ilyamiro/serpantinum/commit/433541b3d82b174d834699acbf2e00321ab9ae9c) — ilyamiro: fix(settings): keep the requested tab when the last-tab restore loads after first open
- [d3dff6d078eb](https://github.com/ilyamiro/serpantinum/commit/d3dff6d078eb739cb877ebb186e4bafe0444adc1) — ilyamiro: feat(presets): show more presets from the same author on the preset page
- [6a29962f5d16](https://github.com/ilyamiro/serpantinum/commit/6a29962f5d1635148f702028d69c86dbd2560bf0) — ilyamiro: fix(widgets): show the Material clock in preset snapshots
- [838617d5f445](https://github.com/ilyamiro/serpantinum/commit/838617d5f445b1f65085bf454ad56fba4c5bbeca) — ilyamiro: style(widgets): add a drop shadow to the Material clock face
- [c991425dc372](https://github.com/ilyamiro/serpantinum/commit/c991425dc372331f8848728af971aa2a65e0583a) — ilyamiro: feat(widgets): add a font size control to the simple lyrics face
- [3285d4e51de4](https://github.com/ilyamiro/serpantinum/commit/3285d4e51de4a68a16b32e016b7af3b39b1aecca) — ilyamiro: feat(widgets): show the simple lyrics font size as a percentage
- [b9624463ac67](https://github.com/ilyamiro/serpantinum/commit/b9624463ac672434392391cf012a4a448f411202) — ilyamiro: feat(widgets): add the font size control to the lyrics face
- [edd2232e5c7b](https://github.com/ilyamiro/serpantinum/commit/edd2232e5c7b265a8f2ccbb970035b68bb8d9e19) — ilyamiro: fix(wallpaper): skip search results whose full image can&#x27;t be downloaded
- [1ea5a1f85b80](https://github.com/ilyamiro/serpantinum/commit/1ea5a1f85b80c968399c49c2dfa2be0f63d5792b) — ilyamiro: feat(wallpaper): rename DuckDuckGo provider to web search and fall back to Bing when rate limited
- [c7b54a2490dd](https://github.com/ilyamiro/serpantinum/commit/c7b54a2490dd326fa2106266e24fde4eecd3079e) — ilyamiro: perf(presets): make preset saving non-blocking with async captures and incremental list updates
- [30093e2c2319](https://github.com/ilyamiro/serpantinum/commit/30093e2c2319176f3e95ab580a5e5c6bf9fc5a1a) — ilyamiro: fix(lock): keep the editor chrome on the last selection while it fades out
- [4839b5ea05e5](https://github.com/ilyamiro/serpantinum/commit/4839b5ea05e50aafa4ac2875ed04c112923aa81e) — ilyamiro: fix(presets): keep offscreen capture stages clipped and non-interactive
- [489b7ede71fd](https://github.com/ilyamiro/serpantinum/commit/489b7ede71fd3c5185f915b5809d665c09d5dcba) — ilyamiro: fix(buttons): let wheel events pass through click buttons to scrollable parents
- [dc361a15b316](https://github.com/ilyamiro/serpantinum/commit/dc361a15b316b98f010904cc41a8f200c6adf34e) — ilyamiro: fix(presets): harden async preset captures, tab keep-alive, and lockscreen preview rendering
- [5a3021bf5783](https://github.com/ilyamiro/serpantinum/commit/5a3021bf578321bbc3911fb962212ccfb87e3cad) — ilyamiro: fix(website): stop clipping card shadows in supported platforms and star history
- [888fda381f96](https://github.com/ilyamiro/serpantinum/commit/888fda381f961dcceac9b3c22f3d1cd18732d8a8) — ilyamiro: fix(location): resolve localized city names and drop Unknown placeholders
- [b34942324171](https://github.com/ilyamiro/serpantinum/commit/b3494232417101326f79b1767aed108f276343b7) — Mr_Model: fix(weather): retry Open-Meteo through the public host when the API host is unreachable
- [33f1da3012ba](https://github.com/ilyamiro/serpantinum/commit/33f1da3012bad13c71484cc171c1024df016874e) — ilyamiro: style(theme): redesign app issue popup with a tinted header and bottom-right actions
- [1d0e845f4494](https://github.com/ilyamiro/serpantinum/commit/1d0e845f4494d2641ea2844e47b1fc2f1e612f69) — ilyamiro: style(theme): move app issue popup actions below the code block
- [a6a8d4ffbb0d](https://github.com/ilyamiro/serpantinum/commit/a6a8d4ffbb0d175f125407de21fae7f48f8896aa) — ilyamiro: perf(widgets): stop usage graph animations once further frames are invisible
- [c10795d95fc6](https://github.com/ilyamiro/serpantinum/commit/c10795d95fc63f00b9f0cbae9f34876c03fc64d3) — ilyamiro: feat(website): add a My presets filter to the presets page
- The complete commit/author list is in `data/upstream/credits.json` and the report.

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
