## Upstream update: caelestia

- [caelestia-dots/shell](https://github.com/caelestia-dots/shell): [18e5e002c550 → be1da29ae455](https://github.com/caelestia-dots/shell/compare/18e5e002c5504e32842fa5d7e0af997f24a8779e...be1da29ae4552cb01531c9ceb5ccc488413367a8)
- [caelestia-dots/cli](https://github.com/caelestia-dots/cli): [0a8354190367 → 1d30663744b1](https://github.com/caelestia-dots/cli/compare/0a835419036758daa3600c50a52f38f2a4136e80...1d30663744b1dd0eab9379806a01b94839355265)

**0 things Ryoku does not ship, 7 decisions, 13 places to merge by hand in 7 files.** 283 port files touched, 4 overlaps settled by the bot.

### Needs something Ryoku does not ship

Nothing new: no QML module, program, Python package or service this port did not already use.

### What changes for people

- rewrite in C++ backed by lib (#189)
- animate notif replacements (#2454)
- support all dynamic schemes (#2444)
- add internal IPC registry + wallpaper IPC (#2438)
- use recording state from the lib (#2437)
- add standalone region picker, annotate &amp; IPC (#2297)
- improve region picker + add annotations (#2296)
- allow video profile pics (#2269)
- improve file dialog (#2267)
- support custom notif actions via hints (#2259)
- add notif models (#2246)
- add C++ scheme module (#2242)
- Plus 8 fixes, such as: update quickshell flake url (#2478)

### Decide

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target without a name in qml/services/InternalIpc.qml

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/modules/launcher/services/M3Variants.qml`
- [ ] `qml/modules/lock/NotifGroup.qml`
- [ ] `qml/modules/sidebar/NotifGroupList.qml`
- [ ] `qml/services/Colours.qml`
- [ ] `qml/services/Wallpapers.qml`

**A type these files use was removed or moved**

- [ ] `qml/modules/sidebar/NotifGroupList.qml`: uses Notif, which upstream removed

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve caelestia <file>`; it takes the paths of the decisions too.

- [ ] `qml/components/containers/StyledWindow.qml`: line 21
- [ ] `qml/modules/launcher/services/Schemes.qml`: line 14, 25, 35, 42, 55
- [ ] `qml/modules/lock/NotifDock.qml`: line 90
- [ ] `qml/modules/nexus/pages/LanguageAndRegion.qml`: line 119
- [ ] `qml/modules/nexus/pages/wallandstyle/WallpaperSelect.qml`: line 73, 77
- [ ] `qml/modules/sidebar/NotifDockList.qml`: line 66, 73
- [ ] `qml/modules/windowinfo/Buttons.qml`: line 121

<details>
<summary>What upstream changed at each place</summary>

`qml/components/containers/StyledWindow.qml`

Line 21:

```diff
     contentItem.Tokens.screen: screen.name
+
+    Component.onCompleted: {
+        const rule = {
+            match: {
+                namespace: WlrLayershell.namespace
+            }
+        };
+        if (animType === StyledWindow.Fade)
+            rule.animation = "fade";
+        else if (animType === StyledWindow.NoAnim)
+            rule.no_anim = true;
+
+        Hypr.extras.registerLayerRule(rule);
+    }
```

`qml/modules/launcher/services/Schemes.qml`

Line 14:

```diff
-    property string currentScheme
-    property string currentVariant
-
```

Line 25:

```diff
-    function reload(): void {
-        getCurrent.running = true;
-    }
-
-    list: schemes.instances
+    list: vars.instances
```

Line 35:

```diff
-        id: schemes
+        id: vars
 
-        Scheme {}
-    }
-
-    Process {
-        id: getSchemes
-
-        running: true
-        command: ["caelestia", "scheme", "list"]
-        stdout: StdioCollector {
-            onStreamFinished: {
-                const schemeData = JSON.parse(text);
-                const list = Object.entries(schemeData).map(([name, f]) => Object.entries(f).map(([flavour, colours]) => ({
-                                name,
-                                flavour,
-                                colours
-                            })));
-
-                const flat = [];
-                for (const s of list)
-                    for (const f of s)
-                        flat.push(f);
-
-                schemes.model = flat.sort((a, b) => String(a.name + a.flavour).localeCompare((b.name + b.flavour)));
-            }
+        model: {
+            const list = [];
+            for (const s of Colours.schemes)
+                for (const f of s.flavours)
+                    list.push({
+                        name: s.name,
+                        flavour: f.flavour,
+                        modes: f.modes
+                    });
+            return list;
         }
-    }
```

Line 42:

```diff
-    Process {
-        id: getCurrent
-
-        running: true
-        command: ["caelestia", "scheme", "get", "-nfv"]
-        stdout: StdioCollector {
-            onStreamFinished: {
-                const [name, flavour, variant] = text.trim().split("\n");
-                root.currentScheme = `${name} ${flavour}`;
-                root.currentVariant = variant;
-            }
-        }
+        Scheme {}
```

Line 55:

```diff
-            Quickshell.execDetached(["caelestia", "scheme", "set", "-n", name, "-f", flavour]);
```

`qml/modules/lock/NotifDock.qml`

Line 90:

```diff
-                values: {
-                    const list = Notifs.notClosed.map(n => [n.appName, null]);
-                    return [...new Map(list).keys()];
-                }
+                values: [...Notifs.groups]
```

`qml/modules/nexus/pages/LanguageAndRegion.qml`

Line 119:

```diff
                     text: "map"
-                    color: Colours.palette.m3outlineVariant
+                    color: Colours.palette.outlineVariant
                     fontStyle: Tokens.font.icon.extraLarge
                     text: Tr.tr("Location picker coming soon")
-                    color: Colours.palette.m3outlineVariant
+                    color: Colours.palette.outlineVariant
                     font: Tokens.font.title.small
                     text: Tr.tr("Choose your weather location on a map in a future update")
-                    color: Colours.palette.m3outlineVariant
+                    color: Colours.palette.outlineVariant
                     font: Tokens.font.body.small
```

`qml/modules/nexus/pages/wallandstyle/WallpaperSelect.qml`

Line 73:

```diff
-            source: Quickshell.shellPath("assets/wallpaper.webp")
+            source: Wallpapers.defaultWallpaper()
```

Line 77:

```diff
-                Wallpapers.setWallpaper(Quickshell.shellPath("assets/wallpaper.webp"));
+                Wallpapers.setWallpaper(Wallpapers.defaultWallpaper());
```

`qml/modules/sidebar/NotifDockList.qml`

Line 66:

```diff
-            LazyListView.trackViewport: !notifInner.expanded && notifInner.nonAnimHeight < notifInner.implicitHeight
-            LazyListView.preferredHeight: closed ? 0 : notifInner.nonAnimHeight
-            LazyListView.visibleHeight: notifInner.implicitHeight
-            implicitHeight: notifInner.implicitHeight
+            Component.onDestruction: {
+                if (closed && expanded)
+                    toggleExpand(false);
+            }
+
+            LazyListView.trackViewport: !expanded && card.nonAnimHeight < card.implicitHeight
+            LazyListView.preferredHeight: closed ? 0 : card.nonAnimHeight
+            LazyListView.visibleHeight: card.implicitHeight
+            implicitHeight: card.implicitHeight
```

Line 73:

```diff
             opacity: LazyListView.removing || closed || LazyListView.adding ? 0 : 1
-            scale: LazyListView.removing || closed ? 0.6 : LazyListView.adding ? 0 : 1
+            scale: LazyListView.adding ? 0 : 1
```

`qml/modules/windowinfo/Buttons.qml`

Line 121:

```diff
-            color: Colours.palette.m3secondaryContainer
-            textColor: Colours.palette.m3onSecondaryContainer
+            color: Colours.palette.secondaryContainer
+            textColor: Colours.palette.onSecondaryContainer
```


</details>

### Warnings

- Upstream changed the source of Ryoku adapter qml/modules/nexus/pages/wallandstyle/ColourSelect.qml: modules/nexus/pages/wallandstyle/ColourSelect.qml (Upstream ships this page as &#x27;Page under construction&#x27;. Ryoku fills it with the schemes and M3 variants the launcher&#x27;s &gt;scheme and &gt;variant apply (ryoku-shell shells apply caelestia &lt;preset&gt;, Ryoku&#x27;s matugen writer) and a row to Ryoku&#x27;s Style page for the colour source.)
- Upstream changed the source of Ryoku adapter qml/port/components/ButtonRow.qml: plugin/src/Caelestia/Components/buttonrow.hpp (The native Caelestia plugin&#x27;s types in plain QML, over Ryoku&#x27;s services. tests/test_native_api.py checks that they offer everything the carried files use.)
- Upstream changed the source of Ryoku adapter qml/port/components/LazyListView.qml: plugin/src/Caelestia/Components/lazylistview.hpp (The native Caelestia plugin&#x27;s types in plain QML, over Ryoku&#x27;s services. tests/test_native_api.py checks that they offer everything the carried files use.)
- Upstream changed the source of Ryoku adapter qml/port/images/ImageAnalyser.qml: plugin/src/Caelestia/Images/imageanalyser.hpp (The native Caelestia plugin&#x27;s types in plain QML, over Ryoku&#x27;s services. tests/test_native_api.py checks that they offer everything the carried files use.)
- Upstream changed the source of Ryoku adapter qml/port/models/FileSystemModel.qml: plugin/src/Caelestia/Models/filesystemmodel.hpp (The native Caelestia plugin&#x27;s types in plain QML, over Ryoku&#x27;s services. tests/test_native_api.py checks that they offer everything the carried files use.)
- Upstream changed the source of Ryoku adapter qml/port/multimedia/VisualSource.qml: plugin/src/Caelestia/Multimedia/visualsource.hpp (The native Caelestia plugin&#x27;s types in plain QML, over Ryoku&#x27;s services. tests/test_native_api.py checks that they offer everything the carried files use.)
- Upstream changed the source of Ryoku adapter qml/port/services/BeatTracker.qml: plugin/src/Caelestia/Services/beattracker.hpp (The native Caelestia plugin&#x27;s types in plain QML, over Ryoku&#x27;s services. tests/test_native_api.py checks that they offer everything the carried files use.)
- Upstream changed the source of Ryoku adapter qml/port/services/HyprExtras.qml: plugin/src/Caelestia/Services/hyprextras.hpp (The native Caelestia plugin&#x27;s types in plain QML, over Ryoku&#x27;s services. tests/test_native_api.py checks that they offer everything the carried files use.)
- Upstream changed the source of Ryoku adapter qml/port/shaders/Shaders.qml: plugin/src/Caelestia/Shaders/shaders.hpp (The native Caelestia plugin&#x27;s types in plain QML, over Ryoku&#x27;s services. tests/test_native_api.py checks that they offer everything the carried files use.)
- Upstream changed the source of Ryoku adapter qml/port/state/PersistentState.qml: plugin/src/Caelestia/State/rootnodes.hpp (The native Caelestia plugin&#x27;s types in plain QML, over Ryoku&#x27;s services. tests/test_native_api.py checks that they offer everything the carried files use.)
- Upstream changed the source of Ryoku adapter qml/port/core/CUtils.qml: plugin/src/Caelestia/cutils.hpp (The native Caelestia plugin&#x27;s types in plain QML, over Ryoku&#x27;s services. tests/test_native_api.py checks that they offer everything the carried files use.)
- Upstream changed the source of Ryoku adapter qml/services/Brightness.qml: services/Brightness.qml (Upstream probes ddcutil, asdbctl and brightnessctl itself. Ryoku&#x27;s device service owns those and the brightness keys, so this keeps upstream&#x27;s API over it.)
- Upstream changed the source of Ryoku adapter qml/services/Recorder.qml: services/Recorder.qml (Ryoku&#x27;s Recorder keeps the capture and its state: the service forwards to it instead of polling pidof gpu-screen-recorder and calling caelestia record.)
- Upstream changed the source of Ryoku adapter qml/Scene.qml: shell.qml (Ryoku&#x27;s entry: builds upstream&#x27;s shell.qml inside Ryoku&#x27;s shell process and routes its surfaces through Ryoku&#x27;s bus.)
- Derive on upstream head failed: caelestia-dots/cli:src/caelestia/data/schemes/*/*/*.txt: sources from a second upstream are read offline only

<details>
<summary>4 overlaps settled by the bot</summary>

**both sides changed different words**

- qml/modules/dashboard/performance/HeroCard.qml:91
- qml/modules/drawers/ContentWindow.qml:142
- qml/modules/lock/NotifDock.qml:29

**both sides&#x27; import changes are in**

- qml/modules/launcher/services/Schemes.qml:6


</details>

<details>
<summary>33 new files</summary>

- qml/components/annotation/Annotation.qml
- qml/components/annotation/AnnotationSubmenu.qml
- qml/components/annotation/AnnotationToolbar.qml
- qml/components/annotation/AnnotationWindow.qml
- qml/components/annotation/ToolbarButton.qml
- qml/components/controls/ColourPicker.qml
- qml/components/controls/TextAreaBase.qml
- qml/components/controls/TextCursor.qml
- qml/components/filedialog/DialogState.qml
- qml/components/filedialog/FooterSearch.qml
- qml/components/widgets/notifs/NotifActions.qml
- qml/components/widgets/notifs/NotifAvatar.qml
- qml/components/widgets/notifs/NotifGroupCard.qml
- qml/components/widgets/notifs/NotifGroupHeader.qml
- qml/components/widgets/notifs/NotifGroupList.qml
- qml/components/widgets/notifs/NotifItem.qml
- qml/components/widgets/notifs/NotifSwipeArea.qml
- qml/daemons/BlurController.qml
- qml/daemons/IpcReceiver.qml
- qml/modules/drawers/PanelBlobs.qml
- qml/modules/launcher/services/WallpaperSearch.qml
- qml/modules/overlays/CaptureOverlay.qml
- qml/modules/overlays/CaptureState.qml
- qml/modules/overlays/CaptureSurface.qml
- qml/modules/overlays/RegionClients.qml
- qml/modules/overlays/RegionSelect.qml
- qml/modules/overlays/RegionSelectOverlay.qml
- qml/modules/overlays/RegionSelectSurface.qml
- qml/modules/overlays/RegionSelection.qml
- qml/modules/overlays/RegionState.qml
- qml/modules/overlays/RegionToolbar.qml
- data/source/plugin/Config/libconfig.hpp
- qml/services/InternalIpc.qml

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- daemons/GameMode.qml: 0 added or changed, 1 removed or changed
- daemons/Shortcuts.qml: 0 added or changed, 1 removed or changed
- modules/lock/Lock.qml: 1 added or changed, 0 removed or changed
- services/Audio.qml: 0 added or changed, 1 removed or changed
- services/Brightness.qml: 0 added or changed, 1 removed or changed
- services/Hypr.qml: 1 added or changed, 2 removed or changed
- services/InternalIpc.qml: 1 added or changed, 0 removed or changed
- services/Notifs.qml: 0 added or changed, 1 removed or changed
- services/Players.qml: 0 added or changed, 1 removed or changed
- services/Wallpapers.qml: 0 added or changed, 1 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 43 upstream commits</summary>

- [e2548b68985b](https://github.com/caelestia-dots/shell/commit/e2548b68985bd4f5103e58b34c1eb519b9192842) — Danny Atropos: fix(services): prevent caps/num lock binds from being shadowed (#2425)
- [39fab9b5c7d8](https://github.com/caelestia-dots/shell/commit/39fab9b5c7d8d8e3544af9396e4936eaea29ce45) — Danny Atropos: fix(config): import vmap in utilitiesconfig (#2430)
- [886941fe29f8](https://github.com/caelestia-dots/shell/commit/886941fe29f8bcefe0a0d2cddeb6bd3ed0eee20e) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [691289d4dbfd](https://github.com/caelestia-dots/shell/commit/691289d4dbfdaa23437f62276ff1ffd6c9327880) — 2 * r + 2 * t: refactor: use lib in multimedia module (#2241)
- [d7da41fdad86](https://github.com/caelestia-dots/shell/commit/d7da41fdad86f1b8f72d65633be1172629fdcfd1) — 2 * r + 2 * t: feat: add C++ scheme module (#2242)
- [a16c9a396ed8](https://github.com/caelestia-dots/shell/commit/a16c9a396ed82e212eed4a30fd0ec7b1b1526f61) — 2 * r + 2 * t: refactor!: migrate to C++ scheme module (#2244)
- [d80556bc2e37](https://github.com/caelestia-dots/shell/commit/d80556bc2e37e6aaabce57157a8723ba38d82289) — 2 * r + 2 * t: build: use lib CMake macros (#2245)
- [db5a1e571f02](https://github.com/caelestia-dots/shell/commit/db5a1e571f0253807d2293cbabf23fd83944671a) — 2 * r + 2 * t: feat(models): add notif models (#2246)
- [5c96659ba4f7](https://github.com/caelestia-dots/shell/commit/5c96659ba4f7d8dfa003d26527585cd7987b3b70) — 2 * r + 2 * t: refactor: wire up notif models to QML (#2247)
- [bad3e455a0aa](https://github.com/caelestia-dots/shell/commit/bad3e455a0aac89c3e80061f6c85062efc67600d) — 2 * r + 2 * t: refactor(models,notifs): per monitor popup notifs (#2255)
- [7490f463be2d](https://github.com/caelestia-dots/shell/commit/7490f463be2db2fb13331180ca0c935860fad755) — 2 * r + 2 * t: feat(notifs): support custom notif actions via hints (#2259)
- [8c92a8cffdeb](https://github.com/caelestia-dots/shell/commit/8c92a8cffdeba9cd3768fc9eb26762e0c2b7d74f) — 2 * r + 2 * t: fix(notifs): invoke default for actionOnClick (#2262)
- [039ff5c89730](https://github.com/caelestia-dots/shell/commit/039ff5c89730d1044ef38d1f34a5a88cc287a214) — 2 * r + 2 * t: feat(components)!: improve file dialog (#2267)
- [c0451ad8fb4d](https://github.com/caelestia-dots/shell/commit/c0451ad8fb4d65e3ee16f6b7d45fa1db6cd14ec0) — 2 * r + 2 * t: perf(multimedia): thumbnail videos without loading player (#2268)
- [36cc254b2a9a](https://github.com/caelestia-dots/shell/commit/36cc254b2a9abfb61c1a5c6789c49e4b334a56f6) — 2 * r + 2 * t: feat(dash,lock): allow video profile pics (#2269)
- [de243690eaf0](https://github.com/caelestia-dots/shell/commit/de243690eaf07e32e1616d77cdafdca10e2467fc) — 2 * r + 2 * t: feat!: improve region picker + add annotations (#2296)
- [94e2e4b4a974](https://github.com/caelestia-dots/shell/commit/94e2e4b4a974c68899fe5a3f4d3ee86c96360642) — 2 * r + 2 * t: feat: add standalone region picker, annotate &amp; IPC (#2297)
- [0314f12c46e6](https://github.com/caelestia-dots/shell/commit/0314f12c46e69ce3bd64d0b8ac1925b84603c378) — 2 * r + 2 * t: fix: resolve opaque qml types (#2300)
- [ffd9b9cf43f5](https://github.com/caelestia-dots/shell/commit/ffd9b9cf43f5a0177c1b923d98c17cf6a061ea6f) — 2 * r + 2 * t: refactor(scheme,settings): use FileWatcher from lib (#2385)
- [8b3ba15e1daa](https://github.com/caelestia-dots/shell/commit/8b3ba15e1daae75a1c53d9c91c31262bd3b2fe74) — 2 * r + 2 * t: feat(services): use recording state from the lib (#2437)
- [4a11471febb8](https://github.com/caelestia-dots/shell/commit/4a11471febb83d54e95a5196aee7af2db34dd0cb) — 2 * r + 2 * t: feat!: add internal IPC registry + wallpaper IPC (#2438)
- [23152036d05a](https://github.com/caelestia-dots/shell/commit/23152036d05a1292a8449a990d25b108ac482327) — 2 * r + 2 * t: refactor(config)!: move wall dir &amp; smart scheme to lib config (#2443)
- [2db5a09bbce3](https://github.com/caelestia-dots/shell/commit/2db5a09bbce3876703419cee31be631335570d81) — 2 * r + 2 * t: feat(scheme): support all dynamic schemes (#2444)
- [dd7414e21f71](https://github.com/caelestia-dots/shell/commit/dd7414e21f7185ac0c4b1bea15b7beb9cff9ff91) — Danny Atropos: chore(nix): add caelestia-lib input mapping (#2448)
- [9e9bc9b93eb6](https://github.com/caelestia-dots/shell/commit/9e9bc9b93eb67a560aa5f685d29acc8e6d1beedc) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [2d186dd796cf](https://github.com/caelestia-dots/shell/commit/2d186dd796cff6fc0f171fa10773ddb295de84c7) — 2 * r + 2 * t: ci: use reusable workflows from .github (#2446)
- [392906cbcc7a](https://github.com/caelestia-dots/shell/commit/392906cbcc7a6c8397f81af1140fb23020f964d7) — 2 * r + 2 * t: build(nix): expose plugin manifest on main derivation (#2451)
- [6243d2dd327d](https://github.com/caelestia-dots/shell/commit/6243d2dd327d920b602083a2b5940178bc64e355) — 2 * r + 2 * t: fix(models): emit notify when notif image changes (#2453)
- [ebe500dd4262](https://github.com/caelestia-dots/shell/commit/ebe500dd4262158962ddde541511141b3214d284) — 2 * r + 2 * t: feat(components): animate notif replacements (#2454)
- [5eed782b5e25](https://github.com/caelestia-dots/shell/commit/5eed782b5e25a07529d0c4922af6449aac8ab61f) — 2 * r + 2 * t: fix(overlays): set region select open on complete (#2456)
- [6dfba1227ff4](https://github.com/caelestia-dots/shell/commit/6dfba1227ff4fa018c9e45ab60b7d2467c2a4de1) — 2 * r + 2 * t: fix(components): elide compact notif bodies (#2459)
- [9a7020641b63](https://github.com/caelestia-dots/shell/commit/9a7020641b63351145671497b56f808f4a7daf91) — Shrewdy was taken: fix(nix): update quickshell flake url (#2478)
- [84a08ca45e2e](https://github.com/caelestia-dots/shell/commit/84a08ca45e2e9d1ad65080a50048d206e61a2804) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [be1da29ae455](https://github.com/caelestia-dots/shell/commit/be1da29ae4552cb01531c9ceb5ccc488413367a8) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [567814da9271](https://github.com/caelestia-dots/cli/commit/567814da9271772869e4d19cc3c06f37e70566b5) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [4f895548b3e1](https://github.com/caelestia-dots/cli/commit/4f895548b3e1b4b86aed18ac91a74c68fafa5f6f) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [86d44cad45a5](https://github.com/caelestia-dots/cli/commit/86d44cad45a50c8bb210659d4aef75f36f7cf136) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [686e9c08cc1b](https://github.com/caelestia-dots/cli/commit/686e9c08cc1bb3b01becc9daa2520d3acabb3179) — 2 * r + 2 * t: ci: add workflow to generate CI image (#196)
- [e4ab3b834cc8](https://github.com/caelestia-dots/cli/commit/e4ab3b834cc8bcb58e620fd447b144481b9e328f) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [1f428513a797](https://github.com/caelestia-dots/cli/commit/1f428513a79742df2365f297a089b96821e96b61) — 2 * r + 2 * t: feat!: rewrite in C++ backed by lib (#189)
- [979a5e79299c](https://github.com/caelestia-dots/cli/commit/979a5e79299cbd4144f59435c1754093f85f9a8b) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [7e7eabd8dc8d](https://github.com/caelestia-dots/cli/commit/7e7eabd8dc8d9c1dca0fb630f3b0abeb914a7654) — Danny Atropos: ci: align workflows with shell counterparts (#197)
- [1d30663744b1](https://github.com/caelestia-dots/cli/commit/1d30663744b1dd0eab9379806a01b94839355265) — github-actions[bot]: chore(nix): update flake inputs [CI]

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
