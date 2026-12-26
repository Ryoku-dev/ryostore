## Upstream update: iris

- [snowarch/iNiR](https://github.com/snowarch/iNiR): [28365436c2a0 → a2d353216e43](https://github.com/snowarch/iNiR/compare/28365436c2a00d083d29503aacfc0b5b321d67c6...a2d353216e43cf8e225e87da5ace878e190abf00)
- [snowarch/inir-hub](https://github.com/snowarch/inir-hub): [295acfaca01c → 795e08d75798](https://github.com/snowarch/inir-hub/compare/295acfaca01cc44e3bd1994f3e9f4a5001424e1f...795e08d757987498ffd499d3396b8bd95a53f25e)

**2 things Ryoku does not ship, 34 decisions, 155 places to merge by hand in 51 files, 1 problem to fix.** 1109 port files touched, 62 overlaps settled by the bot.

570 new files, most of them in `qml/inir/assets` (418), `qml/inir/modules` (152). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] program `inir`, used by qml/inir/modules/iris/prism/PrismPanel.qml, qml/inir/modules/iris/state/AnimeWatch.qml, qml/inir/modules/iris/bar/IrisIsland.qml and 4 more
- [ ] program `inir-accel`, used by qml/inir/modules/common/ThemePresets.qml

### What changes for people

- a new look, with the old one a click away (#107)
- options in four short pages, in a small floating window
- worn with every panel family, in its own glass
- the bar&#x27;s glass behind Zen Browser
- sand that follows the music or your own drawing
- optionally match the popular version&#x27;s speed
- add a Prism style and a wider number (#101)
- change the speed live while dragging (#95)
- slow down or speed up the music that plays
- integrate rain chances across family faces
- lyrics for slowed and sped up songs
- add iNiR Cast 1.0.1 (address review: clean choices, native discovery, docs)
- ... and 476 more. The full list is in `data/upstream/report.json`.
- Plus 751 fixes, such as: titles are capitalized again

### Decide

**The upstream licence or notice changed**

- [ ] `snowarch/inir-hub:components/inir-cast/LICENSE`, `snowarch/inir-hub:widgets/inir-scope-light/LICENSE`: upstream licence/notice changed

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target timer in services/TimerService.qml

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/inir/GlobalStates.qml` lacks bootGreetingStill, desktopReady, restOpen
- [ ] `qml/inir/modules/common/Appearance.qml` lacks familyNativeGlass, glassBorder, glassTint, liquidEverywhere, umbrielNativeGlass
- [ ] `qml/inir/modules/common/Config.qml` lacks _isQtObject, _plain, family
- [ ] `qml/inir/modules/iris/style/IrisCompositorBlur.qml` lacks background
- [ ] `qml/inir/modules/iris/style/IrisDesign.qml` lacks glassTint, light, surfaceChoice
- [ ] `qml/inir/modules/iris/style/IrisStyle.qml` lacks classicFills, coverMelts, coverRound, lens, liquidGlass, liquidVeil, materialFill, materialRest, materialSheet, oklchOf, partColour, posterGround, quietHover, rinLiquid, tintWash, and 6 more in `data/upstream/conflicts.json`
- [ ] `qml/inir/services/Audio.qml` lacks chooseEventPack, choosePack, eventPackChoices, eventRows, familyPack, packChoices, packLabel, packSource, previewEvent, refreshPacks, soundPack
- [ ] `qml/inir/services/CompositorConfig.qml` lacks appRules, bind, displayFacts, jayActive, jayCompatibility, layoutModes, openJayControlCenter, own, rin, rinOwnBinds, watchDisplays, watchEvery
- [ ] `qml/inir/services/CompositorService.qml` lacks activateJayWorkspaceOnOutput, activeWindowOnOutput, blurRegions, fullscreenStateSupported, isHyprland, isJay, isNiri, isRin, isUmbriel, jayCaptureId, jayWindowCapture, jayWorkspaceWindows, niriNative, workspaceEmptyOnOutput
- [ ] `qml/inir/services/DateTime.qml` lacks uptimeDisplay, uptimeDisplayParts
- [ ] `qml/inir/services/DesktopEditHistory.qml` lacks canRedo, canUndo, cancel, changed, exitPending, finish, optionChanged, requestClose, revertOption, trackBasePaths
- [ ] `qml/inir/services/DesktopEditStage.qml` lacks setAside, setPreparing, setTiles
- [ ] `qml/inir/services/Hub.qml` lacks approveUpdate, authorLinks, installCount, readyUpdates, reviewOf, reviewText, supportLinks
- [ ] `qml/inir/services/MaterialThemeLoader.qml` lacks holdRecolour, releaseRecolour
- [ ] `qml/inir/services/MprisController.qml` lacks selectablePlayers
- [ ] `qml/inir/services/Notifications.qml` lacks gameModeSuppressionActive, open, quietHoursActive, sendTestNotifications
- [ ] `qml/inir/services/RecorderStatus.qml` lacks applyQualityPreset, recordingVideoCodecs, requestRecordingCapabilities
- [ ] `qml/inir/services/TimerService.qml` lacks adjustPomodoroLap
- [ ] `qml/inir/services/Translation.qml` lacks activeTranslations, trLabel
- [ ] `qml/inir/services/Wallhaven.qml` lacks catalogCachedImage, catalogNeedsAgent, fetch, fetchProgress, fetchingKey, isLive, openBrowser, requestCatalogImage, safeImages, wallhavenExclusions
- [ ] `qml/inir/services/Wallpapers.qml` lacks canGoBack, canGoForward, checkPlaces, clearGlyphPhase, clearVideoSource, configuredTransitionDuration, familyTarget, fileRevisions, folderInfo, folderPinned, getExpectedThumbnailPath, glyphPhases, imageFillFor, internalPreviewMonitor, internalPreviewPath, and 20 more in `data/upstream/conflicts.json`
- [ ] `qml/inir/services/Weather.qml` lacks probability, rainChance, rainLabel, withRain
- [ ] `qml/inir/services/deferred/AnimeService.qml` lacks coverSource

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/inir/modules/iris/edit/IrisShelfOptions.qml`

**A type these files use was removed or moved**

- [ ] `qml/inir/modules/iris/background/IrisBackground.qml`: uses WallpaperGlyphs, which upstream moved to qml/inir/modules/common/glyph/WallpaperGlyphs.qml

**Not allowed by the store's checks**

- [ ] `qml/inir/modules/common/widgets/WallpaperVideoTransition.qml`: &#x27;Qt.resolvedUrl(&quot;wallpaperTransitions/&quot; + shaderName + &quot;.frag.qsb&quot;)&#x27; may load each of qml/inir/modules/common/widgets/wallpaperTransitions/Doom.frag.qsb, qml/inir/modules/common/widgets/wallpaperTransitions/Peel.frag.qsb and 23 more, which part &#x27;bar&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27; and 133 more does not hold
- [ ] `qml/inir/modules/iris/prism/controls/PrismModes.qml`: relative import &#x27;root:modules/common/glyph/GlyphArt.js&#x27; must be relative to the item
- [ ] `qml/inir/modules/iris/prism/model/PrismModel.qml`: &#x27;Qt.resolvedUrl(&quot;../../settings/&quot; + dress.view)&#x27; may load each of qml/inir/modules/iris/settings/IrisSettingsOverlay.qml, qml/inir/modules/iris/settings/IrisSketches.js, which part &#x27;bar&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27; and 133 more does not hold
- [ ] `qml/inir/modules/iris/screens/IrisRest.qml`: QML module &#x27;inir.modules.shared.rest&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/inir/modules/iris/settings/IrisWindowRules.qml`: calls niri directly (niri msg)

**Files the bot could not read or place**

- [ ] `qml/inir/assets/wallpapers/120523661_p0.jpg`: Mapped file is over the 4 MiB limit or missing from the verified archive: assets/wallpapers/120523661_p0.jpg

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve iris <file>`; it takes the paths of the decisions too.

- [ ] `qml/inir/modules/common/Directories.qml`: line 49, 117
- [ ] `qml/inir/modules/common/ThemePresets.qml`: line 3455, 3463, 3466
- [ ] `qml/inir/modules/common/functions/Session.qml`: line 19, 38, 63, 68, 81
- [ ] `qml/inir/modules/common/functions/ShellExec.qml`: line 73
- [ ] `qml/inir/modules/common/models/quickToggles/CloudflareWarpToggle.qml`: line 101
- [ ] `qml/inir/modules/common/models/quickToggles/ScreenSnipToggle.qml`: line 24
- [ ] `qml/inir/modules/common/widgets/CavaSpectrum.qml`: line 27
- [ ] `qml/inir/modules/common/widgets/CircularProgress.qml`: line 31
- [ ] `qml/inir/modules/common/widgets/ContextMenu.qml`: line 78, 175
- [ ] `qml/inir/modules/common/widgets/LiveWindowCapture.qml`: line 33
- [ ] `qml/inir/modules/common/widgets/LiveWindowCaptureView.qml`: line 12
- [ ] `qml/inir/modules/common/widgets/LiveWindowCropView.qml`: line 11
- [ ] `qml/inir/modules/common/widgets/ThumbnailImage.qml`: line 32, 64, 93, 123, 136
- [ ] `qml/inir/modules/mediaControls/MediaControls.qml`: line 54
- [ ] `qml/inir/modules/regionSelector/RegionSelectorRouter.qml`: line 14, 24, 51
- [ ] `qml/inir/modules/iris/ShellIrisPanelsImpl.qml`: line 56, 158, 184, 207, 240, 306
- [ ] `qml/inir/modules/iris/background/IrisDesktopActions.qml`: line 37, 39, 41, 43, 45, 47, 49
- [ ] `qml/inir/modules/iris/bar/IrisBar.qml`: line 1028, 1037, 1144, 1414
- [ ] `qml/inir/modules/iris/bar/IrisIsland.qml`: line 462, 1195, 3783
- [ ] `qml/inir/modules/iris/bar/island/IslandBarZones.qml`: line 83, 863, 880, 937
- [ ] `qml/inir/modules/iris/bar/island/IslandDesktopPage.qml`: line 183, 559, 653
- [ ] `qml/inir/modules/iris/bar/island/designs/ledger/Desktop.qml`: line 274
- [ ] `qml/inir/modules/iris/bar/island/designs/tiles/Desktop.qml`: line 308
- [ ] `qml/inir/modules/iris/components/IrisArtwork.qml`: line 33, 46
- [ ] `qml/inir/modules/iris/components/IrisColumnStrip.qml`: line 19, 30, 35, 72, 110
- [ ] `qml/inir/modules/iris/components/IrisGlassEdge.qml`: line 17
- [ ] `qml/inir/modules/iris/control/IrisControlGrid.qml`: line 420
- [ ] `qml/inir/modules/iris/control/IrisQuickPanel.qml`: line 226
- [ ] `qml/inir/modules/iris/dock/IrisDock.qml`: 12 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/inir/modules/iris/edit/IrisEditBar.qml`: line 717
- [ ] `qml/inir/modules/iris/edit/IrisEditRows.qml`: line 93
- [ ] `qml/inir/modules/iris/notificationPopup/IrisBanners.qml`: line 26, 112
- [ ] `qml/inir/modules/iris/notificationPopup/IrisNotificationPopup.qml`: line 101
- [ ] `qml/inir/modules/iris/onScreenDisplay/IrisOSD.qml`: line 37
- [ ] `qml/inir/modules/iris/palette/IrisPalette.qml`: line 1026, 1168, 1275, 1282, 1343
- [ ] `qml/inir/modules/iris/pieces/IrisPieces.qml`: line 72, 79, 238
- [ ] `qml/inir/modules/iris/preview/IrisGroupPreview.qml`: line 131
- [ ] `qml/inir/modules/iris/preview/scenes/BarZonesScene.qml`: line 80
- [ ] `qml/inir/modules/iris/settings/IrisAboutPage.qml`: line 36, 42, 100, 138
- [ ] `qml/inir/modules/iris/settings/IrisOptions.qml`: line 19, 335, 967, 969, 993, 1042, 1078, 1094, 1104, 1124, 1144, 1227, 1323, 1374, 1407, 1506, 1641, 1655, 1915, 1927, 1939, 1946, 2093, 2103, 2115, 2383, 2454, 2787, 2805
- [ ] `qml/inir/modules/iris/settings/IrisShortcutsPage.qml`: line 37, 55, 204, 246, 465, 572
- [ ] `qml/inir/modules/iris/settings/IrisThemes.qml`: line 225
- [ ] `qml/inir/modules/iris/settings/IrisWallpaperCard.qml`: line 82
- [ ] `qml/inir/modules/iris/sidebar/IrisSidebarSection.qml`: line 1034, 1417
- [ ] `qml/inir/modules/iris/stage/IrisCardContent.qml`: line 656, 660, 689, 711, 717, 736, 1345
- [ ] `qml/inir/modules/iris/wallpaper/IrisWallpaperPicker.qml`: line 29
- [ ] `qml/inir/modules/iris/wallpaper/WallpaperEngine.qml`: line 749
- [ ] `qml/inir/modules/iris/widgets/IrisDayFace.qml`: line 129
- [ ] `qml/inir/modules/iris/widgets/IrisNowPlayingFace.qml`: line 500, 649
- [ ] `qml/inir/modules/iris/widgets/IrisWidgetFace.qml`: line 204, 260, 262
- [ ] `qml/inir/modules/iris/widgets/IrisWidgetGallery.qml`: line 80

<details>
<summary>What upstream changed at each place</summary>

`qml/inir/modules/common/Directories.qml`

Line 49:

```diff
     property string scriptPath: Quickshell.shellPath("scripts")
+    // The inir binary (inir-cli), required (docs/adr/0007). The launcher that starts the shell names it (INIR_CLI); a
+    // shell started any other way reaches it through this tree's launcher, which hands over to it.
+    readonly property string inir: Quickshell.env("INIR_CLI") || Quickshell.shellPath("scripts/inir")
```

Line 117:

```diff
     property string generatedAppPalettePath: `${Directories.stateUserPath}/generated/app-palette.json`
+    property string generatedAppLookPath: `${Directories.stateUserPath}/generated/app-look.json`
     property string generatedTerminalPalettePath: `${Directories.stateUserPath}/generated/terminal.json`
     property string screenshotTemp: "/tmp/quickshell/media/screenshot"
-    property string wallpaperSwitchScriptPath: `${Directories.scriptsPath}/colors/switchwall.sh`
+    readonly property string shellRootPath: FileUtils.trimFileProtocol(Quickshell.shellPath(""))
+    readonly property string colorsPath: `${shellRootPath}/defaults/colors`
+    readonly property string accelPath: Quickshell.env("INIR_ACCEL") || `${FileUtils.trimFileProtocol(genericData)}/inir/accel/current/inir-accel`
+    readonly property var wallpaperSwitchCommand: [accelPath, "switchwall-native", shellRootPath]
+    // Compatibility for already-installed Hub components; built-in callers use the native command.
+    readonly property string wallpaperSwitchScriptPath: `${scriptsPath}/lib/switchwall`
     property string defaultAiPrompts: Quickshell.shellPath("defaults/ai/prompts")
     property string aiChats: `${Directories.stateUserPath}/ai/chats`
-    property string aiTranslationScriptPath: `${Directories.scriptsPath}/ai/gemini-translate.sh`
-    property string recordScriptPath: `${Directories.scriptsPath}/videos/record.sh`
-    property string recorderPidsScriptPath: `${Directories.scriptsPath}/videos/recorder-pids.sh`
+    readonly property var recordCommand: [Directories.inir, "__record-gsr"]
+    readonly property var recorderPidsCommand: [Directories.inir, "__recorder-gsr-pids"]
```

`qml/inir/modules/common/ThemePresets.qml`

Line 3455:

```diff
+    // A palette's ink as its author drew it, unless it cannot be read on its own ground: then the same hue moves just far
+    // enough (Latte's lilac words on a pale container stood at 2:1).
+    readonly property var inkGrounds: ({
+        m3onPrimary: "m3primary", m3onPrimaryContainer: "m3primaryContainer",
+        m3onSecondary: "m3secondary", m3onSecondaryContainer: "m3secondaryContainer",
+        m3onTertiary: "m3tertiary", m3onTertiaryContainer: "m3tertiaryContainer",
+        m3onSurfaceVariant: "m3surfaceContainer"
+    })
+    function readableInks(colorsObj) {
+        const next = Object.assign({}, colorsObj);
+        for (const ink in root.inkGrounds) {
+            const ground = next[root.inkGrounds[ink]];
+            if (next[ink] && ground && !ColorUtils.meetsWcagAA(next[ink], ground))
+                next[ink] = ColorUtils.ensureReadable(next[ink], ground).toString();
+        }
+        return next;
+    }
+
```

Line 3463:

```diff
         var shouldSoften = (Config.options?.appearance?.softenColors ?? true) && (id !== "custom");
-        var c = shouldSoften ? softenColors(cSource) : cSource;
+        var c = readableInks(shouldSoften ? softenColors(cSource) : cSource);
 
         const m3 = Appearance.m3colors;
+        // The shell's copy, with the accent and the third colour traded when asked; colors.json keeps the preset.
+        const s = MaterialThemeLoader.swapAccents ? MaterialThemeLoader.swappedAccents(c) : c;
         
-        m3.darkmode = c.darkmode;
-        m3.transparent = c.transparent ?? false;
-        m3.m3background = c.m3background;
-        m3.m3onBackground = c.m3onBackground;
-        m3.m3surface = c.m3surface;
-        m3.m3surfaceDim = c.m3surfaceDim;
-        m3.m3surfaceBright = c.m3surfaceBright;
-        m3.m3surfaceContainerLowest = c.m3surfaceContainerLowest;
-        m3.m3surfaceContainerLow = c.m3surfaceContainerLow;
-        m3.m3surfaceContainer = c.m3surfaceContainer;
-        m3.m3surfaceContainerHigh = c.m3surfaceContainerHigh;
-        m3.m3surfaceContainerHighest = c.m3surfaceContainerHighest;
-        m3.m3onSurface = c.m3onSurface;
-        m3.m3surfaceVariant = c.m3surfaceVariant;
-        m3.m3onSurfaceVariant = c.m3onSurfaceVariant;
-        m3.m3inverseSurface = c.m3inverseSurface;
-        m3.m3inverseOnSurface = c.m3inverseOnSurface;
-        m3.m3outline = c.m3outline;
-        m3.m3outlineVariant = c.m3outlineVariant;
-        m3.m3shadow = c.m3shadow;
-        m3.m3scrim = c.m3scrim;
-        m3.m3surfaceTint = c.m3surfaceTint;
-        m3.m3primary = c.m3primary;
-        m3.m3onPrimary = c.m3onPrimary;
-        m3.m3primaryContainer = c.m3primaryContainer;
-        m3.m3onPrimaryContainer = c.m3onPrimaryContainer;
-        m3.m3inversePrimary = c.m3inversePrimary;
-        m3.m3secondary = c.m3secondary;
-        m3.m3onSecondary = c.m3onSecondary;
-        m3.m3secondaryContainer = c.m3secondaryContainer;
-        m3.m3onSecondaryContainer = c.m3onSecondaryContainer;
-        m3.m3tertiary = c.m3tertiary;
...
```

Line 3466:

```diff
         
-        // Fan out to the same pipeline used by wallpaper auto-generation so
-        // terminals/editors/chrome/spicetify/sddm/steam/pear stay in sync.
-        // Delay: _writeDebounce (60ms) + bash write must finish before
-        // applycolor.sh reads the generated JSON files.
-        // restart() coalesces the double-call from setTheme + onCurrentThemeChanged.
-        if (enableAppsAndShell || enableTerminal) {
-            _delayedExternalApplyTimer.restart();
-        }
-    }
-
-    Timer {
-        id: _delayedExternalApplyTimer
-        interval: 250  // > _writeDebounce (60ms) + bash write time, with margin
-        repeat: false
-        running: false
-        // MaterialThemeLoader owns the applycolor.sh run: it applies the active
-        // global style's surface ramp to app-palette.json first, and its own
-        // debounce collapses this with the colors.json watcher firing on the
-        // very files _doWriteGeneratedFiles just wrote.
-        onTriggered: MaterialThemeLoader.requestExternalApply()
+        if (enableAppsAndShell || enableTerminal)
+            MaterialThemeLoader.requestExternalApply();
     }
     
-    function generateColorsJson(c) {
+    function generateColorsJson(c, id, applyExternal) {
         _log("[ThemePresets] Generating colors.json for preset theme");
         const terminalJsonStr = JSON.stringify(terminalJson, null, 2);
-        const themeMetaStr = JSON.stringify(buildThemeMeta(c), null, 2);
+        const themeMetaStr = JSON.stringify(buildThemeMeta(c, id), null, 2);
         const scssStr = generateScssFromColors(c);
 
-        // Write all generated files in one atomic bash process.
-        // FileView.setText() drops async write operations when called rapidly
-        // (applyPreset runs 2-3x on startup), causing preset colors to never
-        // reach disk — external apps then read stale wallpaper colors.
-        _writeGeneratedFiles(colorsJsonStr, paletteJsonStr, appPaletteJsonStr, terminalJsonStr, themeMetaStr, scssStr, chromiumRgb);
-
-        if ((Config.options?.appearance?.wallpaperTheming?.enableVesktop ?? true) !== false) {
...
```

`qml/inir/modules/common/functions/Session.qml`

Line 19:

```diff
         repeat: false
-        onTriggered: {
-            if (CompositorService.isNiri) {
-                Quickshell.execDetached(["niri", "msg", "action", "power-off-monitors"])
-            } else if (CompositorService.isHyprland) {
-                Quickshell.execDetached(["hyprctl", "dispatch", "dpms", "off"])
-            }
-        }
+        onTriggered: CompositorService.powerOffMonitors()
     }
```

Line 38:

```diff
-        Quickshell.execDetached(["/bin/sh", "-c", root.powerActionScript, "sh"].concat(args))
+        Quickshell.execDetached([Directories.inir, "__power", ...args])
```

Line 63:

```diff
-    function closeAllWindows() {
-        // Sólo tiene sentido en sesiones Hyprland; en Niri no hay HyprlandData
-        if (!CompositorService.isHyprland)
-            return;
-
-        HyprlandData.windowList.map(w => w.pid).forEach(pid => {
-            Quickshell.execDetached(["kill", pid]);
-        });
-    }
-
```

Line 68:

```diff
-        Quickshell.execDetached([Quickshell.shellPath("scripts/inir"), "lock", "activate"]);
+        ShellExec.ipc("lock", "activate");
```

Line 81:

```diff
-        if (CompositorService.isNiri) {
-            NiriService.quit();
-            return;
-        }
-
-        closeAllWindows();
-        Quickshell.execDetached(["pkill", "-i", "Hyprland"]);
+        NiriService.quit();
```

`qml/inir/modules/common/functions/ShellExec.qml`

Line 73:

```diff
         const workDir = String(workingDirectory ?? "").trim()
+
+        // The compositor (Niri or Umbriel) starts it, exactly as it starts a keybind's command: from the session's
+        // own environment (never the shell's Qt scaling, allocator or GPU policy), in the compositor's transient
+        // scope, with an activation token. The shell writes one line to the socket it already holds: no shell, no
+        // environment rebuild and no systemd-run round trip before the app runs (~60 ms a launch before). For Path= entries,
+        // the native CLI sets the working directory before exec.
+        const command = workDir.length > 0
+            ? [Directories.inir, "__exec-at", workDir, ...argv]
+            : argv
+        // Java (AWT) apps on xwayland-satellite draw blank windows without it. The compositor's environment carries it
+        // on fresh installs (the launcher mirrors Niri's into the shell); an older config lacks it, so the launch adds it.
+        const spawned = String(Quickshell.env("_JAVA_AWT_WM_NONREPARENTING") ?? "").length > 0
+            ? command
+            : ["env", "_JAVA_AWT_WM_NONREPARENTING=1", ...command]
+        if (NiriService.spawn(spawned))
+            return
+
+        // No compositor socket is open (another compositor, or it is still connecting): start it from here.
         // A transient scope, never a service. Launchers like zeditor and
         // gone and a fallback there would relaunch it.
-        const script = `
-            # Rebuild the application-facing environment from the live user
-            # session. Quickshell intentionally carries shell-only Qt scaling,
-            # rendering and optional GPU policy that must not leak into apps.
-            # The socket exists only while the user manager runs: a probe that
-            # times out means a busy manager, still systemd, and an app left out
-            # of its scope would die with the shell's own unit.
-            manager_env=""
-            systemd_user_manager_usable=false
-            if [ -S "\${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/systemd/private" ] &&
-               command -v systemctl >/dev/null && command -v timeout >/dev/null; then
-                manager_env="$(timeout 3s systemctl --user show-environment 2>/dev/null)"
-                case $? in 0|124) systemd_user_manager_usable=true ;; esac
-            fi
-
-            manager_value() {
-                [ -n "$manager_env" ] || return 0
-                while IFS='=' read -r _key _entry_value; do
-                    [ "$_key" = "$1" ] || continue
...
```

`qml/inir/modules/common/models/quickToggles/CloudflareWarpToggle.qml`

Line 101:

```diff
-        command: ["/bin/sh", "-c", root.warpCliPath + " status"]
+        command: [root.warpCliPath, "status"]
```

`qml/inir/modules/common/models/quickToggles/ScreenSnipToggle.qml`

Line 24:

```diff
-            Quickshell.execDetached([Quickshell.shellPath("scripts/inir"), "region", "screenshot"]);
+            ShellExec.ipc("region", "screenshot");
```

The other places are in `data/upstream/conflicts.json`.

</details>

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/iris/qml/inir/modules/iris/prism/model/PrismModel.qml:110: &#x27;Qt.resolvedUrl(&quot;../../settings/&quot; + dress.view)&#x27; may load each of qml/inir/modules/iris/settings/IrisSettingsOverlay.qml, qml/inir/modules/iris/settings/IrisSketches.js and 2 more, which part &#x27;bar&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27; and 133 more does not hold

### Warnings

- Upstream changed the source of Ryoku adapter qml/inir/GlobalStates.qml: GlobalStates.qml (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/colors/targets/umbriel.json: defaults/colors/targets/umbriel.json (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/modules/common/Appearance.qml: modules/common/Appearance.qml (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/modules/common/Config.qml: modules/common/Config.qml (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/modules/common/glyph/qmldir: modules/common/glyph/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/modules/common/qmldir: modules/common/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/modules/common/widgets/qmldir: modules/common/widgets/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/modules/mediaControls/components/qmldir: modules/shared/mediaControls/components/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/modules/mediaControls/presets/qmldir: modules/shared/mediaControls/presets/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/accounts/set-avatar.sh: scripts/accounts/set-avatar.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/audio/easyeffects-eq.sh: scripts/audio/easyeffects-eq.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/capture-windows-umbriel.sh: scripts/capture-windows-umbriel.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/capture-windows.sh: scripts/capture-windows.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/clipboard-copy.sh: scripts/clipboard-copy.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/colors/link-bundled-fonts.sh: scripts/colors/link-bundled-fonts.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/colors/modules/15-umbriel.sh: scripts/colors/modules/15-umbriel.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/colors/sync-system-fonts.sh: scripts/colors/sync-system-fonts.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/innertube-runtime.sh: scripts/innertube-runtime.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/install-japanese-dictionary.sh: scripts/install-japanese-dictionary.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/japanese-dictionary.py: scripts/japanese-dictionary.py (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/launch-privileged-gui.sh: scripts/launch-privileged-gui.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/lib/apply-gtk-theme.sh: scripts/lib/apply-gtk-theme.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/lib/apply-targets.sh: scripts/lib/apply-targets.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/lib/color-module-runtime.sh: scripts/lib/color-module-runtime.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/lib/compositor.sh: scripts/lib/compositor.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/lib/ipc.json: scripts/lib/ipc.json (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/lib/keyboard-backlight.sh: scripts/lib/keyboard-backlight.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/lib/link-bundled-fonts.sh: scripts/lib/link-bundled-fonts.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/lib/runit-session.sh: scripts/lib/runit-session.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/lib/switchwall: scripts/lib/switchwall (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/musicRecognition/recognize-music.sh: scripts/musicRecognition/recognize-music.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/ocr-runner.sh: scripts/ocr-runner.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/restart-shell.sh: scripts/restart-shell.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/translate-ocr.sh: scripts/translate-ocr.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/videos/recorder-pids.sh: scripts/videos/recorder-pids.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/videos/video-playback-copy.sh: scripts/videos/video-playback-copy.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/yt-dlp-runtime.sh: scripts/yt-dlp-runtime.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/scripts/ytmusic_auth.py: scripts/ytmusic_auth.py (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/services/AppSearch.qml: services/AppSearch.qml (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/inir/services/Audio.qml: services/Audio.qml (Ryoku adapter (protected in schema 1).)
- ... and 94 more. The full list is in `data/upstream/report.json`.

<details>
<summary>62 overlaps settled by the bot</summary>

**both sides changed different words**

- qml/inir/modules/common/Directories.qml:58
- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:137
- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:146
- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:191
- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:199
- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:215
- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:251
- qml/inir/modules/iris/background/IrisDesktopActions.qml:88
- qml/inir/modules/iris/bar/IrisBar.qml:1045
- qml/inir/modules/iris/bar/island/IslandActivityPage.qml:301
- qml/inir/modules/iris/bar/island/IslandBarZones.qml:955
- qml/inir/modules/iris/bar/island/IslandDesktopPage.qml:644
- qml/inir/modules/iris/bar/island/IslandLiveGrid.qml:212
- qml/inir/modules/iris/bar/island/IslandShelfPage.qml:206
- qml/inir/modules/iris/control/IrisControlOptions.qml:276
- qml/inir/modules/iris/control/IrisQuickPanel.qml:70
- qml/inir/modules/iris/pieces/IrisPieces.qml:51
- qml/inir/modules/iris/settings/IrisOptions.qml:698
- qml/inir/modules/iris/settings/IrisOptions.qml:1091
- qml/inir/modules/iris/settings/IrisOptions.qml:1140
- qml/inir/modules/iris/settings/IrisOptions.qml:1206
- qml/inir/modules/iris/settings/IrisOptions.qml:1317
- qml/inir/modules/iris/settings/IrisOptions.qml:1481
- qml/inir/modules/iris/settings/IrisOptions.qml:1847
- qml/inir/modules/iris/settings/IrisOptions.qml:2041
- qml/inir/modules/iris/settings/IrisOptions.qml:2057
- qml/inir/modules/iris/settings/IrisOptions.qml:2109
- qml/inir/modules/iris/settings/IrisOptions.qml:2123
- qml/inir/modules/iris/settings/IrisOptions.qml:2225
- qml/inir/modules/iris/settings/IrisOptions.qml:2250
- qml/inir/modules/iris/settings/IrisOptions.qml:2458
- qml/inir/modules/iris/settings/IrisOptions.qml:2472
- qml/inir/modules/iris/settings/IrisOptions.qml:2799
- qml/inir/modules/iris/settings/IrisShortcutsPage.qml:242
- qml/inir/modules/iris/settings/IrisThemes.qml:169
- qml/inir/modules/iris/settings/IrisThemes.qml:413
- qml/inir/modules/iris/settings/IrisThemes.qml:416
- qml/inir/modules/iris/settings/IrisThemes.qml:435
- qml/inir/modules/iris/settings/IrisThemes.qml:465
- qml/inir/modules/iris/settings/IrisThemes.qml:556
- qml/inir/modules/iris/settings/IrisWallpaperCard.qml:71
- qml/inir/modules/iris/stage/IrisCardContent.qml:729
- qml/inir/modules/iris/widgets/IrisNowPlayingFace.qml:690
- qml/inir/modules/iris/widgets/IrisWeatherFace.qml:233

**both sides&#x27; import changes are in**

- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:8
- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:11
- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:12
- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:17
- qml/inir/modules/iris/ShellIrisPanelsImpl.qml:19
- qml/inir/modules/iris/bar/IrisBar.qml:19
- qml/inir/modules/iris/bar/IrisIsland.qml:12
- qml/inir/modules/iris/components/IrisArtwork.qml:3
- qml/inir/modules/iris/components/IrisGlassEdge.qml:4
- qml/inir/modules/iris/preview/scenes/BarZonesScene.qml:4
- qml/inir/modules/iris/session/IrisSessionScreen.qml:16
- qml/inir/modules/iris/settings/IrisOptions.qml:1402
- qml/inir/modules/iris/settings/IrisOptions.qml:1479
- qml/inir/modules/iris/sidebar/IrisSidebarSection.qml:10
- qml/inir/modules/iris/widgets/IrisWidgetControls.qml:12

**upstream edited lines Ryoku had removed; they stay out**

- qml/inir/modules/iris/orbit/IrisOrbitThumb.qml:62
- qml/inir/modules/iris/settings/IrisOptions.qml:400
- qml/inir/modules/iris/stage/IrisCardContent.qml:653


</details>

<details>
<summary>570 new files</summary>

- qml/inir/assets/icons/aerynos-symbolic.svg
- qml/inir/assets/sounds/README.md
- qml/inir/assets/sounds/arcade/batteryCritical.oga
- qml/inir/assets/sounds/arcade/batteryFull.oga
- qml/inir/assets/sounds/arcade/batteryLow.oga
- qml/inir/assets/sounds/arcade/boot.oga
- qml/inir/assets/sounds/arcade/close.oga
- qml/inir/assets/sounds/arcade/deviceAdded.oga
- qml/inir/assets/sounds/arcade/deviceRemoved.oga
- qml/inir/assets/sounds/arcade/error.oga
- qml/inir/assets/sounds/arcade/lock.oga
- qml/inir/assets/sounds/arcade/login.oga
- qml/inir/assets/sounds/arcade/navigate.oga
- qml/inir/assets/sounds/arcade/notification.oga
- qml/inir/assets/sounds/arcade/notificationCritical.oga
- qml/inir/assets/sounds/arcade/open.oga
- qml/inir/assets/sounds/arcade/pomodoroDone.oga
- qml/inir/assets/sounds/arcade/powerPlug.oga
- qml/inir/assets/sounds/arcade/powerUnplug.oga
- qml/inir/assets/sounds/arcade/screenshot.oga
- qml/inir/assets/sounds/arcade/select.oga
- qml/inir/assets/sounds/arcade/timerDone.oga
- qml/inir/assets/sounds/arcade/toggleOff.oga
- qml/inir/assets/sounds/arcade/toggleOn.oga
- qml/inir/assets/sounds/arcade/volume.oga
- qml/inir/assets/sounds/aurora/batteryCritical.oga
- qml/inir/assets/sounds/aurora/batteryFull.oga
- qml/inir/assets/sounds/aurora/batteryLow.oga
- qml/inir/assets/sounds/aurora/boot.oga
- qml/inir/assets/sounds/aurora/close.oga
- qml/inir/assets/sounds/aurora/deviceAdded.oga
- qml/inir/assets/sounds/aurora/deviceRemoved.oga
- qml/inir/assets/sounds/aurora/error.oga
- qml/inir/assets/sounds/aurora/lock.oga
- qml/inir/assets/sounds/aurora/login.oga
- qml/inir/assets/sounds/aurora/navigate.oga
- qml/inir/assets/sounds/aurora/notification.oga
- qml/inir/assets/sounds/aurora/notificationCritical.oga
- qml/inir/assets/sounds/aurora/open.oga
- qml/inir/assets/sounds/aurora/pomodoroDone.oga
- qml/inir/assets/sounds/aurora/powerPlug.oga
- qml/inir/assets/sounds/aurora/powerUnplug.oga
- qml/inir/assets/sounds/aurora/screenshot.oga
- qml/inir/assets/sounds/aurora/select.oga
- qml/inir/assets/sounds/aurora/timerDone.oga
- qml/inir/assets/sounds/aurora/toggleOff.oga
- qml/inir/assets/sounds/aurora/toggleOn.oga
- qml/inir/assets/sounds/aurora/volume.oga
- qml/inir/assets/sounds/crystal/batteryCritical.oga
- qml/inir/assets/sounds/crystal/batteryFull.oga
- qml/inir/assets/sounds/crystal/batteryLow.oga
- qml/inir/assets/sounds/crystal/boot.oga
- qml/inir/assets/sounds/crystal/close.oga
- qml/inir/assets/sounds/crystal/deviceAdded.oga
- qml/inir/assets/sounds/crystal/deviceRemoved.oga
- qml/inir/assets/sounds/crystal/error.oga
- qml/inir/assets/sounds/crystal/lock.oga
- qml/inir/assets/sounds/crystal/login.oga
- qml/inir/assets/sounds/crystal/navigate.oga
- qml/inir/assets/sounds/crystal/notification.oga
- ... and 510 more. The full list is in `data/upstream/report.json`.

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- GlobalStates.qml: 0 added or changed, 1 removed or changed
- modules/shared/cheatsheet/CheatsheetKeybinds.qml: 2 added or changed, 0 removed or changed
- modules/shared/regionSelector/RegionSelectorRouter.qml: 0 added or changed, 6 removed or changed
- services/Brightness.qml: 0 added or changed, 1 removed or changed
- services/HyprlandModel.js: 1 added or changed, 0 removed or changed
- services/Idle.qml: 1 added or changed, 0 removed or changed
- snowarch/inir-hub:families/iris/control/IrisControlCenter.qml: 0 added or changed, 1 removed or changed
- snowarch/inir-hub:families/iris/dock/IrisDock.qml: 0 added or changed, 1 removed or changed
- snowarch/inir-hub:families/iris/edit/IrisEditBar.qml: 2 added or changed, 0 removed or changed
- snowarch/inir-hub:families/iris/edit/IrisEditStage.qml: 10 added or changed, 0 removed or changed
- snowarch/inir-hub:families/iris/edit/IrisWidgetBar.qml: 4 added or changed, 3 removed or changed
- snowarch/inir-hub:families/iris/orbit/IrisOrbit.qml: 0 added or changed, 2 removed or changed
- snowarch/inir-hub:families/iris/palette/IrisPalette.qml: 0 added or changed, 2 removed or changed
- snowarch/inir-hub:families/iris/stage/IrisStage.qml: 0 added or changed, 1 removed or changed
- snowarch/inir-hub:families/iris/wallpaper/IrisWallpaperPicker.qml: 0 added or changed, 2 removed or changed
- snowarch/inir-hub:families/iris/wallpaper/WallpaperEngine.qml: 0 added or changed, 1 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 1980 upstream commits</summary>

- [cb71d0538233](https://github.com/snowarch/iNiR/commit/cb71d0538233cab45c8fda837259fd0f78766344) — snowarch: fix(ai): no keyless zen lane, it answers only opencode
- [c2187283d657](https://github.com/snowarch/iNiR/commit/c2187283d6573d9709e9c415d4a9d873b293e94e) — snowarch: fix(ai): cerebras is a paid key now
- [8c04e209dba6](https://github.com/snowarch/iNiR/commit/8c04e209dba6f2a2119d45917b70ee6bddf0488c) — snowarch: fix(search): strip accents in qt&#x27;s js engine
- [c3b37fc7af46](https://github.com/snowarch/iNiR/commit/c3b37fc7af46d5ac4c8effda8df0d6c44b68d445) — snowarch: feat(settings): a door to change settings with undo
- [48fb0a07aeba](https://github.com/snowarch/iNiR/commit/48fb0a07aeba2b52cdc371b02bbb23cff7b52a4a) — snowarch: feat(settings): quiet requests and undo by id
- [de46d9054df9](https://github.com/snowarch/iNiR/commit/de46d9054df96e33ff9490c72d1f7b87531a23a0) — snowarch: feat(settings): find scores each hit, quiet index cache
- [bdc94b28bb51](https://github.com/snowarch/iNiR/commit/bdc94b28bb51636bbf3ad1403b5e4aaa03618923) — snowarch: perf(background): one wallpaper decode, meters ease less
- [780d5ed50f21](https://github.com/snowarch/iNiR/commit/780d5ed50f212da26a8cd8f90f2b564f497390a0) — snowarch: perf(overview): media clock ticks only while shown
- [e8bc85a084c2](https://github.com/snowarch/iNiR/commit/e8bc85a084c2706bb27af80062c231e96dec0295) — snowarch: perf(background): image drop choice builds on first drop
- [1d32906ffcaa](https://github.com/snowarch/iNiR/commit/1d32906ffcaa0238dbe4f2eaa99e295415c07a73) — snowarch: chore(settings): drop the settings door
- [4c59a9f93070](https://github.com/snowarch/iNiR/commit/4c59a9f93070bd7d4ab05a20c10c1f3c6e180815) — snowarch: fix(edit): the card zooms once its parts are made
- [33efa1ee585c](https://github.com/snowarch/iNiR/commit/33efa1ee585cf6acf2671473a771c82e6e9db932) — snowarch: perf(gamemode): fullscreen settles before the wallpaper goes
- [fa195e4f5e11](https://github.com/snowarch/iNiR/commit/fa195e4f5e1194564c49a8eeffa1aa4803a29f5a) — snowarch: fix(update): only what the person installed comes from the hub
- [bd835fb18710](https://github.com/snowarch/iNiR/commit/bd835fb1871056a9f754b174d5f326f6d150ebc9) — snowarch: fix(update): what an update brought unasked goes, once
- [4920ade8c8d0](https://github.com/snowarch/iNiR/commit/4920ade8c8d0d7fbfd951b2c307f15fec8153b6e) — snowarch: build(prebuilt): qs-rs 0.1.9
- [7cf6a8de6b8b](https://github.com/snowarch/iNiR/commit/7cf6a8de6b8badb672e98c6fa241533f625b9080) — snowarch: docs(changelog): 3.1.2 notes and pictures
- [7a6708c7471f](https://github.com/snowarch/iNiR/commit/7a6708c7471ffd49e824f1f49c3880eedd7dff1d) — snowarch: chore(release): prepare 3.1.2
- [703ca7776574](https://github.com/snowarch/iNiR/commit/703ca7776574ca6545dd758452fc922ae12a58fb) — snowarch: docs(changelog): settings where you look for it
- [a39f942b804f](https://github.com/snowarch/iNiR/commit/a39f942b804fc963d8f2222117117a9691ed9ba8) — snowarch: docs(changelog): 3.1.2 opens on what it adds
- [7077f77478e5](https://github.com/snowarch/iNiR/commit/7077f77478e5d244f93df986754ca19dee652b6b) — snowarch: docs(release): 3.1.2 pictures show today&#x27;s settings
- [ec4a01619adb](https://github.com/snowarch/iNiR/commit/ec4a01619adba4a627d286d711be2357c4d255fa) — snowarch: docs(release): 3.1.2 goes without pictures
- [6e542aa1d2ae](https://github.com/snowarch/iNiR/commit/6e542aa1d2aee1ef716a7e490f278ebce21d91c4) — snowarch: feat(config): iris banner position default
- [5ecb21359522](https://github.com/snowarch/iNiR/commit/5ecb213595225eeb41b4114656b678e2c3d65d2a) — snowarch: feat(lock): synced lyrics under the lock player (#307)
- [dc429dbc4317](https://github.com/snowarch/iNiR/commit/dc429dbc4317361a63168e0c930eb01a87d14c36) — snowarch: feat(sddm): the login wears the family, waffle&#x27;s own face
- [86a3ac1b4dd4](https://github.com/snowarch/iNiR/commit/86a3ac1b4dd4acb265499f1a8565de0dfbc687b3) — snowarch: docs: defaults and paths as the code has them
- [c00f5e55b8ef](https://github.com/snowarch/iNiR/commit/c00f5e55b8ef6f2aaa34c3d2105517f12890970b) — snowarch: docs: iris settings paths, home page, fonts, umbriel
- [3410a67d3a4d](https://github.com/snowarch/iNiR/commit/3410a67d3a4d70c1093e6b9382ecba0fa99dd7f8) — snowarch: chore(prebuilt): inir-accel 0.1.3, waffle&#x27;s login
- [37d54758401f](https://github.com/snowarch/iNiR/commit/37d54758401f9e1f050624ca6115ff1fb88665bc) — snowarch: docs(readme): one header with the mark over the desktop
- [b6366379de60](https://github.com/snowarch/iNiR/commit/b6366379de603992471210669881d1794c54bf46) — snowarch: chore(prebuilt): qs-rs 0.1.10, inir-accel 0.1.4
- [9852ee8abc26](https://github.com/snowarch/iNiR/commit/9852ee8abc2630ecb94980023d757dc02bba3c7b) — snowarch: fix(umbriel): say the validator&#x27;s words, not its colours
- [71bc3f0728dd](https://github.com/snowarch/iNiR/commit/71bc3f0728dd8a5b4e049d4a47eaa91088681e39) — snowarch: docs(changelog): 3.1.2 brings the raell tech review work
- [995cc77c138d](https://github.com/snowarch/iNiR/commit/995cc77c138d6b86fc15f90b03bf8e5d6624ce28) — snowarch: feat(umbriel): settings write and read binds live
- [d95ee34422c6](https://github.com/snowarch/iNiR/commit/d95ee34422c6d1df5907161e815e17b6115dec3a) — snowarch: fix(i18n): uptime reads as time on, not up to
- [bef4c1bf5ec2](https://github.com/snowarch/iNiR/commit/bef4c1bf5ec24063691eac520e941f5ee80d95cb) — snowarch: feat(niri): settings restore iNiR&#x27;s values and keys
- [7feb9122aebc](https://github.com/snowarch/iNiR/commit/7feb9122aebc453b5ee521f25ae6923f7f289a0b) — snowarch: docs(changelog): changed keys marked, all back at once
- [48d2bf47ae39](https://github.com/snowarch/iNiR/commit/48d2bf47ae39b6fa5b38daf6f13501c24cafa5ad) — snowarch: docs(changelog): prism points at the scene&#x27;s parts
- [38efd722c274](https://github.com/snowarch/iNiR/commit/38efd722c274268f00e2ff51a71a7eee9c265ba1) — snowarch: docs(changelog): prism parts on every page with a scene
- [6fe9814546ef](https://github.com/snowarch/iNiR/commit/6fe9814546efc0d76da278a1e1aa5feaf8ec39f1) — snowarch: docs(changelog): prism says what each setting does
- [227b9cb6fcd3](https://github.com/snowarch/iNiR/commit/227b9cb6fcd3cdd468f8bc03faac75dea6969134) — snowarch: fix(i18n): german names displays as screens
- [46a6a6f631fa](https://github.com/snowarch/iNiR/commit/46a6a6f631faf7a9d72a6eac54d6b0d6288f7498) — snowarch: feat(services): each app&#x27;s window rules, niri and umbriel
- [f84d0a97d039](https://github.com/snowarch/iNiR/commit/f84d0a97d03984f89be0c2c54f8cb3ed91cd2122) — snowarch: feat(setup): aerynos support through moss
- [de36010d2a9e](https://github.com/snowarch/iNiR/commit/de36010d2a9e9a84fa9110c3c76e83c279bac070) — snowarch: chore(i18n): place shared compositor strings
- [3f1f7f211a8c](https://github.com/snowarch/iNiR/commit/3f1f7f211a8cfccd54fe0336de96e716cb7f3cb4) — snowarch: docs(install): aerynos in every distro list
- [b9db297ff4c4](https://github.com/snowarch/iNiR/commit/b9db297ff4c4dc9c1ed74577f4b442237b9ff262) — snowarch: fix(setup): aerynos fresh install, what its vm run found
- [92a226055952](https://github.com/snowarch/iNiR/commit/92a226055952409d248aca6fffccb62f59c13d37) — snowarch: fix(i18n): settings window reads the base catalogue
- [2cb714c655ec](https://github.com/snowarch/iNiR/commit/2cb714c655eca31e52d530f5f59ff9f05299c0a5) — snowarch: feat(settings): compositor rows and rule sketch in base
- [c2ca0a83bb17](https://github.com/snowarch/iNiR/commit/c2ca0a83bb17324c76911dc18390552e4720ed7e) — snowarch: fix(setup): mesa&#x27;s drivers with niri on aerynos
- [e7b2f2abb774](https://github.com/snowarch/iNiR/commit/e7b2f2abb7742f6bf67f8480d7f1ade71ab46c78) — snowarch: docs(packages): mesa&#x27;s drivers on aerynos
- [886ad3f10492](https://github.com/snowarch/iNiR/commit/886ad3f104928580c4de3295040450dcab43e5a5) — snowarch: feat(bar): aerynos logo as the distro icon
- [1b56f8433c10](https://github.com/snowarch/iNiR/commit/1b56f8433c10dd38961747ed459c8fed33bc6cad) — snowarch: fix(setup): diffutils on aerynos for cmp
- ... and 1930 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos, methos28.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
