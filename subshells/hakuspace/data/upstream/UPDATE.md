## Upstream update: hakuspace

- [hakuimaku/hakuspace](https://github.com/hakuimaku/hakuspace): [1cc1afbb7ba2 → f9d83e85b229](https://github.com/hakuimaku/hakuspace/compare/1cc1afbb7ba2812cb84eac2f104396769de30f50...f9d83e85b22967e3a1ac9a893d67e1c8852e778e)

**4 things Ryoku does not ship, 30 decisions, 12 places to merge by hand in 9 files.** 300 port files touched, 6 overlaps settled by the bot.

132 new files, most of them in `qml/hakuspace/components` (82), `qml/hakuspace/assets` (33), `qml/hakuspace/services` (16), `qml/hakuspace` (1). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] program `git`, used by qml/hakuspace/services/agent-repo.sh
- [ ] programs `kitty`, `shell_switcher.sh`, used by qml/hakuspace/config/UiCatalog.js
- [ ] program `wl-mirror`, used by qml/hakuspace/components/actionmenu/pages/DisplaySharePage.qml

### What changes for people

- hikai: open keyboard-triggered panels on the focused monitor (#49)
- hikai: derive workarea edge border and shadow from surface luminance
- hikai(wallpaper): launch native renderer from shell root entrypoint
- hikai(hakumenu): speed up and widen underline tab indicator
- hikai(widgets): raise widgets window to top layer while dragging
- core(backend): stop desktop icons synchronously before hikai startup
- hikai(settings): smooth sidebar wheel scroll without eating first click
- hikai(agent): add default llm install option and keep updates repo-only
- core(theme): add slate surface tone across shell and shared backends
- hikai(wm): streamline hyprbar install, update, and delete settings
- core(hyprland): add self-built hyprbar install, update, and clean delete
- hikai(hakumenu): reduce open animation lag and per-frame overhead
- hikai(wm): add hyprbar controls to wm settings and hakumenu theme
- core(hyprland): add hyprbar visibility toggle and plugin removal
- hikai(agent): add clean tensey agent and llm removal in settings
- ... and 142 more. The full list is in `data/upstream/report.json`.

### Decide

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/hakuspace/services/DockApps.qml` lacks activateWindow, activeWindow, canMinimize, captureSource, closeWindow, cycleWindow, iconSource, identity, launchNewInstance, minimizeWindow, restoreWindow, toggleMinimizeWindow, trayIconSource
- [ ] `qml/hakuspace/services/Env.qml` lacks stateDesktopIconsEnabled, stateDesktopWidgetsLayout
- [ ] `qml/hakuspace/services/Recorder.qml` lacks actionBusy, actionError
- [ ] `qml/hakuspace/services/ShellHealth.qml` lacks advisoryDetail, advisoryTitle, hasAdvisory
- [ ] `qml/hakuspace/services/ShellSettingsStore.qml` lacks agentOpenTrigger, barVisibilityMode, clock24h, clockSeconds, conflicts, hakuMenuAnimation, hyprbarColorMode, hyprbarFollowColorMode, roundedScreenEnabled, soundControls, soundEnabled, soundHover, soundPanels, soundSystem, soundVolume, and 5 more in `data/upstream/conflicts.json`
- [ ] `qml/hakuspace/services/SysStats.qml` lacks hasCpu
- [ ] `qml/hakuspace/services/Theme.qml` lacks agentPanelHeightRatio, agentPanelMinHeight, agentPanelMinWidth, agentPanelWidthRatio, agentTriggerHeight, agentTriggerWidthRatio, borderFocus, borderSubtle, borderWidthHairline, compactControlHeight, controlBorderWidth, controlHoverScaleDelta, controlHoverScaleDeltaStrong, controlPressScaleDelta, dangerBg, and 54 more in `data/upstream/conflicts.json`
- [ ] `qml/hakuspace/services/WM/WM.qml` lacks supportsAnimationControl, supportsDynamicDisplay
- [ ] `qml/hakuspace/services/AppState.qml` lacks cavaColorMode, cavaLayerState

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `qml/hakuspace/components/actionmenu/pages/ThemeFontPage.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/components/actionmenu/pages/ThemeFontPage.qml since 1cc1afbb7ba2: 12 lines added, 11 lines removed
- [ ] `qml/hakuspace/components/actionmenu/pages/ThemeFontSizePage.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/components/actionmenu/pages/ThemeFontSizePage.qml since 1cc1afbb7ba2: 8 lines added, 8 lines removed
- [ ] `qml/hakuspace/services/Audio.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/Audio.qml since 1cc1afbb7ba2: 12 lines added, 1 line removed
- [ ] `qml/hakuspace/services/Brightness.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/Brightness.qml since 1cc1afbb7ba2: 12 lines added, 1 line removed
- [ ] `qml/hakuspace/services/Cava.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/Cava.qml since 1cc1afbb7ba2: 2 lines added, 2 lines removed
- [ ] `qml/hakuspace/services/DeviceHubService.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/DeviceHubService.qml since 1cc1afbb7ba2: 6 lines added, 0 lines removed
- [ ] `qml/hakuspace/services/LockState.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/LockState.qml since 1cc1afbb7ba2: 29 lines added, 0 lines removed
- [ ] `qml/hakuspace/services/Notifications.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/Notifications.qml since 1cc1afbb7ba2: 21 lines added, 4 lines removed
- [ ] `qml/hakuspace/services/PowerProfile.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/PowerProfile.qml since 1cc1afbb7ba2: 30 lines added, 4 lines removed
- [ ] `qml/hakuspace/services/TaskManagerService.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/TaskManagerService.qml since 1cc1afbb7ba2: 29 lines added, 5 lines removed
- [ ] `qml/hakuspace/services/UserIdentity.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/UserIdentity.qml since 1cc1afbb7ba2: 1 line added, 1 line removed
- [ ] `qml/hakuspace/services/WallpaperLibrary.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/WallpaperLibrary.qml since 1cc1afbb7ba2: 99 lines added, 9 lines removed
- [ ] `qml/hakuspace/services/WallpaperService.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/WallpaperService.qml since 1cc1afbb7ba2: 24 lines added, 4 lines removed
- [ ] `qml/hakuspace/services/WindowNavigator.qml`: upstream changed the source of Ryoku adapter qml/hakuspace/services/WindowNavigator.qml since 1cc1afbb7ba2: 126 lines added, 16 lines removed
- [ ] `qml/hakuspace/services/qmldir`: upstream changed the source of Ryoku adapter qml/hakuspace/services/qmldir since 1cc1afbb7ba2: 16 lines added, 0 lines removed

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
- [ ] `qml/hakuspace/components/hakumenu/ThemeList.qml`: line 77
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

Line 77:

```diff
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
-        }
-        // Persist mode changes through the shared store and keep the menu open.
-        if (item.stateKind === "colorMode") {
-            ShellSettingsStore.applyColorMode(Theme.isLight ? "dark" : "light")
-            root.launched(false)
-            return
-        }
-        if (item.action === "Change Wallpaper") { wallpaperRequested(); return }
-        if (item.backendSwitch) {
-            var screenName = UiState.hakuMenuScreenName || (Quickshell.screens.length ? Quickshell.screens[0].name : "")
-            root.launched(true)
-            if (screenName) UiState.openActionMenu(screenName, "backend")
-            return
-        }
-
-        actionProcess.running = false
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


<details>
<summary>What upstream changed behind each adapter</summary>

`qml/hakuspace/components/actionmenu/pages/ThemeFontPage.qml` (1cc1afbb7ba2)

```diff
@@ -2,15 +2,17 @@
 import QtQuick.Controls
 import QtQuick.Layouts
 import Quickshell.Io
+import "../../../config/UiCatalog.js" as UiCatalog
 import "../../../services"
 import ".." as ActionMenu
+import "../../ui" as UI
 
 ActionMenu.ActionMenuPage {
     id: root
 
     title: "Change Font"
     subtitle: "Current: " + Theme.fontFamily
-    icon: ""
+    icon: UiCatalog.icons.font
     geometryProfile: "option"
     canGoBack: true
 
@@ -175,13 +177,12 @@
         spacing: Theme.spaceMd
 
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
 
         // Search input
@@ -200,8 +201,8 @@
                 spacing: Theme.actionLayerButtonSpacing
...
```

`qml/hakuspace/components/actionmenu/pages/ThemeFontSizePage.qml` (1cc1afbb7ba2)

```diff
@@ -4,13 +4,14 @@
 import "../../../services"
 import "../../../config/UiCatalog.js" as UiCatalog
 import ".." as ActionMenu
+import "../../ui" as UI
 
 ActionMenu.ActionMenuPage {
     id: root
 
     title: "Change Font Size"
     subtitle: "Current: " + Theme.fontSize + " px"
-    icon: ""
+    icon: UiCatalog.icons.fontSize
     geometryProfile: "option"
     canGoBack: true
 
@@ -110,13 +111,12 @@
         spacing: Theme.actionLayerListSpacing
 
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
 
         Repeater {
@@ -125,7 +125,7 @@
             delegate: ActionMenu.ActionMenuButton {
                 id: sizeBtn
                 Layout.fillWidth: true
-                icon: ""
...
```

`qml/hakuspace/services/Audio.qml` (1cc1afbb7ba2)

```diff
@@ -8,6 +8,9 @@
     property int subscribers: 0
     property int volume: -1
     property bool muted: false
+    readonly property string error: _actionError || _pollError
+    property string _actionError: ""
+    property string _pollError: ""
     property bool refreshPending: false
     property bool pendingFeedback: false
     property var queuedCommands: []
@@ -56,7 +59,11 @@
     }
     property Process poll: Process {
         running: false
-        onExited: {
+        stderr: StdioCollector { id: pollStderr }
+        onExited: code => {
+            const message = code === 0 ? "" : pollStderr.text.trim() || "exit code " + code
+            if (message && message !== root._pollError) console.warn("Audio: volume read failed:", message)
+            root._pollError = message
             if (root.refreshPending) {
                 root.refreshPending = false
                 Qt.callLater(root.refresh)
@@ -73,13 +80,17 @@
                 // Notify the OSD only after polling the resulting sink state.
                 if (root.pendingFeedback && !root.refreshPending) {
                     root.pendingFeedback = false
+                    SoundEffects.play(root.muted ? "osd.mute" : "osd.volume")
                     root.userChanged()
                 }
             }
         }
     }
     property Process action: Process {
+        stderr: StdioCollector { id: actionStderr }
         onExited: exitCode => {
+            root._actionError = exitCode === 0 ? "" : actionStderr.text.trim() || "exit code " + exitCode
+            if (root._actionError) console.warn("Audio: volume change failed:", root._actionError)
             root.actionBusy = false
             if (exitCode === 0) root.hadSuccessfulAction = true
...
```

`qml/hakuspace/services/Brightness.qml` (1cc1afbb7ba2)

```diff
@@ -7,6 +7,9 @@
     // Poll only while visible controls subscribe; actions still refresh immediately.
     property int subscribers: 0
     property int level: -1
+    readonly property string error: _actionError || _pollError
+    property string _actionError: ""
+    property string _pollError: ""
     property bool refreshPending: false
     property bool pendingFeedback: false
     property var queuedCommands: []
@@ -55,7 +58,11 @@
     }
     property Process poll: Process {
         running: false
-        onExited: {
+        stderr: StdioCollector { id: pollStderr }
+        onExited: code => {
+            const message = code === 0 ? "" : pollStderr.text.trim() || "exit code " + code
+            if (message && message !== root._pollError) console.warn("Brightness: backlight read failed:", message)
+            root._pollError = message
             if (root.refreshPending) {
                 root.refreshPending = false
                 Qt.callLater(root.refresh)
@@ -71,13 +78,17 @@
                 root.level = maximum > 0 && !isNaN(value) ? Math.round(value / maximum * 100) : -1
                 if (root.pendingFeedback && !root.refreshPending) {
                     root.pendingFeedback = false
+                    SoundEffects.play("osd.brightness")
                     root.userChanged()
                 }
             }
         }
     }
     property Process action: Process {
+        stderr: StdioCollector { id: actionStderr }
         onExited: exitCode => {
+            root._actionError = exitCode === 0 ? "" : actionStderr.text.trim() || "exit code " + exitCode
+            if (root._actionError) console.warn("Brightness: change failed:", root._actionError)
             root.actionBusy = false
             if (exitCode === 0) root.hadSuccessfulAction = true
...
```

`qml/hakuspace/services/Cava.qml` (1cc1afbb7ba2)

```diff
@@ -30,8 +30,8 @@
         }
     }
 
-    // Run cava while a player is active in either the media center mode (if TopBar Cava is enabled) OR requested by Dashboard.
-    readonly property bool topbarRequested: ShellSettingsStore.showCava && CenterState.baseMode === "media"
+    // Run cava while a player is active in either the TopBar media center mode (if TopBar Cava is enabled) OR requested by Dashboard.
+    readonly property bool topbarRequested: ChromeLayout.topBarMode && ShellSettingsStore.showCava && CenterState.baseMode === "media"
     readonly property bool policyEnabled: available && (ShellSettingsStore.showCava || dashboardRequested)
     readonly property bool shouldRun: Media.playing && Media.title !== "" && available && (topbarRequested || dashboardRequested)
     property bool stoppingForPolicy: false
```

`qml/hakuspace/services/DeviceHubService.qml` (1cc1afbb7ba2)

```diff
@@ -206,6 +206,8 @@
                 root._refreshPending = true
                 return
             }
+            var wasInitialized = root.initialized
+            var prevSinkCount = root.sinks.length
             root.initialized = true
             if (code === 0) {
                 try {
@@ -221,6 +223,10 @@
                     if (sinksJson !== root._lastSinksJson) {
                         root._lastSinksJson = sinksJson
                         root.sinks = nextSinks
+                        if (wasInitialized) {
+                            if (nextSinks.length > prevSinkCount) SoundEffects.play("device.connect")
+                            else if (nextSinks.length < prevSinkCount) SoundEffects.play("device.disconnect")
+                        }
                     }
                     if (sourcesJson !== root._lastSourcesJson) {
                         root._lastSourcesJson = sourcesJson
```

`qml/hakuspace/services/LockState.qml` (1cc1afbb7ba2)

```diff
@@ -20,7 +20,9 @@
     property int failureCount: 0
     property int clearGeneration: 0
     property int unlockDelayMs: root.reducedMotion ? 180 : 850
+    property int unlockSoundDelayMs: root.reducedMotion ? 0 : 280
     property bool reducedMotion: Quickshell.env("HAKUSPACE_REDUCED_MOTION") === "1"
+    property int _unlockSoundSessionId: 0
 
     // Transient secret held only until PamContext requests its conversation response.
     property string _pendingPassword: ""
@@ -66,6 +68,7 @@
         }
 
         unlockTimer.stop()
+        unlockSoundTimer.stop()
         pamWatchdog.stop()
         if (pam.active) pam.abort()
         root._wipeSecret()
@@ -79,6 +82,7 @@
         root.clearGeneration += 1
         root.clearInputRequested()
         root.refocusInputRequested()
+        SoundEffects.play("lock.engage")
         return "ok"
     }
 
@@ -115,6 +119,7 @@
             root.statusMessage = "AUTH ERROR"
             root.failureCount += 1
             root._clearAndRefocus()
+            SoundEffects.play("lock.error")
             return false
         }
         return true
@@ -164,6 +169,13 @@
                 root.successSinceMs = Date.now()
                 root.authState = "Success"
                 root.statusMessage = "UNLOCKING"
+                root._unlockSoundSessionId = root.lockSessionId
+                if (root.unlockSoundDelayMs > 0) {
...
```

`qml/hakuspace/services/Notifications.qml` (1cc1afbb7ba2)

```diff
@@ -16,6 +16,7 @@
     }).length
     property var _handles: ({})
     property var _deadlines: ({})
+    property var _popupDeadlines: ({})
     property var _bellItems: ({})
     property int _nextKey: 1
     property var _memory: null
@@ -56,6 +57,8 @@
 
     // Hide one popup or all popups while preserving their history entries.
     function hidePopups(key) {
+        if (key === undefined) _popupDeadlines = ({})
+        else delete _popupDeadlines[key]
         records = records.map(function(record) {
             return record.popupEligible && (key === undefined || record.key === key)
                 ? Object.assign({}, record, { popupEligible: false }) : record
@@ -186,10 +189,11 @@
         // This installed Quickshell 0.3.1 exposes the D-Bus timeout in ms.
         var timeoutMs = notification.expireTimeout
         if (timeoutMs < 0)
-            timeoutMs = notification.urgency === NotificationUrgency.Critical ? 10000 : 5000
+            timeoutMs = notification.urgency === NotificationUrgency.Critical ? 10000 : Math.max(5000, ShellSettingsStore.notificationTimeoutSeconds * 1000)
+        _popupDeadlines[key] = Date.now() + ShellSettingsStore.notificationTimeoutSeconds * 1000
         if (timeoutMs === 0) delete _deadlines[key]
         else _deadlines[key] = Date.now() + timeoutMs
-        expiryTimer.running = Object.keys(_deadlines).length > 0
+        expiryTimer.running = Object.keys(_deadlines).length > 0 || Object.keys(_popupDeadlines).length > 0
     }
 
     // Closes a notification, cleans up handles/deadlines, and updates status.
@@ -197,7 +201,8 @@
         if (_handles[key] !== notification) return
         delete _handles[key]
         delete _deadlines[key]
-        expiryTimer.running = Object.keys(_deadlines).length > 0
+        delete _popupDeadlines[key]
+        expiryTimer.running = Object.keys(_deadlines).length > 0 || Object.keys(_popupDeadlines).length > 0
         var index = indexOfKey(key)
         if (index < 0) return
...
```

The other adapter changes are in `data/upstream/report.json`.

</details>

### Warnings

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
<summary>132 new files</summary>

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
- ... and 72 more. The full list is in `data/upstream/report.json`.

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- src/home/.config/hypr/config/keybinding.lua: 74 added or changed, 0 removed or changed
- src/home/.config/mango/bind.conf: 77 added or changed, 0 removed or changed
- src/home/.config/niri/keybinds.kdl: 92 added or changed, 0 removed or changed
- src/home/.config/quickshell/hakuspace/components/NavigationPanel.qml: 1 added or changed, 1 removed or changed
- src/home/.config/quickshell/hakuspace/ipc/MediaIpc.qml: 1 added or changed, 0 removed or changed
- src/home/.config/quickshell/hakuspace/ipc/NavigationIpc.qml: 1 added or changed, 0 removed or changed
- src/home/.config/quickshell/hakuspace/ipc/UtilityIpc.qml: 1 added or changed, 0 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 169 upstream commits</summary>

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
- ... and 119 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
