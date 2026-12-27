## Upstream update: ii-p3drovfx

- [P3DROVFX/ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx): [3086c28f452b → 22d550005b8f](https://github.com/P3DROVFX/ii-p3drovfx/compare/3086c28f452bd8f0328343898c115bb0f0c81cd6...22d550005b8ff648b60650072a92e36fd70c5dcb)
- [end-4/rounded-polygon-qmljs](https://github.com/end-4/rounded-polygon-qmljs): [e31ec4cb4ebf → e31ec4cb4ebf](https://github.com/end-4/rounded-polygon-qmljs/compare/e31ec4cb4ebf6a46b267f5c42eabf6874916fa16...e31ec4cb4ebf6a46b267f5c42eabf6874916fa16)

**50 things Ryoku does not ship, 129 decisions, 31 places to merge by hand in 25 files, 3 problems to fix.** 2290 port files touched, 36 overlaps settled by the bot.

1354 new files, most of them in `qml/apps/music` (266), `qml/modules/ii` (209), `qml/modules/settings` (91), `qml/apps/calendar` (88), `data/scripts/ytmusic` (78), `qml/apps/monitor` (64). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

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
- [ ] program `flatpak`, used by data/scripts/filemanager/games_helper.py, data/scripts/programs/programs.py
- [ ] programs `gamemoderun`, `heroic`, `lutris`, `omikuji`, `steam`, `wine`, used by data/scripts/filemanager/games_helper.py
- [ ] program `hyprpm`, used by data/scripts/hyprglass/build-hyprglass-plugin.sh
- [ ] programs `ii-wf-recorder`, `wf-recorder`, used by data/scripts/colors/download_wpe_wallpaper.py
- [ ] programs `install_atomic`, `installed_plugin_dir`, `loads_dir`, `plugin_state`, `write_stamp`, used by data/scripts/video/build-mpv-player-plugin.sh
- [ ] program `iptables`, used by data/scripts/network/hotspot-root.sh, data/scripts/network/hotspot.sh
- [ ] program `java`, used by data/scripts/ytmusic/kotlin/gradlew, data/scripts/ytmusic/music
- [ ] program `libcamera-hello`, used by qml/apps/camera/CameraStore.qml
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
- prioritize local search matches and auto-select the best result
- draw files and folders with the desktop&#x27;s icon pack
- let the user&#x27;s Hyprland config own the window borders
- add a toggle for corner-first wallpaper blur on lock and unlock
- open audio files in Now Playing and set ii Music as default player
- let the user&#x27;s Hyprland config own the animations
- ripple the wallpaper from the password island on unlock
- morph shell panels into lock islands with a shared blur transition
- liquid glass widgets and icons, dashboard and notifications widgets
- faster thumbnails, page motion, track cards and floating sheets
- customize widget shapes, sizes and color schemes
- add ii Video, a standalone player with a shared libmpv engine
- ... and 143 more. The full list is in `data/upstream/report.json`.
- Plus 225 fixes, such as: keep GL context creation out of the lock and unlock animations

### Decide

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target calculator in qml/apps/calculator.qml
- [ ] IPC target monitor in qml/apps/monitor.qml
- [ ] IPC target music in qml/apps/music.qml
- [ ] IPC target notes in qml/apps/notes.qml
- [ ] IPC target programs in qml/apps/programs.qml
- [ ] IPC target texteditor in qml/apps/texteditor.qml
- [ ] IPC target video in qml/apps/video.qml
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
- [ ] `qml/services/Notifications.qml` lacks appImportanceRule, discardSection, hasBypassPopup, importanceEnabled, sectionGroupsByKey, sectionRank, sectionRows, setAppImportanceRule, sortedPopupList

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/modules/ii/dynamicIsland/core/sources/AskpassSource.qml`
- [ ] `qml/modules/settings/configs/hyprland/DefaultAppsTab.qml`
- [ ] `qml/modules/settings/configs/hyprland/EnvironmentTab.qml`
- [ ] `qml/modules/settings/configs/hyprland/HyprAppRuleCard.qml`
- [ ] `qml/modules/settings/configs/hyprland/RulesTab.qml`
- [ ] `qml/modules/settings/configs/hyprland/ShortcutsTab.qml`

**A type these files use was removed or moved**

- [ ] `qml/extras/Main.qml`: uses OutlookIcsImport, which upstream moved to qml/apps/services/OutlookIcsImport.qml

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
- [ ] `qml/apps/camera.qml`: IPC target &#x27;camera&#x27; belongs to Ryoku
- [ ] `qml/apps/camera/CameraStore.qml`, `qml/apps/gallery/tests/behaviour.qml`, `qml/apps/gallery/tests/pss.qml`, `qml/apps/gallery/tests/shot.qml`, `qml/apps/music/tests/base.qml`, `qml/apps/music/tests/centering.qml`, `qml/apps/music/tests/cover_motion.qml`, `qml/apps/music/tests/home_feed.qml`, `qml/apps/music/tests/np_queue.qml`, `qml/apps/music/tests/np_stages.qml` and 7 more: repeating Timer with running: true
- [ ] `qml/apps/modules/common/Directories.qml`: &#x27;${notesDir}/index.json&#x27; may load one of qml/assets/icons/phone/index.json, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/apps/monitor/MonitorAppContent.qml`: &#x27;&quot;pages/&quot; + (MonitorStore.showAll ? &quot;DisksPage&quot; : MonitorStore.isPart ? &quot;PartPage&quot; : ({ home: &quot;HomePage&quot;, proc: &quot;Processe&#x27; may load each of qml/apps/monitor/pages/DisksPage.qml, qml/apps/monitor/pages/HardwarePage.qml and 4 more, which part &#x27;bar&#x27;, &#x27;cheatsheet/ii-p3drovfx-cheatsheet&#x27; and 26 more does not hold
- [ ] `qml/apps/monitor/MonitorData.qml`: &#x27;${Directories.scriptPath}/sysmon/run.sh&#x27; may load one of data/scripts/sysmon/run.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/apps/monitor/MonitorSystem.qml`, `qml/apps/services/CalculatorService.qml`, `qml/apps/settingsApp/SettingsSession.qml`, `qml/apps/settingsApp/SettingsWindow.qml`: calls hyprland directly (hyprctl)
- [ ] `qml/apps/music/tests/catalog_index.qml`: repeating 20 ms Timer whose running (!win.done) is not bound to visibility or activity
- [ ] `qml/apps/music/tests/familiar.qml`, `qml/apps/music/tests/motion.qml`, `qml/apps/music/tests/refresh.qml`, `qml/apps/music/tests/selection.qml`, `qml/apps/music/tests/strip_scroll.qml`, `qml/apps/music/tests/toasts.qml`: QML module &#x27;QtTest&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/apps/music/tests/integrations.qml`: repeating 50 ms Timer whose running (!win.finished) is not bound to visibility or activity
- [ ] `qml/apps/music/tests/relief.qml`: repeating 100 ms Timer whose running (test.step &lt; 0) is not bound to visibility or activity
- [ ] `qml/apps/music/tests/sources.qml`: repeating 120 ms Timer whose running (!win.done &amp;&amp; !win.failed) is not bound to visibility or activity
- [ ] `qml/apps/music/tests/test_catalog_index.py`, `qml/apps/music/tests/test_cover_motion.py`, `qml/apps/music/tests/test_decades.py`, `qml/apps/music/tests/test_integrations.py`, `qml/apps/music/tests/test_mpris.py`, `qml/apps/music/tests/test_np_queue.py`, `qml/apps/music/tests/test_persistence.py`, `qml/apps/music/tests/test_queue_link.py`, `qml/apps/music/tests/test_queue_recommendations.py`, `qml/apps/music/tests/test_queue_session.py` and 3 more: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE)
- [ ] `qml/apps/music/tests/ux_integration.qml`: repeating 140 ms Timer whose running (!win.done &amp;&amp; !win.failed) is not bound to visibility or activity
- [ ] `qml/apps/notes/NotesDetail.qml`: &#x27;spark-symbolic.svg&#x27; may load one of qml/assets/icons/spark-symbolic.svg, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/apps/services/CalendarService.qml`: &#x27;/calendar/ensure_local_calendar.py&#x27; may load one of data/scripts/calendar/ensure_local_calendar.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;lockscreen/ii-p3drovfx-wlock&#x27; and 8 more does not hold
- [ ] `qml/apps/services/EmailService.qml`: &#x27;/email/check_credentials.py&#x27; may load one of data/scripts/email/check_credentials.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;lockscreen/ii-p3drovfx-wlock&#x27; and 9 more does not hold
- [ ] `qml/apps/services/FileManagerService.qml`: &#x27;${Directories.scriptPath}/filemanager/fs_helper.py&#x27; may load one of data/scripts/filemanager/fs_helper.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/apps/services/GitService.qml`: &#x27;${Directories.scriptPath}/filemanager/git_helper.py&#x27; may load one of data/scripts/filemanager/git_helper.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/apps/services/ProgramsService.qml`: &#x27;${Directories.scriptPath}/programs/programs.py&#x27; may load one of data/scripts/programs/programs.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/apps/services/TransferService.qml`: &#x27;${Directories.scriptPath}/filemanager/transfer_worker.py&#x27; may load one of data/scripts/filemanager/transfer_worker.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/apps/services/VitalsService.qml`: &#x27;${root.storeDir}/index.json&#x27; may load one of qml/assets/icons/phone/index.json, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/apps/texteditor/editor/TeHighlighterBridge.qml`: QML module &#x27;TextEditorHighlighter&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/apps/video/VideoMpris.qml`, `qml/modules/common/video/MpvEngine.qml`, `qml/modules/common/video/VideoSeekPreview.qml`: QML module &#x27;MpvPlayer&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/apps/vitals/pages/VitalsEmptyPage.qml`: &#x27;devices/IiToolsConfig.qml&#x27; may load one of qml/modules/settings/configs/devices/IiToolsConfig.qml, which part &#x27;cheatsheet/ii-p3drovfx-cheatsheet&#x27;, &#x27;clipboard/ii-p3drovfx-clipboard&#x27; and 25 more does not hold
- [ ] `qml/modules/common/Appearance.qml`: &#x27;${Directories.scriptPath}/hyprglass/build-hyprglass-plugin.sh&#x27; may load one of data/scripts/hyprglass/build-hyprglass-plugin.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/modules/common/BarComponentRegistry.qml`: &#x27;AudioVisualizerConfig.qml&#x27; may load one of qml/modules/settings/configs/widgets/AudioVisualizerConfig.qml, which part &#x27;cheatsheet/ii-p3drovfx-cheatsheet&#x27;, &#x27;clipboard/ii-p3drovfx-clipboard&#x27; and 25 more does not hold
- [ ] `qml/modules/common/PanelSchedule.qml`: repeating 8 ms Timer whose running (!root.hold &amp;&amp; root.canGrant) is not bound to visibility or activity
- [ ] `qml/modules/common/utils/LyricsCache.qml`: &#x27;${Directories.scriptPath}/lyrics/split-cache.py&#x27; may load one of data/scripts/lyrics/split-cache.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/modules/common/utils/ScreenshotAction.qml`: &#x27;${Directories.scriptPath}/images/lens-search.sh&#x27; may load one of data/scripts/images/lens-search.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/modules/ii/background/blur/VideoEdgeBlur.qml`: QML module &#x27;MpvWallpaper&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/modules/ii/dynamicIsland/styles/notch/resting/RestingPhoneCallSlot.qml`: repeating 1000 ms Timer whose running (callSlot.present &amp;&amp; PhoneCallService.callState === &quot;talking&quot;) is not bound to visibility or activity
- [ ] `qml/modules/ii/overview/SearchWidget.qml`: &#x27;BestMatchRow.qml&#x27; may load one of qml/modules/ii/overview/resultRows/BestMatchRow.qml, which part &#x27;bar&#x27;, &#x27;clipboard/ii-p3drovfx-clipboard&#x27; and 2 more does not hold
- [ ] `data/scripts/video/player-plugin.sh`: item scripts may not escalate privileges
- [ ] `data/scripts/ytmusic/WebLogin.qml`: QML module &#x27;QtWebEngine&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/services/ChargeLimit.qml`: &#x27;scripts/battery/install.sh&#x27; may load one of data/scripts/battery/install.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/services/ExtensionManager.qml`: &#x27;${Directories.scriptPath}/extensions.py&#x27; may load one of data/scripts/extensions.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- ... and 9 more. The full list is in `data/upstream/report.json`.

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
- [ ] `qml/modules/ii/regionSelector/RegionSelection.qml`: line 599
- [ ] `qml/modules/ii/usage/UsageSettingsPage.qml`: line 528
- [ ] `qml/modules/settings/configs/AboutConfig.qml`: line 342
- [ ] `qml/modules/settings/configs/HyprlandConfig.qml`: line 277
- [ ] `qml/modules/settings/configs/OverlaysConfig.qml`: line 43, 45
- [ ] `qml/modules/settings/configs/devices/IiToolsPromoCard.qml`: 1 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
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

`qml/modules/common/SettingsPageRegistry.qml`

Line 203:

```diff
             "component": "modules/settings/configs/HyprlandConfig.qml",
-            "subPages": [],
-            "searchSources": ["hyprland/InputTab.qml", "hyprland/LayoutTab.qml", "hyprland/ShortcutsTab.qml", "hyprland/DefaultAppsTab.qml", "hyprland/RulesTab.qml", "hyprland/EnvironmentTab.qml", "h
-            "aliases": ["Compositor", "Keyboard layout", "Key repeat", "Mouse", "Touchpad", "Cursor", "Dwindle", "Master layout", "Keybinds", "Default apps", "Default applications", "XDG", "MIME type
+            "subPages": ["hyprland/HyprInputPage.qml", "hyprland/HyprLayoutPage.qml", "hyprland/HyprShortcutsPage.qml", "hyprland/HyprDefaultAppsPage.qml", "hyprland/HyprRulesPage.qml", "hyprland/Hyp
+            "aliases": ["Compositor", "Keyboard layout", "Key repeat", "Mouse", "Touchpad", "Cursor", "Dwindle", "Master layout", "Keybinds", "Default apps", "Default applications", "XDG", "MIME type
```

Line 271:

```diff
             "subPages": ["power/FanControlConfig.qml", "power/BatteryUsageConfig.qml",
-                "power/BatteryAlertsConfig.qml", "power/KeepAwakeConfig.qml"],
-            "aliases": ["Core Services", "Suspend", "Fan curve", "Fans", "Fan control", "Temperature",
+                "power/IdleTimeoutsConfig.qml", "power/BatteryAlertsConfig.qml", "power/KeepAwakeConfig.qml", "power/ChargeLimitConfig.qml"],
+            "aliases": ["Core Services", "Suspend", "Hypridle", "Idle timeouts", "Fan curve", "Fans", "Fan control", "Temperature",
```

`qml/modules/common/widgets/ContentSection.qml`

Line 62:

```diff
-        win.pendingSectionHighlight = highlight;
-        win.pendingSubPage = targetSubPage;
-
-        if (win.currentPage === idx) {
-            if (win.pendingSubPage && win.restoreSubPagePath) {
-                win.restoreSubPagePath(win.pendingSubPage);
-                win.pendingSubPage = "";
-            }
-            SearchRegistry.currentSearch = highlight;
-            win.pendingSectionHighlight = "";
-        } else {
-            win.currentPage = idx;
-        }
+        win.openDestination(idx, targetSubPage, highlight);
```

`qml/modules/ii/background/widgets/AbstractBackgroundWidget.qml`

Line 318:

```diff
-        interval: Math.max(1, root.staggerDelay)
+        // At least 16ms so the newly loaded item paints at opacity 0 before
+        // entryProgress animates 0 -> 1 (avoids first-frame pop-in) and stays
+        // aligned with moving widgets' staggerTimer.
+        interval: Math.max(16, root.staggerDelay)
         running: !root.isPreview && !root.entryDone && !GlobalStates.presetHoldMotion
```

`qml/modules/ii/dynamicIsland/styles/notch/NotchContent.qml`

Line 827:

```diff
-            source: active ? Quickshell.shellPath("modules/ii/overview/OverviewWidget.qml") : ""
+
+            function syncSource() {
+                if (active) {
+                    if (source.toString() === "") {
+                        setSource(Quickshell.shellPath("modules/ii/overview/OverviewWidget.qml"), {
+                            hosted: true,
+                            panelWindow: content.overviewPanelWindow,
+                            monitorIndex: content.overviewMonitorIndex,
+                            gridRows: content.overviewRows,
+                            gridColumns: content.overviewColumns,
+                            fixedScale: content.overviewScale,
+                            suppressEntrance: false
+                        });
+                    }
+                } else if (source.toString() !== "") {
+                    setSource("");
+                }
+            }
+
+            onActiveChanged: syncSource()
+            Component.onCompleted: syncSource()
```

`qml/modules/ii/dynamicIsland/styles/notch/NotchRestingFace.qml`

Line 241:

```diff
-    component SideSlot: Item {
-        id: slot
-        required property string sideId
-        required property real contentWidth
-        readonly property bool present: face.isPresent(slot.sideId)
-        /** Left end: the gap is to the right of the content; right end: to its left. */
-        readonly property bool leftSide: face.leftIds.indexOf(slot.sideId) !== -1
-        default property alias contents: holder.data
+    readonly property var slotFiles: ({
+        media: "resting/RestingMediaSlot.qml",
+        mediaViz: "resting/RestingMediaVizSlot.qml",
+        phoneCall: "resting/RestingPhoneCallSlot.qml",
+        privacy: "resting/RestingPrivacySlot.qml",
+        discordVoice: "resting/RestingDiscordVoiceSlot.qml",
+        phoneMirror: "resting/RestingPhoneMirrorSlot.qml",
+        phoneLink: "resting/RestingPhoneLinkSlot.qml",
+        sports: "resting/RestingSportsSlot.qml",
+        phoneLive: "resting/RestingPhoneLiveSlot.qml",
+        ai: "resting/RestingAiSlot.qml",
+        recording: "resting/RestingRecordingSlot.qml",
+        timer: "resting/RestingTimerSlot.qml",
+        mode: "resting/RestingModeSlot.qml",
+        update: "resting/RestingUpdateSlot.qml",
+        earbuds: "resting/RestingEarbudsSlot.qml",
+        weather: "resting/RestingWeatherSlot.qml",
+        batteryGlance: "resting/RestingBatteryGlanceSlot.qml",
+        date: "resting/RestingDateSlot.qml",
+        reminderSoon: "resting/RestingReminderSoonSlot.qml",
+        easyEffects: "resting/RestingEasyEffectsSlot.qml"
+    })
 
-        x: face.slotX(slot.sideId)
-        width: slot.present ? slot.contentWidth + face.itemGap : 0
-        height: face.height
-        opacity: slot.present ? 1 : 0
-        visible: slot.width > 0.5
-        Behavior on width {
-            animation: Appearance.animation.elementResize.numberAnimation.createObject(slot)
+    function syncSlots() {
+        for (let i = slotModel.count - 1; i >= 0; --i) {
...
```

Line 861:

```diff
-        }
-    }
-
-    // A Discord call: whoever is talking, the headcount, a red ring while muted. A click
-    // is the mute key, the one thing worth doing to a call without opening anything.
-    SideSlot {
-        id: discordSlot
-        sideId: "discordVoice"
-        contentWidth: face.glanceSize
-
-        AuxiliaryBubbleContent {
-            anchors.verticalCenter: parent.verticalCenter
-            width: face.glanceSize
-            activityId: face.isPresent("discordVoice") ? "discordVoice" : ""
-            diameter: face.glanceSize
-            glanceOnly: true
-        }
-
-        MouseArea {
-            anchors.fill: parent
-            cursorShape: Qt.PointingHandCursor
-            onClicked: DiscordVoice.setMuted(!DiscordVoice.muted)
-        }
-    }
-
-    SideSlot {
-        id: phoneMirrorSlot
-        sideId: "phoneMirror"
-        contentWidth: phoneMirrorGlance.preferredWidth
-
-        AuxiliaryBubbleContent {
-            id: phoneMirrorGlance
-            anchors.verticalCenter: parent.verticalCenter
-            width: phoneMirrorGlance.preferredWidth
-            activityId: "phoneMirror"
-            diameter: face.glanceSize
-            glanceOnly: true
-        }
-
-        MouseArea {
...
```

Line 916:

```diff
-
-    // The phone's camera or microphone streaming here. A click opens that stream's page
-    // in the Phone tab, where it is stopped or adjusted.
-    SideSlot {
-        id: phoneLinkSlot
-        sideId: "phoneLink"
-        contentWidth: phoneLinkGlance.preferredWidth
-
-        AuxiliaryBubbleContent {
-            id: phoneLinkGlance
-            anchors.verticalCenter: parent.verticalCenter
-            width: phoneLinkGlance.preferredWidth
-            activityId: "phoneLink"
-            diameter: face.glanceSize
-            glanceOnly: true
-        }
-
-        MouseArea {
-            anchors.fill: parent
-            cursorShape: Qt.PointingHandCursor
-            onClicked: {
-                const page = GlobalStates.phoneCameraRunning ? "PhoneWebcamPage.qml" : "PhoneMicPage.qml";
-                GlobalStates.phoneRequestSubPage = Qt.resolvedUrl(
-                    Quickshell.shellPath("modules/ii/sidebarPolicies/phone/" + page));
-                GlobalStates.policiesRequestTabIcon = "smartphone";
-                GlobalStates.openLeftSidebar();
-            }
-        }
-    }
-
```

`qml/modules/ii/dynamicIsland/widgets/FloatingNotchAiStatus.qml`

Line 8:

```diff
-import "../../../../services"
-import Quickshell
+import "../../bar/widgets/indicators"
+import "../activities/parts"
+import "../core"
 
+/**
+ * An AI agent in the island's centre.
+ *
+ * With something to say - it wants an answer, or its turn just ended - it is a strip like
+ * the Bluetooth one: the mark, what happened, and the way to it. Otherwise (the bubbles
+ * are off) it is a line at the bar's own height. The agents' card is AgentExpanded.
+ */
```

The other places are in `data/upstream/conflicts.json`.

</details>

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/ii-p3drovfx/manifest.json: 4.1 MiB is over the store limit even when compact, so the item must carry fewer files
- [ ] subshells/ii-p3drovfx/data/scripts/ai/settings_source_index.json: source files changed
- [ ] subshells/ii-p3drovfx/qml/services/WallpaperLayout.qml:300: &#x27;scripts/images/point-of-interest-venv.sh&#x27; may load one of data/scripts/images/point-of-interest-venv.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold

### Warnings

- Upstream changed the source of Ryoku adapter qml/modules/common/Directories.qml: modules/common/Directories.qml (Payload paths resolve inside the item instead of Quickshell.shellPath(); settings live in ~/.config/ryoku/subshells/ii-p3drovfx/settings.json and state/cache in the matching ryoku/subshells folders.)
- Upstream changed the source of Ryoku adapter qml/modules/common/functions/Session.qml: modules/common/functions/Session.qml (Session actions go through Ryoku&#x27;s SessionActions instead of systemctl, loginctl, hyprlock and pkill.)
- Upstream changed the source of Ryoku adapter data/scripts/colors/switchwall.sh: scripts/colors/switchwall.sh (Ryoku stand-in for upstream&#x27;s colour switcher, which every light/dark toggle, the colour picker and Edit Mode&#x27;s style history call: --mode applies the applied theme preset of this item in that mode (&#x27;ryoku-shell shells apply&#x27;), or sets Ryoku&#x27;s palette mode when there is none; --type sets the variant Ryoku&#x27;s wallpaper palette is generated with; --color hands off to Settings &gt; Style. The wallpaper ...
- Upstream changed the source of Ryoku adapter data/scripts/presets.sh: scripts/presets.sh (Ryoku stand-in for upstream&#x27;s preset script: the item&#x27;s presets are its store presets, one per ii theme. &#x27;list&#x27; prints them from Ryoku&#x27;s shells index, &#x27;load&#x27; applies one whole with &#x27;ryoku-shell shells apply&#x27; (colours and light or dark across the desktop), &#x27;revert&#x27; is Ryoku&#x27;s Restore my previous look; saving, updating, deleting, importing and exporting have no Ryoku apply path and fail with a message.)
- Upstream changed the source of Ryoku adapter data/scripts/videos/record.sh: scripts/videos/record.sh (Ryoku&#x27;s Recorder keeps the capture: upstream&#x27;s record.sh command line (toggle, --pause, --fullscreen/--region/--window, --sound, --mic) becomes ryoku-shell record calls; pause or resume follows the Recorder&#x27;s own state (ryoku-shell record status).)
- Upstream changed the source of Ryoku adapter qml/services/MaterialThemeLoader.qml: services/MaterialThemeLoader.qml (Appearance.m3colors follows Ryoku&#x27;s Theme (Ryoku colours or the wallpaper, light or dark) instead of matugen&#x27;s colors.json and switchwall.sh.)
- Upstream changed the source of Ryoku adapter qml/services/Notifications.qml: services/Notifications.qml (Ryoku&#x27;s shell keeps the one notification server; upstream&#x27;s arrival handling runs on Ryoku&#x27;s tracked notifications, and do-not-disturb is Ryoku&#x27;s.)
- Upstream changed the source of Ryoku adapter qml/services/PresetStore.qml: services/PresetStore.qml (Ryoku seam: the preset in use is the theme Ryoku applied last (its shells index&#x27;s lookApplied) and reverting is there while Ryoku keeps the user&#x27;s own look, instead of presets.sh&#x27;s marker file in ~/.config/illogical-impulse.)

<details>
<summary>36 overlaps settled by the bot</summary>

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
- qml/services/calendarImports/GmailCalendarImport.qml:7
- qml/services/calendarImports/OutlookCalendarImport.qml:7
- qml/services/calendarImports/OutlookIcsImport.qml:7

**upstream edited lines Ryoku had removed; they stay out**

- qml/modules/common/SettingsPageRegistry.qml:53
- qml/modules/common/SettingsPageRegistry.qml:183
- qml/modules/common/SettingsPageRegistry.qml:265
- qml/modules/common/SettingsPageRegistry.qml:291
- data/scripts/rust-helpers.sh:91

**both sides changed different words**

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
<summary>1354 new files</summary>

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
- ... and 1294 more. The full list is in `data/upstream/report.json`.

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
<summary>Contributor credit: 478 upstream commits</summary>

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
- [caf9f8a79b3b](https://github.com/P3DROVFX/ii-p3drovfx/commit/caf9f8a79b3b495ecbf29a88c84fbefebf75db4d) — P3DROVFX: perf(file-manager): fix and improve ram usage by removing variable fonts, adding lazy loading and others
- [de422368f834](https://github.com/P3DROVFX/ii-p3drovfx/commit/de422368f834504846b5eefd47556f5bd702a74b) — Scrimas: fix(lock): stop the lock blur from leaking a shader per frame
- [2f7178911ca4](https://github.com/P3DROVFX/ii-p3drovfx/commit/2f7178911ca416cd2cf7b8d004e768b5ceea9477) — P3DROVFX: fix(file-manager): fix open in terminal
- [1d28235e2832](https://github.com/P3DROVFX/ii-p3drovfx/commit/1d28235e283201c3ea0a3c76c20840e0eff39f89) — yahya9090: fix(calendar-app): read the phone calendar feed from the shell&#x27;s cache
- [704e5080edee](https://github.com/P3DROVFX/ii-p3drovfx/commit/704e5080edee3748eadfbc8f25980b75bb53ff0e) — P3DROVFX: fix(dynamic-island): pass required panelWindow via Loader.setSource for overview
- [8a1bc38cef60](https://github.com/P3DROVFX/ii-p3drovfx/commit/8a1bc38cef60d597dc5ac83c7f1dc68f2a37db56) — P3DROVFX: fix(workspaces): merge scrolling columns in model and fix split icon edge cases
- [6736021b2c7b](https://github.com/P3DROVFX/ii-p3drovfx/commit/6736021b2c7b0219b621f5da67ee560d36cf1319) — P3DROVFX: fix(calendar-app): fix phone settings status, peers parsing, and config writes
- [6226e00dc6cb](https://github.com/P3DROVFX/ii-p3drovfx/commit/6226e00dc6cbad12574b83d802b97ba9db18151c) — Pedro Lucas: Merge pull request #188 from ChickenSoupe/feat/scrolling-column-icon-merge
- [07897ea3db18](https://github.com/P3DROVFX/ii-p3drovfx/commit/07897ea3db18a239b992c0de61fa3c3a0c9266c7) — Pedro Lucas: Merge pull request #190 from yahya9090/fix/calendar-app-phone-feed
- [3e6fccd9c822](https://github.com/P3DROVFX/ii-p3drovfx/commit/3e6fccd9c8224d9f039c9c205eba78c295b596fb) — P3DROVFX: fix(ii-link): prevent Wi-Fi screen freezes with immediate encoder info, HEVC config mirroring, forced IDR and UDP fallback
- [628417f32e18](https://github.com/P3DROVFX/ii-p3drovfx/commit/628417f32e18aa6b7fd295baead0525f9487ea6a) — alan7383: fix(profile): reload avatar when overwriting same profile image extension
- [bdb331bd4045](https://github.com/P3DROVFX/ii-p3drovfx/commit/bdb331bd4045649c4ecd42a9d0d8e27dfec34020) — Pedro Lucas: Merge pull request #191 from alan7383/fix/profile-avatar-reload
- [f95ee6dfc4d7](https://github.com/P3DROVFX/ii-p3drovfx/commit/f95ee6dfc4d740ce83743f7ea4f2eccfc7b91d4e) — P3DROVFX: feat(widgets): create github contributions desktop widget under utility widgets
- [9f8ebb725718](https://github.com/P3DROVFX/ii-p3drovfx/commit/9f8ebb7257182e32b8ba6aa145e124997bc079d3) — P3DROVFX: fix(booru): open post page when clicking image instead of direct file URL
- [36f2ae26fa52](https://github.com/P3DROVFX/ii-p3drovfx/commit/36f2ae26fa529221f3c71c54468187bc7797059c) — P3DROVFX: feat(wallpaper-engine): add a toggle to record wallpapers
- [8e353aef73ae](https://github.com/P3DROVFX/ii-p3drovfx/commit/8e353aef73aea6abcde5f3c0e8db49410a5a2c8e) — P3DROVFX: fix(file-manager): fix mount devices and change icons thumbnail in list view to their own art
- [3f8c0f0976d2](https://github.com/P3DROVFX/ii-p3drovfx/commit/3f8c0f0976d2e035ed32a2e17be7d2b4cc754de4) — P3DROVFX: feat(file-manager): add toggle to switch icons to material symbols instead of my artwork
- [c800ef1248e6](https://github.com/P3DROVFX/ii-p3drovfx/commit/c800ef1248e6834cff7a3772699e5c0da6e221ef) — P3DROVFX: feat(file-manager): add &quot;open with&quot; inside context menu
- [7c82a609fb25](https://github.com/P3DROVFX/ii-p3drovfx/commit/7c82a609fb254d6bbb1c43d95ac4f453cc5d4923) — Scrimas: feat(helpers): add &#x27;helpers build&#x27; command, keep local Rust builds on update
- [b5bf5230ee20](https://github.com/P3DROVFX/ii-p3drovfx/commit/b5bf5230ee203fb35276eaddb6d1f42d459c9ba7) — Scrimas: feat(setup): update finishes on the updater it fetched
- [3e82382ded9e](https://github.com/P3DROVFX/ii-p3drovfx/commit/3e82382ded9e74abdd5194a24d68bf5048335bd7) — P3DROVFX: fix(apps): make File Manager and Gallery window sizes adaptive
- [168e277ada12](https://github.com/P3DROVFX/ii-p3drovfx/commit/168e277ada124039bb035a8fc8006ac1ed211647) — P3DROVFX: fix(dynamic-island): support leaderboard sports (F1, individual golf)
- [06ee048922d5](https://github.com/P3DROVFX/ii-p3drovfx/commit/06ee048922d53eb6c58bfd8369314b9802b3b7ca) — P3DROVFX: fix(live-draw): eliminate highlighter light strips while drawing
- [d3ceb493c9de](https://github.com/P3DROVFX/ii-p3drovfx/commit/d3ceb493c9deda7d62d0adad7580dfa5df2f7447) — P3DROVFX: fix(media): clear stale cover art and support untagged playing media
- [4d215f3ef642](https://github.com/P3DROVFX/ii-p3drovfx/commit/4d215f3ef64207783657b6c6399d9c6ab62deac1) — P3DROVFX: feat(notes): add latex support to notes app
- [a5995c066ff6](https://github.com/P3DROVFX/ii-p3drovfx/commit/a5995c066ff6ff60e5d5b3e095ab7f1e61a8f271) — P3DROVFX: feat(apps): port Notes to individual app
- [95cb38b02895](https://github.com/P3DROVFX/ii-p3drovfx/commit/95cb38b02895d6385280be2046c21c05e200b666) — P3DROVFX: perf(file-manager): optimize launch time for file manager
- [29ffb33a142b](https://github.com/P3DROVFX/ii-p3drovfx/commit/29ffb33a142beb9f4685eb5cb722c50411736992) — P3DROVFX: perf(file-manager): make the search faster
- [d0f420abdd07](https://github.com/P3DROVFX/ii-p3drovfx/commit/d0f420abdd079c5541fcd97340444c78bfcb814d) — P3DROVFX: fix(zscroll): support mouse window resize
- [ec3335b39fb8](https://github.com/P3DROVFX/ii-p3drovfx/commit/ec3335b39fb8bf656623eb64ac580770479fa3e9) — P3DROVFX: fix(zscroll): handle splitratio and dead_acute bind
- [723c48645e3d](https://github.com/P3DROVFX/ii-p3drovfx/commit/723c48645e3d28116f46d4ed1f346dee0454cde3) — P3DROVFX: fix(file-manager): fix missing mounted devices and fs_helper fallback
- [daffc41cf3fc](https://github.com/P3DROVFX/ii-p3drovfx/commit/daffc41cf3fc7aa49d5b87c3dfe0ea471195fd8d) — P3DROVFX: feat(budsLink): add more toggles to control the earbuds in bluetooth page
- [de39ed9b67cf](https://github.com/P3DROVFX/ii-p3drovfx/commit/de39ed9b67cfeb68c9b1ef9652e43a2ce39f91d5) — P3DROVFX: feat(apps): add calendar, email and notes their own icon design
- [1cd8becf86cf](https://github.com/P3DROVFX/ii-p3drovfx/commit/1cd8becf86cf913a6108e0b51e9cdeb7f48cdb15) — P3DROVFX: fix(file-manager): fix transparency corner masks, fullscreen sizing, repos empty state, and close tooltip
- ... and 428 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
