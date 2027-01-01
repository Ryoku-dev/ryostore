## Upstream update: ii-p3drovfx

- [P3DROVFX/ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx): [3eba68abad3c → 23d36f50913d](https://github.com/P3DROVFX/ii-p3drovfx/compare/3eba68abad3c02b56f55e3919fb1854369ad6d0c...23d36f50913d59dfbc5990b73dfe1ce98e354d4c)
- [end-4/rounded-polygon-qmljs](https://github.com/end-4/rounded-polygon-qmljs): [e31ec4cb4ebf → e31ec4cb4ebf](https://github.com/end-4/rounded-polygon-qmljs/compare/e31ec4cb4ebf6a46b267f5c42eabf6874916fa16...e31ec4cb4ebf6a46b267f5c42eabf6874916fa16)

**3 things Ryoku does not ship, 5 decisions, 7 places to merge by hand in 3 files, 1 problem to fix.** 294 port files touched, 12 overlaps settled by the bot.

124 new files, most of them in `qml/apps/iitools` (82), `qml/modules/ii` (17), `qml/modules/common` (5), `qml/assets/icons` (3), `data/scripts/hyprland` (3), `qml/services` (3). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] Quickshell configuration `imi`, used by qml/translations/en_US.json, qml/translations/es_MX.json
- [ ] programs `hyprcursor-util`, `win2xcur`, used by data/scripts/hyprland/cursor_studio.py

### What changes for people

- one motion engine for the bar popups
- card in Settings, menu entry, logo, search action and shortcuts
- Portuguese texts, layout fixes
- ii-tools as an app of its own (work in progress)
- receive the phone&#x27;s own wallpaper
- receive Faster transfers over UDP
- publish multiple cursors into a single ii-cursors repo
- allow publishing installed cursor themes directly from theme cards and store
- add GitHub-backed community cursor store
- render sweezycursors.net/#cursor-* packs directly as vector SVGs
- add per-image rotate controls below each cursor slot
- improve small-screen scaling, sidebar proportions, and settings sliders
- ... and 4 more. The full list is in `data/upstream/report.json`.
- Plus 25 fixes, such as: short labels on the phone&#x27;s buttons, and room above the charge

### Decide

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target iitools in qml/apps/iitools.qml

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/services/PhoneMirrorService.qml` lacks host

**Not allowed by the store's checks**

- [ ] `qml/apps/iitools/components/DropZone.qml`: repeating 350 ms Timer whose running (root.sending) is not bound to visibility or activity
- [ ] `qml/apps/iitools/components/PairCard.qml`: repeating 1000 ms Timer whose running (root.pairing !== null) is not bound to visibility or activity
- [ ] `qml/apps/iitools/components/Stage.qml`: repeating 50 ms Timer whose running (root.framed) is not bound to visibility or activity

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve ii-p3drovfx <file>`; it takes the paths of the decisions too.

- [ ] `qml/GlobalStates.qml`: line 247, 2574
- [ ] `qml/modules/common/utils/GeniusLyrics.qml`: line 50
- [ ] `qml/modules/settings/configs/OverlaysConfig.qml`: line 44, 66, 110, 739

<details>
<summary>What upstream changed at each place</summary>

`qml/GlobalStates.qml`

Line 247:

```diff
 
+    /// Standalone ii tools (apps/iitools.qml): the phone in a window of its own. Runs in its own
+    /// qs -p process; what it shows comes from this shell through PhoneAppLink. `page` is home,
+    /// screen, camera, gallery, people or settings.
+    function openIiToolsApp(page = ""): void {
+        if (!(Config.options?.iiToolsApp?.enable ?? true))
+            return;
+        const floating = Config.options?.iiToolsApp?.openFloating ?? true;
+        Quickshell.execDetached([Quickshell.shellPath("scripts/iitools/launch.sh"), floating ? "--floating" : "--tiling", String(page ?? "")]);
+    }
+
+    function closeIiToolsApp(): void {
+        Quickshell.execDetached(["qs", "-p", Quickshell.shellPath("apps/iitools.qml"), "ipc", "call", "iitools", "quit"]);
+    }
+
+    function toggleIiToolsApp(): void {
+        if (Config.options?.iiToolsApp?.enable ?? true)
+            Quickshell.execDetached([Quickshell.shellPath("scripts/iitools/launch.sh"), "--toggle"]);
+    }
+
     /// Standalone ii Weather app (apps/weather.qml). Runs in its own qs -p process so closing it
```

Line 2574:

```diff
     IpcHandler {
+        target: "iiToolsApp"
+
+        function open(): void {
+            root.openIiToolsApp("");
+        }
+
+        function openPage(page: string): void {
+            root.openIiToolsApp(page);
+        }
+
+        function close(): void {
+            root.closeIiToolsApp();
+        }
+
+        function quit(): void {
+            root.closeIiToolsApp();
+        }
+
+        function toggle(): void {
+            root.toggleIiToolsApp();
+        }
+    }
+
+    GlobalShortcut {
+        name: "iiToolsAppOpen"
+        description: "Opens the standalone ii tools app"
+        onPressed: root.openIiToolsApp("")
+    }
+
+    GlobalShortcut {
+        name: "iiToolsAppToggle"
+        description: "Toggles the standalone ii tools app"
+        onPressed: root.toggleIiToolsApp()
+    }
+
+    IpcHandler {
         target: "weatherApp"
```

`qml/modules/common/utils/GeniusLyrics.qml`

Line 50:

```diff
-        fetchLyricsProcess.command = ["node", Directories.geniusLyricsScriptPath, root.geniusApiKey, queryArtist, queryTitle]
+        _inFlightKey = key
+        if (force || key !== _completedKey)
+            _completedKey = ""
+        if (force || key !== _notFoundKey || now >= _notFoundUntilMs) {
+            _notFoundKey = ""
+            _notFoundUntilMs = 0
+        }
+        console.log("[Genius Lyrics] Fetching lyrics for", queryArtist, "-", queryTitle)
+        fetchLyricsProcess.requestSeq = _requestSeq
+        fetchLyricsProcess.requestKey = key
+        fetchLyricsProcess.command = ["node", Directories.geniusLyricsScriptPath, apiKey, queryArtist, queryTitle]
```

`qml/modules/settings/configs/OverlaysConfig.qml`

Line 44:

```diff
     readonly property string monitorGeneratedLogoPath: `${FileUtils.trimFileProtocol(Directories.state)}/user/generated/apps/ii-monitor.png`
+    readonly property string iiToolsGeneratedLogoPath: `${FileUtils.trimFileProtocol(Directories.state)}/user/generated/apps/ii-iitools.png`
     readonly property string weatherGeneratedLogoPath: `${FileUtils.trimFileProtocol(Directories.state)}/user/generated/apps/ii-weather.png`
```

Line 66:

```diff
-                shelf.gallery, shelf.video, shelf.music, shelf.fileManager, shelf.health, shelf.vitals, shelf.weather, shelf.calculator
+                shelf.gallery, shelf.video, shelf.music, shelf.fileManager, shelf.health, shelf.vitals, shelf.weather, shelf.calculator, shelf.iiTools
```

Line 110:

```diff
             property alias monitor: monitorCard
+            property alias iiTools: iiToolsCard
             property alias weather: weatherCard
```

Line 739:

```diff
             AppCard {
+                id: iiToolsCard
+                width: shelf.cardWidth
+                height: shelf.cardHeight
+                accent: "primary"
+                symbol: "phonelink_ring"
+                customLogoSource: Config.appIconUrl("iitools") || `file://${overlaysConfigRoot.iiToolsGeneratedLogoPath}?r=${overlaysConfigRoot.shellAppsBrandingRev}`
+                customLogoFallback: `file://${Quickshell.shellPath("assets/icons/ii-iitools.svg")}`
+                shape: MaterialShape.Shape.Cookie9Sided
+                title: "ii tools"
+                summary: Translation.tr("Your phone in a window of its own: notifications, screen, apps, camera, photos and contacts.")
+                keys: {
+                    const bind = HyprlandBinds.boundToGlobal("quickshell:iiToolsAppToggle") ?? HyprlandBinds.boundToGlobal("quickshell:iiToolsAppOpen");
+                    if (!bind)
+                        return [];
+                    const mods = Array.from(bind.mods ?? []).map(m => m.charAt(0) + m.slice(1).toLowerCase());
+                    return mods.concat([String(bind.key ?? "").toUpperCase()]).filter(Boolean);
+                }
+                checked: Config.options.iiToolsApp?.enable ?? true
+                onToggled: value => {
+                    if (Config.ready && Config.options.iiToolsApp)
+                        Config.options.iiToolsApp.enable = value;
+                }
+                onOpenRequested: GlobalStates.openIiToolsApp("")
+
+                ColorsChip {
+                    readonly property bool isFloating: Config.options.iiToolsApp?.openFloating ?? true
+                    symbol: isFloating ? "picture_in_picture_alt" : "grid_view"
+                    label: isFloating ? Translation.tr("Floating") : Translation.tr("Tiling")
+                    chosen: isFloating
+                    colContent: iiToolsCard.colOnPlate
+                    colChosen: iiToolsCard.colStrong
+                    colOnChosen: iiToolsCard.colOnStrong
+                    onClicked: {
+                        if (Config.ready && Config.options.iiToolsApp)
+                            Config.options.iiToolsApp.openFloating = !isFloating;
+                    }
+                    StyledToolTip {
+                        text: Translation.tr("Toggle whether ii tools opens as a centered floating window or tiled.")
+                    }
...
```


</details>

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/ii-p3drovfx/data/scripts/ai/settings_source_index.json: source files changed

### Warnings

- Derive on upstream head failed: modules/ii/background/widgets/WidgetsRegistry.qml: builtinWidgets[180]: expected an object

<details>
<summary>12 overlaps settled by the bot</summary>

**both sides changed different words**

- qml/modules/common/utils/YTMusicLyrics.qml:47

**both sides&#x27; import changes are in**

- data/scripts/ytmusic/mix_daemon.py:16

**upstream&#x27;s test file, which nothing in the item refers to, stays out**

- qml/apps/iitools/tests/fake_link.py
- qml/apps/iitools/tests/fixture.py
- qml/apps/iitools/tests/measure.py
- qml/apps/iitools/tests/shot.qml
- qml/apps/iitools/tests/shots.py
- qml/apps/iitools/tests/test_bridge.py
- qml/apps/iitools/tests/world.py

**imports through an upstream folder link point at the folder it names**

- qml/apps/services/QrCode.qml

**upstream removed it, nothing uses it and Ryoku had only changed imports or spelling; it is gone**

- qml/modules/ii/onScreenDisplay/components/OsdToggleRow.qml
- qml/modules/ii/onScreenDisplay/components/OsdTopButton.qml


</details>

<details>
<summary>124 new files</summary>

- qml/apps/iitools.qml
- qml/apps/iitools/PhoneLink.qml
- qml/apps/iitools/ToolsAppContent.qml
- qml/apps/iitools/ToolsFormat.qml
- qml/apps/iitools/ToolsOptions.qml
- qml/apps/iitools/ToolsPlayer.qml
- qml/apps/iitools/ToolsShapes.qml
- qml/apps/iitools/ToolsStore.qml
- qml/apps/iitools/cards/AppsCard.qml
- qml/apps/iitools/cards/ClipCard.qml
- qml/apps/iitools/cards/MediaCard.qml
- qml/apps/iitools/cards/NowCard.qml
- qml/apps/iitools/cards/PeopleCard.qml
- qml/apps/iitools/cards/PerfCard.qml
- qml/apps/iitools/cards/PhotosCard.qml
- qml/apps/iitools/cards/ScreentimeCard.qml
- qml/apps/iitools/cards/UseCard.qml
- qml/apps/iitools/components/AppGrid.qml
- qml/apps/iitools/components/AppIcon.qml
- qml/apps/iitools/components/AppsPane.qml
- qml/apps/iitools/components/Bento.qml
- qml/apps/iitools/components/BigMessage.qml
- qml/apps/iitools/components/CallNotice.qml
- qml/apps/iitools/components/CameraDock.qml
- qml/apps/iitools/components/CameraPicture.qml
- qml/apps/iitools/components/CameraView.qml
- qml/apps/iitools/components/CardNote.qml
- qml/apps/iitools/components/CardTitle.qml
- qml/apps/iitools/components/Elapsed.qml
- qml/apps/iitools/components/Face.qml
- qml/apps/iitools/components/Follow.qml
- qml/apps/iitools/components/Header.qml
- qml/apps/iitools/components/Hero.qml
- qml/apps/iitools/components/IconTile.qml
- qml/apps/iitools/components/ListItem.qml
- qml/apps/iitools/components/LiveCard.qml
- qml/apps/iitools/components/LockScreen.qml
- qml/apps/iitools/components/Mark.qml
- qml/apps/iitools/components/MemoryCard.qml
- qml/apps/iitools/components/MicPane.qml
- qml/apps/iitools/components/MirrorPane.qml
- qml/apps/iitools/components/ModuleTile.qml
- qml/apps/iitools/components/NavBar.qml
- qml/apps/iitools/components/NotifGroup.qml
- qml/apps/iitools/components/OptionRows.qml
- qml/apps/iitools/components/OptionSection.qml
- qml/apps/iitools/components/OptionSheet.qml
- qml/apps/iitools/components/PairNotice.qml
- qml/apps/iitools/components/Pane.qml
- qml/apps/iitools/components/PerfReader.qml
- qml/apps/iitools/components/PersonTile.qml
- qml/apps/iitools/components/PhotoView.qml
- qml/apps/iitools/components/RoundButton.qml
- qml/apps/iitools/components/Scroller.qml
- qml/apps/iitools/components/SearchField.qml
- qml/apps/iitools/components/Section.qml
- qml/apps/iitools/components/ShapeIcon.qml
- qml/apps/iitools/components/ShapedImage.qml
- qml/apps/iitools/components/Sheet.qml
- qml/apps/iitools/components/StatTiles.qml
- ... and 64 more. The full list is in `data/upstream/report.json`.

</details>

### Pictures, sounds, fonts and themes

The maker has 788 of them and 749 are here.

<details>
<summary>Files with changed shortcut definitions</summary>

- apps/iitools.qml: 1 added or changed, 0 removed or changed
- apps/iitools/ToolsAppContent.qml: 2 added or changed, 0 removed or changed
- scripts/hyprland/cursor_studio.py: 1 added or changed, 0 removed or changed
- scripts/iiLink/ii_link_src/src/lane_udp.rs: 1 added or changed, 0 removed or changed
- services/PhoneMirrorService.qml: 5 added or changed, 2 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review. Once merged, unstable users get this version; stable users when `stable.json` names it.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 70 upstream commits</summary>

- [6e4cb6cbbbf4](https://github.com/P3DROVFX/ii-p3drovfx/commit/6e4cb6cbbbf48d7c4c10a8772d63f68d0ad397ba) — k4hav: feat(portwatcher): warn on Wi-Fi networks without a password
- [51d0987c2987](https://github.com/P3DROVFX/ii-p3drovfx/commit/51d0987c29874a7f7b1d6fc6f74252dd43e154c3) — k4hav: fix(portwatcher): address open Wi-Fi review feedback
- [64bb21d76c05](https://github.com/P3DROVFX/ii-p3drovfx/commit/64bb21d76c0582abac30d46ec43779c61e94b456) — Tanishk: feat(hyprland): add inline cursor maker for 2-image and Windows cursor themes
- [1efaa2d7d7bf](https://github.com/P3DROVFX/ii-p3drovfx/commit/1efaa2d7d7bf22261e30f6dd515a3a47f45694bd) — Tanishk: fix(hyprland): avoid colliding with AbstractButton checked/toggled in ToggleChip
- [f220e780331c](https://github.com/P3DROVFX/ii-p3drovfx/commit/f220e780331c6582c04afbec003f331c8aa6e6d8) — Tanishk: feat(hyprland): add URL fetch with auto-detection, full pack builder, and shareable pack export/import
- [823c8841255c](https://github.com/P3DROVFX/ii-p3drovfx/commit/823c8841255cff08f4e0f2f13db3a6159c8b4aa9) — Tanishk: feat(hyprland): resolve cursor files from any website, Pling, GitLab, Codeberg, and cloud links
- [48bd8f72674b](https://github.com/P3DROVFX/ii-p3drovfx/commit/48bd8f72674b874a8860360d316dbdad1b1f4f0e) — Rythjaymm: fix(rendering): improve text, crescent glyph, and SVG antialiasing
- [87446ce747d6](https://github.com/P3DROVFX/ii-p3drovfx/commit/87446ce747d6ea6ebab3f9808665253cd0d2bcee) — Rythjaymm: fix(cheatsheet): split Nerd Font glyphs from monospace text in KeyChip
- [45d5da7043cc](https://github.com/P3DROVFX/ii-p3drovfx/commit/45d5da7043ccf24526094480b0ee4db950d30253) — Rythjaymm: fix(worldClocks): eliminate light_mode inner seam and supersample card mask
- [f3a8b23ed82f](https://github.com/P3DROVFX/ii-p3drovfx/commit/f3a8b23ed82fbf3e62f02b54f2cfc220ccff24e8) — Rythjaymm: fix(icons): keep image:// provider loads on GUI thread to avoid KIconLoader race
- [73c2a0698ef8](https://github.com/P3DROVFX/ii-p3drovfx/commit/73c2a0698ef8e68d51b7dd104c1636876e4a4295) — Rythjaymm: perf(qml): reduce widget sync churn, duplicate lyrics fetches, and surface rebuilds
- [7ae8396a7a80](https://github.com/P3DROVFX/ii-p3drovfx/commit/7ae8396a7a80a1b6a251ad1c46efba8d5b7cb69a) — Rythjaymm: fix(neural): keep translucent NeuralCard edge crisp over compositor blur
- [bd87b0bfa6c7](https://github.com/P3DROVFX/ii-p3drovfx/commit/bd87b0bfa6c764ea62b94612c7f76a87522785c6) — Rythjaymm: fix(mediaMode): stabilize close teardown and avoid surface remapping
- [6a7926b6cfce](https://github.com/P3DROVFX/ii-p3drovfx/commit/6a7926b6cfce3993c31e28d939e1a625c6cb240b) — Rythjaymm: fix(topLayer): wait for shellFullySeated before attaching bar input masks
- [ac86bfd728a1](https://github.com/P3DROVFX/ii-p3drovfx/commit/ac86bfd728a1c820c225e9a43f0b80513a01f14f) — Pedro Lucas: feat(filemanager): improve small-screen scaling, sidebar proportions, and settings sliders
- [25c6179ddd54](https://github.com/P3DROVFX/ii-p3drovfx/commit/25c6179ddd54537255daabe4b2bdf75673208d10) — Tanishk: fix(hyprland): fetch complete cursor pairs, preserve --cursor/--pointer tags, and dedup .cur/.png
- [b44f8184bce7](https://github.com/P3DROVFX/ii-p3drovfx/commit/b44f8184bce71c8fa4dc70a5c747cbd5091b910a) — Tanishk: feat(hyprland): add per-image rotate controls below each cursor slot
- [a413eaf456ea](https://github.com/P3DROVFX/ii-p3drovfx/commit/a413eaf456ea50012ff331de7a41b4127acb56b2) — Tanishk: fix(hyprland): include 96px and 128px in default cursor sizes so &gt;80px stays sharp
- [e0d54f6ae412](https://github.com/P3DROVFX/ii-p3drovfx/commit/e0d54f6ae41212db53cf65476f07c263ce910630) — Tanishk: fix(hyprland): set 0755 permissions on built and installed cursor theme directories
- [b0144e21f0bf](https://github.com/P3DROVFX/ii-p3drovfx/commit/b0144e21f0bf502b4f9dd9f831a502492ece414a) — Tanishk: fix(hyprland): keep Full pack mode on fetch, ignore og:image/favicons, explain JS-only cursor sites
- [c18c51124d35](https://github.com/P3DROVFX/ii-p3drovfx/commit/c18c51124d35e00a2b6bb13ad866d4ebec93ee75) — Tanishk: feat(hyprland): render sweezycursors.net/#cursor-* packs directly as vector SVGs
- [b09c7a4da15e](https://github.com/P3DROVFX/ii-p3drovfx/commit/b09c7a4da15eb1d856af93901f0ac4f89f3387ab) — Tanishk: fix(hyprland): show online URL fetch bar only in 2-cursor mode
- [713db28a4078](https://github.com/P3DROVFX/ii-p3drovfx/commit/713db28a4078ee217c38bd57db4c648bfbf7b336) — Tanishk: feat(hyprland): add GitHub-backed community cursor store
- [e302c3eb0096](https://github.com/P3DROVFX/ii-p3drovfx/commit/e302c3eb0096048ce09322e5b88d42d12ebb74eb) — Tanishk: feat(hyprland): allow publishing installed cursor themes directly from theme cards and store
- [18a1bbb924e7](https://github.com/P3DROVFX/ii-p3drovfx/commit/18a1bbb924e75c14bc9e8ac8255e52831548e7d2) — Tanishk: fix(hyprland): resolve full theme path (dir/name) when publishing installed cursors
- [99b3336ec93d](https://github.com/P3DROVFX/ii-p3drovfx/commit/99b3336ec93dafb53ed0ba954e7cf8ab8ccc3797) — Tanishk: feat(hyprland): publish multiple cursors into a single ii-cursors repo
- [c4ebfc34d971](https://github.com/P3DROVFX/ii-p3drovfx/commit/c4ebfc34d971c0ebf696fa7e4f1de0d8521e3cc3) — Rythjaymm: test(cheatsheet): add KeyChipTypography regression test
- [ba2f4b4ca4c7](https://github.com/P3DROVFX/ii-p3drovfx/commit/ba2f4b4ca4c7e9390f3cc091ef1e31fb5a965270) — Rythjaymm: fix(mediaMode): pause hidden bar visuals and keep pinned dock exclusiveZone
- [fbc1bb794e27](https://github.com/P3DROVFX/ii-p3drovfx/commit/fbc1bb794e27f38e61b0130704b60437a7f73eb8) — Rythjaymm: fix(rendering): drop QSG_DISTANCEFIELD_ANTIALIASING=gray from PR scope
- [47c1b94cc12c](https://github.com/P3DROVFX/ii-p3drovfx/commit/47c1b94cc12c13d3473fdeec147f4e4e07bba92e) — Rythjaymm: fix(icons): scope synchronous image:// guard to KDE platform theme
- [32510f2dd6ff](https://github.com/P3DROVFX/ii-p3drovfx/commit/32510f2dd6ff0e40cebcae481c88cd97a258f6ee) — Rythjaymm: fix(perf): address review feedback on lyrics retry, overview guards, widget monitors, and drawer loading
- [95b7eda4dac2](https://github.com/P3DROVFX/ii-p3drovfx/commit/95b7eda4dac2e7e653167eb13a8d24adca876f6a) — Rythjaymm: fix(region-selector): map screenshot crops using actual capture scale
- [2e08936da34f](https://github.com/P3DROVFX/ii-p3drovfx/commit/2e08936da34f64213d3d2060c669aee24e7ba3a8) — Pedro Lucas: fix(filemanager): commit scale sliders on release and keep sidebarScale per-window
- [674c14e296c3](https://github.com/P3DROVFX/ii-p3drovfx/commit/674c14e296c3ac12c7fdf61a21dcdcaa90809afd) — Rythjaymm: perf(ii): gate looping dashboard, loading and media animations on live visibility
- [54966f51466c](https://github.com/P3DROVFX/ii-p3drovfx/commit/54966f51466c73192a1d007011ed1ddd683a25eb) — Claude: refactor(osd): rebuild the Android style after the Android 16 volume dialog
- [e29b597d7d59](https://github.com/P3DROVFX/ii-p3drovfx/commit/e29b597d7d5940e265cf8d5a8534681a464eddff) — Claude: docs(osd): screenshots for the pull request
- [15357dbf6ce8](https://github.com/P3DROVFX/ii-p3drovfx/commit/15357dbf6ce854d332071add577dea0cdc82255c) — Claude: docs(osd): drop the screenshots, the pull request links them by commit
- [84937b4810dc](https://github.com/P3DROVFX/ii-p3drovfx/commit/84937b4810dcfc37052d4bc06c5bc10e8cb9d5bc) — Rythjaymm: fix(perf): keep focused drawer resident, cool down Genius not-found, reset unfocused Overview state
- [2e1db54825f2](https://github.com/P3DROVFX/ii-p3drovfx/commit/2e1db54825f221e9591e45df18a258df9a74c7c6) — Claude: feat(iiLink): receive Faster transfers over UDP
- [253bc7f5d3d8](https://github.com/P3DROVFX/ii-p3drovfx/commit/253bc7f5d3d8499fbf0ff6deadf7dd8023f85c55) — Claude: fix(music): end everything on close and keep the mix when minimizing
- [99c8d8f57a9e](https://github.com/P3DROVFX/ii-p3drovfx/commit/99c8d8f57a9e119ecf540922fc8b06614f7ed805) — Claude: docs: add ii Music header captures
- [a4e2d337d4b6](https://github.com/P3DROVFX/ii-p3drovfx/commit/a4e2d337d4b656da861beceb860c47c834c04af7) — Claude: docs: drop ii Music header captures from the tree
- [de3020121398](https://github.com/P3DROVFX/ii-p3drovfx/commit/de3020121398057cedabe2f3488490d063cb9f68) — Tanishk: fix(hyprland): address PR #259 privacy, overwrite, repo safety, and search review findings
- [c29f29b5f786](https://github.com/P3DROVFX/ii-p3drovfx/commit/c29f29b5f7865323c07d8b2ed5d15eb051bd5246) — Claude: feat(iiLink): receive the phone&#x27;s own wallpaper
- [a91ed22b07b7](https://github.com/P3DROVFX/ii-p3drovfx/commit/a91ed22b07b7e530a69f8c7742b3a7913362c1d7) — Claude: feat(iitools): ii-tools as an app of its own (work in progress)
- [7bc26969bbf4](https://github.com/P3DROVFX/ii-p3drovfx/commit/7bc26969bbf4f762e7d9128fd843977b49e06474) — Claude: feat(iitools): Portuguese texts, layout fixes
- [e851b3706ecb](https://github.com/P3DROVFX/ii-p3drovfx/commit/e851b3706ecb0910715743cc762158e279fff749) — Claude: feat(iitools): card in Settings, menu entry, logo, search action and shortcuts
- [a80ecbc10b0d](https://github.com/P3DROVFX/ii-p3drovfx/commit/a80ecbc10b0d0bc9d2949754230cf5f85d0672ee) — Claude: test(iitools): a made-up phone behind the real services, and a memory probe
- [1cd66039d007](https://github.com/P3DROVFX/ii-p3drovfx/commit/1cd66039d007bee641e7a02d01a010176290d5d6) — Claude: docs(iitools): how the app works and is tested
- [c1a9e60b6bee](https://github.com/P3DROVFX/ii-p3drovfx/commit/c1a9e60b6bee3819c0fc384bec10fb4296001515) — Claude: fix(iitools): short labels on the phone&#x27;s buttons, and room above the charge
- [6310b8475410](https://github.com/P3DROVFX/ii-p3drovfx/commit/6310b847541083a1e7c2e6deee1ac30781256be1) — Claude: feat(bar): one motion engine for the bar popups
- [27296242a93e](https://github.com/P3DROVFX/ii-p3drovfx/commit/27296242a93edf0055411315667c18edbc654ebf) — Pedro Lucas: Merge pull request #255 from k4hav/feat/open-wifi-guard
- [063ce693a078](https://github.com/P3DROVFX/ii-p3drovfx/commit/063ce693a0784e7cac7ce222459cc52652564bda) — Pedro Lucas: Merge pull request #261 from Rythjaymm/pr/toplayer-bar-mask
- [7965ed4265f1](https://github.com/P3DROVFX/ii-p3drovfx/commit/7965ed4265f1a94fdee02a82e46b1a0f5285fdc9) — Pedro Lucas: Merge pull request #263 from Rythjaymm/pr/cheatsheet-keychip-font
- [75e021d55ea4](https://github.com/P3DROVFX/ii-p3drovfx/commit/75e021d55ea416c075fce429da5c8c76aabdd884) — Pedro Lucas: Merge pull request #264 from Rythjaymm/pr/neural-translucent-edge
- [d4461f8e4b6c](https://github.com/P3DROVFX/ii-p3drovfx/commit/d4461f8e4b6c9147de53a650f0748fcb2d24eaf6) — Pedro Lucas: Merge pull request #265 from Rythjaymm/pr/rendering-antialiasing
- [0a9a10a71565](https://github.com/P3DROVFX/ii-p3drovfx/commit/0a9a10a7156541dcfb2d0929a277fffbe6dc8026) — Pedro Lucas: Merge pull request #266 from Rythjaymm/pr/icons-gui-thread-guard
- [c058122f0b70](https://github.com/P3DROVFX/ii-p3drovfx/commit/c058122f0b7046449db841c5db38f2353d30d957) — Pedro Lucas: Merge pull request #262 from Rythjaymm/pr/mediamode-teardown
- [231e9740963e](https://github.com/P3DROVFX/ii-p3drovfx/commit/231e9740963e1c78c4f19afc244aeee2a6285497) — Pedro Lucas: Merge pull request #268 from Rythjaymm/pr/perf-qml-hotpaths
- [34d2ee37b86c](https://github.com/P3DROVFX/ii-p3drovfx/commit/34d2ee37b86c2adca18325f1f0673f0dd4553c00) — Pedro Lucas: Merge pull request #269 from Rythjaymm/pr/region-selector-capture-scale
- [6bb54aa5bc02](https://github.com/P3DROVFX/ii-p3drovfx/commit/6bb54aa5bc029e89888500930776b6cbc47a8724) — Pedro Lucas: Merge pull request #270 from Rythjaymm/pr/perf-hidden-animations-live
- [34b908ccaace](https://github.com/P3DROVFX/ii-p3drovfx/commit/34b908ccaace89fe49abdac71770934f0c6e8b91) — Pedro Lucas: Merge pull request #259 from TanishkMalik01/feat/cursor-store
- [a7504c5210e8](https://github.com/P3DROVFX/ii-p3drovfx/commit/a7504c5210e89bb88324fe4ff87770391d54d6ef) — Pedro Lucas: Merge pull request #260 from P3DROVFX/fix/filemanager-scaling-proportions
- [75b03b89393a](https://github.com/P3DROVFX/ii-p3drovfx/commit/75b03b89393ac466987cb0945cd4900023e0dcd7) — Pedro Lucas: Merge pull request #272 from P3DROVFX/refactor/android-osd-pixel
- [e6bad6f6965c](https://github.com/P3DROVFX/ii-p3drovfx/commit/e6bad6f6965ce118b64412451362caf553930f72) — Pedro Lucas: Merge pull request #273 from P3DROVFX/fast-lane-udp
- [97c4bae8859f](https://github.com/P3DROVFX/ii-p3drovfx/commit/97c4bae8859f559378958cc4119e22db3a172255) — Pedro Lucas: Merge pull request #274 from P3DROVFX/fix/music-close-minimize
- [457c313c0fab](https://github.com/P3DROVFX/ii-p3drovfx/commit/457c313c0fab7ee696251a4a68237c870e2c2ead) — Pedro Lucas: Merge pull request #275 from P3DROVFX/phone-wallpaper
- [483b452ac2e7](https://github.com/P3DROVFX/ii-p3drovfx/commit/483b452ac2e705e0ea6f60c0435420a7cb27dac0) — Pedro Lucas: Merge pull request #276 from P3DROVFX/iitools-app
- [f3a13b41cc0a](https://github.com/P3DROVFX/ii-p3drovfx/commit/f3a13b41cc0a001c27a0baa69fedf84695122235) — Pedro Lucas: Merge pull request #277 from P3DROVFX/popup-motion-engine
- [23d36f50913d](https://github.com/P3DROVFX/ii-p3drovfx/commit/23d36f50913d59dfbc5990b73dfe1ce98e354d4c) — Scrimas: perf(dock): pace window preview captures instead of looping at the refresh rate

</details>

Local port contributors: carlos, neur0map.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
