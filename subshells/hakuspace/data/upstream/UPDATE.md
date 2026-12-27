## Upstream update: hakuspace

- [hakuimaku/hakuspace](https://github.com/hakuimaku/hakuspace): [1cc1afbb7ba2 → a480dfc27ab2](https://github.com/hakuimaku/hakuspace/compare/1cc1afbb7ba2812cb84eac2f104396769de30f50...a480dfc27ab21f17b006a056d4523984de5117ae)

**4 things Ryoku does not ship, 15 decisions, 12 places to merge by hand in 9 files.** 299 port files touched, 6 overlaps settled by the bot.

131 new files, most of them in `qml/hakuspace/components` (82), `qml/hakuspace/assets` (33), `qml/hakuspace/services` (16). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] program `git`, used by qml/hakuspace/services/agent-repo.sh
- [ ] programs `kitty`, `shell_switcher.sh`, used by qml/hakuspace/config/UiCatalog.js
- [ ] program `wl-mirror`, used by qml/hakuspace/components/actionmenu/pages/DisplaySharePage.qml

### What changes for people

- hikai(settings): add rounded screen and edge border/shadow controls
- hikai(ui): migrate dashboard and hakumenu controls to UI kit
- install: drop unreachable nixos hooks and standardize visual source env names
- .gitignore: ignore all local tests and stop tracking tests/
- hikai: migrate panel windows to LayerWindow and expose wm capabilities
- hikai: replace detached system actions, align defaults and remove dead tokens
- core(lib): unify compositor detection across shell and python scripts
- hikai(display): unify projection and night light ownership with close guard
- hikai: harden service error capture, wm action queues and stream backoff
- core(theme): report style regeneration and compositor reload failures
- classic(rofi): show labwc classic-mode advisory in backend switcher
- hikai(health): add non-bug labwc compositor advisory
- mango: source dynamic display layer after user custom
- niri: include dynamic display layer before user custom
- hyprland: source dynamic display layer before user custom
- ... and 126 more. The full list is in `data/upstream/report.json`.

### Decide

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/hakuspace/services/AppState.qml` lacks cavaColorMode, cavaLayerState
- [ ] `qml/hakuspace/services/DockApps.qml` lacks activateWindow, activeWindow, canMinimize, captureSource, closeWindow, cycleWindow, iconSource, identity, launchNewInstance, minimizeWindow, restoreWindow, toggleMinimizeWindow, trayIconSource
- [ ] `qml/hakuspace/services/Env.qml` lacks stateDesktopIconsEnabled, stateDesktopWidgetsLayout
- [ ] `qml/hakuspace/services/Recorder.qml` lacks actionBusy, actionError
- [ ] `qml/hakuspace/services/ShellHealth.qml` lacks advisoryDetail, advisoryTitle, hasAdvisory
- [ ] `qml/hakuspace/services/ShellSettingsStore.qml` lacks agentOpenTrigger, barVisibilityMode, clock24h, clockSeconds, conflicts, hakuMenuAnimation, roundedScreenEnabled, soundControls, soundEnabled, soundHover, soundPanels, soundSystem, soundVolume, visualEcosystem, visualEcosystemCursor, and 3 more in `data/upstream/conflicts.json`
- [ ] `qml/hakuspace/services/SysStats.qml` lacks hasCpu
- [ ] `qml/hakuspace/services/Theme.qml` lacks agentPanelHeightRatio, agentPanelMinHeight, agentPanelMinWidth, agentPanelWidthRatio, agentTriggerHeight, agentTriggerWidthRatio, borderFocus, borderSubtle, borderWidthHairline, compactControlHeight, controlBorderWidth, controlHoverScaleDelta, controlHoverScaleDeltaStrong, controlPressScaleDelta, dangerBg, and 54 more in `data/upstream/conflicts.json`
- [ ] `qml/hakuspace/services/WM/WM.qml` lacks supportsAnimationControl, supportsDynamicDisplay

**A type these files use was removed or moved**

- [ ] `qml/hakuspace/components/sidebar/SidebarControlCenter.qml`: uses SidebarControlTooltip, which upstream removed

**Not allowed by the store's checks**

- [ ] `qml/hakuspace/config/Design.qml`, `qml/hakuspace/config/UiCatalog.js`: Ryoku&#x27;s themes and widgets can no longer be read from it: src/home/.config/quickshell/hakuspace/config/UiCatalog.js: line 432: unterminated expression
- [ ] `qml/hakuspace/services/AgentSettingsStore.qml`: &#x27;services/agent-repo.sh&#x27; may load one of qml/hakuspace/services/agent-repo.sh, which part &#x27;bar&#x27;, &#x27;clipboard/hakuspace-clipboard&#x27; and 32 more does not hold
- [ ] `qml/hakuspace/services/HyprlandWindowActions.qml`, `qml/hakuspace/services/WindowModeSettings.qml`: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE)

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve hakuspace <file>`; it takes the paths of the decisions too.

- [ ] `qml/hakuspace/components/NavigationPanel.qml`: line 448
- [ ] `qml/hakuspace/components/actionmenu/pages/ExitPage.qml`: line 25, 33, 64
- [ ] `qml/hakuspace/components/actionmenu/pages/RecordPage.qml`: line 31
- [ ] `qml/hakuspace/components/actionmenu/pages/ThemeAccentPage.qml`: line 114
- [ ] `qml/hakuspace/components/sidebar/SidebarControlCenter.qml`: 2 overlapping edit(s) in a file upstream also moved to qml/hakuspace/components/hakumenu/ControlCenter.qml
- [ ] `qml/hakuspace/components/hakumenu/ThemeList.qml`: line 71
- [ ] `qml/hakuspace/components/top/RecorderGroup.qml`: line 24
- [ ] `qml/hakuspace/components/top/SettingsGroup.qml`: line 108
- [ ] `qml/hakuspace/services/UiState.qml`: line 633

<details>
<summary>What upstream changed at each place</summary>

`qml/hakuspace/components/NavigationPanel.qml`

Line 448:

```diff
-    // Keep dispatch in the parent so closing the tool cannot cancel its command.
-    function runControlCenterAction(key) {
-        if (key === "settings") {
-            if (sidebarToolOpen) closeSidebarTool()
-            if (sidebarExpanded) UiState.cancelNavigationHandoff()
-            UiState.openSettings(modelData.name)
-            return
-        }
-        if (key === "wallpaper") {
-            if (sidebarToolOpen) closeSidebarTool()
-            if (sidebarExpanded) UiState.cancelNavigationHandoff()
-            UiState.openWallpaperWorkspace(modelData.name)
-        }
-    }
-
-    function runPowerAction(id) {
-        if (id === "logout") {
-            if (sidebarToolOpen) closeSidebarTool()
-            if (sidebarExpanded) UiState.cancelNavigationHandoff()
-            UiState.openActionMenu(modelData.name, "exit")
-            return
-        }
-        if (["suspend", "reboot", "poweroff", "hibernate", "lock"].indexOf(id) < 0) return
-        UiState.closeNavigation()
-        Qt.callLater(function() { Quickshell.execDetached([Env.binDir + "/power_ctl.sh", id]) })
-    }
-
```

`qml/hakuspace/components/actionmenu/pages/ExitPage.qml`

Line 25:

```diff
 
-    Process {
+    ActionProcess {
         id: prepareExitProc
-        onExited: (exitCode, exitStatus) => {
+        onFinished: error => {
             if (!root.exiting) return;
 
-            // The active Hikai WM backend already owns a proven-live compositor
-            // IPC connection. Let it deliver the quit request while Quickshell is
-            // still alive instead of asking a teardown script to rediscover IPC.
-            if (exitCode === 0 && WM.quitSession()) {
+            // The WM connection is still live after preparation, before session teardown.
+            if ((!error && WM.quitSession()) || ShellActions.exitSession()) {
                 root.requestClose();
-                return;
+            } else {
+                root.exiting = false;
```

Line 33:

```diff
-
-            // Defensive fallback for an unsupported/failed backend. This keeps
-            // the old headless path available instead of leaving the UI stuck.
-            Quickshell.execDetached([Env.binDir + "/session_exit_ctl.sh", "execute"]);
-            root.requestClose();
         }
```

Line 64:

```diff
-        prepareExitProc.command = [Env.binDir + "/session_exit_ctl.sh", "prepare-hikai"];
-        prepareExitProc.running = true;
+        prepareExitProc.run([Env.binDir + "/session_exit_ctl.sh", "prepare-hikai"], false);
```

`qml/hakuspace/components/actionmenu/pages/RecordPage.qml`

Line 31:

```diff
-        } else {
-            Quickshell.execDetached([Env.binDir + "/record_ctl.sh", "start", mode.id, "--target", root.captureTarget]);
+        } else if (Recorder.startRecording(mode.id, root.captureTarget)) {
```

`qml/hakuspace/components/actionmenu/pages/ThemeAccentPage.qml`

Line 114:

```diff
         // Error message banner
-        Text {
+        UI.Banner {
             visible: root.errorMessage.length > 0
-            text: root.errorMessage
-            font.family: Theme.fontFamily
-            font.pixelSize: Theme.fontSize
-            color: Theme.danger
-            Layout.alignment: Qt.AlignHCenter
+            Layout.fillWidth: true
+            tone: "danger"
+            variant: "inline"
+            message: root.errorMessage
         }
```

`qml/hakuspace/components/sidebar/SidebarControlCenter.qml`

```diff
-    property bool horizontal: false
     property var toggleStates: ({})
```

```diff
 
-    Column {
+    Item {
```

`qml/hakuspace/components/hakumenu/ThemeList.qml`

Line 71:

```diff
-        var count = visibleItems.length
-        if (count === 0) return
-        var next = themeList.currentIndex
-        if (next < 0) next = 0
-        else next = Math.max(0, Math.min(count - 1, next + delta))
-        themeList.currentIndex = next
-        themeList.positionViewAtIndex(next, ListView.Contain)
-        syncSelectionLabel()
-        var item = visibleItems[next]
-        if (item && (item.shellLayoutSwitch || item.cavaPositionSwitch || item.backendSwitch)) {
-            root.isLowerSectionActive = true
-        } else {
-            root.isLowerSectionActive = false
-            root.lastUpperIndex = next
-        }
-    }
-
-    function activateIndex(index) {
-        if (index < 0 || index >= visibleItems.length) return
-        var item = visibleItems[index]
-        if (!item || !available(item)) return
-        if (item.shellLayoutSwitch && hikaiBackend) {
-            var currentLayout = ChromeLayout.taskbarMode ? "taskbar" : ChromeLayout.leftBarMode ? "leftbar" : "topbar"
-            var nextLayout = currentLayout === "topbar" ? "leftbar" : currentLayout === "leftbar" ? "taskbar" : "topbar"
-            if (typeof SettingsCoordinator !== "undefined") {
-                SettingsCoordinator.set("layout", nextLayout)
-            }
-            root.launched(false)
-            return
-        }
-        if (item.cavaPositionSwitch && hikaiBackend) {
-            if (!AppState.cavaDynamicPosition) {
-                var currentPos = AppState.cavaPosition
-                var nextPos = currentPos === "top" ? "bottom" : currentPos === "bottom" ? "left" : currentPos === "left" ? "right" : "top"
-                if (typeof SettingsCoordinator !== "undefined") {
-                    SettingsCoordinator.set("cava-position", nextPos)
-                }
-            }
-            root.launched(false)
-            return
...
```

`qml/hakuspace/components/top/RecorderGroup.qml`

Line 24:

```diff
-    onClicked: Quickshell.execDetached([Env.binDir + "/record.sh"])
+    onClicked: Recorder.toggleOrStop()
```

`qml/hakuspace/components/top/SettingsGroup.qml`

Line 108:

```diff
-                    onClicked: Quickshell.execDetached([Env.binDir + "/nightlight_toggle.sh"])
+                    onClicked: if (!DisplayService.nightLightBusy) DisplayService.toggleNightLight()
```

`qml/hakuspace/services/UiState.qml`

Line 633:

```diff
-    // Opens centered settings panel on the specified screen.
-    function openSettings(screenName) {
+    function openSettings(screenName, category) {
+        closeAgent()
+        settingsPendingExternalCmd = null
+        settingsReturnScreenName = ""
+        settingsReturnCategory = ""
         settingsScreenName = screenName
+        if (category) settingsGroup = category
+        settingsOpen = true
         claimInteraction("settings", screenName)
-        activePanel = "settings"
+    }
+
+    // Temporarily closes Settings, waits for full visual release, runs an external tool, then reopens Settings.
+    function runExternalFromSettings(category, command) {
+        if (!settingsOpen || settingsExternalProc.running || !Array.isArray(command) || !command.length) return false
+        settingsReturnScreenName = settingsScreenName
+        settingsReturnCategory = category || ""
+        settingsPendingExternalCmd = command
+        closeSettings()
+        return true
+    }
+
+    // Launches the queued external command once Settings has fully finished closing.
+    function notifySettingsReleased() {
+        if (settingsOpen || !settingsPendingExternalCmd || settingsExternalProc.running) return
+        var cmd = settingsPendingExternalCmd
+        settingsPendingExternalCmd = null
+        settingsExternalProc.command = cmd
+        settingsExternalProc.running = true
+    }
+
+    property Process settingsExternalProc: Process {
+        onExited: {
+            var screenName = root.settingsReturnScreenName
+            var category = root.settingsReturnCategory
+            root.settingsReturnScreenName = ""
+            root.settingsReturnCategory = ""
+            if (!screenName || !Quickshell.screens.length) return
...
```


</details>

### Warnings

- Upstream changed the source of Ryoku adapter qml/hakuspace/components/actionmenu/pages/ThemeFontPage.qml: src/home/.config/quickshell/hakuspace/components/actionmenu/pages/ThemeFontPage.qml (Ryoku seam: HakuSpace&#x27;s font family and size are the item&#x27;s own settings, so the Theme page&#x27;s font rows open them in Hub instead of listing fc-list&#x27;s fonts.)
- Upstream changed the source of Ryoku adapter qml/hakuspace/components/actionmenu/pages/ThemeFontSizePage.qml: src/home/.config/quickshell/hakuspace/components/actionmenu/pages/ThemeFontSizePage.qml (Ryoku seam: HakuSpace&#x27;s font family and size are the item&#x27;s own settings, so the Theme page&#x27;s font rows open them in Hub instead of listing fc-list&#x27;s fonts.)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Audio.qml: src/home/.config/quickshell/hakuspace/services/Audio.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Brightness.qml: src/home/.config/quickshell/hakuspace/services/Brightness.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Cava.qml: src/home/.config/quickshell/hakuspace/services/Cava.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/DeviceHubService.qml: src/home/.config/quickshell/hakuspace/services/DeviceHubService.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/DockApps.qml: src/home/.config/quickshell/hakuspace/services/DockApps.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Env.qml: src/home/.config/quickshell/hakuspace/services/Env.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/LockState.qml: src/home/.config/quickshell/hakuspace/services/LockState.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Notifications.qml: src/home/.config/quickshell/hakuspace/services/Notifications.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/PowerProfile.qml: src/home/.config/quickshell/hakuspace/services/PowerProfile.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Recorder.qml: src/home/.config/quickshell/hakuspace/services/Recorder.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/ShellHealth.qml: src/home/.config/quickshell/hakuspace/services/ShellHealth.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/ShellSettingsStore.qml: src/home/.config/quickshell/hakuspace/services/ShellSettingsStore.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/SysStats.qml: src/home/.config/quickshell/hakuspace/services/SysStats.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/TaskManagerService.qml: src/home/.config/quickshell/hakuspace/services/TaskManagerService.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Theme.qml: src/home/.config/quickshell/hakuspace/services/Theme.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/UserIdentity.qml: src/home/.config/quickshell/hakuspace/services/UserIdentity.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/WM/WM.qml: src/home/.config/quickshell/hakuspace/services/WM/WM.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/WallpaperLibrary.qml: src/home/.config/quickshell/hakuspace/services/WallpaperLibrary.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/WallpaperService.qml: src/home/.config/quickshell/hakuspace/services/WallpaperService.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/WindowNavigator.qml: src/home/.config/quickshell/hakuspace/services/WindowNavigator.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/qmldir: src/home/.config/quickshell/hakuspace/services/qmldir (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Derive on upstream head failed: src/home/.config/quickshell/hakuspace/config/UiCatalog.js: line 443: unterminated expression

<details>
<summary>6 overlaps settled by the bot</summary>

**both sides&#x27; import changes are in**

- qml/hakuspace/components/actionmenu/pages/ClipboardPage.qml:5
- qml/hakuspace/components/actionmenu/pages/ExitPage.qml:4
- qml/hakuspace/components/lock/LockSurface.qml:2
- qml/hakuspace/components/sidebar/SidebarClipboard.qml:2

**upstream edited lines Ryoku had removed; they stay out**

- qml/hakuspace/components/lock/LockSurface.qml:220

**both sides changed different words**

- qml/hakuspace/components/top/BugsGroup.qml:26


</details>

<details>
<summary>131 new files</summary>

- qml/hakuspace/assets/logo.svg
- qml/hakuspace/assets/sounds/obsidian/dashboard.close.wav
- qml/hakuspace/assets/sounds/obsidian/dashboard.open.wav
- qml/hakuspace/assets/sounds/obsidian/device.connect.wav
- qml/hakuspace/assets/sounds/obsidian/device.disconnect.wav
- qml/hakuspace/assets/sounds/obsidian/drawer.close.wav
- qml/hakuspace/assets/sounds/obsidian/drawer.open.wav
- qml/hakuspace/assets/sounds/obsidian/lock.engage.wav
- qml/hakuspace/assets/sounds/obsidian/lock.error.wav
- qml/hakuspace/assets/sounds/obsidian/lock.unlock.wav
- qml/hakuspace/assets/sounds/obsidian/notify.critical.wav
- qml/hakuspace/assets/sounds/obsidian/notify.dismiss.wav
- qml/hakuspace/assets/sounds/obsidian/notify.normal.wav
- qml/hakuspace/assets/sounds/obsidian/osd.brightness.wav
- qml/hakuspace/assets/sounds/obsidian/osd.mute.wav
- qml/hakuspace/assets/sounds/obsidian/osd.volume.wav
- qml/hakuspace/assets/sounds/obsidian/power.profile.wav
- qml/hakuspace/assets/sounds/obsidian/recorder.start.wav
- qml/hakuspace/assets/sounds/obsidian/recorder.stop.wav
- qml/hakuspace/assets/sounds/obsidian/sidebar.close.wav
- qml/hakuspace/assets/sounds/obsidian/sidebar.open.wav
- qml/hakuspace/assets/sounds/obsidian/tab.switch.wav
- qml/hakuspace/assets/sounds/obsidian/timer.complete.wav
- qml/hakuspace/assets/sounds/obsidian/timer.pause.wav
- qml/hakuspace/assets/sounds/obsidian/timer.start.wav
- qml/hakuspace/assets/sounds/obsidian/ui.click.wav
- qml/hakuspace/assets/sounds/obsidian/ui.confirm.wav
- qml/hakuspace/assets/sounds/obsidian/ui.error.wav
- qml/hakuspace/assets/sounds/obsidian/ui.hover.wav
- qml/hakuspace/assets/sounds/obsidian/ui.slider.tick.wav
- qml/hakuspace/assets/sounds/obsidian/ui.toggle.off.wav
- qml/hakuspace/assets/sounds/obsidian/ui.toggle.on.wav
- qml/hakuspace/assets/sounds/obsidian/workspace.switch.wav
- qml/hakuspace/components/AgentPanel.qml
- qml/hakuspace/components/AppBarPreviewPanel.qml
- qml/hakuspace/components/CenterPromptOverlay.qml
- qml/hakuspace/components/DesktopWidgetDrawerPanel.qml
- qml/hakuspace/components/WorkareaTooltipHost.qml
- qml/hakuspace/components/actionmenu/pages/DisplaySharePage.qml
- qml/hakuspace/components/agent/AgentBackground.qml
- qml/hakuspace/components/agent/AgentSurface.qml
- qml/hakuspace/components/agent/AgentTrigger.qml
- qml/hakuspace/components/agent/CharacterPose.qml
- qml/hakuspace/components/agent/ChatText.js
- qml/hakuspace/components/agent/WelcomeCharacter.qml
- qml/hakuspace/components/agent/assets/background/cloud.svg
- qml/hakuspace/components/agent/assets/background/poses/confused.svg
- qml/hakuspace/components/agent/assets/background/poses/head-static.svg
- qml/hakuspace/components/agent/assets/background/poses/head.svg
- qml/hakuspace/components/agent/assets/background/poses/listening.svg
- qml/hakuspace/components/agent/assets/background/poses/responding.svg
- qml/hakuspace/components/agent/assets/background/poses/resting.svg
- qml/hakuspace/components/agent/assets/background/poses/thinking.svg
- qml/hakuspace/components/agent/assets/background/welcome.svg
- qml/hakuspace/components/agent/assets/background/welcome/ahoge.svg
- qml/hakuspace/components/agent/assets/background/welcome/bangs.svg
- qml/hakuspace/components/agent/assets/background/welcome/body.svg
- qml/hakuspace/components/agent/assets/background/welcome/hair-back.svg
- qml/hakuspace/components/agent/assets/background/welcome/hair-left.svg
- qml/hakuspace/components/agent/assets/background/welcome/hair-right.svg
- ... and 71 more. The full list is in `data/upstream/report.json`.

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- src/home/.config/hypr/config/keybinding.lua: 74 added or changed, 0 removed or changed
- src/home/.config/mango/bind.conf: 77 added or changed, 0 removed or changed
- src/home/.config/niri/keybinds.kdl: 92 added or changed, 0 removed or changed
- src/home/.config/quickshell/hakuspace/components/NavigationPanel.qml: 1 added or changed, 1 removed or changed
- src/home/.config/quickshell/hakuspace/ipc/UtilityIpc.qml: 1 added or changed, 0 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 153 upstream commits</summary>

- [f8ed7f74fb79](https://github.com/hakuimaku/hakuspace/commit/f8ed7f74fb79ef7b5d496b2422a6cc3f9da56aba) — hakuimaku: update README screenshot
- [466bad528dcb](https://github.com/hakuimaku/hakuspace/commit/466bad528dcb901defc110985d9894e935d1065e) — hakuimaku: hikai(sound): add monoline sound effects with pulse-simple daemon (#39)
- [1c2811d673ec](https://github.com/hakuimaku/hakuspace/commit/1c2811d673ec2fd8c0c3326a9495339c02267c56) — hakuimaku: thunar: add document templates and default mime apps
- [f477767e397f](https://github.com/hakuimaku/hakuspace/commit/f477767e397f30ede851e98e4195224719dc8bad) — hakuimaku: niri: bind alt-tab switcher across all workspaces
- [5ac2f7735a7e](https://github.com/hakuimaku/hakuspace/commit/5ac2f7735a7e59e0628b041d4848709e6be0fb27) — hakuimaku: mango: use native switcher across all workspaces for alt-tab
- [d23b582182d8](https://github.com/hakuimaku/hakuspace/commit/d23b582182d8ad6b8d97d02716a0e46990b98ff2) — hakuimaku: labwc: include all workspaces in alt-tab window switcher
- [d6e3ddea0255](https://github.com/hakuimaku/hakuspace/commit/d6e3ddea025560bf121ae00534f829d40bc1c281) — hakuimaku: core(theme): style mangowm switcher title bar with theme tokens
- [6833dace4f57](https://github.com/hakuimaku/hakuspace/commit/6833dace4f57b5110a18feeb0dbf9060ff7624b0) — hakuimaku: core(display): add wired screen sharing and remap record keybinds
- [edcff811cb54](https://github.com/hakuimaku/hakuspace/commit/edcff811cb540bec5ec8ee7545a0002f945a6194) — hakuimaku: hikai(workspaces): highlight and group extended display workspaces
- [9212dcdb39c5](https://github.com/hakuimaku/hakuspace/commit/9212dcdb39c5f0e7cd158fc8f8051f3d8154fd71) — Arucaden: feat(hikai): add auto-hide visibility mode for status bars
- [f817d13e02cb](https://github.com/hakuimaku/hakuspace/commit/f817d13e02cb069fc3036388c9fdb8cbf162cf07) — hakuimaku: core(theme): update color0 to match surface for better readability in dark mode
- [cdfb6bda05cc](https://github.com/hakuimaku/hakuspace/commit/cdfb6bda05cc20f7761fb9f15c1f95533b0127f1) — hakuimaku: core(fastfetch): update disk module key and format for improved display
- [1786654b584c](https://github.com/hakuimaku/hakuspace/commit/1786654b584c8420f2ab7f7128225e9f32f9ecf7) — hakuimaku: hyprland: enable wobble, haze blur, motion blur and speed up animations
- [b6503975dc69](https://github.com/hakuimaku/hakuspace/commit/b6503975dc6973579e1d1b6e86613ea86cb0cc74) — hakuimaku: hyprland: refactor window and layer rules into data tables
- [4740d3e072a7](https://github.com/hakuimaku/hakuspace/commit/4740d3e072a743773a93372fb0f2536eb10e2d8a) — hakuimaku: hikai(hakumenu): add expand open animation and setting
- [671c5f4e76f2](https://github.com/hakuimaku/hakuspace/commit/671c5f4e76f24392425210af10a9f0b20ffed729) — hakuimaku: hikai(settings): add hakumenu animation preview
- [b07a7c16d1b0](https://github.com/hakuimaku/hakuspace/commit/b07a7c16d1b0a8c06cdfeda709e7d425cd387db7) — Arucaden: feat(hikai): refine bar visibility transitions and HakuMenu sync
- [c596f39cb94a](https://github.com/hakuimaku/hakuspace/commit/c596f39cb94ae67a3488c149946ba6583b0d00a8) — Arucaden: Merge remote-tracking branch &#x27;upstream/main&#x27; into feat/topbar-autohide
- [a1664e0ea498](https://github.com/hakuimaku/hakuspace/commit/a1664e0ea49847219fa0496bb70e56b75e0a90d0) — Daffa Maulana Satria: feat(hikai): add auto-hide visibility mode for status bars (#41)
- [7eb818714417](https://github.com/hakuimaku/hakuspace/commit/7eb81871441744a89f6a370d4c9d5ce649a3c301) — hakuimaku: hikai(settings): preserve selected pill text contrast when disabled
- [4f9642578537](https://github.com/hakuimaku/hakuspace/commit/4f96425785379a2570b70f9e5cb4c480d49464a9) — hakuimaku: hikai(agent): add tensey agent panel, isolated repo lifecycle and settings
- [90660c1b4306](https://github.com/hakuimaku/hakuspace/commit/90660c1b4306c221917bf05d4e0900c0ec6c160d) — hakuimaku: docs(readme): add community contributors table
- [58ff00242a48](https://github.com/hakuimaku/hakuspace/commit/58ff00242a48edccb8ce92242550cc2e9fe567b5) — hakuimaku: feat(agent): show live CPU temperature and LLM RAM
- [fa141156ce18](https://github.com/hakuimaku/hakuspace/commit/fa141156ce18bc314219165be719360c933f1187) — hakuimaku: hikai(hakumenu): add reveal animation option
- [0cdff7ba5806](https://github.com/hakuimaku/hakuspace/commit/0cdff7ba5806997470082f31bc1f4a76717ae5c0) — hakuimaku: hikai: keep autohide status bars aligned with hakumenu and navigation
- [e9cd08fffa89](https://github.com/hakuimaku/hakuspace/commit/e9cd08fffa896fa43de6bcc210cb8041783458ce) — hakuimaku: hikai(agent): refine chat rendering and text selection
- [7b17db3e22f9](https://github.com/hakuimaku/hakuspace/commit/7b17db3e22f9e6de5129765d77c7edb947b69b08) — hakuimaku: kitty: update color8 to a lighter shade for better contrast
- [9bbf7c6a837e](https://github.com/hakuimaku/hakuspace/commit/9bbf7c6a837e285d381e7b09e1e6cbdf4f4a988b) — hakuimaku: feat(agent): add Chat and Agent tabs with live CPU usage
- [cf53677af8b8](https://github.com/hakuimaku/hakuspace/commit/cf53677af8b8e0cf58489c0e7b1aea82deedfa8a) — hakuimaku: feat(agent): add persistent chat history and conversation drawer
- [e4d82998767f](https://github.com/hakuimaku/hakuspace/commit/e4d82998767fa2bc1c39a8aec589bd60a4b85157) — hakuimaku: feat(agent): dock conversation sidebar and add transcript controls
- [446bf6777a27](https://github.com/hakuimaku/hakuspace/commit/446bf6777a27d41832f28813743a30acc0d2e04a) — hakuimaku: fix(agent): refine the Tensey mode picker
- [74ad7c113785](https://github.com/hakuimaku/hakuspace/commit/74ad7c113785926ff920ee278212237558998873) — hakuimaku: hikai(agent): refine tensey controls, model registry and popup anchoring
- [0cf0ddc22ffb](https://github.com/hakuimaku/hakuspace/commit/0cf0ddc22ffb6fcba2eb2ed2dbe158cdd5f1d55f) — hakuimaku: feat(agent): integrate Tensey GPU settings
- [94f6f22435e2](https://github.com/hakuimaku/hakuspace/commit/94f6f22435e2e915f313a63ef11f131b627976ac) — hakuimaku: docs(core): annotate HakuSpace scripts for discovery
- [e814848e5463](https://github.com/hakuimaku/hakuspace/commit/e814848e5463301d214e0d0ed17d218a37f3475c) — hakuimaku: feat(core): validate and publish HakuSpace knowledge catalogs
- [a5b46d543645](https://github.com/hakuimaku/hakuspace/commit/a5b46d5436458383bd4bcc8aec5ccccef06fde9a) — hakuimaku: feat(settings): expose attested typed read-only preferences
- [62700c0157e8](https://github.com/hakuimaku/hakuspace/commit/62700c0157e83e6ba7dfa8d0a854ac421f673773) — hakuimaku: feat(hikai): observe sound runtime and preserve Settings drafts
- [b6f3993772ea](https://github.com/hakuimaku/hakuspace/commit/b6f3993772eac425ea6c67b739468bb08fb5b13f) — hakuimaku: feat(settings): qualify isolated authorized mutation and recovery
- [78403c86a381](https://github.com/hakuimaku/hakuspace/commit/78403c86a3815f423f572f723ad44e9058d3fe05) — hakuimaku: fix(leftbar): report Classic layout cycling rejection
- [7c93c6470a42](https://github.com/hakuimaku/hakuspace/commit/7c93c6470a42e246afe7fdeb4e03788e0da77b9e) — hakuimaku: test(leftbar): restore the isolated harness after core layout changes
- [9854dc519a07](https://github.com/hakuimaku/hakuspace/commit/9854dc519a075d5fd660055a1527b58c797dd552) — hakuimaku: test(settings): retain the isolated Tray reload fixture
- [7a00638ce62c](https://github.com/hakuimaku/hakuspace/commit/7a00638ce62c7a55e481d5802020ada4ce59f4f5) — hakuimaku: fix(sound): stabilize daemon lifecycle during shell teardown
- [a7465c245c11](https://github.com/hakuimaku/hakuspace/commit/a7465c245c11adb233e02552d9e7e09fa5e15488) — hakuimaku: test(leftbar): align runtime contract with current shell behavior
- [7f48668de8a2](https://github.com/hakuimaku/hakuspace/commit/7f48668de8a28130f21b76cff6b531dba32e7012) — hakuimaku: feat(settings): qualify deployable mutation owner and attestation
- [69d8de17469d](https://github.com/hakuimaku/hakuspace/commit/69d8de17469d63096b51112a16ef6a0182728f5e) — hakuimaku: fix(settings): tighten worker evidence and qualify IPC accounting
- [fb0055814b41](https://github.com/hakuimaku/hakuspace/commit/fb0055814b410237a6d2771ffaedc8c852803a8c) — hakuimaku: feat(hikai): add native agent settings confirmation
- [91f28c2e9e42](https://github.com/hakuimaku/hakuspace/commit/91f28c2e9e4244e5065c5acc3f525092e51a3bca) — Daffa Maulana Satria: feat(hikai): show periodic prompt overlay in topbar autohide mode (#42)
- [238736b4843a](https://github.com/hakuimaku/hakuspace/commit/238736b4843a01dc3eaa4a94a7105bf8c7423329) — hakuimaku: feat: integrate attested Settings providers for Tensey V6 (#43)
- [06b327f48486](https://github.com/hakuimaku/hakuspace/commit/06b327f4848631ac258523fc8c5a341cc1a404c5) — hakuimaku: fix(wallpaper): detect Niri from the current session
- [0baa1bdc0746](https://github.com/hakuimaku/hakuspace/commit/0baa1bdc074603fbd0124eacbe629a0e40fadfc2) — hakuimaku: fix(hikai): append agent messages incrementally and reuse transcript delegates
- [74c0e949795d](https://github.com/hakuimaku/hakuspace/commit/74c0e949795dd74965afa8548a23f3e7bd383f18) — Daffa Maulana Satria: fix(screenshot): guard against overlapping capture sessions (#44)
- [cc83357e7d9d](https://github.com/hakuimaku/hakuspace/commit/cc83357e7d9d452053f9c64226ae4f6b554e0c8e) — hakuimaku: docs(readme): credit Arucaden for all merged contributions
- [8b14912cbc5d](https://github.com/hakuimaku/hakuspace/commit/8b14912cbc5d3c6b8eb7a6c8ee11a21c0e83617b) — hakuimaku: fix(agent): enhance setup card with scrolling logs and dynamic messages
- [1376199a7aa4](https://github.com/hakuimaku/hakuspace/commit/1376199a7aa4dd641533b3344a33e61b59570e3d) — hakuimaku: fix(agent): restore the last selected mode when reopening the panel
- [f7ed9d273fdc](https://github.com/hakuimaku/hakuspace/commit/f7ed9d273fdcbf289b5b1563812f095e5a056797) — hakuimaku: feat(hakumenu): move sidebar controls into the Hub tab
- [fc307d2cefe6](https://github.com/hakuimaku/hakuspace/commit/fc307d2cefe65a4381873618061ae52fb7a48ab3) — hakuimaku: core(record): include source labels, ports, and default state in json
- [df6a946e14d7](https://github.com/hakuimaku/hakuspace/commit/df6a946e14d742da8072f23e2c2bb6bfa10de4a6) — hakuimaku: hikai(record): display human-readable microphone labels and default state
- [9b48bbc76706](https://github.com/hakuimaku/hakuspace/commit/9b48bbc767065fc08e6eb969f078cbb73e1c2f8d) — hakuimaku: feat(session): unify autostart across compositors
- [728fb7cce1ed](https://github.com/hakuimaku/hakuspace/commit/728fb7cce1ede25c81090f58da6f33747efc5d8d) — hakuimaku: hikai: add workarea edge border and shadow for frame and flare surfaces
- [fd8613c6ef6c](https://github.com/hakuimaku/hakuspace/commit/fd8613c6ef6c6f18d96711d3ec28a362d7fd70ba) — hakuimaku: hikai: replace flare MultiEffect shadows with zero-FBO vector strokes
- [64292ac9dc1b](https://github.com/hakuimaku/hakuspace/commit/64292ac9dc1b015e77e9a72c8e7ee1450861724b) — hakuimaku: hikai: reduce idle surface footprint and standardize tooltip policy
- [20e1e66572df](https://github.com/hakuimaku/hakuspace/commit/20e1e66572dfdf95bd0f12d23b545daea411ac4a) — hakuimaku: feat(hyprland): add opt-in floating window mode
- [47ad4b2ab227](https://github.com/hakuimaku/hakuspace/commit/47ad4b2ab227263ba3b0c8786449d271880ee9de) — hakuimaku: hikai(theme): add window titlebar button color tokens
- [519b35c8238f](https://github.com/hakuimaku/hakuspace/commit/519b35c8238fbd621a52486242dea38315b20bc5) — hakuimaku: core(hyprland): refine floating mode titlebar, snap, maximize, and geometry
- [227a845996b3](https://github.com/hakuimaku/hakuspace/commit/227a845996b34147ff57bdc1f43cc09fee49730e) — hakuimaku: hikai(settings): remove routine autosave status messages
- [217d28fe054c](https://github.com/hakuimaku/hakuspace/commit/217d28fe054c097533b8cf7a54fa1eb1d62ac872) — hakuimaku: hikai(dock): expand dockbar full width on maximized windows
- [d62edd60c954](https://github.com/hakuimaku/hakuspace/commit/d62edd60c954ae4d5af1f3d0dd2000d20b2cc495) — hakuimaku: hikai(leftbar): align side flares and modules to bottom inset
- [b10afa4a034b](https://github.com/hakuimaku/hakuspace/commit/b10afa4a034b98d5301a8d3565c8997b32d6048b) — hakuimaku: hikai(navigator): speed up alt-tab focus and activation
- [5df8a2f7dc9e](https://github.com/hakuimaku/hakuspace/commit/5df8a2f7dc9ec10a25b76478ae51618a155117f2) — hakuimaku: hyprland: cache shell backend in window navigator keybind
- [c88bba461820](https://github.com/hakuimaku/hakuspace/commit/c88bba4618206aa9de98b8ceaead81c9c59b9a08) — hakuimaku: core(hyprland): add floating mode policy and titlebar unit tests
- [ac92aef823f1](https://github.com/hakuimaku/hakuspace/commit/ac92aef823f1e54854f447a4b00846f973a2926d) — hakuimaku: hikai(settings): update preference schema version in protocol test
- [716dc4a503c9](https://github.com/hakuimaku/hakuspace/commit/716dc4a503c95ceac2196400ac43b998e54d5c30) — hakuimaku: core(hyprland): keep titlebars on all floating windows and fix minimize button
- [967c9cb6059d](https://github.com/hakuimaku/hakuspace/commit/967c9cb6059d44e9bf0dc9e8b6d210ae5ddfe4e6) — hakuimaku: classic(appbar): add window preview popover, hover-to-peek and nav
- [33d1342424e1](https://github.com/hakuimaku/hakuspace/commit/33d1342424e16b4cf39e07b7d32cb50b40651a23) — hakuimaku: hikai(appbar): add floating window previews, hover-to-peek and nav
- [a96d68624cab](https://github.com/hakuimaku/hakuspace/commit/a96d68624cab66bfd68f81f28adb0e7e0012e08a) — hakuimaku: hikai(windownav): add thumbnails to alt-tab and flush textures
- [12c8a684966e](https://github.com/hakuimaku/hakuspace/commit/12c8a684966e6ece52ff0eb4715d5cdeb125a364) — hakuimaku: core(hyprland): add drag-to-edge snap and restore titlebar on refloat
- [be8402f764d6](https://github.com/hakuimaku/hakuspace/commit/be8402f764d6cf573ae1084c04665f636f4931fe) — hakuimaku: hikai(hakumenu): suppress top-edge trigger during window drags
- [8ea0825688d9](https://github.com/hakuimaku/hakuspace/commit/8ea0825688d91b82ee6ae4d225d34d3221290b3f) — hakuimaku: hikai(navigator): enlarge switcher grid and broaden alt release
- [3e7db6be282d](https://github.com/hakuimaku/hakuspace/commit/3e7db6be282dbe98776b04d303614d189e985198) — hakuimaku: hyprland: add titlebar toggle keybind and alt-release watchdog
- [d55abef8fb71](https://github.com/hakuimaku/hakuspace/commit/d55abef8fb711b181e8e10d59b257b4b3fcb7056) — hakuimaku: README: document hyprland floating mode features and keybinds
- [84ee66c3c9f4](https://github.com/hakuimaku/hakuspace/commit/84ee66c3c9f42e81cd652d909789a3b18d50dfc9) — hakuimaku: core(hyprland): suspend and restore sibling fullscreen on focus
- [c0effb522e53](https://github.com/hakuimaku/hakuspace/commit/c0effb522e53dad4a8f63b098c108a34bcd74cd2) — hakuimaku: hikai(windownav): preserve client fullscreen state on switch
- [f8748eae4151](https://github.com/hakuimaku/hakuspace/commit/f8748eae41511ca8aea246ffdeb59996e14ebf1c) — hakuimaku: hikai(dock): keep autohide dock compact when maximized
- [dd972a78f96d](https://github.com/hakuimaku/hakuspace/commit/dd972a78f96d07aaabb1ed7cd8d97e688d0aa968) — hakuimaku: core(hyprland): expand floating windows when Hyprbar is hidden
- [64a6f71495d7](https://github.com/hakuimaku/hakuspace/commit/64a6f71495d7c52bd008a073d793f86454885a1a) — hakuimaku: core(appearance): add per-mode visual ecosystem toggle
- [aa83b73347c1](https://github.com/hakuimaku/hakuspace/commit/aa83b73347c1868655903a1bffd3ff0adb75d821) — hakuimaku: hikai: make settings and agent layers persistent across overlays
- [2ce018d63a8f](https://github.com/hakuimaku/hakuspace/commit/2ce018d63a8fdd135aa8a8b1c7945ee4459b5a20) — hakuimaku: hikai(settings): add wifi, bluetooth, sound, display and accent controls
- [f2ed2ab6c465](https://github.com/hakuimaku/hakuspace/commit/f2ed2ab6c465f09a6ed478e8f738f19b3e66eba0) — hakuimaku: test(settings): update expected preference schema value in schema backend test
- [cffa9441f5e6](https://github.com/hakuimaku/hakuspace/commit/cffa9441f5e67d6cd031a5c8911e50356d6ff9d9) — hakuimaku: core(appearance): add per-component visual ecosystem and manual theme setters
- [d0eb76cd7586](https://github.com/hakuimaku/hakuspace/commit/d0eb76cd7586ad6cd15d71fab6efd5f917189e25) — hakuimaku: classic(theme): add visual ecosystem component toggles to rofi menu
- [554133826523](https://github.com/hakuimaku/hakuspace/commit/554133826523a60e9a65d898a0717d594abe5b19) — hakuimaku: hikai(settings): add ecosystem and wm tabs, polish controls and dropdown token
- [dd2450dd0da4](https://github.com/hakuimaku/hakuspace/commit/dd2450dd0da4581953e5abd95abfaa05f42aabc3) — hakuimaku: hikai(hakumenu): add performance tab pin button to keep menu open on exit
- [c1249e63110f](https://github.com/hakuimaku/hakuspace/commit/c1249e63110f307162fcacc33e80c6298a4353a9) — hakuimaku: hyprland: enable blur xray and reduce haze passes and size
- [0c8feb3a73ab](https://github.com/hakuimaku/hakuspace/commit/0c8feb3a73ab63f2deec3e766dfde5e64c103e64) — hakuimaku: fix(tests): update expected preference schema value in SettingsProtocolTests
- [40e6473e97c6](https://github.com/hakuimaku/hakuspace/commit/40e6473e97c6bbd9863805e61b1d1d523347121c) — hakuimaku: hikai: scope workarea edge border and shadow to RoundedScreen
- [a98bf09fb4bd](https://github.com/hakuimaku/hakuspace/commit/a98bf09fb4bd549434b3e65d560e40bba764ae7f) — hakuimaku: hikai(notifications): show red notification dot on all status bars
- [e1a818314ea0](https://github.com/hakuimaku/hakuspace/commit/e1a818314ea02bc75058dd7ddace91498b05df7d) — hakuimaku: hikai(settings): add hyprbar color mode option in wm tab
- [703db9c0bbf3](https://github.com/hakuimaku/hakuspace/commit/703db9c0bbf364e38be4510d008b1ead62be2c2d) — hakuimaku: core(theme): cap HLS saturation by seed chroma
- [cf1ecc0b8299](https://github.com/hakuimaku/hakuspace/commit/cf1ecc0b8299271bbe594de0136aefc7ae2a0c44) — hakuimaku: core(hyprland): use neutral ink tokens for hikai titlebar text
- [db9f3cc244ec](https://github.com/hakuimaku/hakuspace/commit/db9f3cc244ec56dcd8be2e94c86dfa33646dd888) — hakuimaku: hikai(theme): update workarea border properties to use color values instead of opacity
- ... and 53 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
