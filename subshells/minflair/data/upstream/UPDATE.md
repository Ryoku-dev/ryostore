## Upstream update: minflair

- [t4lentles5/minflair](https://github.com/t4lentles5/minflair): [ac28d2657c29 → d840560cf774](https://github.com/t4lentles5/minflair/compare/ac28d2657c29c64c06b1b5d1c4d9945cb8196b97...d840560cf774e43834989564a4ea1aa99f594c7e)

**2 things Ryoku does not ship, 20 decisions, 47 places to merge by hand in 19 files.** 224 port files touched, 4 overlaps settled by the bot.

72 new files, most of them in `qml/Core/Components` (18), `qml/assets` (17), `qml/Modules/Bar` (9), `qml/Modules/Settings` (9), `qml/Modules/ScreenCapture` (4), `qml/Core/Services` (3). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] program `blueman-manager`, used by qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BluetoothList.qml
- [ ] program `nm-connection-editor`, used by qml/Modules/ControlCenter/Widgets/QuickSettings/Components/WifiList.qml

### What changes for people

- update image assets and enhance README with new style previews
- enhance screenshot handling to manage pending photos and improve widget loading logic
- update roomForMeters property logic to remove dependency on RecorderService
- update changelog for version 2.6.0 release and enhance README with new features
- enhance bar and dashboard components for improved media handling and stability during transitions
- update font handling in PersonalizationSettings and enhance ProfileSettings integration
- enhance ActiveApp component to display shell title and adjust maximum width logic
- update workspace background color logic and adjust capacity calculation
- implement dynamic bar style switching and enhance transition animations
- add Edge bar style and share drawer behavior across Quickshell modules
- improve active widget management by restoring previous widget state in AppState
- enhance profile components with improved frame handling and layout adjustments
- ... and 71 more. The full list is in `data/upstream/report.json`.
- Plus 11 fixes, such as: refresh cached applications when opening the menu

### Decide

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target deploymentNotice in qml/Core/Windows/DeploymentNotice.qml

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/Core/Services/DisplayProfileService.qml` lacks appliedNiriProfile, applyNiriProfile, niriProfileError
- [ ] `qml/Core/Services/RecorderService.qml` lacks busy, counting, niriState, pending
- [ ] `qml/Core/Services/SettingsService.qml` lacks avatarCrop, bannerCrop, barEdgeMode, barShowApp, barShowMeters, customProfileImages, dashboardAvatar, dashboardBanner, launcherFrequentApps, launcherLaunchCounts, profileBio, profileBioSource, profileName, profileNameSource, temperatureUnit, and 4 more in `data/upstream/conflicts.json`
- [ ] `qml/Core/Theme.qml` lacks bgHover, bgPressed, bgSelected
- [ ] `qml/Core/Services/AudioService.qml` lacks hasOutput, inputs, outputMuted, outputVolume, outputs, selectDevice, setOutputMuted, setOutputVolume, sink, streams
- [ ] `qml/Core/Services/CavaService.qml` lacks consumerCount
- [ ] `qml/Core/Services/ClipboardService.qml` lacks historyCount, requestImage
- [ ] `qml/Core/Services/HyprlandService.qml` lacks directionalEffects, wallpaperDirections, wallpaperEasings, wallpaperEffects, wpTransitionDirection, wpTransitionEasing
- [ ] `qml/Core/Services/MprisService.qml` lacks hasTrack, playerOptions, positionInterval, setDefaultPlayer, trackArtist, trackTitle
- [ ] `qml/Core/Services/SystemInfoService.qml` lacks clockDate, clockPeriod, clockTime, longDate, performanceInterval, today
- [ ] `qml/Core/Services/SystemStats.qml` lacks memTotalGib, selectedDiskMount, selectedGpuPci
- [ ] `qml/Core/Services/WallpaperManager.qml` lacks cropFor, displayPath, failed, presented, previewUrl, requestWallpaper, saveCrop, transitionDuration

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/Modules/Settings/WallpaperSettings/Components/WallpaperCropPreview.qml`

**A type these files use was removed or moved**

- [ ] `qml/Modules/Settings/WallpaperSettings/Components/WallpaperCropPreview.qml`: uses WallpaperCropPositionBar, which upstream removed

**Not allowed by the store's checks**

- [ ] `qml/Core/Services/CompositorService.qml`: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE)
- [ ] `qml/Core/Services/Compositors/HyprlandBackend.qml`, `qml/Core/Services/Compositors/HyprlandPanelFocusGrab.qml`, `qml/Modules/Wallpaper/WallpaperWindow.qml`: calls hyprland directly (import Quickshell.Hyprland)
- [ ] `qml/Core/Services/Compositors/NiriBackend.qml`: calls niri directly (niri msg)

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve minflair <file>`; it takes the paths of the decisions too.

- [ ] `qml/Core/Windows/WidgetLoader.qml`: line 15
- [ ] `qml/Modules/Bar/BarOverlayWindow.qml`: line 33, 88, 132, 176
- [ ] `qml/Modules/Bar/Components/Workspaces.qml`: 5 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/Modules/Bar/Styles/Convex/ConvexDesktop.qml`: line 28, 35, 70, 76, 99, 185, 204
- [ ] `qml/Modules/KeybindsCheatSheet/KeybindsCheatSheet.qml`: line 282, 284
- [ ] `qml/Modules/Launcher/LauncherContent.qml`: line 239, 263, 266, 278, 301, 360, 378
- [ ] `qml/Modules/ScreenCapture/ScreenCaptureContent.qml`: line 12, 73
- [ ] `qml/Modules/Settings/EffectsSettings/EffectsSettings.qml`: line 43
- [ ] `qml/Modules/Settings/InputAndClipboardSettings/InputAndClipboardSettings.qml`: line 87, 101
- [ ] `qml/Modules/Clipboard/Components/ClipboardItemDelegate.qml`: line 152
- [ ] `qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BluetoothList.qml`: 3 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/Modules/ControlCenter/Widgets/QuickSettings/Components/WifiList.qml`: 2 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/Modules/Dashboard/UpdatesCard.qml`: line 91
- [ ] `qml/Modules/KeybindsCheatSheet/Components/KeybindsHeader.qml`: line 12
- [ ] `qml/Modules/KeybindsCheatSheet/Components/KeybindsSidebar.qml`: line 10
- [ ] `qml/Modules/Launcher/Components/LauncherCommands.qml`: line 3
- [ ] `qml/Modules/LockScreen/Components/ClockGroup.qml`: line 54
- [ ] `qml/Modules/Settings/PersonalizationSettings/PersonalizationSettings.qml`: line 85, 102
- [ ] `qml/Modules/WallpaperSelector/WallpaperSelectorContent.qml`: line 285, 320, 352

<details>
<summary>What upstream changed at each place</summary>

`qml/Core/Windows/WidgetLoader.qml`

Line 15:

```diff
-    readonly property bool isBarOverlayHandled: AppState.isBarOverlayWidget(widgetId)
-    readonly property bool isIslandHandled: !DisplayProfileService.gameModeActive && SettingsService.barIslandMode && isBarOverlayHandled
-    readonly property bool isConvexHandled: !DisplayProfileService.gameModeActive && SettingsService.barConvexMode && isBarOverlayHandled
-    readonly property bool isGamingHandled: DisplayProfileService.gameModeActive && isBarOverlayHandled
-    readonly property bool shouldLoadWindow: enabled && !isIslandHandled && !isConvexHandled && !isGamingHandled
+    readonly property bool shouldLoadWindow: enabled && !AppState.isBarOverlayWidget(widgetId)
```

`qml/Modules/Bar/BarOverlayWindow.qml`

Line 33:

```diff
-    function triggerStyleSwitch() {
-        if (!root.isShellReady || !SettingsService.settingsLoaded) {
-            root.activeBarStyle = SettingsService.barStyle;
-            return ;
-        }
-        let newStyle = SettingsService.barStyle;
-        let oldStyle = root.activeBarStyle;
-        if (oldStyle === newStyle) {
-            let isConvexMode = newStyle === "convex";
-            if (!isConvexMode && barStrip.opacity < 0.05) {
-                barExitOnlyAnim.stop();
-                barStyleSwitchAnim.stop();
-                barEntranceAnim.stop();
-                barStrip.opacity = 1;
-                barTranslate.y = 0;
-                barStrip.scale = 1;
-            }
-            return ;
-        }
-        let wasConvex = oldStyle === "convex";
-        let isConvex = newStyle === "convex";
-        if (isConvex) {
-            barStyleSwitchAnim.stop();
-            barEntranceAnim.stop();
-            barExitOnlyAnim.stop();
-            barStrip.opacity = 1;
-            barTranslate.y = 0;
-            barStrip.scale = 1;
-            root.activeBarStyle = newStyle;
-        } else if (wasConvex) {
-            barExitOnlyAnim.stop();
-            barStyleSwitchAnim.stop();
-            barEntranceAnim.stop();
-            root.activeBarStyle = newStyle;
-            root.currentBarMarginTop = Qt.binding(() => {
-                return root.barSurface.barMarginTop;
-            });
-            root.currentBarMarginSide = Qt.binding(() => {
-                return root.barSurface.barMarginSide;
-            });
...
```

Line 88:

```diff
-    WlrLayershell.keyboardFocus: needsFocus ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
-    color: "transparent"
-    focusable: needsFocus
-    Component.onCompleted: {
-        activeBarStyle = SettingsService.barStyle;
-    }
-    onVisibleChanged: {
-        if (visible) {
-            let isConvexMode = SettingsService.barStyle === "convex";
-            if (!isConvexMode) {
-                root.activeBarStyle = SettingsService.barStyle;
-                root.currentBarMarginTop = Qt.binding(() => {
-                    return root.barSurface.barMarginTop;
-                });
-                root.currentBarMarginSide = Qt.binding(() => {
-                    return root.barSurface.barMarginSide;
-                });
-                root.currentBarHeight = Qt.binding(() => {
-                    return root.barSurface.barHeight;
-                });
-                barExitOnlyAnim.stop();
-                barStyleSwitchAnim.stop();
-                barEntranceAnim.stop();
-                barStrip.opacity = 1;
-                barTranslate.y = 0;
-                barStrip.scale = 1;
-            }
-        }
-    }
+    WlrLayershell.keyboardFocus: {
+        if (!needsFocus)
+            return WlrKeyboardFocus.None;
```

Line 132:

```diff
         command: ["sh", "-c", "pidof slurp"]
-        onExited: {
+        onExited: (exitCode) => {
             if (exitCode !== 0) {
 
-    HyprlandFocusGrab {
-        id: surfaceFocusGrab
-
-        active: root.focusable
-        windows: [root]
+    PanelFocusGrab {
+        panel: root
+        needsFocus: root.needsFocus
```

Line 176:

```diff
-        layer.effect: MultiEffect {
-            shadowEnabled: true
-            shadowColor: Theme.shadow
-            blurMax: HyprlandService.hyprShadowRange * 2
-            shadowBlur: 1
-            shadowVerticalOffset: 0
-            shadowHorizontalOffset: 0
-        }
+    }
```

`qml/Modules/Bar/Components/Workspaces.qml`

```diff
-    property int dotSpacing: compact ? 5 : 6
-    readonly property int dotHeight: compact ? 6 : 8
-    readonly property int activePillWidth: compact ? 18 : 24
-    readonly property int activeWsId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
-    readonly property int maxOccupiedWsId: {
-        let maxId = 1;
-        if (Hyprland.workspaces && Hyprland.workspaces.values) {
-            const list = Hyprland.workspaces.values;
-            for (let i = 0; i < list.length; i++) {
-                const ws = list[i];
-                if (!ws || ws.id <= 0)
-                    continue;
+    property int dotSpacing: Constants.size2Xs
+    readonly property bool circles: !DisplayProfileService.gameModeActive && SettingsService.workspaceStyle !== "dots"
+    readonly property bool useKanji: circles && SettingsService.workspaceStyle === "kanji" && !!SettingsService.workspaceKanjiFont
+    readonly property int dotHeight: circles ? Constants.barIndicatorHeight : Constants.sizeXs - Constants.size3Xs
+    readonly property int activePillWidth: compact ? Constants.sizeLg + Constants.size3Xs : Constants.size2Xl
+    readonly property bool usesNumberedWorkspaces: CompositorService.isHyprland
+    readonly property string outputName: QsWindow.window?.screen?.name ?? ""
+    readonly property var workspaces: CompositorService.workspacesForOutput(outputName)
+    readonly property var activeWsId: CompositorService.activeWorkspaceForOutput(outputName)
+    readonly property int maxOccupiedWsId: workspaces.reduce((maxId, workspace) => {
+        return workspace.hasWindows ? Math.max(maxId, workspace.position) : maxId;
+    }, 1)
+    property real availableWidth: Infinity
+    readonly property int capacity: Math.max(1, Math.floor((availableWidth - 2 * horizontalPadding + dotSpacing - (circles ? 0 : activePillWidth - dotHeight)) / (dotHeight + dotSpacing)))
+    readonly property int currentIndex: usesNumberedWorkspaces ? activeWsId - 1 : workspaces.findIndex(ws => ws.id === activeWsId)
+    readonly property int firstIndex: Math.max(0, Math.min(slotCount - capacity, currentIndex - Math.floor(capacity / 2)))
+    readonly property int slotCount: usesNumberedWorkspaces ? visibleWorkspaceCount : workspaces.length
+    readonly property int visibleWorkspaceCount: Math.min(SettingsService.numberOfWorkspaces, Math.max(Math.max(activeWsId, maxOccupiedWsId) + 1, 5))
 
-                let hasWins = false;
-                if (ws.toplevels && ws.toplevels.values && ws.toplevels.values.length > 0)
-                    hasWins = true;
-
-                if (!hasWins && Hyprland.toplevels && Hyprland.toplevels.values)
-                    hasWins = Hyprland.toplevels.values.some((top) => {
-                    return top && top.workspace && top.workspace.id === ws.id;
-                });
-
...
```

```diff
-        const currentId = Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1;
-        const targetId = wheel.angleDelta.y > 0 ? (currentId - 1) : (currentId + 1);
-        if (targetId >= 1 && targetId <= 10)
-            Hyprland.dispatch('hl.dsp.focus({workspace=' + targetId + '})');
+        if (activeWsId === null || wheel.angleDelta.y === 0)
+            return;
 
+        const direction = wheel.angleDelta.y > 0 ? -1 : 1;
+        if (usesNumberedWorkspaces) {
+            const targetId = activeWsId + direction;
+            if (targetId >= 1 && targetId <= SettingsService.numberOfWorkspaces)
+                CompositorService.focusWorkspace(targetId);
+        } else {
+            const activeIndex = workspaces.findIndex(workspace => workspace.id === activeWsId);
+            const target = workspaces[activeIndex + direction];
+            if (activeIndex >= 0 && target)
+                CompositorService.focusWorkspace(target.id);
+        }
```

```diff
-                readonly property int wsId: index + 1
-                readonly property bool isVisibleSlot: wsId <= root.visibleWorkspaceCount
-                readonly property var workspace: Hyprland.workspaces.values.find((ws) => {
-                    return ws.id === wsId;
-                })
+                readonly property int position: index + 1
+                readonly property var workspace: root.usesNumberedWorkspaces
+                    ? root.workspaces.find(entry => entry.position === index + 1)
+                    : root.workspaces[index]
+                readonly property var wsId: root.usesNumberedWorkspaces ? index + 1 : workspace?.id
+                readonly property bool isVisibleSlot: index >= root.firstIndex && index < Math.min(root.slotCount, root.firstIndex + root.capacity)
```

```diff
-                readonly property bool hasActualWindows: {
-                    if (workspace && workspace.toplevels && workspace.toplevels.values) {
-                        if (workspace.toplevels.values.length > 0)
-                            return true;
-
-                    }
-                    if (Hyprland.toplevels && Hyprland.toplevels.values)
-                        return Hyprland.toplevels.values.some((top) => {
-                        return top && top.workspace && top.workspace.id === wsId;
-                    });
-
-                    return false;
-                }
-                readonly property bool hasWindows: hasActualWindows
+                readonly property bool hasWindows: workspace?.hasWindows ?? false
+                readonly property color ink: isActive ? Theme.accent : hasWindows || isHovered ? Theme.fg : Theme.muted
```

```diff
-                    onClicked: Hyprland.dispatch('hl.dsp.focus({workspace=' + wsSlot.wsId + '})')
+                    onClicked: CompositorService.focusWorkspace(wsSlot.wsId)
```

The other places are in `data/upstream/conflicts.json`.

</details>

### Warnings

- Upstream changed the source of Ryoku adapter qml/Core/Services/AudioService.qml: config/quickshell/Core/Services/AudioService.qml (Ryoku adapter: microphone state from Ryoku.Audio and the OSD feed.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/CavaService.qml: config/quickshell/Core/Services/CavaService.qml (Ryoku adapter: spectrum from Ryoku&#x27;s shared AudioBars demand instead of its own cava process.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/ClipboardService.qml: config/quickshell/Core/Services/ClipboardService.qml (Ryoku adapter: history from Ryoku.Clipboard instead of cliphist processes.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/DisplayProfileService.qml: config/quickshell/Core/Services/DisplayProfileService.qml (Ryoku adapter: night light, keep-awake and game mode through Ryoku&#x27;s Nightlight and Flags.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/GithubService.qml: config/quickshell/Core/Services/GithubService.qml (Ryoku adapter: XMLHttpRequest to the same GitHub endpoints on demand, replacing python fetchers.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/HyprlandService.qml: config/quickshell/Core/Services/HyprlandService.qml (Ryoku adapter: compositor state through the Wm facade; compositor configuration is Hub&#x27;s, look switches stay minflair&#x27;s.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/MprisService.qml: config/quickshell/Core/Services/MprisService.qml (Ryoku adapter: players from Ryoku.Media; launching through AppLaunch, no player-probing script.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/NotificationService.qml: config/quickshell/Core/Services/NotificationService.qml (Ryoku adapter: follows Ryoku&#x27;s notification server (Ryoku.Notifs) instead of running a second NotificationServer.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/RecorderService.qml: config/quickshell/Core/Services/RecorderService.qml (Ryoku adapter: recording state and control through Ryoku.Recorder.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/SettingsService.qml: config/quickshell/Core/Services/SettingsService.qml (Ryoku adapter: preferences in ~/.config/ryoku/subshells/minflair/settings.json (Hub&#x27;s Subshell settings), legacy file migrated without touching it; fonts, cursor, layouts and scale read from Ryoku.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/SystemInfoService.qml: config/quickshell/Core/Services/SystemInfoService.qml (Ryoku adapter: battery from Ryoku.Battery, profile from Ryoku.PowerProfiles.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/SystemStats.qml: config/quickshell/Core/Services/SystemStats.qml (Ryoku adapter: readings from Ryoku.Sysinfo and StatsFeed, claimed only while shown.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/UpdateService.qml: config/quickshell/Core/Services/UpdateService.qml (Ryoku adapter: update counts from the daemon&#x27;s updates topic; updating runs from Hub.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/WallpaperManager.qml: config/quickshell/Core/Services/WallpaperManager.qml (Ryoku adapter: current wallpaper from Ryoku.Session; applying through Ryogami.)
- Upstream changed the source of Ryoku adapter qml/Core/Theme.qml: config/quickshell/Core/Theme.qml (Ryoku adapter: colours read live from Ryoku&#x27;s palette bridge onto minflair&#x27;s slot names; upstream&#x27;s wallpaper theme pipeline is replaced by Settings &gt; Appearance &gt; Style.)
- Upstream changed the source of Ryoku adapter qml/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml: config/quickshell/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml (Ryoku adapter: upstream&#x27;s floating overlay style from fb80e9a, removed upstream in 0529875 while OverlayWindow still selects it; the parts Ryoku offers beside another bar open in it.)
- Upstream changed the source of Ryoku adapter qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BatteryLimitControl.qml: config/quickshell/Modules/ControlCenter/Widgets/QuickSettings/Components/BatteryLimitControl.qml (Ryoku adapter: the charge limit is a privileged Hub &gt; Power setting with no readable topic; the tile opens it.)
- Upstream changed the source of Ryoku adapter qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BluetoothControl.qml: config/quickshell/Modules/ControlCenter/Widgets/QuickSettings/Components/BluetoothControl.qml (Ryoku adapter: adapter and devices from Ryoku&#x27;s Bluetooth services instead of bluetoothctl scripts.)
- Upstream changed the source of Ryoku adapter qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BrightnessSlider.qml: config/quickshell/Modules/ControlCenter/Widgets/QuickSettings/Components/BrightnessSlider.qml (Ryoku adapter: backlight from Ryoku.Devices and the daemon&#x27;s backlight.set.)
- Upstream changed the source of Ryoku adapter qml/Modules/ControlCenter/Widgets/QuickSettings/Components/WifiControl.qml: config/quickshell/Modules/ControlCenter/Widgets/QuickSettings/Components/WifiControl.qml (Ryoku adapter: Wi-Fi state and actions from Ryoku.Network instead of nmcli scripts.)
- Derive on upstream head: config/quickshell/Modules/Wallpaper: folder is neither a mapped component nor ignored
- 1 keybinding ledger finding(s) still need a decision; see data/KEYBINDINGS.md

<details>
<summary>4 overlaps settled by the bot</summary>

**both sides&#x27; import changes are in**

- qml/Modules/Bar/BarOverlayWindow.qml:3
- qml/Modules/Bar/Styles/Convex/ConvexDesktop.qml:3
- qml/Modules/Launcher/LauncherContent.qml:6

**both sides changed different words**

- qml/Modules/Settings/PersonalizationSettings/PersonalizationSettings.qml:15


</details>

<details>
<summary>72 new files</summary>

- qml/Core/Components/AppSearchBar.qml
- qml/Core/Components/AudioVolumeSlider.qml
- qml/Core/Components/ConvexShadow.qml
- qml/Core/Components/EventRefresh.qml
- qml/Core/Components/FallbackImage.qml
- qml/Core/Components/ImageCropEditor.qml
- qml/Core/Components/ImageCropFrame.qml
- qml/Core/Components/LoopingVideo.qml
- qml/Core/Components/PositionedImage.qml
- qml/Core/Components/ProfileAvatar.qml
- qml/Core/Components/ProfileBanner.qml
- qml/Core/Components/ProfileCard.qml
- qml/Core/Components/ProfileEditBadge.qml
- qml/Core/Components/ProfileMedia.qml
- qml/Core/Components/ProgressRing.qml
- qml/Core/Components/SliderTrack.qml
- qml/Core/Components/ThemedSegmented.qml
- qml/Core/Components/WallpaperStill.qml
- qml/Core/Services/CavaConsumer.qml
- qml/Core/Services/ProfileService.qml
- qml/Core/Services/WallpaperPoster.qml
- qml/Modules/Bar/Components/ActiveApp.qml
- qml/Modules/Bar/Components/AnimatedBarItem.qml
- qml/Modules/Bar/Components/BarMeters.qml
- qml/Modules/Bar/Components/TrayCapsule.qml
- qml/Modules/Bar/Styles/Convex/SidebarBlurRegion.qml
- qml/Modules/Bar/Styles/Edge/EdgeBar.qml
- qml/Modules/Bar/Styles/Edge/EdgeBarRegion.qml
- qml/Modules/Bar/Styles/Edge/EdgeFeedback.qml
- qml/Modules/Bar/Styles/Island/IslandPanelHost.qml
- qml/Modules/Clipboard/Components/ClipboardImage.qml
- qml/Modules/ControlCenter/Widgets/QuickSettings/Components/ConnectionList.qml
- qml/Modules/ControlCenter/Widgets/QuickSettings/Components/SliderCard.qml
- qml/Modules/Dashboard/DashboardHeader.qml
- qml/Modules/Dashboard/DashboardWeather.qml
- qml/Modules/Dashboard/SystemUsageSummary.qml
- qml/Modules/LockScreen/Components/LockContent.qml
- qml/Modules/LockScreen/Components/LockControls.qml
- qml/Modules/Music/Components/MusicPlayerPicker.qml
- qml/Modules/Notifications/Components/NotificationContentRow.qml
- qml/Modules/ScreenCapture/Components/CaptureController.qml
- qml/Modules/ScreenCapture/Components/CaptureCountdown.qml
- qml/Modules/ScreenCapture/Components/CaptureToolbar.qml
- qml/Modules/ScreenCapture/Components/RecordingControls.qml
- qml/Modules/Settings/AudioSettings/AudioSettings.qml
- qml/Modules/Settings/AudioSettings/Components/AudioDeviceSection.qml
- qml/Modules/Settings/AudioSettings/Components/AudioMixer.qml
- qml/Modules/Settings/AudioSettings/Components/AudioStreamDelegate.qml
- qml/Modules/Settings/IntegrationsSettings/WeatherSettings.qml
- qml/Modules/Settings/ProfileSettings/ProfileField.qml
- qml/Modules/Settings/ProfileSettings/ProfileImageSetting.qml
- qml/Modules/Settings/ProfileSettings/ProfileSettings.qml
- qml/Modules/Settings/WallpaperSettings/Components/NativeWallpaperPreview.qml
- qml/Modules/Wallpaper/Components/WallpaperSurface.qml
- qml/Modules/Wallpaper/WallpaperRenderer.qml
- qml/assets/arrow-up-right.svg
- qml/assets/battery.svg
- qml/assets/bell-check.svg
- qml/assets/calculator.svg
- qml/assets/cloud-fog.svg
- ... and 12 more. The full list is in `data/upstream/report.json`.

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- config/hypr/keybinds.lua: 88 added or changed, 0 removed or changed
- config/quickshell/Core/Services/RecorderService.qml: 1 added or changed, 0 removed or changed
- config/quickshell/Core/Windows/AppWindow.qml: 3 added or changed, 0 removed or changed
- config/quickshell/Modules/KeybindsCheatSheet/KeybindsCheatSheet.qml: 0 added or changed, 1 removed or changed
- config/quickshell/shell.qml: 1 added or changed, 0 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 113 upstream commits</summary>

- [f8171704e8ff](https://github.com/t4lentles5/minflair/commit/f8171704e8ffe6ad92503278ebcd0d272f707fee) — Omar Obregon: fix(shell): reorder IpcHandler target and adjust GamingBar visibility
- [e59fe1b6797e](https://github.com/t4lentles5/minflair/commit/e59fe1b6797e613c5c58bde2f7fc65d24d2fcc5f) — Omar Obregon: fix(quote): refactor cycleQuote function and update text display properties
- [92dd14dacbe2](https://github.com/t4lentles5/minflair/commit/92dd14dacbe227e403a1f17926ce6a2af230c726) — Omar Obregon: fix(clipboard): adjust item height and enhance URL handling in ClipboardItemDelegate
- [f6dd10598307](https://github.com/t4lentles5/minflair/commit/f6dd1059830745ed964315d5527b9d6149d2bfb0) — Omar Obregon: fix(calendar): enhance visibility logic and improve month navigation in CalendarWidget
- [4a17606e62ce](https://github.com/t4lentles5/minflair/commit/4a17606e62cec7ee4ae3d32fc103f0ac4fa4cbd5) — Omar Obregon: feat: Enhance Bluetooth and WiFi components with connection status handling and improved device details
- [d1cdf80282db](https://github.com/t4lentles5/minflair/commit/d1cdf80282db9eacd8f2e6bd7ab2e23ce55b6ac5) — Omar Obregon: feat(audio): implement audio settings module with device management and volume control
- [e1fb97883c3f](https://github.com/t4lentles5/minflair/commit/e1fb97883c3fc17391e7e0926c21a918fc4df18b) — Omar Obregon: refactor(WallpaperSelector): update properties and improve layout for better responsiveness
- [d1974dd87410](https://github.com/t4lentles5/minflair/commit/d1974dd8741028159e59802a1e625106eac5fc5b) — Omar Obregon: feat: Add DashboardHeader and DashboardWeather components
- [0fff466750fb](https://github.com/t4lentles5/minflair/commit/0fff466750fb86f4367921d503a2284f494d90b6) — Omar Obregon: feat(WallpaperSelector): enhance card selection logic and improve visual index handling
- [3bea50e17e67](https://github.com/t4lentles5/minflair/commit/3bea50e17e6758ee530d2fdbae44fb11738413b7) — Omar Obregon: Refactor UI components and improve performance settings
- [1a137e61471e](https://github.com/t4lentles5/minflair/commit/1a137e61471e8fd6e8670311eaa6ab53f31b89e7) — Omar Obregon: feat(AudioService): add support for Bluetooth audio outputs and update handling logic
- [6b3dcce796f1](https://github.com/t4lentles5/minflair/commit/6b3dcce796f153e282ea99a1d97f266fc0c37a0a) — Omar Obregon: Refactor System Usage Module and Remove Unused Components
- [f75efbc832c5](https://github.com/t4lentles5/minflair/commit/f75efbc832c5d215f82374a6ea2a126cd717ec98) — Omar Obregon: feat: enhance wallpaper preview functionality and add movie icon
- [5f4b667f6755](https://github.com/t4lentles5/minflair/commit/5f4b667f6755645d7fa64100395020c876af95be) — Omar Obregon: feat: add new SVG icons for quickshell assets
- [fa3f155a7696](https://github.com/t4lentles5/minflair/commit/fa3f155a769678b9507abb8a0ba2ed965c377ace) — Omar Obregon: feat(NotificationCenter): update layout and styling for improved notification display
- [55f07907a29f](https://github.com/t4lentles5/minflair/commit/55f07907a29fce8d485bdd5b06cb32ee519020ab) — Omar Obregon: feat: enhance UI components with new properties and gradient effects
- [8f11afb766eb](https://github.com/t4lentles5/minflair/commit/8f11afb766eb4c9c9d4f6434967e9830faf58e35) — Omar Obregon: feat: refactor music components for improved functionality and UI enhancements
- [13a8048610f0](https://github.com/t4lentles5/minflair/commit/13a8048610f07e00cb50e3d41c60e9da73e5afab) — Omar Obregon: feat: enhance launcher components with improved properties and search functionality
- [3185d1e1f96a](https://github.com/t4lentles5/minflair/commit/3185d1e1f96a16024e670f01af8a6525ec4c7bf7) — Omar Obregon: feat(Dashboard): update layout and styling for improved UI consistency and responsiveness
- [92190a9d0f11](https://github.com/t4lentles5/minflair/commit/92190a9d0f110a300f698923877d13303107abbc) — Omar Obregon: feat(ControlCenter): update layout and styling for improved UI consistency and responsiveness
- [f807609c9153](https://github.com/t4lentles5/minflair/commit/f807609c91530566121a9d11feafa0510a6418f6) — Omar Obregon: feat(CalendarWidget): enhance calendar functionality with improved date handling and UI elements
- [ca9553d35862](https://github.com/t4lentles5/minflair/commit/ca9553d35862115e193f3959d7f843f2cc562dd7) — Omar Obregon: feat(BarComponents): adjust spacing and sizes for improved layout consistency
- [bd9d894d88c9](https://github.com/t4lentles5/minflair/commit/bd9d894d88c9ddba069ed535585bb37dd1ba83a0) — Omar Obregon: feat(Clipboard): enhance filtering and preview functionality for clipboard items
- [b522d417d58c](https://github.com/t4lentles5/minflair/commit/b522d417d58c81ff9402bea90d12f1a6fb08e7d4) — Omar Obregon: feat(MusicPlayerPicker): simplify player selection by removing custom command input
- [b50c7b74c14a](https://github.com/t4lentles5/minflair/commit/b50c7b74c14aba998e9549b348c05b02c9d862ad) — Omar Obregon: feat(ActionMenu): adjust width and spacing calculations for improved layout
- [4c62353140c5](https://github.com/t4lentles5/minflair/commit/4c62353140c5ec2027853e221d26697561ce733a) — Omar Obregon: Refactor Screen Capture Module and Remove Screenshot Functionality
- [0df5daeaf1c0](https://github.com/t4lentles5/minflair/commit/0df5daeaf1c0a2d310d9164116ce6781c4db0160) — Omar Obregon: feat: enhance sidebar and navigation components with improved layout and search functionality
- [cad6926a08ba](https://github.com/t4lentles5/minflair/commit/cad6926a08bad38878f87539a4f680fe8ddfa983) — Omar Obregon: feat(WallpaperSelector): enhance keyboard navigation and selection handling
- [a1cf71180734](https://github.com/t4lentles5/minflair/commit/a1cf71180734ce87ef916d5c4f43b68c7ea7ff1b) — Omar Obregon: feat(SettingsSidebar): refactor sidebar structure and enhance search functionality feat(PersonalizationSettings): update descriptions and improve accessibility of settings feat(Settings): streamline tab metadata and enhance sidebar integration
- [2f8618f1915b](https://github.com/t4lentles5/minflair/commit/2f8618f1915b492e24e2de8c9d489a05875e2022) — Omar Obregon: feat(ScreenCapture): adjust button radius for improved consistency in UI
- [24e7a1fbef3c](https://github.com/t4lentles5/minflair/commit/24e7a1fbef3cf2844eefe01c12f12fcdd53c218e) — Omar Obregon: feat(Pomodoro): update AppHeader properties for improved clarity and layout
- [f56b7faf32d6](https://github.com/t4lentles5/minflair/commit/f56b7faf32d6f731d7da803f2faf2dc39dedfcde) — Omar Obregon: feat(PackageManager): enhance terminal output handling and UI components for improved user experience
- [fa4288a0c237](https://github.com/t4lentles5/minflair/commit/fa4288a0c23722b5a3b5942266d03bb53716fdff) — Omar Obregon: feat(KeybindsSidebar): enhance search functionality and improve UI consistency
- [1b0f622b957a](https://github.com/t4lentles5/minflair/commit/1b0f622b957a7c28c60ba83cfd7ed1902b9c7f13) — Omar Obregon: feat(KeybindsCheatSheet): refactor search field handling and improve category selection logic
- [f3ef90efbe10](https://github.com/t4lentles5/minflair/commit/f3ef90efbe10761beccb24f99b61ddd7c427fbaa) — Omar Obregon: feat(Dashboard): refactor layout and update properties for improved responsiveness
- [9d0413639feb](https://github.com/t4lentles5/minflair/commit/9d0413639febdc538af4a9e0f466c87c55750652) — Omar Obregon: feat(profile): Add profile settings and image management features
- [dfbef928db5f](https://github.com/t4lentles5/minflair/commit/dfbef928db5f2820d470c28da49f566230391236) — Omar Obregon: feat(wallpaper): enhance wallpaper settings and add video support
- [c8e02b77a78a](https://github.com/t4lentles5/minflair/commit/c8e02b77a78ae7df587e546c1843a4cf55e57341) — Omar Obregon: feat(autostart): remove aww-daemon from startup services and streamline command execution
- [945f3d8a6db0](https://github.com/t4lentles5/minflair/commit/945f3d8a6db0e1be3717881fead9a101105979f3) — Omar Obregon: feat(config): add QT_QPA_PLATFORMTHEME environment variable for Qt integration
- [e18eae9cf711](https://github.com/t4lentles5/minflair/commit/e18eae9cf711ecf579866df03bf4700e66a2b190) — Omar Obregon: Refactor Lock Screen Components and Enhance Functionality
- [813cad1febdd](https://github.com/t4lentles5/minflair/commit/813cad1febdd1e1c0313605a3db3153f9b55b15f) — Omar Obregon: feat(aeri): add Aeri theme support and update component manifest
- [f4e1c063f876](https://github.com/t4lentles5/minflair/commit/f4e1c063f876f5928b727f35dd4d8fff87794642) — Omar Obregon: feat: update version to 2.6.0 and enhance component configurations
- [6825674886d7](https://github.com/t4lentles5/minflair/commit/6825674886d749ca6a45f59e1ed507adfafeec92) — Omar Obregon: feat: update changelog for version 2.6.0 and enhance setup documentation
- [bf5a709e9be8](https://github.com/t4lentles5/minflair/commit/bf5a709e9be85c0ac4389a12525b6d13154d937d) — Omar Obregon: refactor: remove preview command and associated QML file from deployment notice
- [4f42352e9f4f](https://github.com/t4lentles5/minflair/commit/4f42352e9f4f4868807a95cc4dc54e5a68d7d6dd) — Omar Obregon: feat: enhance wallpaper optimization with new script and improved handling
- [b32379f622fc](https://github.com/t4lentles5/minflair/commit/b32379f622fc9cc2038cd0a6d30b250b732da3bc) — Omar Obregon: feat: update wallpaper transition settings and effects in HyprlandService and WallpaperRenderer
- [70a7e980099f](https://github.com/t4lentles5/minflair/commit/70a7e980099f76f8bc3c7f45e4065777561060cf) — Omar Obregon: feat: enhance page transition animations and loading behavior in Settings.qml
- [cddb469b432d](https://github.com/t4lentles5/minflair/commit/cddb469b432d6ca4a5463fc27e95da084bfed099) — Omar Obregon: feat(components): Enhance interaction animations and scaling for buttons and cards
- [2ea4a1c2f6ce](https://github.com/t4lentles5/minflair/commit/2ea4a1c2f6ce82fa8cafe721b6d4700dba2d78b0) — Omar Obregon: feat: enhance sidebar navigation with animated indicator and improved layout
- [17d06c10f2d8](https://github.com/t4lentles5/minflair/commit/17d06c10f2d8d8bbff1f81fa2740554e537525a0) — Omar Obregon: feat: enhance GhostEmptyState components with improved messaging and animations
- ... and 63 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
