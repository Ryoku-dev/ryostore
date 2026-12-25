## Upstream update: minflair

- [t4lentles5/minflair](https://github.com/t4lentles5/minflair): [0410b148eb8d → ac28d2657c29](https://github.com/t4lentles5/minflair/compare/0410b148eb8dc314ae428e2906251966839e0fb9...ac28d2657c29c64c06b1b5d1c4d9945cb8196b97)

**0 things Ryoku does not ship, 9 decisions, 20 places to merge by hand in 9 files.** 56 port files touched, 8 overlaps settled by the bot.

### Needs something Ryoku does not ship

Nothing new: no QML module, program, Python package or service this port did not already use.

### What changes for people

- add welcome and update notices
- share global opacity with Quickshell
- pin floating windows across workspaces
- add a workspace scratchpad
- edit configured displays and outer gaps
- add floating rules for apps and dialogs
- apply gaming and power-saving compositor profiles
- integrate compositor and shell effects controls
- add keyboard layout picker and lock key feedback
- configure mouse, touchpad and cursor in Settings
- update default column width for tiled windows; set to Niri&#x27;s default half width
- refine layout configuration; adjust window gaps, focus ring colors, and shadow properties
- ... and 16 more. The full list is in `data/upstream/report.json`.
- Plus 20 fixes, such as: set rounded borders for hover and signature help handlers

### Decide

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target deploymentNotice in qml/Core/Windows/DeploymentNotice.qml

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/Core/Services/DisplayProfileService.qml` lacks appliedNiriProfile, applyNiriProfile, niriProfileError
- [ ] `qml/Core/Services/RecorderService.qml` lacks niriState, pending
- [ ] `qml/Core/Services/SettingsService.qml` lacks niriShellAnimationSpeed, niriShellShadow, niriShellShadowRange, niriShellShadowSpread
- [ ] `qml/Core/Theme.qml` lacks saveScheme

**Not allowed by the store's checks**

- [ ] `qml/Core/Services/CompositorService.qml`: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE)
- [ ] `qml/Core/Services/Compositors/HyprlandBackend.qml`, `qml/Core/Services/Compositors/HyprlandPanelFocusGrab.qml`: calls hyprland directly (import Quickshell.Hyprland)
- [ ] `qml/Core/Services/Compositors/NiriBackend.qml`: calls niri directly (niri msg)

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve minflair <file>`; it takes the paths of the decisions too.

- [ ] `qml/Core/Windows/WidgetLoader.qml`: line 15
- [ ] `qml/Modules/Bar/BarOverlayWindow.qml`: line 130
- [ ] `qml/Modules/Bar/Components/Workspaces.qml`: line 20, 63, 118, 122, 182
- [ ] `qml/Modules/Bar/Styles/Convex/ConvexDesktop.qml`: line 28, 75
- [ ] `qml/Modules/KeybindsCheatSheet/KeybindsCheatSheet.qml`: line 291, 293
- [ ] `qml/Modules/Launcher/LauncherContent.qml`: line 246, 273, 285, 308, 367
- [ ] `qml/Modules/ScreenCapture/ScreenCaptureContent.qml`: line 90
- [ ] `qml/Modules/Settings/EffectsSettings/EffectsSettings.qml`: line 43
- [ ] `qml/Modules/Settings/InputAndClipboardSettings/InputAndClipboardSettings.qml`: line 87, 101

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

Line 130:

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

Line 20:

```diff
-    readonly property int activeWsId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
-    readonly property int maxOccupiedWsId: {
-        let maxId = 1;
-        if (Hyprland.workspaces && Hyprland.workspaces.values) {
-            const list = Hyprland.workspaces.values;
-            for (let i = 0; i < list.length; i++) {
-                const ws = list[i];
-                if (!ws || ws.id <= 0)
-                    continue;
-
-                let hasWins = false;
-                if (ws.toplevels && ws.toplevels.values && ws.toplevels.values.length > 0)
-                    hasWins = true;
-
-                if (!hasWins && Hyprland.toplevels && Hyprland.toplevels.values)
-                    hasWins = Hyprland.toplevels.values.some((top) => {
-                    return top && top.workspace && top.workspace.id === ws.id;
-                });
-
-                if (hasWins && ws.id > maxId)
-                    maxId = ws.id;
-
-            }
-        }
-        if (Hyprland.toplevels && Hyprland.toplevels.values) {
-            for (let j = 0; j < Hyprland.toplevels.values.length; j++) {
-                const top = Hyprland.toplevels.values[j];
-                if (top && top.workspace && top.workspace.id > maxId)
-                    maxId = top.workspace.id;
-
-            }
-        }
-        return maxId;
-    }
+    readonly property bool usesNumberedWorkspaces: CompositorService.isHyprland
+    readonly property string outputName: QsWindow.window?.screen?.name ?? ""
+    readonly property var workspaces: CompositorService.workspacesForOutput(outputName)
+    readonly property var activeWsId: CompositorService.activeWorkspaceForOutput(outputName)
+    readonly property int maxOccupiedWsId: workspaces.reduce((maxId, workspace) => {
+        return workspace.hasWindows ? Math.max(maxId, workspace.position) : maxId;
...
```

Line 63:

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
+            if (targetId >= 1 && targetId <= 10)
+                CompositorService.focusWorkspace(targetId);
+        } else {
+            const activeIndex = workspaces.findIndex(workspace => workspace.id === activeWsId);
+            const target = workspaces[activeIndex + direction];
+            if (activeIndex >= 0 && target)
+                CompositorService.focusWorkspace(target.id);
+        }
```

Line 118:

```diff
-                readonly property int wsId: index + 1
-                readonly property bool isVisibleSlot: wsId <= root.visibleWorkspaceCount
-                readonly property var workspace: Hyprland.workspaces.values.find((ws) => {
-                    return ws.id === wsId;
-                })
+                readonly property var workspace: root.usesNumberedWorkspaces
+                    ? root.workspaces.find(entry => entry.position === index + 1)
+                    : root.workspaces[index]
+                readonly property var wsId: root.usesNumberedWorkspaces ? index + 1 : workspace?.id
+                readonly property bool isVisibleSlot: !root.usesNumberedWorkspaces || wsId <= root.visibleWorkspaceCount
```

Line 122:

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
```

Line 182:

```diff
-                    onClicked: Hyprland.dispatch('hl.dsp.focus({workspace=' + wsSlot.wsId + '})')
+                    onClicked: CompositorService.focusWorkspace(wsSlot.wsId)
```

`qml/Modules/Bar/Styles/Convex/ConvexDesktop.qml`

Line 28:

```diff
-    property bool hasFullscreen: (Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.hasFullscreen) ? HyprlandService.isTrueFullscreen : false
+    // Niri places true fullscreen above the top layer. Let it decide when
+    // to cover the frame because windowed fullscreen shares the Wayland flag.
+    property bool hasFullscreen: CompositorService.isHyprland
+        && CompositorService.focusedWorkspaceHasFullscreen && HyprlandService.isTrueFullscreen
```

Line 75:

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

`qml/Modules/KeybindsCheatSheet/KeybindsCheatSheet.qml`

Line 291:

```diff
-        command: ["python3", Quickshell.shellDir + "/Modules/KeybindsCheatSheet/scripts/parse_keybinds.py"]
+        command: ["python3", Quickshell.shellDir + "/Modules/KeybindsCheatSheet/scripts/" + (CompositorService.isNiri ? "parse_niri_keybinds.py" : "parse_keybinds.py")]
```

Line 293:

```diff
-            if (exitCode === 0) {
-                try {
-                    let rawData = JSON.parse(hyprOutput.text);
-                    root.hyprlandData = processKeybindData(rawData);
-                } catch (e) {
-                    console.error("Error parsing Hyprland keybinds: " + e);
-                }
+            if (exitCode !== 0) {
+                root.keybindError = "Could not load keyboard shortcuts.";
+                console.error(keybindStderr.text.trim() || root.keybindError);
+                return;
+            }
+            try {
+                const rawData = JSON.parse(keybindOutput.text);
+                root.keybindData = root.processKeybindData(rawData);
+                if (!root.categories.includes(root.selectedCategory))
+                    root.selectCategory("All");
+            } catch (error) {
+                root.keybindError = "Could not read keyboard shortcuts.";
+                console.error(root.keybindError + " " + error);
```

`qml/Modules/Launcher/LauncherContent.qml`

Line 246:

```diff
-    // Launch through the compositor, exactly like the Hyprland keybinds do.
-    // A child started by the shell itself can die together with the closing
-    // window, which is why terminal apps never showed up before.
-    function launchShell(command) {
-        if (!command)
-            return ;
-
-        let request = Hyprland.usingLua ? "hl.dsp.exec_cmd(" + JSON.stringify(command) + ")" : "exec " + command;
-        Hyprland.dispatch(request);
-    }
-
```

Line 273:

```diff
-        launchShell(command);
+        CompositorService.launchShell(command);
```

Line 285:

```diff
         if (!exec) {
-            launchShell("xdg-open " + quoted);
+            CompositorService.launchShell("xdg-open " + quoted);
             return ;
         command = command.replace(/%[a-zA-Z]/g, "").trim();
-        launchShell(command);
+        CompositorService.launchShell(command);
```

Line 308:

```diff
-            launchShell("kitty --hold -e sh -c " + shellQuote(item.command));
+            CompositorService.launchShell("kitty --hold -e sh -c " + shellQuote(item.command));
```

Line 367:

```diff
         }
-        searchField.forceActiveFocus();
+        initialFocusItem.forceActiveFocus();
```

`qml/Modules/ScreenCapture/ScreenCaptureContent.qml`

Line 90:

```diff
         let scriptPath = Quickshell.shellDir + "/Modules/ScreenCapture/scripts/screenshot.sh";
-        Quickshell.execDetached(["bash", scriptPath, mode]);
```

`qml/Modules/Settings/EffectsSettings/EffectsSettings.qml`

Line 43:

```diff
+        visible: !CompositorService.isNiri
         icon: "hyprland"
```

`qml/Modules/Settings/InputAndClipboardSettings/InputAndClipboardSettings.qml`

Line 87:

```diff
                         icon: "trash"
-                        visible: SettingsService.enabledKbLayouts.length > 1
-                        onClicked: {
-                            let layouts = [...SettingsService.enabledKbLayouts];
-                            let idx = layouts.indexOf(modelData);
-                            if (idx !== -1) {
-                                layouts.splice(idx, 1);
-                                SettingsService.enabledKbLayouts = layouts;
-                            }
-                        }
+                        visible: root.enabledLayouts.length > 1
+                        onClicked: root.saveLayouts(root.enabledLayouts.filter(code => code !== modelData))
                     }
```

Line 101:

```diff
                 let code = root.layoutDefinitions[index - 1].code;
-                if (SettingsService.enabledKbLayouts.indexOf(code) === -1) {
-                    let layouts = [...SettingsService.enabledKbLayouts];
-                    layouts.push(code);
-                    SettingsService.enabledKbLayouts = layouts;
-                }
+                if (!root.enabledLayouts.includes(code))
+                    root.saveLayouts(root.enabledLayouts.concat(code));
 
```


</details>

### Warnings

- Upstream changed the source of Ryoku adapter qml/Core/Services/DisplayProfileService.qml: config/quickshell/Core/Services/DisplayProfileService.qml (Ryoku adapter: night light, keep-awake and game mode through Ryoku&#x27;s Nightlight and Flags.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/HyprlandService.qml: config/quickshell/Core/Services/HyprlandService.qml (Ryoku adapter: compositor state through the Wm facade; compositor configuration is Hub&#x27;s, look switches stay minflair&#x27;s.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/RecorderService.qml: config/quickshell/Core/Services/RecorderService.qml (Ryoku adapter: recording state and control through Ryoku.Recorder.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/SettingsService.qml: config/quickshell/Core/Services/SettingsService.qml (Ryoku adapter: preferences in ~/.config/ryoku/subshells/minflair/settings.json (Hub&#x27;s Subshell settings), legacy file migrated without touching it; fonts, cursor, layouts and scale read from Ryoku.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/SystemStats.qml: config/quickshell/Core/Services/SystemStats.qml (Ryoku adapter: readings from Ryoku.Sysinfo and StatsFeed, claimed only while shown.)
- Upstream changed the source of Ryoku adapter qml/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml: config/quickshell/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml (Ryoku adapter: upstream&#x27;s floating overlay style from fb80e9a, removed upstream in 0529875 while OverlayWindow still selects it; the parts Ryoku offers beside another bar open in it.)

<details>
<summary>8 overlaps settled by the bot</summary>

**both sides&#x27; import changes are in**

- qml/Modules/Bar/BarOverlayWindow.qml:4
- qml/Modules/Bar/Components/Workspaces.qml:4
- qml/Modules/Bar/Styles/Convex/ConvexDesktop.qml:4
- qml/Modules/Launcher/LauncherContent.qml:6

**only the spacing differs**

- qml/Modules/Bar/Components/Workspaces.qml:208

**upstream edited lines Ryoku had removed; they stay out**

- qml/Modules/PowerMenu/PowerMenuContent.qml:19
- qml/Modules/PowerMenu/PowerMenuContent.qml:24
- qml/Modules/PowerMenu/PowerMenuContent.qml:29


</details>

<details>
<summary>5 new files</summary>

- qml/Core/Components/SurfaceBlurRegion.qml
- qml/Core/Windows/DeploymentNotice.qml
- qml/Core/Windows/DeploymentNoticeContent.qml
- qml/Modules/Bar/Components/PanelFocusGrab.qml
- qml/Modules/Settings/Components/NiriSettings.qml

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- config/quickshell/Core/Windows/DeploymentNotice.qml: 1 added or changed, 0 removed or changed
- config/quickshell/Core/Windows/DeploymentNoticeContent.qml: 2 added or changed, 0 removed or changed
- config/quickshell/shell.qml: 1 added or changed, 0 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 54 upstream commits</summary>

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
- [fec664303b71](https://github.com/t4lentles5/minflair/commit/fec664303b710b28bcb04111e3cb4fc1b56e4d5c) — Omar Obregon: fix(update): explicitly reload Quickshell on Niri
- [b1e8945891aa](https://github.com/t4lentles5/minflair/commit/b1e8945891aa3c4cbefa19f2e10bc23c8d957cb3) — Omar Obregon: fix(niri): sync recording indicator with the first frame
- [a0a54657ab2d](https://github.com/t4lentles5/minflair/commit/a0a54657ab2db2838b437d71b6948bd982a7791d) — Omar Obregon: fix(lsp): set rounded borders for hover and signature help handlers
- [ac28d2657c29](https://github.com/t4lentles5/minflair/commit/ac28d2657c29c64c06b1b5d1c4d9945cb8196b97) — Omar Obregon: refactor(readme): update project description and feature list for clarity

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
