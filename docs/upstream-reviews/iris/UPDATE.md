## Upstream update: iris

Source: [snowarch/iNiR](https://github.com/snowarch/iNiR).
[48cdcecb0f60 → 28365436c2a0](https://github.com/snowarch/iNiR/compare/48cdcecb0f6089cfbb7019054602eab28e154b3b...28365436c2a00d083d29503aacfc0b5b321d67c6)

Ryoku adapters and contributor edits are preserved by a mapped three-way merge. No automatic merge or installation is enabled.

### Review and acceptance

- Keybinding source changed; review and announce all bindings: GlobalStates.qml
- Protected Ryoku adapter changed upstream: GlobalStates.qml -&gt; qml/inir/GlobalStates.qml
- qml/inir/ShellIrisPanels.qml: add/delete conflicts with local contribution
- Unmapped upstream file requires porting review: assets/fonts/google-sans-flex/GoogleSansFlex.ttf
- Unmapped upstream file requires porting review: assets/fonts/google-sans-flex/OFL.txt
- Unmapped upstream file requires porting review: assets/icons/fluent/cloudflare-filled.svg
- Unmapped upstream file requires porting review: assets/icons/fluent/cloudflare.svg
- Unmapped upstream file requires porting review: assets/icons/inir.svg
- Keybinding source changed; review and announce all bindings: defaults/niri/config.d/70-binds.kdl
- Upstream licence/notice changed; review and preserve credit: dots/sddm/pixel/shapes/LICENSE
- Protected Ryoku adapter changed upstream: modules/background/qmldir -&gt; qml/inir/modules/background/qmldir
- Keybinding source changed; review and announce all bindings: modules/background/widgets/AbstractBackgroundWidget.qml
- qml/inir/modules/background/widgets/AbstractBackgroundWidget.qml: add/delete conflicts with local contribution
- qml/inir/modules/background/widgets/DesktopEditToolbar.qml: add/delete conflicts with local contribution
- qml/inir/modules/background/widgets/DesktopWidgetIdentity.qml: add/delete conflicts with local contribution
- qml/inir/modules/background/widgets/EditorialWidget.qml: add/delete conflicts with local contribution
- qml/inir/modules/background/widgets/ManifestPopover.qml: add/delete conflicts with local contribution
- qml/inir/modules/background/widgets/WidgetLibraryCard.qml: add/delete conflicts with local contribution
- Keybinding source changed; review and announce all bindings: modules/background/widgets/WidgetManagerPanel.qml
- qml/inir/modules/background/widgets/WidgetManagerPanel.qml: add/delete conflicts with local contribution
- qml/inir/modules/background/widgets/WidgetQuickChoice.qml: add/delete conflicts with local contribution
- qml/inir/modules/background/widgets/WidgetQuickSection.qml: add/delete conflicts with local contribution
- qml/inir/modules/background/widgets/WidgetSurface.qml: add/delete conflicts with local contribution
- qml/inir/modules/background/widgets/battery/BatteryWidget.qml: add/delete conflicts with local contribution
- Protected Ryoku adapter changed upstream: modules/background/widgets/battery/qmldir -&gt; qml/inir/modules/background/widgets/battery/qmldir
- Keybinding source changed; review and announce all bindings: modules/background/widgets/calendar/CalendarUpcomingWidget.qml
- qml/inir/modules/background/widgets/calendar/CalendarUpcomingWidget.qml: add/delete conflicts with local contribution
- Keybinding source changed; review and announce all bindings: modules/background/widgets/calendar/MonthCalendarWidget.qml
- qml/inir/modules/background/widgets/calendar/MonthCalendarWidget.qml: add/delete conflicts with local contribution
- Protected Ryoku adapter changed upstream: modules/background/widgets/calendar/qmldir -&gt; qml/inir/modules/background/widgets/calendar/qmldir
- All 1026 blockers are retained in `data/upstream/report.json`.
- [ ] Verify independent/full/mixed entry loading and complete unload.
- [ ] Verify Settings palette and Ryoku/authored design modes.
- [ ] Review keybinding ports and announce remaps/exclusions.
- [ ] Capture changed UI and run version-matched resource measurements.
- [ ] Owner review; downloads stay paused until accepted.

### Ryoku-owned shortcuts

| Shortcut | Owner/action |
| --- | --- |
| Super+W | Ryogami wallpaper picker |
| Super+V | Ryoku clipboard |
| Super+Escape | Ryoku control menu |
| Super+, | Ryoku Hub |

The item’s `data/KEYBINDINGS.md` records each port, remap, exclusion and outstanding definition.

### Affected files and components

| Source | Port | Components | Result |
| --- | --- | --- | --- |
| .github/CODE_OF_CONDUCT.md | outside port | shared | outside port |
| .github/CONTRIBUTING.md | outside port | shared | outside port |
| .github/ISSUE_TEMPLATE/config.yml | outside port | shared | outside port |
| .github/ISSUE_TEMPLATE/question.yml | outside port | shared | outside port |
| .github/SECURITY.md | outside port | shared | outside port |
| .github/pull_request_template.md | outside port | shared | outside port |
| .gitignore | outside port | shared | outside port |
| ARCHITECTURE.md | outside port | shared | outside port |
| CHANGELOG.md | outside port | shared | outside port |
| GlobalStates.qml | qml/inir/GlobalStates.qml | shared | Ryoku-owned adapter |
| Makefile | outside port | shared | outside port |
| README.md | outside port | shared | outside port |
| STRUCTURE.md | outside port | shared | outside port |
| ShellIiPanels.qml | outside port | shared | outside port |
| ShellIrisPanels.qml | qml/inir/ShellIrisPanels.qml | shared | conflict |
| ShellWafflePanels.qml | outside port | shared | outside port |
| VERSION | outside port | shared | outside port |
| assets/applications/inir-settings.desktop | outside port | desktop, settings | excluded: Not vendored in this baseline; see the reported diff before deciding to port it. |
| assets/applications/inir.desktop | outside port | desktop | excluded: Not vendored in this baseline; see the reported diff before deciding to port it. |
| assets/fonts/google-sans-flex/GoogleSansFlex.ttf | outside port | shared | unmapped |
| assets/fonts/google-sans-flex/OFL.txt | outside port | shared | unmapped |
| assets/icons/desktop-symbolic.svg | qml/inir/assets/icons/desktop-symbolic.svg | desktop | merged; local changes preserved |
| assets/icons/fluent/README.md | qml/inir/assets/icons/fluent/README.md | shared | merged; local changes preserved |
| assets/icons/fluent/add-filled.svg | qml/inir/assets/icons/fluent/add-filled.svg | shared | merged; local changes preserved |
| assets/icons/fluent/add.svg | qml/inir/assets/icons/fluent/add.svg | shared | merged; local changes preserved |
| assets/icons/fluent/alert-filled.svg | qml/inir/assets/icons/fluent/alert-filled.svg | shared | merged; local changes preserved |
| assets/icons/fluent/alert-off-filled.svg | qml/inir/assets/icons/fluent/alert-off-filled.svg | shared | merged; local changes preserved |
| assets/icons/fluent/alert-off.svg | qml/inir/assets/icons/fluent/alert-off.svg | shared | merged; local changes preserved |
| assets/icons/fluent/alert-snooze-filled.svg | qml/inir/assets/icons/fluent/alert-snooze-filled.svg | shared | merged; local changes preserved |
| assets/icons/fluent/alert-snooze.svg | qml/inir/assets/icons/fluent/alert-snooze.svg | shared | merged; local changes preserved |
| assets/icons/fluent/alert.svg | qml/inir/assets/icons/fluent/alert.svg | shared | merged; local changes preserved |
| assets/icons/fluent/app-generic-filled.svg | qml/inir/assets/icons/fluent/app-generic-filled.svg | shared | merged; local changes preserved |
| assets/icons/fluent/app-generic.svg | qml/inir/assets/icons/fluent/app-generic.svg | shared | merged; local changes preserved |
| assets/icons/fluent/apps-filled.svg | qml/inir/assets/icons/fluent/apps-filled.svg | shared | merged; local changes preserved |
| assets/icons/fluent/apps.svg | qml/inir/assets/icons/fluent/apps.svg | shared | merged; local changes preserved |
| assets/icons/fluent/arrow-clockwise-filled.svg | qml/inir/assets/icons/fluent/arrow-clockwise-filled.svg | shared | merged; local changes preserved |
| assets/icons/fluent/arrow-clockwise.svg | qml/inir/assets/icons/fluent/arrow-clockwise.svg | shared | merged; local changes preserved |
| assets/icons/fluent/arrow-counterclockwise-filled.svg | qml/inir/assets/icons/fluent/arrow-counterclockwise-filled.svg | shared | merged; local changes preserved |
| assets/icons/fluent/arrow-counterclockwise.svg | qml/inir/assets/icons/fluent/arrow-counterclockwise.svg | shared | merged; local changes preserved |
| assets/icons/fluent/arrow-enter-left-filled.svg | qml/inir/assets/icons/fluent/arrow-enter-left-filled.svg | shared | merged; local changes preserved |
| assets/icons/fluent/arrow-enter-left.svg | qml/inir/assets/icons/fluent/arrow-enter-left.svg | shared | merged; local changes preserved |
| assets/icons/fluent/arrow-left-filled.svg | qml/inir/assets/icons/fluent/arrow-left-filled.svg | shared | merged; local changes preserved |
| assets/icons/fluent/arrow-left.svg | qml/inir/assets/icons/fluent/arrow-left.svg | shared | merged; local changes preserved |
| assets/icons/fluent/arrow-reset.svg | qml/inir/assets/icons/fluent/arrow-reset.svg | shared | merged; local changes preserved |
| assets/icons/fluent/arrow-right-filled.svg | qml/inir/assets/icons/fluent/arrow-right-filled.svg | shared | merged; local changes preserved |

All 2434 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- GlobalStates.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- defaults/niri/config.d/70-binds.kdl: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/background/widgets/AbstractBackgroundWidget.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/background/widgets/WidgetManagerPanel.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/background/widgets/calendar/CalendarUpcomingWidget.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/background/widgets/calendar/MonthCalendarWidget.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/common/Config.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/common/Directories.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/common/functions/ColorUtils.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/common/widgets/CavaWavyLine.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/common/widgets/DotGridCanvas.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/common/widgets/SettingsSearchRegistry.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/common/widgets/ToolbarTabBar.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/common/widgets/WallpaperCrossfader.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/bar/IrisBar.qml: 0 added/changed, 3 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/bar/IrisIsland.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/bar/IrisTools.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/components/IrisMotionMeter.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/components/IrisVisualizer.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/control/IrisControlCenter.qml: 0 added/changed, 1 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/control/IrisControlGrid.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/control/IrisControlOptions.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/dock/IrisDock.qml: 0 added/changed, 1 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/dock/IrisDockOrder.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/edit/IrisWidgetBar.qml: 0 added/changed, 11 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/field/IrisBlurRegion.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/palette/IrisPalette.qml: 0 added/changed, 2 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/session/IrisSessionScreen.qml: 0 added/changed, 2 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/settings/IrisOptions.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/settings/IrisSearch.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/settings/IrisSettings.qml: 0 added/changed, 7 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/settings/IrisShortcutsPage.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/sidebar/IrisSidebar.qml: 0 added/changed, 3 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/stage/IrisStage.qml: 0 added/changed, 1 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/studio/IrisStudio.qml: 0 added/changed, 5 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/style/IrisStyle.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/wallpaper/IrisWallpaperPicker.qml: 0 added/changed, 6 removed/changed definitions. Full old/new inventories are in the report.
- modules/iris/widgets/IrisAgendaFace.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/background/Background.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/background/widgets/clock/ClockWidget.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/background/widgets/clock/CookieClock.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/background/widgets/customImage/CustomImageWidget.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/background/widgets/imageConverter/ImageConverterWidget.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/background/widgets/japaneseTypography/VerticalJapaneseText.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/cheatsheet/CheatsheetKeybindRow.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/cheatsheet/CheatsheetKeybinds.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/mediaControls/BarMediaPopup.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/overlay/Overlay.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/overlay/crosshair/CrosshairContent.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/shared/regionSelector/RegionSelectorRouter.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/waffle/settings/WKeybindRow.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- modules/waffle/settings/pages/WShortcutsPage.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- scripts/hyprland/get_keybinds.py: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- scripts/parse_niri_keybinds.py: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- sdata/migrations/004-audio-keybinds-ipc.sh: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- sdata/migrations/007-brightness-keybinds.sh: 0 added/changed, 2 removed/changed definitions. Full old/new inventories are in the report.
- sdata/migrations/008-media-keybinds.sh: 0 added/changed, 4 removed/changed definitions. Full old/new inventories are in the report.
- sdata/migrations/010-terminal-keybinds-dynamic.sh: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- sdata/migrations/017-dedupe-hardware-keybinds.sh: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- sdata/migrations/026-fix-duplicate-keybind.sh: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- sdata/migrations/030-unified-snip-keybind.sh: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/AppSearch.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/BluetoothStatus.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/Booru.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/Brightness.qml: 1 added/changed, 1 removed/changed definitions. Full old/new inventories are in the report.
- services/CavaTheme.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/CompositorService.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/CustomWidgets.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/DateTime.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/DesktopWidgetLayout.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/DesktopWidgetStacks.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/Events.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/GameMode.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/GlobalActions.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/Lume.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/LyricsService.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/MprisController.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/Notifications.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/ScreenTime.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/TimerService.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/Todo.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/Wallhaven.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/WallpaperLuma.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/Wallpapers.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/Weather.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/WidgetPowerManager.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/WorldClock.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/deferred/AnimeWatch.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/deferred/CavaService.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/deferred/EasyEffects.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/deferred/HyprlandKeybinds.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/deferred/NewsService.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/deferred/NiriKeybinds.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- services/deferred/PackageSearch.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.

### Contributor credit

Upstream commits (original authors and links):

- [d57952600897](https://github.com/snowarch/iNiR/commit/d579526008979e7340c4f9b0abfe2d436daccf97) — snowarch: fix(release): publish goes on past what the remote already has
- [a45ff058d1dd](https://github.com/snowarch/iNiR/commit/a45ff058d1dd1b2614370011ad54eeae78abbae2) — snowarch: fix(setup): a copy over an old clone retires its .git
- [4b734a6edb1d](https://github.com/snowarch/iNiR/commit/4b734a6edb1de1bf6a046a5273c070452e5063c7) — snowarch: fix(debian): stop rewriting QML at install
- [ac2074fb9ff2](https://github.com/snowarch/iNiR/commit/ac2074fb9ff284114351c26ccf79f76c3d15db7d) — snowarch: feat(iris): Light leak, a third texture of faded film light
- [539a2785929a](https://github.com/snowarch/iNiR/commit/539a2785929a08c09d9ba790583a85fb4b89bd63) — snowarch: fix(wallpapers): keep the thumbnail log under 1 MB
- [70923f7b64d4](https://github.com/snowarch/iNiR/commit/70923f7b64d4fed0e99bf2a020550609e429ce33) — snowarch: feat(hub): a community hub for widgets, themes and web apps
- [71166a1f3e05](https://github.com/snowarch/iNiR/commit/71166a1f3e0540b421c74ca303d867dcab525b51) — snowarch: fix(hub): point iRiS themes at the apply:&lt;id&gt; verb
- [8ef2ccb83126](https://github.com/snowarch/iNiR/commit/8ef2ccb83126f7a5b569f4c1d27fb82e4e94af78) — snowarch: fix(theme): colour strength and Neutral shape the accent again
- [9ceb0c260c7a](https://github.com/snowarch/iNiR/commit/9ceb0c260c7afb09f8c133fa7d536d6e37171ab0) — snowarch: fix(wallpaper-selector): skew view stops warning and trashes instead of deleting
- [03c13370a5ce](https://github.com/snowarch/iNiR/commit/03c13370a5ce07ee3e91b9228ce152db2b9b12a9) — snowarch: fix(wallpaper-selector): skew cards keep one mipmap setting
- [4b8593a371ca](https://github.com/snowarch/iNiR/commit/4b8593a371ca4ed096bf1fdff7893e3c364b6e3d) — snowarch: fix(mascot): a disabled mascot loads nothing
- [dfd404d3a3d4](https://github.com/snowarch/iNiR/commit/dfd404d3a3d4554fe9eb2191c9c8bb17e470ef8b) — snowarch: fix(wallpaper): a moved or deleted wallpaper is replaced, not stared at
- [ad72592be41d](https://github.com/snowarch/iNiR/commit/ad72592be41df370d47334ec1f7b8a4836e2fe23) — snowarch: fix(wallpaper-selector): the skew deck pushes the windows behind it back
- [87efbd665244](https://github.com/snowarch/iNiR/commit/87efbd665244c0d5f389fd6a852efe4835632a01) — snowarch: fix(theme): accents in band work with materialyoucolor 2.x
- [889ccbf0e991](https://github.com/snowarch/iNiR/commit/889ccbf0e9917c1b6d9fffb5e6684893c5283e3d) — snowarch: fix(setup): python packages below their minimum get upgraded
- [959799d9b8df](https://github.com/snowarch/iNiR/commit/959799d9b8dfd2ac37ce37a7044fa57af0982c1c) — snowarch: test(mascot): companion loader follows the mascot switches
- [6009d18e6643](https://github.com/snowarch/iNiR/commit/6009d18e664318f9e5f97f9a6b95a569bdf6958f) — snowarch: fix(material): chips and icon buttons centre their label and keep it inside
- [78644b1261ad](https://github.com/snowarch/iNiR/commit/78644b1261ade8af9e8aa9d5a9e723e8e15086d5) — snowarch: feat(hub): the Material Hub page reads like a store
- [25639f59f84a](https://github.com/snowarch/iNiR/commit/25639f59f84a228f1e0fe4569256f36e2a6a1989) — snowarch: fix(widgets): an updated custom widget runs its new code without a restart
- [cef91e76e628](https://github.com/snowarch/iNiR/commit/cef91e76e628b9712184480269538b1cd59d1a6b) — snowarch: feat(wallpaper-selector): the skew picker previews the wallpaper full screen under one row of slanted controls
- [54e3487cbca9](https://github.com/snowarch/iNiR/commit/54e3487cbca99e2c9a2802db992bfcffb2cbc2aa) — snowarch: feat(wallpaper-selector): the gallery joins the skew picker&#x27;s preview and controls
- [5d1cb8130248](https://github.com/snowarch/iNiR/commit/5d1cb8130248e3d0515ea77bb0181f25665f3ee4) — snowarch: fix(wallpaper-selector): thumbnail badges stay sharp and the current-wallpaper check shows no tooltip
- [a0b6078c4a17](https://github.com/snowarch/iNiR/commit/a0b6078c4a17a86b0cb31962aaa41b90657c94de) — snowarch: fix(settings): contrast, Gowall swatch and calendar error tooltips show on hover only
- [1459ad184b2f](https://github.com/snowarch/iNiR/commit/1459ad184b2f5747bb0c874e113b5c3d0544738e) — snowarch: feat(iris-settings): every option answers on the right, and small sections show everything at once
- [107b71b6b775](https://github.com/snowarch/iNiR/commit/107b71b6b775fe31ab5bf660389429dd6d715175) — snowarch: fix(iris-settings): every section fits the sidebar, the mic mute control has its own name, and Spanish and Chinese read right
- [ce78ea81fb44](https://github.com/snowarch/iNiR/commit/ce78ea81fb44ed5b156ac85a49a8b90b1026335a) — snowarch: feat(iris-settings): Spotlight prefixes, song recognition, the update command and system readings live in iRiS Settings
- [7288d1a55509](https://github.com/snowarch/iNiR/commit/7288d1a5550905487944b2e4cc12de3f11de2d19) — snowarch: fix(settings): under iRiS, Services shows only what iRiS Settings has no row for
- [d1b5d4deaa25](https://github.com/snowarch/iNiR/commit/d1b5d4deaa251ba6ac928453594d1924efdb965d) — snowarch: feat(iris-settings): the charged notice and the startup and Hyprlock locks move into iRiS Settings
- [4808b3f04a73](https://github.com/snowarch/iNiR/commit/4808b3f04a73ee2cd07c21df2e45e07f7922c530) — snowarch: fix(settings): under iRiS, Tools and the wallpaper engine stop repeating what iRiS Settings sets
- [b87cdbea1f29](https://github.com/snowarch/iNiR/commit/b87cdbea1f292f7026cc9350ad299b607ebeb8f5) — snowarch: fix(iris-settings): the shuffle folder&#x27;s empty field says what it uses
- [d141ddf10329](https://github.com/snowarch/iNiR/commit/d141ddf1032930bad8d854a8373702c342bbd42d) — snowarch: fix(settings): under iRiS, Advanced and Colour themes keep only what iRiS Settings lacks
- [94d095b7c229](https://github.com/snowarch/iNiR/commit/94d095b7c22968b35fde53f3c2cfeb555a859f2f) — snowarch: feat(iris-settings): a choice that does not fit a segmented control opens as a pop-up menu over its button
- [5f1813ed376b](https://github.com/snowarch/iNiR/commit/5f1813ed376b717639f873723f42c5ba7826fe89) — snowarch: feat(iris-settings): scenes for windows, display, keyboard, Orbit, captures, anime, sources and battery
- [7c832d0b595a](https://github.com/snowarch/iNiR/commit/7c832d0b595a2d700e3ca02ab8ca6c9543bb69b2) — snowarch: feat(iris-settings): a section reads whole in a pane beside the column of its groups
- [4fa8576ae7b5](https://github.com/snowarch/iNiR/commit/4fa8576ae7b582d223cb5450eb54301278642f22) — snowarch: fix(i18n): bubble and anime descriptions in every language, and a guard for iRiS Settings strings
- [ede57d68f765](https://github.com/snowarch/iNiR/commit/ede57d68f76589fe20a4dfc98e2227404970d1c6) — snowarch: fix(iris-settings): the column and the pane read in one order, and where you are reads in the accent
- [6437c816d630](https://github.com/snowarch/iNiR/commit/6437c816d630b8c8cdf5c7f0c075e39aca3043ac) — snowarch: fix(iris): a segmented control holds its longest translation, and its choice reads in the accent
- [a3122480eb90](https://github.com/snowarch/iNiR/commit/a3122480eb90840f402e0562b336df50305cb229) — snowarch: feat(iris-settings): the edge wave has its own controls when music drives it
- [6565b930cefb](https://github.com/snowarch/iNiR/commit/6565b930cefba993e9dcb7df8a30e59271db318c) — snowarch: feat(ipc): iris settingsClose closes iRiS Settings in either host, and settings takes tune:open\|close
- [b296cb45e567](https://github.com/snowarch/iNiR/commit/b296cb45e5674a5c8481c14eb8908e2a93b1f5f6) — snowarch: feat(iris-settings): essentials first, and the chrome sizes from its words
- [bf8e029b9e56](https://github.com/snowarch/iNiR/commit/bf8e029b9e56627788e34eea7bfe297d917c4fd9) — snowarch: fix(iris-settings): a half-screen window reads small sections whole, and a section&#x27;s head never cuts its words
- [477bb797e9fa](https://github.com/snowarch/iNiR/commit/477bb797e9fa7a8ea679ec3f9d6a39c4fd90adda) — snowarch: feat(iris-settings): refinements fold behind Fine-tune in Orbit, Spotlight, Dock, Island, Now Playing and Capture, and a section of galleries reads whole
- [5d1a303e2db6](https://github.com/snowarch/iNiR/commit/5d1a303e2db6658cfffd43f25b5399e99e7b9f52) — snowarch: feat(iris-settings): a choice opens in place as a grid under its row, the column holds the section&#x27;s scene, and the window sits on whole pixels
- [29822b8943af](https://github.com/snowarch/iNiR/commit/29822b8943af346c693ef3eddef3f658ce9932da) — snowarch: perf(iris-preview): scenes rest on what they show after a few still seconds, so an idle Settings stops drawing
- [986855a490e4](https://github.com/snowarch/iNiR/commit/986855a490e4f9dc6532b56f6196ff1f0951cd14) — snowarch: fix(widgets): art widgets start bare, and a widget&#x27;s own iRiS material reaches its Material drawing
- [edecff7e1a99](https://github.com/snowarch/iNiR/commit/edecff7e1a9933867508ea04d7170342e84a65d6) — snowarch: feat(widgets): edit mode arranges: neighbours pull within 12 px with guides, a drop on a taken spot finds the nearest free one, a grown widget makes room
- [0fd3ae73aa8e](https://github.com/snowarch/iNiR/commit/0fd3ae73aa8eea33680fa4bd6afcbbfd05cf8453) — snowarch: feat(iris-settings): Widgets section holds every widget&#x27;s own options as iRiS rows; the Material widgets page leaves More Settings
- [e47a995536dd](https://github.com/snowarch/iNiR/commit/e47a995536dd6dd6bda53ce3bcb04953c3d9c2d2) — snowarch: feat(iris-settings): a page read whole opens each group on its mark and a title above its rows; row labels at body size, descriptions readable
- [639041cfc04f](https://github.com/snowarch/iNiR/commit/639041cfc04f78dbc7e70c6633707dd14d6e70a1) — snowarch: docs(ipc): background arrangeWidget, and the registry and completions that list it
- [35849f1cc638](https://github.com/snowarch/iNiR/commit/35849f1cc6384984a153dda3b772eb696d26fd61) — snowarch: feat(iris-settings): a group that is only a switch is its head, name and switch, with no card under it
- [93b8a4d3a118](https://github.com/snowarch/iNiR/commit/93b8a4d3a11839da6d8cf6ceb1ce0f1250c16089) — snowarch: feat(iris-settings): Sources holds the weather switch and coordinates, the hotspot&#x27;s name, password and band, and the browser identity; fields stay on one line
- [ec2358aed7bc](https://github.com/snowarch/iNiR/commit/ec2358aed7bc29a74d4eb8e122e995e576e6f0ba) — snowarch: feat(iris-settings): Wallpaper holds the transition, the folder, a wallpaper per screen, the small-wallpaper notice and the renderer; the Material wallpaper page leaves More Settings
- [e42d9e5479dc](https://github.com/snowarch/iNiR/commit/e42d9e5479dcf33adb58465ec21a253bae32ed70) — snowarch: feat(iris-settings): Screenshots &amp; Recording and App colours hold every recording, snip, Japanese lookup, terminal and Cava option; Tools and Advanced leave More Settings
- [a120480c6ce5](https://github.com/snowarch/iNiR/commit/a120480c6ce503aa53f9d4d20078c481632865d5) — snowarch: feat(iris-settings): Display holds where the Island and widgets show, the main screen and which side a second screen sits; Monitors leaves More Settings
- [76821b1ac7fa](https://github.com/snowarch/iNiR/commit/76821b1ac7fa602eb7dbece44493e102d6b6f82e) — snowarch: feat(iris-settings): Colour holds a theme for day and night, softer theme colours, the icon theme and which terminals take the colours; Colour themes leaves More Settings
- [f4f7d7687513](https://github.com/snowarch/iNiR/commit/f4f7d7687513100881865cd96a2ffc7264600a8d) — snowarch: feat(iris-settings): General lists what starts at login and Sources edits calendar feeds in place; no Material page opens in iRiS Settings and the last entry is the Community Hub
- [00ee666d32bb](https://github.com/snowarch/iNiR/commit/00ee666d32bb3c80626865f489814c38d7dddf99) — snowarch: feat(iris-settings): the day and night hours are a ring in both themes&#x27; colours with the sun and moon dragged round it; login items are pieces in launch order; calendar feeds show their next event and two weeks
- [9e332d63e3c7](https://github.com/snowarch/iNiR/commit/9e332d63e3c71a0bb16eec8fd41bf1fb5aee6251) — snowarch: feat(iris-design): Designs draw parts their own way, and AIRISU brings its own palette: lacquer black, gofun ink, a vermilion seal and kerria amber, solved to read in Dark, Ink and Light
- [d58ba5710156](https://github.com/snowarch/iNiR/commit/d58ba5710156ffa47f124ed57eb4812ae98cf878) — snowarch: feat(iris-design): a Design can cut every body&#x27;s corners in the field, and AIRISU&#x27;s alerts wear the warning tape&#x27;s amber; a given design is built whole
- [128153e38e03](https://github.com/snowarch/iNiR/commit/128153e38e03d7a645a0fd16b9ad435836eab08d) — snowarch: feat(iris-design): a Design can hold its own scene in a surface&#x27;s body; AIRISU&#x27;s Control Center is «control 操作»: switch tiles parted by fillets, meters of twenty segments with a red line, the record with a vermilion seal and a spec sheet at the foot
- [fc522e239f73](https://github.com/snowarch/iNiR/commit/fc522e239f73574a50476644bc202448af089465) — snowarch: feat(iris-design): a Design can stand its own bar in the Island&#x27;s place; AIRISU&#x27;s is three lacquer plates: the insignia and workspaces, a wedge with what is playing, the machine in mono and the clock wide, and the Control Center hangs from the right one
- [f7db57853798](https://github.com/snowarch/iNiR/commit/f7db57853798590743e3be68f0f1277abbf67c2f) — snowarch: feat(iris-design): a Design can show its own Spotlight over iRiS&#x27;s search; AIRISU&#x27;s has the vermilion bar, the prompt and the query wide, numbered rows and the chosen one on the gofun plate with Enter
- [5a74e59b19c4](https://github.com/snowarch/iNiR/commit/5a74e59b19c4f4c868bdb761ff3c1789e05ccc32) — snowarch: feat(iris-design): a Design can draw the OSD; AIRISU&#x27;s level is its figure wide, twenty ascending steps with the red line and its name on end, the rest a mono caption over the fact; the OSD and recording pill show under a Design&#x27;s own bar
- [39516dd9784e](https://github.com/snowarch/iNiR/commit/39516dd9784ef671d3d4565bdba3dd56ac2b7364) — snowarch: feat(iris-design): a Design can draw the notification banners and say where they gather; AIRISU&#x27;s sweep in at the lower left with a vermilion countdown, the app in mono and the actions as cut plates, and a critical one wears kerria amber with the warning tape
- [15dfcce2a6da](https://github.com/snowarch/iNiR/commit/15dfcce2a6da645ae269686e8ff9a55887cfa465) — snowarch: fix(iris-design): AIRISU&#x27;s banner spaces its lines on the grid
- [d582159e2f5c](https://github.com/snowarch/iNiR/commit/d582159e2f5c4da4f84f0188402da2f0460671a7) — snowarch: feat(iris-design): a Design can stage the lock; AIRISU&#x27;s is a 2.39 letterbox with mono slates, the insignia over the license plate, the key row with its vermilion seal that shakes on a wrong key, the session&#x27;s name and a ticker of the machine
- [0fcd3fb702b6](https://github.com/snowarch/iNiR/commit/0fcd3fb702b6d2c52391dcb57467c402c076209d) — snowarch: feat(iris-design): a Design can bring a desktop widget&#x27;s face, over any widget design; AIRISU&#x27;s clock is the license plate with the host and the weather as a mono slate
- [78ea1ec27007](https://github.com/snowarch/iNiR/commit/78ea1ec27007435e0659f9a999171f40fae313f5) — snowarch: feat(iris-design): Settings › Appearance picks the Design, each drawing its own picture; a Design brings its preset, type, camera, traits and skins of iRiS&#x27;s primitives; AIRISU&#x27;s switch is OFF│ON, its segmented clicks into place, its buttons are blade-cut plates, its levels twenty-segment meters, its rings 270° gauges, and Settings reads as a parts catalogue
- [89e89e7d17bf](https://github.com/snowarch/iNiR/commit/89e89e7d17bfbe0c1bf826c10ef1a1232c8ccbc0) — snowarch: feat(iris-design): the dock follows the Design&#x27;s traits; AIRISU opens the apps from its insignia, cuts the window marks square with the focused one in the seal, and labels a slot in mono capitals
- [8fa9b550e30f](https://github.com/snowarch/iNiR/commit/8fa9b550e30f97a16533f44d770432a03fc9641c) — snowarch: feat(iris-design): menus follow the Design&#x27;s traits; AIRISU lights a row as the gofun plate with the seal at its edge, drops the tinted squircles for line glyphs and sets details in mono
- [dade09bc95a4](https://github.com/snowarch/iNiR/commit/dade09bc95a4a44f2ed2c0c0a09a91fde4c870e1) — snowarch: feat(iris-design): a Design can stage the session screen; AIRISU&#x27;s is the lock&#x27;s letterbox with the actions as a shifter gate, 1–4 and R straight from the keys, a knob that travels neutral, across and into gear, and a gear that asks twice in kerria amber; polkit follows the Design&#x27;s traits
- [7978b3288a8f](https://github.com/snowarch/iNiR/commit/7978b3288a8f7deefce177ad664fec1873eeb5f5) — snowarch: feat(iris-design): card heads and side-panel sections follow the Design; AIRISU names a card in wide capitals with the body stripe and its detail in mono, keeps marks as line glyphs, and squares the icon plates; a squircle&#x27;s plate is its own child so a Design can drop it
- [8d61aaec05a5](https://github.com/snowarch/iNiR/commit/8d61aaec05a5c7cfd28fc6eb426e8d55a713e703) — snowarch: feat(iris-design): sliders, scrubbers and value menus take the Design&#x27;s skin; AIRISU&#x27;s levels are the twenty-segment meter, a position in time is a light trail with the seal at its head, and a menu value reads in mono capitals with its chevron; the profile line names the Design
- [d7783c8303ba](https://github.com/snowarch/iNiR/commit/d7783c8303ba472dafa3ef04c609990bf1e9eb8a) — snowarch: feat(iris-style): selectionFill, selectionInk and selectionText follow the Design&#x27;s selection trait; choice grids and face choices use them, so AIRISU&#x27;s chosen cell is the gofun plate
- [f2bd30979f7d](https://github.com/snowarch/iNiR/commit/f2bd30979f7dee77778fbeb3b961e29b488c2a30) — snowarch: fix(iris-style): the selection label token clashed with selectionText and unloaded IrisStyle; test-qml-pitfalls now fails on a second property of one name in one object
- [db662b804ced](https://github.com/snowarch/iNiR/commit/db662b804ced4da2b6dfc53bda08c67a9b2010ab) — snowarch: feat(iris-settings): beside a section&#x27;s column the sidebar stands as a rail of marks and opens over the column under the pointer; General opens on its desktop and a grid of facts, each group alone under its fact; toolbar actions, badges, scroll bars and the hero&#x27;s buttons take a cutting Design&#x27;s plates
- [52ba0f9a652a](https://github.com/snowarch/iNiR/commit/52ba0f9a652ae391ced66760f5deecd0633d2552) — snowarch: fix(iris-design): AIRISU dresses the Island again instead of standing a three-plate bar in its place; the bar had lost pages, activities, pieces and the field&#x27;s joins, and only paused music. test-iris-designs fails on a Design part that replaces an engine body, a part file that is missing, or a part no owner reads
- [86ca20676730](https://github.com/snowarch/iNiR/commit/86ca20676730dbf022cdae65a8c360cc13f53c54) — snowarch: feat(iris-design): AIRISU draws the Island&#x27;s compact face and page nav on the engine&#x27;s own state, and its pages hang under the strip as a cut plate; field joins in a chamfered Design are 45° gussets, rings run along a piece&#x27;s cut edge, the pointer lights an opaque plate a step above every resting fill, and capsules, small radii and a bubble&#x27;s plate go square or cut with the silhouette (IrisStyle.capsule, IrisCutPlate)
- [ed2e24535d95](https://github.com/snowarch/iNiR/commit/ed2e24535d952d6574f9798efd4666bee7bce910) — snowarch: feat(iris-design): AIRISU&#x27;s controls are printed: the seal, tags and plates run out of register when pressed, crop marks stand outside what the pointer is over and turn to the seal for the keyboard, the switch is an I/O rocker, segmented choices are form boxes, sliders and levels are graduated rules, playback is punched tape and an inactive control is a screen, never a fade
- [3b60b5968133](https://github.com/snowarch/iNiR/commit/3b60b5968133229c399ab2394ecbf11d664be733) — snowarch: feat(iris-design): AIRISU&#x27;s Island sets the date or the weather as ruby over the time, prints a notice as a stamp&#x27;s impression and a level as an LED board; its page nav marks the open page with an ink plate, the player&#x27;s main key is the seal, a stream&#x27;s volume is a graduated rule, and the cover under the page is printed again as a one-ink halftone that fades by its dots
- [c5e265cf4f0a](https://github.com/snowarch/iNiR/commit/c5e265cf4f0aefa691d87f011b01e9038da2daf9) — snowarch: feat(iris-design): AIRISU&#x27;s notification banner is a ticket: the sender&#x27;s mark on the stub, the time it has left as the perforation torn hole by hole from the top on the service&#x27;s own clock and whole again once the pointer keeps it, the app as ruby over the title, the notice&#x27;s line as a short band on the bottom edge and caution tape for a critical one; a notice with no icon of its own wears a printed pictogram plate wherever notifications show, and the Design proof draws scenes beside the controls
- [c6041831cdcd](https://github.com/snowarch/iNiR/commit/c6041831cdcd19819962f6ea8423f2b213f73ea8) — snowarch: feat(iris-design): AIRISU&#x27;s OSD is a stamp&#x27;s impression where the Island is not there: a level is the LED board with its figure set large and its name as ruby, a lock its lamp, a layout its keycap, a song its cover and title, a connection its line as a band on the foot and a volume held back caution tape; Bar slims the board and Minimal prints the level as the postmark round the mark, in the Island too
- [bd21af1dfb57](https://github.com/snowarch/iNiR/commit/bd21af1dfb576f4a2808a97caa50cb61247e0e1e) — snowarch: feat(iris-design): AIRISU&#x27;s Control Center is a printed form: each control a ruled box inked solid in the pigment its Accent row names, round prints a stamp and wide keeps its key at the head of a strip; the heading is a leaf of a tear-off calendar, the cover behind a player a one-ink halftone, and in the library the layouts are imposition sheets with the one in use under the inspector&#x27;s seal; IrisButton can be dressed as another Design part with its data
- [2b22b0f9775b](https://github.com/snowarch/iNiR/commit/2b22b0f9775bf1e76f73679f7662624cb792a682) — snowarch: feat(iris-design): AIRISU&#x27;s Spotlight is a catalogue page on iRiS&#x27;s own Spotlight: what you type is the headline, the mode its key opened is the running head and the count the folio, sections are index tabs in their line colour, results carry part numbers that Alt and the figure open, and the chosen row is a full plate with its switch printed in reverse; the separate scene is gone, so opening from the Island, the clipboard, the calculator and every Spotlight row work in AIRISU too
- [fee6dfc0b69d](https://github.com/snowarch/iNiR/commit/fee6dfc0b69d84912d434f956b2e1bae2ac4a24a) — snowarch: feat(iris-design): AIRISU&#x27;s session screen is a strip of numbered tickets joined by perforations, S1 to S5 with the keys that take them, the date as ruby over the time; Restart, Shut Down and Log Out are sealed by holding, the seal inking from the centre for 600 ms, and the keyboard still asks twice with the seal&#x27;s ring waiting; the Design proof shows the session at rest, keyed, asking and held
- [8cf4c546f02d](https://github.com/snowarch/iNiR/commit/8cf4c546f02da68c6a70f691195d970c647d99ad) — snowarch: feat(iris-design): AIRISU&#x27;s Island is the sheet&#x27;s main sticker: at rest its face is a gofun plate die-cut inside the strip and printed in sumi, while a level stays the LED board and a notice the stamp; its desktop page is the day&#x27;s work order, the time set large with the date as ruby over the wallpaper printed in one ink, the forecast a station timetable with the current column solid, workspaces as station numbers, vitals a spec sheet and the next date a form box, in the order Settings keeps; its activit...
- [e23d7628c371](https://github.com/snowarch/iNiR/commit/e23d7628c3712d02491759873c13f59c6491d58e) — snowarch: feat(iris-design): AIRISU&#x27;s timer keys in the Island&#x27;s tools are boxes of a printed form, the minutes set large and the share of the hour run as a graduated rule along the foot; the running one is the seal, one that cannot be taken is printed as a screen, and dragging and the wheel still set the minutes
- [5b2317b882f3](https://github.com/snowarch/iNiR/commit/5b2317b882f38898bbe34b50bc3bf39b82d5b1fb) — snowarch: fix(iris-design): AIRISU&#x27;s desktop page prints the wallpaper&#x27;s lights on the lacquer and only a breath of its shadows on paper, so a night picture no longer turns the head into a grey block, and its dots die out toward the time instead of stopping at an edge
- [04b5f1e0092e](https://github.com/snowarch/iNiR/commit/04b5f1e0092e61ebe02c22baeb2ac105bbe7be6e) — snowarch: fix(iris-design): AIRISU&#x27;s Island sticker keeps only the cuts its body shows, square where the body hangs from the band and cut at its far corner, and the Island clips square in a chamfered Design so no rounded corner bites the plate it holds
- [1bbaeeba152c](https://github.com/snowarch/iNiR/commit/1bbaeeba152c0751cdf8764f9fb154f8e0cda4b4) — snowarch: feat(washi): airisu keeps pigment hue at night and on paper
- [7f0273214060](https://github.com/snowarch/iNiR/commit/7f02732140608c3b206c0350a649c82723bcfeb6) — snowarch: feat(iris): engine hooks for lacquer Designs
- [05a18bcc2b64](https://github.com/snowarch/iNiR/commit/05a18bcc2b6487aa83dd07b499b5e181bc0bbe7c) — snowarch: feat(iris-design): airisu becomes coloured lacquer
- [6573c0d587d4](https://github.com/snowarch/iNiR/commit/6573c0d587d4ccc881ea219c8c6e82093bce3443) — snowarch: fix(iris-field): frame opening follows the design&#x27;s cut
- [525f7035e9ac](https://github.com/snowarch/iNiR/commit/525f7035e9ac4e60c085fca7606a10f6c9bab7dc) — snowarch: fix(iris-preview): gallery scene skips folders
- [f723b5adb39c](https://github.com/snowarch/iNiR/commit/f723b5adb39cdf2d391fe3f0e77f0de7287840c0) — snowarch: feat(iris-control): fuller media tile, skinnable plates
- [039ba84403ca](https://github.com/snowarch/iNiR/commit/039ba84403ca520308e5dd5847330c73dac69e02) — snowarch: feat(iris-design): airisu figures lean, rulers go
- [a78fe487417a](https://github.com/snowarch/iNiR/commit/a78fe487417af4231dd3676ed61595dea3022b42) — snowarch: perf(iris-island): vitals keep their delegates per tick
- [156ac135d824](https://github.com/snowarch/iNiR/commit/156ac135d8243d157da294d1e54c9fa074396920) — snowarch: refactor(iris-design): airisu reuses shared helpers
- [ce099e118b53](https://github.com/snowarch/iNiR/commit/ce099e118b53c5eb9973499a966ef0f52809857e) — snowarch: feat(washi): airisu themes any colour as lacquer and seal
- [deb44a8988dc](https://github.com/snowarch/iNiR/commit/deb44a8988dc4a0f7ce727fe5f846c19154b4a45) — snowarch: fix(iris-settings): material row works under airisu
- The complete commit/author list is in `data/upstream/credits.json` and the report.

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
