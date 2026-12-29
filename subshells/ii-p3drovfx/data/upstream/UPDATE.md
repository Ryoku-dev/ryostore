## Upstream update: ii-p3drovfx

- [P3DROVFX/ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx): [3086c28f452b → bdea8bc547d3](https://github.com/P3DROVFX/ii-p3drovfx/compare/3086c28f452bd8f0328343898c115bb0f0c81cd6...bdea8bc547d32314c31fea6c4f441c8b302d604c)
- [end-4/rounded-polygon-qmljs](https://github.com/end-4/rounded-polygon-qmljs): [e31ec4cb4ebf → e31ec4cb4ebf](https://github.com/end-4/rounded-polygon-qmljs/compare/e31ec4cb4ebf6a46b267f5c42eabf6874916fa16...e31ec4cb4ebf6a46b267f5c42eabf6874916fa16)

**51 things Ryoku does not ship, 194 decisions, 32 places to merge by hand in 25 files, 7 problems to fix.** 2393 port files touched, 35 overlaps settled by the bot.

1346 new files, most of them in `qml/apps/music` (270), `qml/modules/ii` (211), `qml/modules/settings` (91), `qml/apps/calendar` (86), `qml/modules/common` (85), `data/scripts/ytmusic` (82). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] QML module `MpvPlayer`, used by qml/apps/video/VideoMpris.qml, qml/modules/common/video/MpvEngine.qml, qml/modules/common/video/VideoSeekPreview.qml
- [ ] QML module `MpvWallpaper`, used by qml/modules/ii/background/blur/VideoEdgeBlur.qml
- [ ] QML module `QtWebEngine`, used by data/scripts/ytmusic/WebLogin.qml
- [ ] QML module `TextEditorHighlighter`, used by qml/apps/texteditor/editor/TeHighlighterBridge.qml
- [ ] Python package `PySide6`, used by data/scripts/ytmusic/web-login.py
- [ ] Python packages `google_auth_oauthlib`, `oauthlib`, used by data/scripts/ytmusic/login.py
- [ ] Python package `mpv`, used by data/scripts/ytmusic/backend.py
- [ ] services `firewalld`, `ufw`, used by qml/modules/settings/configs/devices/WebDevicesSection.qml
- [ ] services `org.freedesktop.DBus`, `xdg-desktop-portal`, used by data/scripts/filemanager/system_integration.py
- [ ] programs `apt-get`, `emerge`, used by data/scripts/programs/programs.py
- [ ] program `clang`, used by data/scripts/appStats/install-net-helper.sh
- [ ] program `cmake`, used by data/scripts/texteditor/build-highlighter-plugin.sh, data/scripts/video/build-mpv-player-plugin.sh, data/scripts/video/player-plugin.sh and 2 more
- [ ] program `code`, used by qml/services/SpaceSessions.qml
- [ ] program `cygpath`, used by data/scripts/ytmusic/kotlin/gradlew
- [ ] program `dbus-daemon`, used by data/scripts/ytmusic/scrobbler.py
- [ ] program `desktop-file-validate`, used by data/scripts/ytmusic/install-desktop.sh
- [ ] programs `dnsmasq`, `hostapd`, used by data/scripts/network/hotspot-root.sh
- [ ] program `dpkg-query`, used by data/scripts/programs/programs.py, qml/apps/monitor/MonitorSystem.qml
- [ ] program `flatpak`, used by data/scripts/filemanager/games_helper.py, data/scripts/programs/programs.py, qml/modules/settings/configs/widgets/ScreenRecordingConfig.qml
- [ ] programs `gamemoderun`, `heroic`, `lutris`, `omikuji`, `steam`, `wine`, used by data/scripts/filemanager/games_helper.py
- [ ] program `hyprpm`, used by data/scripts/hyprglass/build-hyprglass-plugin.sh
- [ ] programs `ii-wf-recorder`, `wf-recorder`, used by data/scripts/colors/download_wpe_wallpaper.py
- [ ] programs `install_atomic`, `installed_plugin_dir`, `loads_dir`, `plugin_state`, `write_stamp`, used by data/scripts/video/build-mpv-player-plugin.sh
- [ ] program `iptables`, used by data/scripts/network/hotspot-root.sh, data/scripts/network/hotspot.sh
- [ ] program `java`, used by data/scripts/ytmusic/kotlin/gradlew, data/scripts/ytmusic/music
- [ ] program `libcamera-hello`, used by qml/apps/camera/CameraStore.qml
- [ ] program `mpris-scrobbler`, used by qml/apps/music/pages/LastFmPane.qml
- [ ] programs `nix-store`, `qlist`, used by qml/apps/monitor/MonitorSystem.qml
- [ ] program `pandoc`, used by data/scripts/texteditor/export_pdf.sh, qml/apps/texteditor/TeStore.qml
- [ ] program `powerprofilesctl`, used by qml/apps/monitor/MonitorStore.qml
- [ ] program `setfacl`, used by data/scripts/health/crash-access.sh
- [ ] program `sshfs`, used by qml/services/IiLinkService.qml
- [ ] programs `unar`, `unrar`, used by data/scripts/filemanager/archive_extract.py
- [ ] program `uploads`, used by qml/apps/music/chrome/MusicShell.qml, qml/apps/music/pages/LibraryPage.qml, qml/apps/music/pages/UploadsPage.qml

### What changes for people

- New: widget clock_neural
- New: widget clock_neural_tall
- New: widget weather_neural
- New: widget weather_neural_square
- New: widget calendar_neural
- New: widget calendar_neural_square
- New: widget media_neural_fade
- New: widget media_neural
- New: widget media_neural_tall
- New: widget media_neural_square
- New: widget media_lyrics
- New: widget github_contributions_2x1
- New: widget github_contributions_1x2
- expose the GPU polling interval
- add nine responsive Neural Expressive widgets
- add gpu-screen-recorder support in settings and overlays
- add arabic translation
- show the cover art of audio files
- save lyrics inside downloaded songs
- document mpris-scrobbler setup in Last.fm preferences
- address review fixes for downloads and history
- enrich AI status with tool details, Antigravity/Codex hooks, and inline Claude actions
- add reversible Set as default chip for File Manager
- prioritize local search matches and auto-select the best result
- draw files and folders with the desktop&#x27;s icon pack
- ... and 153 more. The full list is in `data/upstream/report.json`.
- Plus 285 fixes, such as: let the bubble card&#x27;s buttons receive hover

### Decide

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target calculator in qml/apps/calculator.qml
- [ ] IPC target monitor in qml/apps/monitor.qml
- [ ] IPC target music in qml/apps/music.qml
- [ ] IPC target notes in qml/apps/notes.qml
- [ ] IPC target programs in qml/apps/programs.qml
- [ ] IPC target texteditor in qml/apps/texteditor.qml
- [ ] IPC target vitals in qml/apps/vitals.qml
- [ ] IPC target weather in qml/apps/weather.qml
- [ ] global shortcut cheatsheetToggle in qml/modules/ii/cheatsheet/CheatsheetController.qml
- [ ] global shortcut cheatsheetOpen in qml/modules/ii/cheatsheet/CheatsheetController.qml
- [ ] global shortcut cheatsheetClose in qml/modules/ii/cheatsheet/CheatsheetController.qml
- [ ] IPC target appSearch in qml/services/AppSearch.qml
- [ ] IPC target hotspot in qml/services/Hotspot.qml
- [ ] IPC target iiLinkUsb in qml/services/IiLinkUsbService.qml
- [ ] IPC target fileTransfer in qml/services/ProgressService.qml
- [ ] IPC target spaceSession in qml/services/SpaceSessions.qml
- [ ] IPC target wellbeing in qml/services/WellbeingService.qml
- [ ] IPC target quickshellRebuild in qml/services/maintenance/QuickshellRebuild.qml

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/modules/common/Directories.qml` lacks cursorPictures, extensionConfigsPath, rustHelpersScriptPath, specialDatesPath, studyPath, todoRemoteCachePath
- [ ] `qml/services/Notifications.qml` lacks appImportanceRule, discardSection, hasBypassPopup, importanceEnabled, rowExitDuration, sectionGroupsByKey, sectionRank, sectionRows, setAppImportanceRule, sortedPopupList

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `qml/modules/common/functions/Session.qml`: upstream changed the source of Ryoku adapter qml/modules/common/functions/Session.qml since 3086c28f452b: 2 lines added, 0 lines removed
- [ ] `data/scripts/colors/switchwall.sh`: upstream changed the source of Ryoku adapter data/scripts/colors/switchwall.sh since 3086c28f452b: 60 lines added, 19 lines removed
- [ ] `data/scripts/presets.sh`: upstream changed the source of Ryoku adapter data/scripts/presets.sh since 3086c28f452b: 17 lines added, 6 lines removed
- [ ] `data/scripts/videos/record.sh`: upstream changed the source of Ryoku adapter data/scripts/videos/record.sh since 3086c28f452b: 451 lines added, 117 lines removed
- [ ] `qml/services/MaterialThemeLoader.qml`: upstream changed the source of Ryoku adapter qml/services/MaterialThemeLoader.qml since 3086c28f452b: 9 lines added, 3 lines removed
- [ ] `qml/services/PresetStore.qml`: upstream changed the source of Ryoku adapter qml/services/PresetStore.qml since 3086c28f452b: 10 lines added, 1 line removed

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/modules/ii/dynamicIsland/core/sources/AskpassSource.qml`
- [ ] `qml/modules/settings/configs/hyprland/DefaultAppsTab.qml`
- [ ] `qml/modules/settings/configs/hyprland/EnvironmentTab.qml`
- [ ] `qml/modules/settings/configs/hyprland/HyprAppRuleCard.qml`
- [ ] `qml/modules/settings/configs/hyprland/RulesTab.qml`
- [ ] `qml/modules/settings/configs/hyprland/ShortcutsTab.qml`

**A type these files use was removed or moved**

- [ ] `qml/extras/Main.qml`, `qml/services/OutlookCalendarImport.qml`: uses CalendarSubscriptions, which upstream moved to qml/apps/services/CalendarSubscriptions.qml

**Upstream links to a folder: add an import rule, or exclude it**

- [ ] `qml/apps/modules/common/utils`
- [ ] `qml/apps/modules/common/video`
- [ ] `qml/apps/modules/ii/contextMenu`
- [ ] `qml/apps/services/dates`
- [ ] `qml/apps/services/vitals`
- [ ] `qml/apps/settingsApp/.active-branch`
- [ ] `qml/apps/settingsApp/.active-commit`
- [ ] `qml/apps/settingsApp/.active-fork`
- [ ] `qml/apps/settingsApp/assets`
- [ ] `qml/apps/settingsApp/defaults`
- [ ] `qml/apps/settingsApp/modules`
- [ ] `qml/apps/settingsApp/scripts`
- [ ] `qml/apps/settingsApp/services`
- [ ] `qml/apps/settingsApp/translations`

**Not allowed by the store's checks**

- [ ] `qml/GlobalStates.qml`: &#x27;scripts/apps/launch-settings.sh&#x27; may load one of data/scripts/apps/launch-settings.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/apps/calculator/CalculatorAppContent.qml`: &#x27;&quot;pages/&quot; + pages[root.page] + &quot;.qml&quot;&#x27; may load each of qml/apps/calculator/pages/CalculatorPage.qml, qml/apps/calculator/pages/ConvertPage.qml and 2 more, which part &#x27;bar&#x27;, &#x27;cheatsheet/ii-p3drovfx-cheatsheet&#x27; and 26 more does not hold
- [ ] `qml/apps/calculator/components/CalcKeySound.qml`: &#x27;assets/calculator-click.wav&#x27; may load one of qml/assets/calculator-click.wav, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/apps/calendar/TimetableGrid.qml`: repeating 16 ms Timer whose running (root.selection !== null) is not bound to visibility or activity
- [ ] `qml/apps/calendar/dashboard/dates/DateSheet.qml`: relative import &#x27;../../../services/dates/SpecialDatesLogic.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/calendar/dashboard/spaces/SessionSheet.qml`: relative import &#x27;../../../modules/common/functions/SpaceSession.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/camera.qml`: IPC target &#x27;camera&#x27; belongs to Ryoku
- [ ] `qml/apps/camera/CameraStore.qml`, `qml/apps/gallery/tests/behaviour.qml`, `qml/apps/gallery/tests/pss.qml`, `qml/apps/gallery/tests/shot.qml`, `qml/apps/music/tests/base.qml`, `qml/apps/music/tests/centering.qml`, `qml/apps/music/tests/cover_motion.qml`, `qml/apps/music/tests/home_feed.qml`, `qml/apps/music/tests/np_queue.qml`, `qml/apps/music/tests/np_stages.qml` and 6 more: repeating Timer with running: true
- [ ] `qml/apps/filemanager/chrome/FileManagerMenuHost.qml`, `qml/apps/music/overlays/MusicMenu.qml`: relative import &#x27;../../modules/ii/contextMenu&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/gallery/GalleryViewer.qml`, `qml/apps/video/VideoWindow.qml`: relative import &#x27;../modules/common/video&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/modules/common/Directories.qml`: &#x27;${notesDir}/index.json&#x27; may load one of qml/assets/icons/phone/index.json, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/apps/monitor/MonitorAppContent.qml`: &#x27;&quot;pages/&quot; + (MonitorStore.showAll ? &quot;DisksPage&quot; : MonitorStore.isPart ? &quot;PartPage&quot; : ({ home: &quot;HomePage&quot;, proc: &quot;Processe&#x27; may load each of qml/apps/monitor/pages/DisksPage.qml, qml/apps/monitor/pages/HardwarePage.qml and 4 more, which part &#x27;bar&#x27;, &#x27;cheatsheet/ii-p3drovfx-cheatsheet&#x27; and 26 more does not hold
- [ ] `qml/apps/monitor/MonitorData.qml`: &#x27;${Directories.scriptPath}/sysmon/run.sh&#x27; may load one of data/scripts/sysmon/run.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/apps/monitor/MonitorSystem.qml`, `qml/apps/services/CalculatorService.qml`, `qml/apps/settingsApp/SettingsSession.qml`: calls hyprland directly (hyprctl)
- [ ] `qml/apps/music/media/MusicCover.qml`: relative import &#x27;MusicShapeMorph.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/music/media/MusicShapeMorph.js`: .js include &#x27;../../modules/common/widgets/shapes/material-shapes.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/music/tests/catalog_index.qml`: relative import &#x27;legacy_bench/SourceHelpers.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/music/tests/familiar.qml`, `qml/apps/music/tests/motion.qml`, `qml/apps/music/tests/refresh.qml`, `qml/apps/music/tests/selection.qml`, `qml/apps/music/tests/strip_scroll.qml`, `qml/apps/music/tests/toasts.qml`: QML module &#x27;QtTest&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/apps/music/tests/integrations.qml`: repeating 50 ms Timer whose running (!win.finished) is not bound to visibility or activity
- [ ] `qml/apps/music/tests/relief.qml`: repeating 100 ms Timer whose running (test.step &lt; 0) is not bound to visibility or activity
- [ ] `qml/apps/music/tests/sources.qml`: repeating 120 ms Timer whose running (!win.done &amp;&amp; !win.failed) is not bound to visibility or activity
- [ ] `qml/apps/music/tests/stats.qml`: relative import &#x27;music/MusicStatsLogic.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/music/tests/test_catalog_index.py`, `qml/apps/music/tests/test_cover_motion.py`, `qml/apps/music/tests/test_decades.py`, `qml/apps/music/tests/test_integrations.py`, `qml/apps/music/tests/test_mpris.py`, `qml/apps/music/tests/test_np_queue.py`, `qml/apps/music/tests/test_persistence.py`, `qml/apps/music/tests/test_queue_link.py`, `qml/apps/music/tests/test_queue_recommendations.py`, `qml/apps/music/tests/test_queue_session.py` and 2 more: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE)
- [ ] `qml/apps/music/tests/ux_integration.qml`: repeating 140 ms Timer whose running (!win.done &amp;&amp; !win.failed) is not bound to visibility or activity
- [ ] `qml/apps/notes/NotesDetail.qml`: &#x27;spark-symbolic.svg&#x27; may load one of qml/assets/icons/spark-symbolic.svg, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/apps/services/CalendarService.qml`: &#x27;/calendar/ensure_local_calendar.py&#x27; may load one of data/scripts/calendar/ensure_local_calendar.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;lockscreen/ii-p3drovfx-wlock&#x27; and 8 more does not hold
- [ ] `qml/apps/services/EmailService.qml`: &#x27;/email/check_credentials.py&#x27; may load one of data/scripts/email/check_credentials.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;lockscreen/ii-p3drovfx-wlock&#x27; and 9 more does not hold
- [ ] `qml/apps/services/FileManagerService.qml`: &#x27;${Directories.scriptPath}/filemanager/fs_helper.py&#x27; may load one of data/scripts/filemanager/fs_helper.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/apps/services/GitService.qml`: &#x27;${Directories.scriptPath}/filemanager/git_helper.py&#x27; may load one of data/scripts/filemanager/git_helper.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/apps/services/LyricsService.qml`: relative import &#x27;../modules/common/utils&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/services/ProgramsService.qml`: &#x27;${Directories.scriptPath}/programs/programs.py&#x27; may load one of data/scripts/programs/programs.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/apps/services/SpacesService.qml`: relative import &#x27;../modules/common/functions/SpaceLogic.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/services/SpecialDates.qml`: relative import &#x27;./dates/SpecialDatesLogic.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/services/TransferService.qml`: &#x27;${Directories.scriptPath}/filemanager/transfer_worker.py&#x27; may load one of data/scripts/filemanager/transfer_worker.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/apps/services/VitalsService.qml`: relative import &#x27;vitals/VitalsLogic.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/settingsApp/SettingsWindow.qml`: relative import &#x27;modules/settings&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/texteditor/editor/TeHighlighterBridge.qml`: QML module &#x27;TextEditorHighlighter&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/apps/video.qml`: relative import &#x27;modules/common/video&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/video/VideoMpris.qml`, `qml/modules/common/video/MpvEngine.qml`, `qml/modules/common/video/VideoSeekPreview.qml`: QML module &#x27;MpvPlayer&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/apps/video/home/HomeBottomBar.qml`, `qml/apps/video/home/HomePage.qml`, `qml/apps/video/home/HomePillButton.qml`, `qml/apps/video/home/HomeRail.qml`, `qml/apps/video/home/HomeShell.qml`, `qml/apps/video/home/HomeTopBar.qml`, `qml/apps/video/home/LibraryPage.qml`, `qml/apps/video/home/PlaylistsPage.qml`, `qml/apps/video/home/SettingsPage.qml`, `qml/apps/video/home/SettingsRow.qml` and 29 more: relative import &#x27;../../modules/common/video&#x27; points at nothing in the item, so this file cannot load
- ... and 28 more. The full list is in `data/upstream/report.json`.

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve ii-p3drovfx <file>`; it takes the paths of the decisions too.

- [ ] `qml/SettingsWindow.qml`: line 755
- [ ] `qml/apps/services/Ai.qml`: line 41
- [ ] `qml/apps/services/NotesService.qml`: line 41
- [ ] `qml/modules/common/SettingsPageRegistry.qml`: line 203, 271
- [ ] `qml/modules/common/widgets/ContentSection.qml`: line 62
- [ ] `qml/modules/ii/background/widgets/AbstractBackgroundWidget.qml`: line 318
- [ ] `qml/modules/ii/dynamicIsland/styles/notch/NotchContent.qml`: line 827
- [ ] `qml/modules/ii/dynamicIsland/styles/notch/NotchRestingFace.qml`: line 241, 861, 916
- [ ] `qml/modules/ii/dynamicIsland/widgets/FloatingNotchAiStatus.qml`: line 8
- [ ] `qml/modules/ii/health/tabs/HealthSetup.qml`: line 28
- [ ] `qml/modules/ii/onScreenDisplay/OnScreenDisplay.qml`: line 169
- [ ] `qml/modules/ii/regionSelector/RegionSelection.qml`: line 599, 851
- [ ] `qml/modules/ii/usage/UsageSettingsPage.qml`: line 528
- [ ] `qml/modules/settings/configs/AboutConfig.qml`: line 342
- [ ] `qml/modules/settings/configs/HyprlandConfig.qml`: line 277
- [ ] `qml/modules/settings/configs/OverlaysConfig.qml`: line 43, 45
- [ ] `qml/modules/settings/configs/devices/IiToolsPromoCard.qml`: line 74
- [ ] `qml/modules/settings/configs/widgets/VideoWallpaperConfig.qml`: line 83
- [ ] `qml/services/HealthService.qml`: line 601
- [ ] `qml/services/HyprlandSettings.qml`: line 165
- [ ] `qml/services/LauncherSearch.qml`: line 1701
- [ ] `qml/services/RustHelperBuild.qml`: line 209
- [ ] `qml/services/Wallpapers.qml`: line 467, 509
- [ ] `qml/services/Weather.qml`: 2 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/services/WidgetColorScheme.qml`: line 397

<details>
<summary>What upstream changed at each place</summary>

`qml/SettingsWindow.qml`

Line 755:

```diff
-        MaterialThemeLoader.reapplyTheme();
+        MaterialThemeLoader.loadInitialTheme();
         // Re-apply ignore alpha rule: Settings is lazy-loaded, so the rule fired
```

`qml/apps/services/Ai.qml`

Line 41:

```diff
-        Quickshell.execDetached(["qs", "-c", "ii", "ipc", "call", "sidebarLeft", "open"]);
+        root.openChat();
+    }
+
+    function estimateTokens(text): int {
+        const str = String(text ?? "");
+        return Math.max(0, Math.ceil(str.length / 4));
+    }
+
+    Process {
+        id: infoProc
+        command: ["qs", "-c", "ii", "ipc", "call", "aiTask", "info"]
+        stdout: StdioCollector {
+            id: infoOut
+            onStreamFinished: {
+                const raw = infoOut.text.trim();
+                if (!raw)
+                    return;
+                try {
+                    const parsed = JSON.parse(raw);
+                    root.currentModel = String(parsed.currentModel ?? "");
+                    root.currentModelEntry = parsed.modelEntry ?? null;
+                    root.responseProfile = { toolMode: String(parsed.toolMode ?? "none") };
+                } catch (e) {
+                    // Shell not ready or IPC unavailable.
+                }
+            }
+        }
```

`qml/apps/services/NotesService.qml`

Line 41:

```diff
-    function create(title, initialBody = "") {
-        Quickshell.execDetached(["qs", "-c", "ii", "ipc", "call", "notes", "open"]);
-        return 0;
+    signal dataChanged()
+    signal writeFinished(bool success, string error)
+    signal noteChanged(string noteId)
+    signal assetImported(string noteId, string name)
+    signal assetRead(string noteId, string name, var contents)
+    signal assetsReady(string noteId)
+
+    function activate(): void {
+        if (root._activated)
+            return;
+        root._activated = true;
+    }
+
+    Loader {
+        id: storeLoader
+        active: root._activated
+        sourceComponent: NotesStore {
+            onReady: {
+                root.ready = true;
+                root.rebuildTabsProjection();
+                root.dataChanged();
+            }
+            onIndexUpdated: {
+                if (initialised && indexLoaded)
+                    root.ready = true;
+                root.rebuildTabsProjection();
+                root.dataChanged();
+            }
+            onDocumentReady: (noteId, document) => {
+                root.rebuildTabsProjection();
+                root.noteChanged(noteId);
+            }
+            onWriteFinished: (ok, error) => root.writeFinished(ok, error)
+            onAssetImported: (noteId, name) => root.assetImported(noteId, name)
+            onAssetRead: (noteId, name, contents) => root.assetRead(noteId, name, contents)
+            onAssetsReady: noteId => root.assetsReady(noteId)
+        }
```

The other places are in `data/upstream/conflicts.json`.

</details>


<details>
<summary>What upstream changed behind each adapter</summary>

`qml/modules/common/functions/Session.qml` (3086c28f452b)

```diff
@@ -1,5 +1,6 @@
 pragma Singleton
 import Quickshell
+import qs
 import qs.services
 import qs.modules.common
 
@@ -17,6 +18,7 @@
     }
 
     function lock() {
+        GlobalStates.noteLock("session menu");
         Quickshell.execDetached(["loginctl", "lock-session"]);
         if (Config.options.lock.useHyprlock) {
             Quickshell.execDetached(["bash", "-c", "pidof hyprlock || hyprlock"]);
```

`data/scripts/colors/switchwall.sh` (3086c28f452b)

```diff
@@ -71,6 +71,20 @@
     else
         nohup python3 "$script" >/dev/null 2>&1 </dev/null &
     fi
+}
+
+render_filemanager_branding_in_background() {
+    local fm_script="$HOME/.config/quickshell/ii/scripts/filemanager/render_branding.py"
+    local gal_script="$HOME/.config/quickshell/ii/scripts/gallery/render_icon.py"
+    local apps_script="$HOME/.config/quickshell/ii/scripts/apps/render_app_icons.py"
+    for script in "$fm_script" "$gal_script" "$apps_script"; do
+        [[ -f "$script" ]] || continue
+        if command -v setsid >/dev/null 2>&1; then
+            setsid -f python3 "$script" >/dev/null 2>&1 </dev/null
+        else
+            nohup python3 "$script" >/dev/null 2>&1 </dev/null &
+        fi
+    done
 }
 
 handle_kde_material_you_colors() {
@@ -393,6 +407,26 @@
 set_thumbnail_path() {
     local path="$1"
     update_config_value_if_changed '.background.thumbnailPath' string "$path" '""'
+}
+
+generate_terminal_palette() {
+    local output="$STATE_DIR/user/generated/material_colors.scss" staged
+    local venv="${ILLOGICAL_IMPULSE_VIRTUAL_ENV:-$STATE_DIR/.venv}"
+    venv="${venv/#\~/$HOME}"
+    staged=$(mktemp "${output}.tmp.XXXXXX") || return 1
+    if ! "$venv/bin/python3" "$SCRIPT_DIR/generate_colors_material.py" "$@" > "$staged"; then
+        rm -f -- "$staged"
+        echo "[switchwall.sh] Color generation skipped; preserving the previous terminal palette." >&2
+        return 1
+    fi
+    chmod 644 -- "$staged"
+    (
+        flock -x 201
...
```

The other adapter changes are in `data/upstream/report.json`.

</details>

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/ii-p3drovfx/manifest.json: 4.1 MiB is over the store limit even when compact, so the item must carry fewer files
- [ ] subshells/ii-p3drovfx/data/scripts/ai/settings_source_index.json: source files changed
- [ ] subshells/ii-p3drovfx/qml/services/IconThemes.qml:75: &#x27;/colors/recolor_icons.py&#x27; may load one of data/scripts/colors/recolor_icons.py, which part &#x27;launcher/ii-p3drovfx-tdrawer&#x27; does not hold
- [ ] subshells/ii-p3drovfx/qml/services/IconThemes.qml:86: &#x27;/colors/recolor_icons.py&#x27; may load one of data/scripts/colors/recolor_icons.py, which part &#x27;launcher/ii-p3drovfx-tdrawer&#x27; does not hold
- [ ] subshells/ii-p3drovfx/qml/services/IconThemes.qml:198: &#x27;/colors/apply_icon_theme.sh&#x27; may load one of data/scripts/colors/apply_icon_theme.sh, which part &#x27;launcher/ii-p3drovfx-tdrawer&#x27; does not hold
- [ ] subshells/ii-p3drovfx/qml/services/IiIconPack.qml:30: &#x27;${Directories.scriptPath}/icons/ii_icon_pack.sh&#x27; may load one of data/scripts/icons/ii_icon_pack.sh, which part &#x27;launcher/ii-p3drovfx-tdrawer&#x27; does not hold
- [ ] subshells/ii-p3drovfx/qml/services/WallpaperLayout.qml:300: &#x27;scripts/images/point-of-interest-venv.sh&#x27; may load one of data/scripts/images/point-of-interest-venv.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold

<details>
<summary>35 overlaps settled by the bot</summary>

**both sides&#x27; import changes are in**

- qml/SettingsWindow.qml:16
- qml/modules/common/DevToolsRegistry.qml:8
- qml/modules/ii/bar/widgets/bluetooth/BluetoothDevicesWidget.qml:9
- qml/modules/ii/cheatsheet/settings/TimetableSettings.qml:8
- qml/modules/ii/dock/DockPhoneWidget.qml:11
- qml/modules/ii/dynamicIsland/activities/bluetooth/BluetoothDeviceExpanded.qml:8
- qml/modules/ii/dynamicIsland/bubble/AuxiliaryBubbleContent.qml:7
- qml/modules/ii/dynamicIsland/core/sources/AiSource.qml:5
- qml/modules/ii/dynamicIsland/styles/notch/NotchIsland.qml:19
- qml/modules/ii/dynamicIsland/styles/notch/NotchRestingFace.qml:8
- qml/modules/ii/dynamicIsland/widgets/FloatingNotchBluetooth.qml:9
- qml/modules/ii/dynamicIsland/widgets/FloatingNotchMedia.qml:15
- qml/modules/ii/sidebarPolicies/anime/BooruResponse.qml:14
- qml/modules/settings/configs/hyprland/HyprActionPickerPage.qml:3
- qml/modules/settings/configs/hyprland/HyprAppPickerPage.qml:3
- qml/modules/settings/configs/hyprland/HyprIconPackPage.qml:5

**upstream edited lines Ryoku had removed; they stay out**

- qml/modules/common/SettingsPageRegistry.qml:53
- qml/modules/common/SettingsPageRegistry.qml:183
- qml/modules/common/SettingsPageRegistry.qml:265
- qml/modules/common/SettingsPageRegistry.qml:291
- data/scripts/rust-helpers.sh:91

**both sides changed different words**

- qml/modules/common/SettingsPageRegistry.qml:150
- qml/modules/common/SettingsPageRegistry.qml:223
- qml/modules/ii/background/widgets/AbstractBackgroundWidget.qml:503
- qml/modules/ii/cheatsheet/CheatsheetWorkspaces.qml:441
- qml/modules/ii/usage/UsageSetup.qml:54
- qml/modules/settings/configs/DynamicIslandConfig.qml:99
- qml/modules/settings/configs/TouchGesturesConfig.qml:117
- qml/modules/settings/configs/sections/WorkspacesOptionsSection.qml:280
- qml/modules/settings/configs/widgets/OnScreenKeyboardConfig.qml:135
- qml/modules/settings/configs/workspaces/WorkspacesArrangerPane.qml:229
- qml/services/HealthService.qml:595
- qml/services/HyprlandData.qml:508
- qml/services/RustHelperBuild.qml:271

**upstream edited a file Ryoku had removed; it stays out**

- qml/modules/settings/configs/background/VideoPlayerSetup.qml


</details>

<details>
<summary>1346 new files</summary>

- qml/apps/calculator.qml
- qml/apps/calculator/components/CalcBase.qml
- qml/apps/calculator/components/CalcButton.qml
- qml/apps/calculator/components/CalcChip.qml
- qml/apps/calculator/components/CalcConfirmDialog.qml
- qml/apps/calculator/components/CalcDisplay.qml
- qml/apps/calculator/components/CalcEmptyState.qml
- qml/apps/calculator/components/CalcGuides.qml
- qml/apps/calculator/components/CalcHistoryList.qml
- qml/apps/calculator/components/CalcIconButton.qml
- qml/apps/calculator/components/CalcKey.qml
- qml/apps/calculator/components/CalcNavBar.qml
- qml/apps/calculator/components/CalcNavBlur.qml
- qml/apps/calculator/components/CalcOrnament.qml
- qml/apps/calculator/components/CalcPad.qml
- qml/apps/calculator/components/CalcRail.qml
- qml/apps/calculator/components/CalcSegmented.qml
- qml/apps/calculator/components/CalcSettingsRow.qml
- qml/apps/calculator/components/CalcSymbol.qml
- qml/apps/calculator/components/CalcText.qml
- qml/apps/calculator/components/CalcToggleRow.qml
- qml/apps/calculator/components/CalcUnitSheet.qml
- qml/apps/calculator/components/CalculatorStyle.qml
- qml/apps/calculator/logic/CalculatorLogic.js
- qml/apps/calculator/pages/CalculatorPage.qml
- qml/apps/calculator/pages/ConvertPage.qml
- qml/apps/calculator/pages/HistoryPage.qml
- qml/apps/calculator/pages/SettingsPage.qml
- qml/apps/calendar/EventTimeline.js
- qml/apps/calendar/dashboard/DashboardData.qml
- qml/apps/calendar/dashboard/DashboardFormat.qml
- qml/apps/calendar/dashboard/DashboardHost.qml
- qml/apps/calendar/dashboard/DashboardLogic.js
- qml/apps/calendar/dashboard/DashboardNav.qml
- qml/apps/calendar/dashboard/DashboardStyle.qml
- qml/apps/calendar/dashboard/components/AutomationRow.qml
- qml/apps/calendar/dashboard/components/CardEmpty.qml
- qml/apps/calendar/dashboard/components/CardHeader.qml
- qml/apps/calendar/dashboard/components/CountdownBadge.qml
- qml/apps/calendar/dashboard/components/DButton.qml
- qml/apps/calendar/dashboard/components/DText.qml
- qml/apps/calendar/dashboard/components/DashboardCard.qml
- qml/apps/calendar/dashboard/components/DashboardTopBar.qml
- qml/apps/calendar/dashboard/components/ErrorBand.qml
- qml/apps/calendar/dashboard/components/FilterChip.qml
- qml/apps/calendar/dashboard/components/FilterChipRow.qml
- qml/apps/calendar/dashboard/components/GroupedBackground.qml
- qml/apps/calendar/dashboard/components/HorizontalStrip.qml
- qml/apps/calendar/dashboard/components/IconButton.qml
- qml/apps/calendar/dashboard/components/MetaItem.qml
- qml/apps/calendar/dashboard/components/ModePicker.qml
- qml/apps/calendar/dashboard/components/Pill.qml
- qml/apps/calendar/dashboard/components/PortalPicker.qml
- qml/apps/calendar/dashboard/components/SectionCaption.qml
- qml/apps/calendar/dashboard/components/SectionTabs.qml
- qml/apps/calendar/dashboard/components/SegmentedToggle.qml
- qml/apps/calendar/dashboard/components/ShapeIcon.qml
- qml/apps/calendar/dashboard/components/SheetField.qml
- qml/apps/calendar/dashboard/components/SheetFooter.qml
- qml/apps/calendar/dashboard/components/SheetFrame.qml
- ... and 1286 more. The full list is in `data/upstream/report.json`.

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- apps/calculator.qml: 1 added or changed, 0 removed or changed
- apps/calendar/dashboard/spaces/SpaceSheet.qml: 1 added or changed, 0 removed or changed
- apps/camera.qml: 18 added or changed, 0 removed or changed
- apps/filemanager-picker.qml: 10 added or changed, 0 removed or changed
- apps/filemanager.qml: 38 added or changed, 0 removed or changed
- apps/monitor.qml: 1 added or changed, 0 removed or changed
- apps/monitor/MonitorAppContent.qml: 2 added or changed, 0 removed or changed
- apps/monitor/pages/HomePage.qml: 5 added or changed, 0 removed or changed
- apps/music.qml: 1 added or changed, 0 removed or changed
- apps/music/chrome/MusicShell.qml: 21 added or changed, 0 removed or changed
- apps/notes.qml: 1 added or changed, 0 removed or changed
- apps/notes/NotesAppContent.qml: 5 added or changed, 0 removed or changed
- apps/programs.qml: 1 added or changed, 0 removed or changed
- apps/settingsApp/SettingsSession.qml: 1 added or changed, 0 removed or changed
- apps/texteditor.qml: 38 added or changed, 0 removed or changed
- apps/video.qml: 1 added or changed, 0 removed or changed
- apps/video/VideoWindow.qml: 6 added or changed, 0 removed or changed
- apps/vitals.qml: 1 added or changed, 0 removed or changed
- apps/weather.qml: 1 added or changed, 0 removed or changed
- modules/common/Appearance.qml: 2 added or changed, 1 removed or changed
- modules/common/functions/packGlyph.js: 1 added or changed, 0 removed or changed
- modules/common/utils/ScreenshotAction.qml: 1 added or changed, 0 removed or changed
- modules/ii/cheatsheet/Cheatsheet.qml: 0 added or changed, 1 removed or changed
- modules/ii/cheatsheet/CheatsheetController.qml: 1 added or changed, 0 removed or changed
- scripts/colors/recolor_icons.py: 1 added or changed, 0 removed or changed
- scripts/extensions.py: 1 added or changed, 0 removed or changed
- scripts/filemanager/icon_pack.py: 1 added or changed, 0 removed or changed
- scripts/filemanager/save_target.py: 1 added or changed, 0 removed or changed
- scripts/hyprland/cursor_pictures.py: 1 added or changed, 0 removed or changed
- scripts/programs/programs.py: 1 added or changed, 0 removed or changed
- services/AppSearch.qml: 9 added or changed, 0 removed or changed
- services/Hotspot.qml: 1 added or changed, 0 removed or changed
- services/IiLinkUsbService.qml: 1 added or changed, 0 removed or changed
- services/LatexRenderer.qml: 0 added or changed, 4 removed or changed
- services/PhoneAlarmService.qml: 2 added or changed, 0 removed or changed
- services/ProgressService.qml: 1 added or changed, 0 removed or changed
- services/SpaceSessions.qml: 1 added or changed, 0 removed or changed
- services/TimerService.qml: 1 added or changed, 0 removed or changed
- services/Todo.qml: 1 added or changed, 0 removed or changed
- services/WellbeingService.qml: 1 added or changed, 0 removed or changed
- services/WindowSwitcher.qml: 4 added or changed, 0 removed or changed
- services/WorkspaceHomes.qml: 2 added or changed, 0 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 558 upstream commits</summary>

- [16b8fe9ffe1a](https://github.com/P3DROVFX/ii-p3drovfx/commit/16b8fe9ffe1a8b86dc52950941389b4a4659a45b) — P3DROVFX: feat(file-manager): add git &amp; github pages and services, commiting this the from file manager
- [d5c7eb371ec0](https://github.com/P3DROVFX/ii-p3drovfx/commit/d5c7eb371ec0d0bb0d413a4a643dbdf444a45b24) — P3DROVFX: fix(file-manager): fix paths breadcrumb alignment
- [5787f39c249b](https://github.com/P3DROVFX/ii-p3drovfx/commit/5787f39c249b642a398527551c12ceb5e059b7a8) — P3DROVFX: fix(file-manager): fix some shits and find the triple
- [dde45082672a](https://github.com/P3DROVFX/ii-p3drovfx/commit/dde45082672aa5f9ed1fd445d69fd42fcabce96c) — P3DROVFX: fix(file-manager): fix drag and drop and extract
- [9c3833d7cb2b](https://github.com/P3DROVFX/ii-p3drovfx/commit/9c3833d7cb2ba9f93ea126718168221bf5df7514) — P3DROVFX: feat(file-manager): add mouse/keyboard keybinds and change New FAB
- [c2f1b6a89e3b](https://github.com/P3DROVFX/ii-p3drovfx/commit/c2f1b6a89e3b21daaaeaafe911df8f143c11e285) — ChickenSoupe: feat(workspaces): Icon merge when under same scrolling column with toggleable setting
- [5f9402484bdf](https://github.com/P3DROVFX/ii-p3drovfx/commit/5f9402484bdff7be8b490881cbabc765346b6130) — ChickenSoupe: fix(settings): show column icon merge only for scrolling layout
- [d7b5a1c24c1a](https://github.com/P3DROVFX/ii-p3drovfx/commit/d7b5a1c24c1aca59531ff642b022f92fb65f65b2) — ChickenSoupe: fix(settings): name the column icon section Icon Merge
- [7e5cdff8f5b4](https://github.com/P3DROVFX/ii-p3drovfx/commit/7e5cdff8f5b41b9f7e8599feaebe0df1df6e2c6b) — P3DROVFX: feat(file-manager): add workspaces, games, smart folders and space lens page and reordening sidebar
- [4597f296eba0](https://github.com/P3DROVFX/ii-p3drovfx/commit/4597f296eba072da19587cf159a049d7382ba0dc) — P3DROVFX: feat(file-manager): add portal integration, keybind, .desktop and default file manager insidde settings
- [1d6a0abfb34c](https://github.com/P3DROVFX/ii-p3drovfx/commit/1d6a0abfb34c028557048280fb754d720b2d3ffe) — P3DROVFX: feat(file-manager): add new icons, improve toolbar, improve UI/UX and animations, fix some bugs
- [24b98085593c](https://github.com/P3DROVFX/ii-p3drovfx/commit/24b98085593c88a065c2fa54d3659b8259768c77) — P3DROVFX: feat(file-manager): improve workspaces and games hub, more keybinds, some fixes
- [626832b3fb29](https://github.com/P3DROVFX/ii-p3drovfx/commit/626832b3fb29fb6acde7d7a1734ac102c785f252) — P3DROVFX: feat(file-manager): add file manager propaganda, add his icon, some fixes
- [237b5b692fc1](https://github.com/P3DROVFX/ii-p3drovfx/commit/237b5b692fc1f3fa810cf6030663ee7e6b714a57) — P3DROVFX: feat(gallery): add his own logo, fix gradient blur and fix folders opening
- [482c366027e7](https://github.com/P3DROVFX/ii-p3drovfx/commit/482c366027e7b5e52c5d10ee2eaec408daf3ad97) — P3DROVFX: fix(booru): fix Danbooru API requests, mapping and preview downloads
- [7f5ba858a562](https://github.com/P3DROVFX/ii-p3drovfx/commit/7f5ba858a56225a1cbf9d8cdd74dfa9651440749) — P3DROVFX: feat(booru): fix all providers, add API key management and M3E redesign
- ... and 542 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos, neur0map.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
