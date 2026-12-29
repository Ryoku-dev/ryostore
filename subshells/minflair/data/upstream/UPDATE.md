## Upstream update: minflair

- [t4lentles5/minflair](https://github.com/t4lentles5/minflair): [0410b148eb8d → a0ac6e7990e4](https://github.com/t4lentles5/minflair/compare/0410b148eb8dc314ae428e2906251966839e0fb9...a0ac6e7990e40d3624ab02426b2032b0ec1235d9)

**2 things Ryoku does not ship, 28 decisions, 41 places to merge by hand in 19 files.** 237 port files touched, 6 overlaps settled by the bot.

77 new files, most of them in `qml/Core/Components` (19), `qml/assets` (17), `qml/Modules/Bar` (10), `qml/Modules/Settings` (10), `qml/Modules/ScreenCapture` (4), `qml/Core/Services` (3). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] program `blueman-manager`, used by qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BluetoothList.qml
- [ ] program `nm-connection-editor`, used by qml/Modules/ControlCenter/Widgets/QuickSettings/Components/WifiList.qml

### What changes for people

- update video tutorial link in README
- add secondary screen bar toggle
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
- ... and 101 more. The full list is in `data/upstream/report.json`.
- Plus 35 fixes, such as: update wallpapers link in README

### Decide

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target deploymentNotice in qml/Core/Windows/DeploymentNotice.qml

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/Core/Services/AudioService.qml` lacks hasOutput, inputs, outputMuted, outputVolume, outputs, selectDevice, setOutputMuted, setOutputVolume, sink, streams
- [ ] `qml/Core/Services/CavaService.qml` lacks consumerCount
- [ ] `qml/Core/Services/ClipboardService.qml` lacks historyCount, requestImage
- [ ] `qml/Core/Services/DisplayProfileService.qml` lacks appliedNiriProfile, applyNiriProfile, niriProfileError
- [ ] `qml/Core/Services/HyprlandService.qml` lacks blurProfile, blurProfiles, customBlur, directionalEffects, effectsSuspended, hyprPrefsLoaded, selectBlurProfile, shellBlurActive, wallpaperDirections, wallpaperEasings, wallpaperEffects, wpTransitionDirection, wpTransitionEasing
- [ ] `qml/Core/Services/MprisService.qml` lacks hasTrack, playerOptions, positionInterval, setDefaultPlayer, trackArtist, trackTitle
- [ ] `qml/Core/Services/RecorderService.qml` lacks busy, counting, niriState, pending
- [ ] `qml/Core/Services/SettingsService.qml` lacks avatarCrop, bannerCrop, barEdgeMode, barShowApp, barShowMeters, customProfileImages, dashboardAvatar, dashboardBanner, launcherFrequentApps, launcherLaunchCounts, niriShellAnimationSpeed, niriShellShadow, niriShellShadowRange, niriShellShadowSpread, profileBio, and 8 more in `data/upstream/conflicts.json`
- [ ] `qml/Core/Services/SystemInfoService.qml` lacks clockDate, clockPeriod, clockTime, longDate, performanceInterval, today
- [ ] `qml/Core/Services/SystemStats.qml` lacks memTotalGib, selectedDiskMount, selectedGpuPci
- [ ] `qml/Core/Services/WallpaperManager.qml` lacks cropFor, displayPath, failed, presented, previewUrl, requestWallpaper, saveCrop, transitionDuration
- [ ] `qml/Core/Theme.qml` lacks bgHover, bgPressed, bgSelected, saveScheme

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `qml/Core/Services/GithubService.qml`: upstream changed the source of Ryoku adapter qml/Core/Services/GithubService.qml since 0410b148eb8d: 41 lines added, 4 lines removed
- [ ] `qml/Core/Services/NotificationService.qml`: upstream changed the source of Ryoku adapter qml/Core/Services/NotificationService.qml since 0410b148eb8d: 46 lines added, 13 lines removed
- [ ] `qml/Core/Services/UpdateService.qml`: upstream changed the source of Ryoku adapter qml/Core/Services/UpdateService.qml since 0410b148eb8d: 23 lines added, 28 lines removed
- [ ] `qml/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml`: upstream changed the source of Ryoku adapter qml/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml since the first look: 72 lines added, 0 lines removed
- [ ] `qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BatteryLimitControl.qml`: upstream changed the source of Ryoku adapter qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BatteryLimitControl.qml since 0410b148eb8d: 15 lines added, 14 lines removed
- [ ] `qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BluetoothControl.qml`: upstream changed the source of Ryoku adapter qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BluetoothControl.qml since 0410b148eb8d: 62 lines added, 36 lines removed
- [ ] `qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BrightnessSlider.qml`: upstream changed the source of Ryoku adapter qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BrightnessSlider.qml since 0410b148eb8d: 17 lines added, 11 lines removed
- [ ] `qml/Modules/ControlCenter/Widgets/QuickSettings/Components/WifiControl.qml`: upstream changed the source of Ryoku adapter qml/Modules/ControlCenter/Widgets/QuickSettings/Components/WifiControl.qml since 0410b148eb8d: 60 lines added, 30 lines removed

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
- [ ] `qml/Modules/Bar/BarOverlayWindow.qml`: line 56
- [ ] `qml/Modules/Bar/Components/Workspaces.qml`: 5 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/Modules/Bar/Styles/Convex/ConvexDesktop.qml`: line 33, 77, 83
- [ ] `qml/Modules/Clipboard/Components/ClipboardItemDelegate.qml`: line 152
- [ ] `qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BluetoothList.qml`: 3 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/Modules/ControlCenter/Widgets/QuickSettings/Components/WifiList.qml`: 2 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/Modules/Dashboard/UpdatesCard.qml`: line 91
- [ ] `qml/Modules/KeybindsCheatSheet/Components/KeybindsHeader.qml`: line 12
- [ ] `qml/Modules/KeybindsCheatSheet/Components/KeybindsSidebar.qml`: line 10
- [ ] `qml/Modules/KeybindsCheatSheet/KeybindsCheatSheet.qml`: line 282, 284
- [ ] `qml/Modules/Launcher/Components/LauncherCommands.qml`: line 3
- [ ] `qml/Modules/Launcher/LauncherContent.qml`: line 239, 263, 266, 278, 301, 360, 378
- [ ] `qml/Modules/LockScreen/Components/ClockGroup.qml`: line 54
- [ ] `qml/Modules/ScreenCapture/ScreenCaptureContent.qml`: line 27
- [ ] `qml/Modules/Settings/EffectsSettings/EffectsSettings.qml`: line 43, 71, 91
- [ ] `qml/Modules/Settings/InputAndClipboardSettings/InputAndClipboardSettings.qml`: line 87, 101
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

Line 56:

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

`qml/Modules/Bar/Styles/Convex/ConvexDesktop.qml`

Line 33:

```diff
-    property int bezelSize: Constants.sizeXs
-    property bool hasFullscreen: (Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.hasFullscreen) ? HyprlandService.isTrueFullscreen : false
+    readonly property int bezelSize: SettingsService.barEdgeMode ? 0 : Constants.sizeXs
+    // Niri places true fullscreen above the top layer. Let it decide when
+    // to cover the frame because windowed fullscreen shares the Wayland flag.
+    // On Hyprland, track fullscreen per output so a true-fullscreen window on
+    // any monitor hides only that monitor's bar, independent of focus.
+    readonly property string outputName: root.screen && root.screen.name ? root.screen.name : ""
+    property bool hasFullscreen: CompositorService.isHyprland && root.outputName !== ""
+        && CompositorService.workspaceHasFullscreenForOutput(root.outputName)
+        && HyprlandService.isTrueFullscreenOnOutput(root.outputName)
```

Line 77:

```diff
 
+        property string previousDrawer: ""
         command: ["sh", "-c", "pidof slurp"]
-        onExited: {
-            if (exitCode !== 0) {
-                if (AppState.activeWidget !== "")
+        onExited: (exitCode) => {
+            if (exitCode !== 0 && root.panelsEnabled) {
+                if (SettingsService.barEdgeMode) {
+                    // Focus may already have moved to the capture toolbar or a new drawer.
+                    if (root.needsFocus && previousDrawer === convexPanels.drawerWidget)
+                        AppState.closeWidget(previousDrawer);
+                } else if (AppState.activeWidget !== "") {
                     AppState.activeWidget = "";
+                }
 
 
-    HyprlandFocusGrab {
-        id: surfaceFocusGrab
-
-        active: root.focusable
-        windows: [root]
+    PanelFocusGrab {
+        panel: root
+        needsFocus: root.needsFocus
```

Line 83:

```diff
-            slurpCheckProcess.running = true;
+            if (!slurpCheckProcess.running) {
+                slurpCheckProcess.previousDrawer = convexPanels.drawerWidget;
+                slurpCheckProcess.running = true;
+            }
```

`qml/Modules/Clipboard/Components/ClipboardItemDelegate.qml`

Line 152:

```diff
-                    fillMode: Image.PreserveAspectFit
-                    horizontalAlignment: Image.AlignLeft
-                    source: delegateRoot.isImg && delegateRoot.itemId ? ("file:///tmp/quickshell-clipboard/" + delegateRoot.itemId + ".png") : ""
-                    asynchronous: true
-                    cache: true
-                    smooth: true
-                    mipmap: true
+                    anchors.margins: 2
+                    active: delegateRoot.isImg
+
+                    sourceComponent: ClipboardImage {
+                        itemId: delegateRoot.itemId
+                    }
+
+                }
+
+            }
+
+            ColumnLayout {
+                Layout.fillWidth: true
+                Layout.alignment: Qt.AlignVCenter
+                spacing: Constants.size2Xs
+                visible: delegateRoot.isImg
+
+                ThemedText {
+                    Layout.fillWidth: true
+                    text: "Image"
+                    color: delegateRoot.isCurrent ? Theme.accent : Theme.fg
+                    font.bold: true
+                    customSize: Constants.sizeSm
+                }
+
+                ThemedText {
+                    Layout.fillWidth: true
+                    text: "Press Space to preview"
+                    color: Theme.muted
+                    customSize: Constants.captionSize
```

The other places are in `data/upstream/conflicts.json`.

</details>


<details>
<summary>What upstream changed behind each adapter</summary>

`qml/Core/Services/GithubService.qml` (0410b148eb8d)

```diff
@@ -29,6 +29,24 @@
     property string topLanguage: "None"
     property bool isFetching: false
     property var contributionData: []
+    property bool fetchPending: false
+    readonly property int refreshInterval: 600000
+    property double nextRefresh: 0
+    readonly property bool autoRefresh: username.trim() !== "" && !DisplayProfileService.gameModeActive && AppState.isWidgetOpen("dashboard")
+
+    function scheduleRefresh() {
+        refreshTimer.stop();
+        if (!autoRefresh)
+            return ;
+
+        const remaining = nextRefresh - Date.now();
+        if (remaining <= 0) {
+            fetchData();
+            return ;
+        }
+        refreshTimer.interval = Math.min(remaining, refreshInterval);
+        refreshTimer.start();
+    }
 
     function getCachedAvatarPath(user) {
         let clean = ("" + user).replace(/[^a-zA-Z0-9_\-]/g, "").trim();
@@ -47,6 +65,10 @@
     }
 
     function executeFetch() {
+        fetchPending = DisplayProfileService.gameModeActive && username !== "";
+        if (fetchPending)
+            return ;
+
         let user = ("" + githubService.username).replace(/[\r\n\t\x00-\x1f\x7f-\xff\s]/g, "").trim();
         if (user === "") {
             githubService.hasToken = false;
@@ -70,6 +92,8 @@
             githubService.contributionData = [];
             return ;
         }
...
```

`qml/Core/Services/NotificationService.qml` (0410b148eb8d)

```diff
@@ -11,6 +11,8 @@
     property alias activeList: activeListModel
     property alias historyList: historyListModel
     property bool dndEnabled: false
+    readonly property int historyLimit: 50
+    property double lastLocalId: 0
     property int unreadCount: historyListModel.count
     property var notificationObjects: ({
     })
@@ -19,6 +21,28 @@
     property var groupRepresentationIds: ({
     })
 
+    function trimHistory() {
+        while (historyListModel.count > historyLimit)removeHistoryItem(historyListModel.count - 1)
+    }
+
+    // A transient popup can be displaced or muted before its normal dismissal.
+    // Wait for both models to finish moving rows before releasing its owner.
+    function releaseUnlisted() {
+        const ids = Object.keys(notificationObjects);
+        if (ids.length <= historyListModel.count)
+            return ;
+
+        const retained = new Set();
+        for (const model of [activeListModel, historyListModel]) {
+            for (let i = 0; i < model.count; i++) retained.add(String(model.get(i).id))
+        }
+        for (const id of ids) {
+            if (!retained.has(id))
+                removeNotification(id);
+
+        }
+    }
+
     function pruneActiveNotifications() {
         let maxCount = 1;
         while (activeListModel.count > maxCount) {
@@ -35,9 +59,12 @@
     }
...
```

`qml/Core/Services/UpdateService.qml` (0410b148eb8d)

```diff
@@ -1,20 +1,22 @@
+import Qt.labs.folderlistmodel
 import QtQuick
 import Quickshell
 import Quickshell.Io
 import qs.Core
+import qs.Core.Services
 pragma Singleton
 
 Item {
     id: updateService
 
     property bool packageOperationRunning: false
-    property bool pacmanLocked: false
+    readonly property bool pacmanLocked: lockFiles.count > 0
     readonly property bool isSystemUpdating: packageOperationRunning || pacmanLocked
     property bool packageManagerChecksEnabled: true
     property int packageManagerCheckInterval: 3.6e+06
     property string pacmanUpdatesCount: "..."
     property string aurUpdatesCount: "..."
-    readonly property bool isCheckingUpdates: pacmanProc.running || aurProc.running
+    readonly property bool isCheckingUpdates: pacmanProc.running === true || aurProc.running === true
 
     signal checkUpdates()
 
@@ -68,39 +70,33 @@
 
     }
 
-    Process {
-        id: checkLockProc
+    FolderListModel {
+        id: lockFiles
 
-        command: ["test", "-f", "/var/lib/pacman/db.lck"]
-        onExited: (code) => {
-            updateService.pacmanLocked = (code === 0);
+        // Directory changes must not restart the hourly timer.
+        property bool initialized: false
+
...
```

`qml/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml` ()

```diff
@@ -0,0 +1,72 @@
+import QtQuick
+import qs.Core
+import qs.Core.Components
+import qs.Core.Services
+
+Item {
+    id: root
+
+    property var widget
+    readonly property bool isOpen: widget ? widget.isOpen : false
+    readonly property real preferredWidth: widget ? widget.smoothPreferredWidth : 0
+    readonly property real preferredHeight: widget ? widget.smoothPreferredHeight : 0
+    readonly property color backgroundColor: widget ? widget.backgroundColor : Theme.bg
+    readonly property real windowRadius: widget ? widget.smoothWindowRadius : 0
+    readonly property real contentPadding: widget ? widget.smoothContentPadding : 0
+    readonly property bool positionAtBottom: widget ? widget.positionAtBottom : false
+    property alias contentSlot: contentLayoutContainer
+    readonly property real blurRadius: floatingBg.radius
+    property alias container: mainContainer
+    property bool isHandover: false
+    property bool isClosing: false
+    readonly property real bounceProgress: widget ? widget.bounceProgress : 0
+
+    anchors.fill: parent
+
+    Item {
+        id: mainContainer
+
+        readonly property real closedY: root.height > 0 ? (root.height + 20) : 1200
+        readonly property real targetY: positionAtBottom ? Math.round(root.height - preferredHeight - (root.widget ? root.widget.bottomOffset : Constants.sizeXs)) : Math.round((root.height - preferre
+
+        width: Math.round(preferredWidth)
+        height: Math.round(preferredHeight)
+        anchors.horizontalCenter: parent.horizontalCenter
+        transformOrigin: positionAtBottom ? Item.Bottom : Item.Center
+        y: positionAtBottom ? Math.round(closedY + (targetY - closedY) * bounceProgress) : Math.round(targetY + (1 - bounceProgress) * 20)
+        scale: positionAtBottom ? 1 : (0.96 + 0.04 * bounceProgress)
+
+        ThemedShadow {
...
```

`qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BatteryLimitControl.qml` (0410b148eb8d)

```diff
@@ -15,24 +15,25 @@
     // Root-owned copy installed by Minflair, and the only path the
     // passwordless sudoers rule allows.
     readonly property string helper: "/usr/local/bin/minflair-battery-limit"
-    readonly property string batteryStateText: {
+
+    available: SystemInfoService.hasBattery && !disabled
+    isActive: root.available && root.isLimitActive
+    icon: isActive ? "charger-filled" : "charger"
+    label: "Charge Limit"
+    subtitle: {
         if (!SystemInfoService.hasBattery)
             return "No battery";
 
-        let status = SystemInfoService.batteryStatus;
-        if (!status || status === "Unknown")
-            return SystemInfoService.batteryPercentage;
+        if (root.disabled)
+            return "Unsupported";
 
-        return SystemInfoService.batteryPercentage + " • " + status;
+        if (toggleProcess.running)
+            return "Applying…";
+
+        return root.isActive ? "On" : "Off";
     }
-
-    isActive: root.isLimitActive
-    icon: (SystemInfoService.batteryStatus === "Charging" || root.isActive) ? "charger-filled" : "charger"
-    label: "Battery"
-    subtitle: root.batteryStateText
-    onMenuClicked: clicked()
     onClicked: {
-        if (!root.disabled)
+        if (root.available && !toggleProcess.running)
             toggleProcess.running = true;
 
     }
@@ -41,7 +42,7 @@
         id: updateTimer
...
```

`qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BluetoothControl.qml` (0410b148eb8d)

```diff
@@ -12,7 +12,11 @@
     property bool expanded: false
     property bool isScanning: btDiscoveryProc.running
     property var btList: []
+    property string connectionStatus: ""
+    property bool isConnecting: btConnectProc.running
     property bool isVisible: true
+    readonly property bool monitoring: isVisible && visible
+    readonly property bool scanVisible: monitoring && expanded && isActive
 
     function toggle() {
         btSetProc.command = ["python3", Quickshell.shellDir + "/Modules/ControlCenter/scripts/bluetooth.py", "toggle-power"];
@@ -20,7 +24,7 @@
     }
 
     function scan() {
-        if (!root.isActive)
+        if (!root.scanVisible)
             return ;
 
         btDiscoveryProc.running = false;
@@ -28,10 +32,27 @@
     }
 
     function connect(mac) {
+        if (btConnectProc.running)
+            return ;
+
+        connectionStatusTimer.stop();
+        btConnectProc.hasResult = false;
+        connectionStatus = "Connecting…";
         btConnectProc.command = ["python3", Quickshell.shellDir + "/Modules/ControlCenter/scripts/bluetooth.py", "toggle-connect", mac];
         btConnectProc.running = true;
     }
 
+    onMonitoringChanged: {
+        if (!monitoring)
+            btGetProc.running = false;
+
+    }
...
```

`qml/Modules/ControlCenter/Widgets/QuickSettings/Components/BrightnessSlider.qml` (0410b148eb8d)

```diff
@@ -23,6 +23,12 @@
 
     }
 
+    function refreshBrightness() {
+        if (isVisible && visible && !pressed && !brightnessThrottleTimer.running && !brightSetProc.running && !brightGetProc.running)
+            brightGetProc.running = true;
+
+    }
+
     value: root.brightness
     icon: "sun"
     onMoved: (val) => {
@@ -45,16 +51,14 @@
         }
     }
 
-    Timer {
-        interval: 250
-        running: root.isVisible && !root.pressed && !brightSetProc.running
-        repeat: true
-        triggeredOnStart: true
-        onTriggered: {
-            if (!brightGetProc.running)
-                brightGetProc.running = true;
-
-        }
+    EventRefresh {
+        active: root.isVisible && root.visible
+        command: ["stdbuf", "-oL", "udevadm", "monitor", "-u", "-s", "backlight"]
+        pattern: /^UDEV.*change/
+        fallbackInterval: 2000
+        // DDC/CI monitors may not emit backlight events.
+        resyncInterval: 5000
+        onRefresh: root.refreshBrightness()
     }
 
     Process {
@@ -65,7 +69,7 @@
         stdout: SplitParser {
...
```

`qml/Modules/ControlCenter/Widgets/QuickSettings/Components/WifiControl.qml` (0410b148eb8d)

```diff
@@ -13,6 +13,7 @@
     property bool isScanning: wifiScanProc.running
     property var wifiList: []
     property string connectedSsid: "Disconnected"
+    property string connectionStatus: ""
     property string currentSsid: {
         if (!isActive)
             return "Off";
@@ -20,6 +21,8 @@
         return connectedSsid;
     }
     property bool isVisible: true
+    readonly property bool monitoring: isVisible && visible
+    readonly property bool scanVisible: monitoring && expanded && isActive
 
     function toggle() {
         wifiSetProc.command = ["python3", Quickshell.shellDir + "/Modules/ControlCenter/scripts/wifi.py", "toggle-radio"];
@@ -28,7 +31,7 @@
     }
 
     function scan(forceRescan) {
-        if (!root.isActive)
+        if (!root.scanVisible)
             return ;
 
         let rescan = (forceRescan === undefined) ? true : forceRescan;
@@ -38,49 +41,48 @@
     }
 
     function connect(ssid) {
+        if (wifiConnectProc.running)
+            return ;
+
+        connectionStatusTimer.stop();
+        wifiConnectProc.hasResult = false;
+        connectionStatus = "Connecting to " + ssid + "…";
         wifiConnectProc.command = ["python3", Quickshell.shellDir + "/Modules/ControlCenter/scripts/wifi.py", "connect", ssid];
         wifiConnectProc.running = true;
     }
 
...
```


</details>

### Warnings

- Derive on upstream head: config/quickshell/Modules/Wallpaper: folder is neither a mapped component nor ignored

<details>
<summary>6 overlaps settled by the bot</summary>

**both sides&#x27; import changes are in**

- qml/Modules/Bar/BarOverlayWindow.qml:3
- qml/Modules/Launcher/LauncherContent.qml:6

**upstream edited lines Ryoku had removed; they stay out**

- qml/Modules/PowerMenu/PowerMenuContent.qml:19
- qml/Modules/PowerMenu/PowerMenuContent.qml:24
- qml/Modules/PowerMenu/PowerMenuContent.qml:29

**both sides changed different words**

- qml/Modules/Settings/PersonalizationSettings/PersonalizationSettings.qml:15


</details>

<details>
<summary>77 new files</summary>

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
- qml/Core/Components/SurfaceBlurRegion.qml
- qml/Core/Components/ThemedSegmented.qml
- qml/Core/Components/WallpaperStill.qml
- qml/Core/Services/CavaConsumer.qml
- qml/Core/Services/ProfileService.qml
- qml/Core/Services/WallpaperPoster.qml
- qml/Core/Windows/DeploymentNotice.qml
- qml/Core/Windows/DeploymentNoticeContent.qml
- qml/Modules/Bar/Components/ActiveApp.qml
- qml/Modules/Bar/Components/AnimatedBarItem.qml
- qml/Modules/Bar/Components/BarMeters.qml
- qml/Modules/Bar/Components/PanelFocusGrab.qml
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
- qml/Modules/Settings/Components/NiriSettings.qml
- qml/Modules/Settings/IntegrationsSettings/WeatherSettings.qml
- qml/Modules/Settings/ProfileSettings/ProfileField.qml
- qml/Modules/Settings/ProfileSettings/ProfileImageSetting.qml
- qml/Modules/Settings/ProfileSettings/ProfileSettings.qml
- qml/Modules/Settings/WallpaperSettings/Components/NativeWallpaperPreview.qml
- qml/Modules/Wallpaper/Components/WallpaperSurface.qml
- qml/Modules/Wallpaper/WallpaperRenderer.qml
- ... and 17 more. The full list is in `data/upstream/report.json`.

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- config/hypr/keybinds.lua: 88 added or changed, 0 removed or changed
- config/quickshell/Core/Services/RecorderService.qml: 1 added or changed, 0 removed or changed
- config/quickshell/Core/Windows/AppWindow.qml: 3 added or changed, 0 removed or changed
- config/quickshell/Core/Windows/DeploymentNotice.qml: 1 added or changed, 0 removed or changed
- config/quickshell/Core/Windows/DeploymentNoticeContent.qml: 2 added or changed, 0 removed or changed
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
<summary>Contributor credit: 185 upstream commits</summary>

- [0b78bda32875](https://github.com/t4lentles5/minflair/commit/0b78bda32875792b89c4e8e8257151ed92e52828) — Omar Obregon: feat: make Niri and Hyprland selectable desktop components
- [c5cdb4e20abc](https://github.com/t4lentles5/minflair/commit/c5cdb4e20abcac324314719ccd1e492512dd4dcd) — Omar Obregon: feat: implement Niri and Hyprland compositor support with backend integration
- [bfa1f943476e](https://github.com/t4lentles5/minflair/commit/bfa1f943476ea44e4b8f1ef28c1eaca593dde393) — Omar Obregon: feat: enhance Niri and Hyprland integration with improved workspace handling and event management
- [6c2b87cf11e3](https://github.com/t4lentles5/minflair/commit/6c2b87cf11e3d2bb6bbdf6e8b664a6d491ca05d5) — Omar Obregon: feat: update startup configuration to launch Minflair bar and enhance key bindings for the launcher
- [b4d94ccf05a2](https://github.com/t4lentles5/minflair/commit/b4d94ccf05a2cbe7722d946e2c49ecafd16d4b48) — Omar Obregon: feat: add FloatingOverlayStyle component and integrate with OverlayWindow; update widget loading logic in WidgetLoader and BarOverlayWindow
- [5d67e19f42e8](https://github.com/t4lentles5/minflair/commit/5d67e19f42e817cf4e6c4cb142bba1e3dae51233) — Omar Obregon: feat: update Niri configuration to start additional services at startup and enhance clipboard and wallpaper selection hotkeys; add test for Niri-only installation retaining shared desktop packages
- [9f89d7c859fa](https://github.com/t4lentles5/minflair/commit/9f89d7c859fae79bcc8aba1bab6667dd07192b0f) — Omar Obregon: feat: add swayidle configuration for session locking and idle management; enhance key bindings for power and screenshot menus
- [3b1f0aba8d4e](https://github.com/t4lentles5/minflair/commit/3b1f0aba8d4eb83ced81a4296069ab0081e51933) — Omar Obregon: feat: enhance Niri integration with session locking, improved settings visibility, and updated screenshot handling
- [d6f51bab5061](https://github.com/t4lentles5/minflair/commit/d6f51bab5061f6d40f07dc0132bf8d456bad07a3) — Omar Obregon: feat: add swayidle and swaylock to package installation; refactor test cases for improved readability
- [652d9d5f9cd8](https://github.com/t4lentles5/minflair/commit/652d9d5f9cd811b9f02e64cd08f775dbf8c211c1) — Omar Obregon: feat: add Niri keyboard shortcuts documentation and update keybinds handling in the Keybinds Cheat Sheet
- [b2079fc7f885](https://github.com/t4lentles5/minflair/commit/b2079fc7f885f741a6f755f37dba45fc22333592) — Omar Obregon: feat: Integrate Niri settings into Quickshell
- [efaf1d316381](https://github.com/t4lentles5/minflair/commit/efaf1d31638165827b4353f7dcb53055f50c464c) — Omar Obregon: feat: enhance Niri recording capabilities with new commands and OCR support; update documentation and package requirements
- [d06e440822d0](https://github.com/t4lentles5/minflair/commit/d06e440822d0939c2466e4e881072313c08efc68) — Omar Obregon: feat: add touchpad control and hardware key mappings; enhance session management in Niri
- [9f06f500262f](https://github.com/t4lentles5/minflair/commit/9f06f500262f9a14c65607057b89eb5a026b5817) — Omar Obregon: feat: enhance night light functionality for Niri; adjust visibility in QuickSettings
- [613734659f50](https://github.com/t4lentles5/minflair/commit/613734659f50df5a22d40c83155a2f456ede6513) — Omar Obregon: feat: update color picker functionality; replace command in keybinds and add pick-color script
- [b65aa6dac868](https://github.com/t4lentles5/minflair/commit/b65aa6dac868795fe04cd7be994bd85c27d9c2b5) — Omar Obregon: feat: enhance Niri settings management; implement queued changes and improve theme application
- [b8e38254155e](https://github.com/t4lentles5/minflair/commit/b8e38254155ed4f438b9fd7836717a4fc3c7cdb9) — Omar Obregon: feat: refine layout configuration; adjust window gaps, focus ring colors, and shadow properties
- [704ee3bdcb29](https://github.com/t4lentles5/minflair/commit/704ee3bdcb295c8059be6127bb7133633a38ac93) — Omar Obregon: feat: update default column width for tiled windows; set to Niri&#x27;s default half width
- [3df5468599ea](https://github.com/t4lentles5/minflair/commit/3df5468599ea9050915d4a5250cbd66678511bb7) — Omar Obregon: chore(release): prepare Minflair 2.5.0
- [b6ccd69af44e](https://github.com/t4lentles5/minflair/commit/b6ccd69af44ed5cc06ca59075f31654c433ae6ab) — Omar Obregon: fix(niri): install Xwayland support
- [493cb8e990cf](https://github.com/t4lentles5/minflair/commit/493cb8e990cfa2721a98e522ace82d39376268fc) — Omar Obregon: feat(niri): configure mouse, touchpad and cursor in Settings
- [497cf677e5ba](https://github.com/t4lentles5/minflair/commit/497cf677e5ba2085776170ac9181ae092295c0af) — Omar Obregon: feat(niri): add keyboard layout picker and lock key feedback
- [00f8ff21ccbb](https://github.com/t4lentles5/minflair/commit/00f8ff21ccbbce4520ddf151e14819303f5bf2db) — Omar Obregon: feat(niri): integrate compositor and shell effects controls
- [6eeab54810d1](https://github.com/t4lentles5/minflair/commit/6eeab54810d13ea985daa0a05edfd8adf7ffff7b) — Omar Obregon: feat(niri): apply gaming and power-saving compositor profiles
- [3f5e0c826592](https://github.com/t4lentles5/minflair/commit/3f5e0c8265925e265ad5da0d7c6fc2d8bc41ce1b) — Omar Obregon: feat(niri): add floating rules for apps and dialogs
- [5ca5724593f1](https://github.com/t4lentles5/minflair/commit/5ca5724593f1a7342e18356a2e9a32e7ebdb4cbe) — Omar Obregon: feat(niri): edit configured displays and outer gaps
- [1751160c0023](https://github.com/t4lentles5/minflair/commit/1751160c0023c25006f7be2883069cb5973a91cd) — Omar Obregon: fix(niri): let the compositor handle fullscreen and dismiss unfocused panels
- [e9b7e730bed5](https://github.com/t4lentles5/minflair/commit/e9b7e730bed5b96f553963c4a40208db34669a95) — Omar Obregon: fix(niri): capture all displays and play screenshot feedback
- [a99b837b7f42](https://github.com/t4lentles5/minflair/commit/a99b837b7f42e3a490e4c3cf2ae94b241d5d9376) — Omar Obregon: feat(niri): add a workspace scratchpad
- [3d1a67edfc3c](https://github.com/t4lentles5/minflair/commit/3d1a67edfc3cc174bf8556900cd160a37b7fa9fb) — Omar Obregon: feat(niri): pin floating windows across workspaces
- [9adc596ef869](https://github.com/t4lentles5/minflair/commit/9adc596ef869eb7ccbe9bf35a434181b494945c1) — Omar Obregon: fix(niri): retain managed settings across updates
- [280bf2061ed4](https://github.com/t4lentles5/minflair/commit/280bf2061ed4c7f82557d4e6af7af01b1026d992) — Omar Obregon: docs(niri): document 2.5.0 integration and shortcuts
- [7febd080287e](https://github.com/t4lentles5/minflair/commit/7febd080287e91a6570a7da6c97883cd2aed5103) — Omar Obregon: fix(niri): confine blur to visible shell surfaces
- [c203117f1269](https://github.com/t4lentles5/minflair/commit/c203117f1269cab83e35c992d96494097198c656) — Omar Obregon: fix(niri): migrate existing fullscreen blur rules
- [01c997fcf446](https://github.com/t4lentles5/minflair/commit/01c997fcf4464f298377cb51097fd83ff9598c00) — Omar Obregon: fix(niri): show when background blur is suspended
- [13fb05f38910](https://github.com/t4lentles5/minflair/commit/13fb05f38910068f26987168b48994ebb65b6bc9) — Omar Obregon: fix(niri): read native KDL numbers and custom corner radii
- [dce92729ba45](https://github.com/t4lentles5/minflair/commit/dce92729ba45e56e219850b3808e74fb70306a5f) — Omar Obregon: fix(niri): preserve per-application window rules
- [ab8c93a8d494](https://github.com/t4lentles5/minflair/commit/ab8c93a8d494f6c6c69ff3f2523a05fa3e6cd0bf) — Omar Obregon: fix(niri): roll back failed compositor profile changes
- [cccb00742655](https://github.com/t4lentles5/minflair/commit/cccb00742655080f77dc3a6869b0ede4a1ea0718) — Omar Obregon: fix(niri): import the blur region type in Convex
- [b98a0b0f38fd](https://github.com/t4lentles5/minflair/commit/b98a0b0f38fd7df6594b5f396281f89da61281a2) — Omar Obregon: fix(niri): save full window opacity as a float
- [4d6d1a92ce4f](https://github.com/t4lentles5/minflair/commit/4d6d1a92ce4f1ebd65beea75c5a5e63c6038ecb3) — Omar Obregon: feat(niri): share global opacity with Quickshell
- [c4dcaf4d67c8](https://github.com/t4lentles5/minflair/commit/c4dcaf4d67c8fabbc2a66aa184c4abfc726b04a6) — Omar Obregon: fix(niri): launch tiled apps and the floating terminal in the right mode
- [598d823b9a40](https://github.com/t4lentles5/minflair/commit/598d823b9a4032017935fa2b1ea153e6902ff69a) — Omar Obregon: fix(niri): keep background effects inside Convex panels
- [dfd587318cef](https://github.com/t4lentles5/minflair/commit/dfd587318cef80f5d739055a15db262e40ca5bef) — t4lentles5: Set GitHub Sponsors username in FUNDING.yml
- [59a36d831c57](https://github.com/t4lentles5/minflair/commit/59a36d831c575874dde962d416d5bc7ffb2a2956) — Omar Obregon: feat(desktop): add welcome and update notices
- [eceac35a5cce](https://github.com/t4lentles5/minflair/commit/eceac35a5cce9979371713040e5ec0fffc95bcda) — Omar Obregon: fix(niri): skip the shortcut overlay at login
- [b9e6873cb8ec](https://github.com/t4lentles5/minflair/commit/b9e6873cb8ec6bfa6131d68f183088ed85ea354c) — t4lentles5: Merge pull request #26 from t4lentles5/release-2.5.0
- [cc379ff678de](https://github.com/t4lentles5/minflair/commit/cc379ff678def0258a5485118690a4bfaebc50df) — Omar Obregon: fix(update): load complete Quickshell configuration on first run
- [2c8ff853e4eb](https://github.com/t4lentles5/minflair/commit/2c8ff853e4ebac8898d6e953684e90274c5b0c2c) — Omar Obregon: style(shell): normalize installer script formatting
- [09f759293d16](https://github.com/t4lentles5/minflair/commit/09f759293d16672f9b822c987afdd52a24f4297a) — Omar Obregon: fix(niri): show OSD on keyboard layout changes
- ... and 135 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
