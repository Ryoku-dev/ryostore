## Upstream update: ii-p3drovfx

- [P3DROVFX/ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx): [3086c28f452b → b72962513c8a](https://github.com/P3DROVFX/ii-p3drovfx/compare/3086c28f452bd8f0328343898c115bb0f0c81cd6...b72962513c8abd42add38139e1837ddd20915fac)
- [end-4/rounded-polygon-qmljs](https://github.com/end-4/rounded-polygon-qmljs): [e31ec4cb4ebf → e31ec4cb4ebf](https://github.com/end-4/rounded-polygon-qmljs/compare/e31ec4cb4ebf6a46b267f5c42eabf6874916fa16...e31ec4cb4ebf6a46b267f5c42eabf6874916fa16)

**22 things Ryoku does not ship, 67 decisions, 41 places to merge by hand in 26 files, 6 problems to fix.** 1580 port files touched, 38 overlaps settled by the bot.

641 new files, most of them in `qml/modules/ii` (230), `qml/modules/settings` (92), `qml/apps/calendar` (86), `qml/modules/common` (85), `qml/assets/icons` (30), `qml/apps/filemanager` (29). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] QML module `MpvPlayer`, used by qml/modules/common/video/MpvEngine.qml, qml/modules/common/video/VideoSeekPreview.qml
- [ ] QML module `MpvWallpaper`, used by qml/modules/ii/background/blur/VideoEdgeBlur.qml
- [ ] services `firewalld`, `ufw`, used by qml/modules/settings/configs/devices/WebDevicesSection.qml
- [ ] services `org.freedesktop.DBus`, `xdg-desktop-portal`, used by data/scripts/filemanager/system_integration.py
- [ ] program `code`, used by qml/services/SpaceSessions.qml
- [ ] programs `dnsmasq`, `hostapd`, used by data/scripts/network/hotspot-root.sh
- [ ] program `flatpak`, used by data/scripts/filemanager/games_helper.py, qml/modules/settings/configs/widgets/ScreenRecordingConfig.qml
- [ ] programs `gamemoderun`, `heroic`, `lutris`, `omikuji`, `steam`, `wine`, used by data/scripts/filemanager/games_helper.py
- [ ] programs `ii-wf-recorder`, `wf-recorder`, used by data/scripts/colors/download_wpe_wallpaper.py
- [ ] program `iptables`, used by data/scripts/network/hotspot-root.sh, data/scripts/network/hotspot.sh
- [ ] program `sshfs`, used by qml/services/IiLinkService.qml
- [ ] programs `unar`, `unrar`, used by data/scripts/filemanager/archive_extract.py

### What changes for people

- add neural expressive lock screen style
- group dashboard widgets by face and select layout in settings
- add nine Neural widgets and 27 dashboard variants
- show git badges on files and folders like Dolphin
- order sets by how hard songs hit and let the Relief lines travel out
- let the first bass of a song take the place of the last one
- mix the folders of the library
- name mixer ids in the app and complete ii Music in Spanish and Portuguese
- mark the kicks of both decks in the transition editor
- order sets by how well the transitions work and fix doubled tempos
- expose the GPU polling interval
- add nine responsive Neural Expressive widgets
- ... and 178 more. The full list is in `data/upstream/report.json`.
- Plus 305 fixes, such as: fix wallpaper transition animation with animated wallpapers

### Decide

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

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
- [ ] `data/scripts/colors/switchwall.sh`: upstream changed the source of Ryoku adapter data/scripts/colors/switchwall.sh since 3086c28f452b: 72 lines added, 24 lines removed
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

**Not allowed by the store's checks**

- [ ] `qml/GlobalStates.qml`: &#x27;scripts/apps/launch-settings.sh&#x27; may load one of data/scripts/apps/launch-settings.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/apps/calendar/TimetableGrid.qml`: repeating 16 ms Timer whose running (root.selection !== null) is not bound to visibility or activity
- [ ] `qml/apps/calendar/dashboard/dates/DateSheet.qml`: relative import &#x27;../../../services/dates/SpecialDatesLogic.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/calendar/dashboard/spaces/SessionSheet.qml`: relative import &#x27;../../../modules/common/functions/SpaceSession.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/filemanager/chrome/FileManagerMenuHost.qml`: relative import &#x27;../../modules/ii/contextMenu&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/gallery/GalleryViewer.qml`: relative import &#x27;../modules/common/video&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/gallery/tests/behaviour.qml`, `qml/apps/gallery/tests/pss.qml`, `qml/apps/gallery/tests/shot.qml`, `qml/services/CalendarNotifier.qml`: repeating Timer with running: true
- [ ] `qml/apps/services/NotesService.qml`: relative import &#x27;notes&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/services/SpacesService.qml`: relative import &#x27;../modules/common/functions/SpaceLogic.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/apps/services/SpecialDates.qml`: relative import &#x27;./dates/SpecialDatesLogic.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/modules/common/BarComponentRegistry.qml`: &#x27;AudioVisualizerConfig.qml&#x27; may load one of qml/modules/settings/configs/widgets/AudioVisualizerConfig.qml, which part &#x27;cheatsheet/ii-p3drovfx-cheatsheet&#x27;, &#x27;clipboard/ii-p3drovfx-clipboard&#x27; and 25 more does not hold
- [ ] `qml/modules/common/PanelSchedule.qml`: repeating 8 ms Timer whose running (!root.hold &amp;&amp; root.canGrant) is not bound to visibility or activity
- [ ] `qml/modules/common/utils/LyricsCache.qml`: &#x27;${Directories.scriptPath}/lyrics/split-cache.py&#x27; may load one of data/scripts/lyrics/split-cache.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/modules/common/utils/ScreenshotAction.qml`: &#x27;${Directories.scriptPath}/images/lens-search.sh&#x27; may load one of data/scripts/images/lens-search.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/modules/common/video/MpvEngine.qml`, `qml/modules/common/video/VideoSeekPreview.qml`: QML module &#x27;MpvPlayer&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/modules/ii/background/blur/VideoEdgeBlur.qml`: QML module &#x27;MpvWallpaper&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/modules/ii/background/widgets/WidgetsRegistry.qml`: Ryoku&#x27;s themes and widgets can no longer be read from it: modules/ii/background/widgets/WidgetsRegistry.qml: builtinWidgets[180]: expected an object
- [ ] `qml/modules/ii/dynamicIsland/styles/notch/resting/RestingPhoneCallSlot.qml`: repeating 1000 ms Timer whose running (callSlot.present &amp;&amp; PhoneCallService.callState === &quot;talking&quot;) is not bound to visibility or activity
- [ ] `qml/modules/ii/overview/SearchWidget.qml`: &#x27;BestMatchRow.qml&#x27; may load one of qml/modules/ii/overview/resultRows/BestMatchRow.qml, which part &#x27;bar&#x27;, &#x27;clipboard/ii-p3drovfx-clipboard&#x27; and 2 more does not hold
- [ ] `qml/services/ChargeLimit.qml`: &#x27;scripts/battery/install.sh&#x27; may load one of data/scripts/anki/install.sh, data/scripts/discordVoice/vencord-companion/install.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/services/ExtensionManager.qml`: &#x27;${Directories.scriptPath}/extensions.py&#x27; may load one of data/scripts/extensions.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/services/GithubContributions.qml`: &#x27;${Directories.scriptPath}/filemanager/contrib_helper.py&#x27; may load one of data/scripts/filemanager/contrib_helper.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/services/IiLinkService.qml`: &#x27;${root.helperDir}/render_queue_covers.py&#x27; may load one of data/scripts/iiLink/render_queue_covers.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/services/NetworkCommands.qml`: &#x27;scripts/network/hotspot.sh&#x27; may load one of data/scripts/network/hotspot.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/services/Todo.qml`: &#x27;/calendar/link_task.py&#x27; may load one of data/scripts/calendar/link_task.py, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;lockscreen/ii-p3drovfx-wlock&#x27; and 8 more does not hold
- [ ] `qml/services/TrashService.qml`: &#x27;scripts/filemanager/open_trash.sh&#x27; may load one of data/scripts/filemanager/open_trash.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 10 more does not hold
- [ ] `qml/services/WallpaperLayout.qml`: &#x27;scripts/images/point-of-interest-venv.sh&#x27; may load one of data/scripts/images/point-of-interest-venv.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold
- [ ] `qml/services/WorkspaceHomes.qml`: &#x27;widgets/WorkspaceHomeConfig.qml&#x27; may load one of qml/modules/settings/configs/widgets/WorkspaceHomeConfig.qml, which part &#x27;cheatsheet/ii-p3drovfx-cheatsheet&#x27;, &#x27;clipboard/ii-p3drovfx-clipboard&#x27; and 25 more does not hold
- [ ] `qml/services/GmailCalendarImport.qml`: relative import &#x27;./emailService&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/services/OutlookCalendarImport.qml`: relative import &#x27;calendarSubscriptions&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/services/OutlookIcsImport.qml`: relative import &#x27;outlookService&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/services/FeatureDeps.qml`: relative import &#x27;shellUpdates&#x27; points at nothing in the item, so this file cannot load

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve ii-p3drovfx <file>`; it takes the paths of the decisions too.

- [ ] `qml/SettingsWindow.qml`: line 755
- [ ] `qml/apps/services/Ai.qml`: line 41
- [ ] `qml/apps/services/FileManagerService.qml`: line 218, 347, 1442, 1451, 2637
- [ ] `qml/modules/common/Appearance.qml`: line 31, 287, 300, 803, 811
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

`qml/apps/services/FileManagerService.qml`

Line 218:

```diff
-    function openGoogleDriveSettings(): void {
-        Quickshell.execDetached([
-            "qs", "-c", "ii", "ipc", "call", "settings", "openSubPage",
+    function openGoogleDriveSettings(): bool {
+        if (!root.iiShellRunning)
+            return false;
+        root.callShellIpc([
+            "settings", "openSubPage",
```

Line 347:

```diff
-        Quickshell.execDetached(["qs", "-c", "ii", "ipc", "call", "phoneGallery", "watchRecents", "false"]);
+        if (root.iiShellRunning)
+            root.callShellIpc(["phoneGallery", "watchRecents", "false"]);
```

Line 1442:

```diff
-        Quickshell.execDetached(["qs", "-c", "ii", "ipc", "call", "iiLink", "unmountPhone", String(dev)]);
+        if (!root.iiShellRunning) {
+            if (cb) cb({ ok: false, error: "ii shell is not running" });
+            return;
+        }
+        root.callShellIpc(["iiLink", "unmountPhone", String(dev)]);
```

Line 1451:

```diff
-        Quickshell.execDetached(["qs", "-c", "ii", "ipc", "call", "iiLink", "refreshPhoneStorage", String(dev)]);
+        root.callShellIpc(["iiLink", "refreshPhoneStorage", String(dev)]);
```

Line 2637:

```diff
-        Quickshell.execDetached(["qs", "-c", "ii", "ipc", "call", "iiLink", "mountPhone", String(dev)]);
+        root.callShellIpc(["iiLink", "mountPhone", String(dev)]);
```

`qml/modules/common/Appearance.qml`

Line 31:

```diff
-        if (Config.ready) {
+        if (Config.ready && !root._isSettingsApp) {
```

Line 287:

```diff
-        let colorStr = root.activeBorderColor.toString();
-        let rgb = "";
-        if (colorStr.startsWith("#")) {
-            let hex = colorStr.substring(1);
-            rgb = hex.length === 8 ? hex.substring(2) : hex;
+        let activeRgb = root._hexRgb(root.activeBorderColor);
+        let inactiveRgb = root._hexRgb(colors.colOutlineVariant);
+        let bgRgb = root._hexRgb(m3colors.m3surface);
+        let pinnedRgb = root._hexRgb(colors.colPrimary);
+
+        let generalParts = [];
+        let configParts = [];
+        if (activeRgb !== "") {
+            let hyprActive = "rgba(" + activeRgb + "AA)";
+            if (root.bordersManaged)
+                generalParts.push("['col.active_border'] = '" + hyprActive + "'");
+            configParts.push("group = { " + (root.bordersManaged ? "['col.border_active'] = '" + hyprActive + "', " : "")
+                + "groupbar = { ['col.active'] = '" + hyprActive + "' } }");
+        }
+        if (inactiveRgb !== "" && root.bordersManaged) {
+            generalParts.push("['col.inactive_border'] = 'rgba(" + inactiveRgb + "55)'");
+        }
+        if (generalParts.length > 0) {
+            configParts.unshift("general = { " + generalParts.join(", ") + " }");
+        }
+        if (bgRgb !== "") {
+            configParts.push("misc = { background_color = 'rgba(" + bgRgb + "FF)' }");
+        }
+
+        let script = "";
+        if (configParts.length > 0) {
+            script += "hl.config({ " + configParts.join(", ") + " }) ";
+        }
+        if (pinnedRgb !== "" && root.bordersManaged) {
+            script += "hl.window_rule({ name = 'ii:colors:pinned-border', match = { pin = true }, border_color = 'rgba(" + pinnedRgb + "AA) rgba(" + pinnedRgb + "77)' })";
```

Line 300:

```diff
+        if (!root.bordersManaged) {
+            borderSizeProbe.running = true;
+            return;
+        }
+        if (root._isSettingsApp)
+            return;
```

Line 803:

```diff
-        if (Config.ready) {
+        if (Config.ready && !root._isSettingsApp) {
```

Line 811:

```diff
-        if (Config.ready) {
+        if (Config.ready && !root._isSettingsApp) {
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
@@ -252,7 +266,7 @@
 # The time is part of the file name, so a new choice is a new path and every
 # Image showing the old poster reloads instead of serving its cache.
 extract_video_frame() {
-    local video="$1" seconds name out
+    local video="$1" seconds name out tmp
     seconds="$(video_frame_time "$video")"
     [[ "$seconds" =~ ^[0-9]+(\.[0-9]+)?$ ]] || seconds=0
     name="$(basename "$video")"
@@ -261,12 +275,19 @@
     else
         out="$THUMBNAIL_DIR/$name@${seconds}s.jpg"
     fi
-    rm -f "$out"
-    ffmpeg -y -ss "$seconds" -i "$video" -frames:v 1 "$out" 2>/dev/null
+    # Moved into place whole: the shell may be reading the old poster right now.
+    tmp="$THUMBNAIL_DIR/.frame-$$.jpg"
+    rm -f "$tmp"
+    ffmpeg -y -ss "$seconds" -i "$video" -frames:v 1 "$tmp" 2>/dev/null
...
```

`data/scripts/presets.sh` (3086c28f452b)

```diff
@@ -217,6 +217,13 @@
     # Desktop photo widget images, as `{name}_photo<N>.<ext>`.
     python3 "$SCRIPTS_DIR/presets_helper.py" bundle-photos \
         "$PRESETS_DIR/$preset_name.json" "$PRESETS_DIR" "$preset_name"
+    dedupe_assets
+}
+
+# Presets mostly share their banner, profile picture and photos; keep one copy
+# of each on disk. Nothing depends on it, so a failure is not the save's.
+dedupe_assets() {
+    python3 "$SCRIPTS_DIR/presets_helper.py" dedupe "$PRESETS_DIR" || true
 }
 
 action=$1
@@ -323,6 +330,7 @@
                 rm -f "$file"
             fi
         done
+        python3 "$SCRIPTS_DIR/presets_helper.py" delete-photos "$PRESETS_DIR" "$name" "$CONFIG_FILE"
         ;;
     scan)
         # One JSON line describing what applying this preset would let run.
@@ -516,6 +524,8 @@
                     python3 "$SCRIPTS_DIR/presets_helper.py" sanitize "$config_json" "$PRESETS_DIR/$preset_name.json"
                     
                     # Find and unpack assets (wallpaper, profile, banner)
+                    # A bundled asset may be hard-linked to other presets' copies:
+                    # replace it, never write into it.
                     for f in "$TMP_DIR"/*; do
                         if [[ -f "$f" ]]; then
                             fname=$(basename "$f")
@@ -524,24 +534,25 @@
                             if [[ "$f_ext" != "json" && "$f_ext" != "zip" ]]; then
                                 fname_lower=$(echo "$fname" | tr '[:upper:]' '[:lower:]')
                                 if [[ "$fname_lower" =~ ^screen[0-9]+\.[^.]+$ ]]; then
-                                    cp "$f" "$PRESETS_DIR/${preset_name}_$fname_lower"
+                                    cp --remove-destination "$f" "$PRESETS_DIR/${preset_name}_$fname_lower"
                                 elif [[ "$fname_lower" =~ ^photo[0-9]+\.[^.]+$ ]]; then
-                                    cp "$f" "$PRESETS_DIR/${preset_name}_$fname_lower"
+                                    cp --remove-destination "$f" "$PRESETS_DIR/${preset_name}_$fname_lower"
...
```

`data/scripts/videos/record.sh` (3086c28f452b)

```diff
@@ -29,16 +29,48 @@
 # (and a plain `pkill wf-recorder` matched it), so pausing or stopping a recording must
 # only signal this one.
 REC_PID_FILE="${XDG_RUNTIME_DIR:-/tmp}/ii-screen-record.pid"
+REC_SERVICE_FILE="${XDG_RUNTIME_DIR:-/tmp}/ii-screen-record.service"
+
+gsr_command() {
+    GSR_CMD=()
+    if command -v gpu-screen-recorder > /dev/null 2>&1; then
+        GSR_CMD=("gpu-screen-recorder")
+        return 0
+    elif [[ -d "/var/lib/flatpak/app/com.dec05eba.gpu_screen_recorder" || -d "$HOME/.local/share/flatpak/app/com.dec05eba.gpu_screen_recorder" ]] \
+        || flatpak list 2>/dev/null | grep -q "com.dec05eba.gpu_screen_recorder"; then
+        GSR_CMD=("flatpak" "run" "--command=gpu-screen-recorder" "com.dec05eba.gpu_screen_recorder")
+        return 0
+    fi
+    return 1
+}
+
+rec_pid_is_gsr() {
+    local pid="$1" comm cmdline svc
+    [[ -n "$pid" ]] || return 1
+    svc="$(cat "$REC_SERVICE_FILE" 2>/dev/null)"
+    if [[ "$svc" == "gpu-screen-recorder" ]]; then
+        return 0
+    fi
+    comm="$(cat "/proc/$pid/comm" 2>/dev/null)"
+    if [[ "$comm" == gpu-screen-reco* ]]; then
+        return 0
+    fi
+    cmdline="$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null)"
+    [[ "$cmdline" == *gpu-screen-recorder* ]]
+}
+
 rec_pid() {
-    local pid comm
+    local pid comm cmdline
     pid="$(cat "$REC_PID_FILE" 2>/dev/null)"
     comm="$(cat "/proc/$pid/comm" 2>/dev/null)"
-    if [[ -n "$pid" && ( "$comm" == "wf-recorder" || "$comm" == "ii-wf-recorder" ) ]]; then
...
```

`qml/services/MaterialThemeLoader.qml` (3086c28f452b)

```diff
@@ -10,7 +10,7 @@
 
 /**
  * Automatically reloads generated material colors.
- * It is necessary to run reapplyTheme() on startup because Singletons are lazily loaded.
+ * The initial FileView load applies the palette once the singleton is in use.
  */
 Singleton {
     id: root
@@ -38,6 +38,12 @@
         m3onTertiaryContainer: true
     })
 
+    // The standalone window starts with a fresh singleton. Its initial
+    // onLoadedChanged already applies colors, with no second read or timer.
+    function loadInitialTheme() {
+        themeFileView.preload = true;
+    }
+
     // FileView.reload() only emits loadedChanged on the initial load, so a
     // reapply has to read the file itself instead of waiting for a signal that
     // never arrives once the view is loaded.
@@ -56,8 +62,8 @@
 
     // Which palette should be on screen right now.
     function applyCurrentPalette(animated) {
-        const lockContent = lockFileView.text();
-        if (root.lockThemeActive && lockContent && lockContent.trim() !== "") {
+        const lockContent = root.lockThemeActive ? lockFileView.text() : "";
+        if (lockContent && lockContent.trim() !== "") {
             root.applyColors(lockContent, animated);
             return;
         }
```

`qml/services/PresetStore.qml` (3086c28f452b)

```diff
@@ -311,6 +311,8 @@
             [name].concat(current.filter(n => n !== name)).slice(0, 50);
     }
 
+    readonly property bool _isSettingsApp: Quickshell.env("II_SETTINGS_APP") === "1"
+
     // Apply and revert queue with the rest on purpose: applying a preset reads
     // the same files an install or a pull rewrites.
     function applyPreset(name) {
@@ -319,7 +321,11 @@
         root.recordRecent(name);
         // Start the staged transition at the click — the earliest point, so the
         // bar is already sliding off its edge by the time the reload lands.
-        PresetTransition.begin();
+        if (root._isSettingsApp) {
+            Quickshell.execDetached(["qs", "-c", "ii", "ipc", "call", "presetStore", "beginTransition"]);
+        } else {
+            PresetTransition.begin();
+        }
         root._enqueue({
             action: "apply",
             name: name,
@@ -1018,6 +1024,9 @@
         function apply(name: string): void {
             root.applyPreset(name);
         }
+        function beginTransition(): void {
+            PresetTransition.begin();
+        }
         function revert(): void {
             root.revert();
         }
```


</details>

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/ii-p3drovfx/data/scripts/ai/settings_source_index.json: source files changed
- [ ] subshells/ii-p3drovfx/qml/services/IconThemes.qml:75: &#x27;/colors/recolor_icons.py&#x27; may load one of data/scripts/colors/recolor_icons.py, which part &#x27;launcher/ii-p3drovfx-tdrawer&#x27; does not hold
- [ ] subshells/ii-p3drovfx/qml/services/IconThemes.qml:86: &#x27;/colors/recolor_icons.py&#x27; may load one of data/scripts/colors/recolor_icons.py, which part &#x27;launcher/ii-p3drovfx-tdrawer&#x27; does not hold
- [ ] subshells/ii-p3drovfx/qml/services/IconThemes.qml:198: &#x27;/colors/apply_icon_theme.sh&#x27; may load one of data/scripts/colors/apply_icon_theme.sh, which part &#x27;launcher/ii-p3drovfx-tdrawer&#x27; does not hold
- [ ] subshells/ii-p3drovfx/qml/services/IiIconPack.qml:30: &#x27;${Directories.scriptPath}/icons/ii_icon_pack.sh&#x27; may load one of data/scripts/icons/ii_icon_pack.sh, which part &#x27;launcher/ii-p3drovfx-tdrawer&#x27; does not hold
- [ ] subshells/ii-p3drovfx/qml/services/WallpaperLayout.qml:300: &#x27;scripts/images/point-of-interest-venv.sh&#x27; may load one of data/scripts/images/point-of-interest-venv.sh, which part &#x27;dock/ii-p3drovfx-tdock&#x27;, &#x27;launcher/ii-p3drovfx-tdrawer&#x27; and 11 more does not hold

### Warnings

- Derive on upstream head failed: modules/ii/background/widgets/WidgetsRegistry.qml: builtinWidgets[180]: expected an object

<details>
<summary>38 overlaps settled by the bot</summary>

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

**both sides changed different words**

- qml/modules/common/Appearance.qml:406
- qml/modules/common/Appearance.qml:741
- qml/modules/common/SettingsPageRegistry.qml:150
- qml/modules/common/SettingsPageRegistry.qml:223
- qml/modules/common/SettingsPageRegistry.qml:318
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

**upstream edited lines Ryoku had removed; they stay out**

- qml/modules/common/SettingsPageRegistry.qml:53
- qml/modules/common/SettingsPageRegistry.qml:183
- qml/modules/common/SettingsPageRegistry.qml:265
- qml/modules/common/SettingsPageRegistry.qml:291
- data/scripts/rust-helpers.sh:91

**upstream edited a file Ryoku had removed; it stays out**

- qml/modules/settings/configs/background/VideoPlayerSetup.qml


</details>

<details>
<summary>641 new files</summary>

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
- qml/apps/calendar/dashboard/components/SheetTextField.qml
- qml/apps/calendar/dashboard/dates/DateBadge.qml
- qml/apps/calendar/dashboard/dates/DateHero.qml
- qml/apps/calendar/dashboard/dates/DateRow.qml
- qml/apps/calendar/dashboard/dates/PeopleStrip.qml
- qml/apps/calendar/dashboard/dates/PersonFace.qml
- qml/apps/calendar/dashboard/habits/HabitDot.qml
- qml/apps/calendar/dashboard/habits/HabitHero.qml
- qml/apps/calendar/dashboard/habits/HabitRow.qml
- qml/apps/calendar/dashboard/habits/HabitSheet.qml
- qml/apps/calendar/dashboard/habits/HabitWeekChart.qml
- qml/apps/calendar/dashboard/links/LinkChip.qml
- qml/apps/calendar/dashboard/links/LinkOpener.qml
- qml/apps/calendar/dashboard/links/LinkPickerSheet.qml
- qml/apps/calendar/dashboard/links/LinkResolver.qml
- qml/apps/calendar/dashboard/links/LinkRow.qml
- qml/apps/calendar/dashboard/links/LinkTypes.js
- qml/apps/calendar/dashboard/overview/BentoLayout.qml
- qml/apps/calendar/dashboard/overview/BoardCard.qml
- qml/apps/calendar/dashboard/overview/HabitsCard.qml
- qml/apps/calendar/dashboard/overview/NextUpHero.qml
- qml/apps/calendar/dashboard/overview/SpacesCard.qml
- qml/apps/calendar/dashboard/overview/TasksCard.qml
- qml/apps/calendar/dashboard/pages/DatesPage.qml
- qml/apps/calendar/dashboard/pages/HabitsPage.qml
- qml/apps/calendar/dashboard/pages/OverviewPage.qml
- qml/apps/calendar/dashboard/pages/SpacePage.qml
- qml/apps/calendar/dashboard/pages/TasksPage.qml
- ... and 581 more. The full list is in `data/upstream/report.json`.

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- apps/calendar/dashboard/spaces/SpaceSheet.qml: 1 added or changed, 0 removed or changed
- apps/filemanager.qml: 38 added or changed, 0 removed or changed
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
<summary>Contributor credit: 614 upstream commits</summary>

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
- ... and 564 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos, neur0map.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
