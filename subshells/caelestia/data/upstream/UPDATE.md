## Upstream update: caelestia

- [caelestia-dots/shell](https://github.com/caelestia-dots/shell): [18e5e002c550 → 6dfba1227ff4](https://github.com/caelestia-dots/shell/compare/18e5e002c5504e32842fa5d7e0af997f24a8779e...6dfba1227ff4fa018c9e45ab60b7d2467c2a4de1)
- [caelestia-dots/cli](https://github.com/caelestia-dots/cli): [0a8354190367 → 979a5e79299c](https://github.com/caelestia-dots/cli/compare/0a835419036758daa3600c50a52f38f2a4136e80...979a5e79299cbd4144f59435c1754093f85f9a8b)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve caelestia <file>`.

- [ ] qml/components/containers/StyledWindow.qml (components/containers/StyledWindow.qml): overlapping upstream and local edits
- [ ] qml/components/filedialog/CurrentItem.qml (components/filedialog/CurrentItem.qml): removed or moved upstream but still listed in the Ryoku adapter qml/components/filedialog/qmldir; update both by hand
- [ ] qml/components/filedialog/Sizes.qml (components/filedialog/Sizes.qml): removed or moved upstream but still listed in the Ryoku adapter qml/components/filedialog/qmldir; update both by hand
- [ ] qml/components/misc/Ref.qml (components/misc/Ref.qml): removed or moved upstream but still listed in the Ryoku adapter qml/components/misc/qmldir; update both by hand
- [ ] qml/components/widgets/ExtraIndicator.qml (components/widgets/ExtraIndicator.qml): removed or moved upstream but still listed in the Ryoku adapter qml/components/widgets/qmldir; update both by hand
- [ ] qml/components/images/FadeImage.qml (components/widgets/FadeImage.qml): removed or moved upstream but still listed in the Ryoku adapter qml/components/images/qmldir; update both by hand
- [ ] qml/modules/dashboard/performance/HeroCard.qml (modules/dashboard/performance/HeroCard.qml): overlapping upstream and local edits
- [ ] qml/modules/drawers/ContentWindow.qml (modules/drawers/ContentWindow.qml): overlapping upstream and local edits
- [ ] qml/modules/launcher/items/VariantItem.qml (modules/launcher/items/VariantItem.qml): removed or moved upstream but still listed in the Ryoku adapter qml/modules/launcher/items/qmldir; update both by hand
- [ ] qml/modules/launcher/services/M3Variants.qml (modules/launcher/services/M3Variants.qml): add/delete conflicts with local contribution
- [ ] qml/modules/launcher/services/Schemes.qml (modules/launcher/services/Schemes.qml): overlapping upstream and local edits
- [ ] qml/modules/lock/NotifDock.qml (modules/lock/NotifDock.qml): overlapping upstream and local edits
- [ ] qml/modules/lock/NotifGroup.qml (modules/lock/NotifGroup.qml): add/delete conflicts with local contribution
- [ ] qml/modules/nexus/pages/LanguageAndRegion.qml (modules/nexus/pages/LanguageAndRegion.qml): overlapping upstream and local edits
- [ ] qml/modules/nexus/pages/wallandstyle/WallpaperSelect.qml (modules/nexus/pages/wallandstyle/WallpaperSelect.qml): overlapping upstream and local edits
- [ ] qml/modules/notifications/Notification.qml (modules/notifications/Notification.qml): removed or moved upstream but still listed in the Ryoku adapter qml/modules/notifications/qmldir; update both by hand
- [ ] qml/modules/sidebar/Notif.qml (modules/sidebar/Notif.qml): removed or moved upstream but still listed in the Ryoku adapter qml/modules/sidebar/qmldir; update both by hand
- [ ] qml/modules/sidebar/NotifActionList.qml (modules/sidebar/NotifActionList.qml): removed or moved upstream but still listed in the Ryoku adapter qml/modules/sidebar/qmldir; update both by hand
- [ ] qml/modules/sidebar/NotifDockList.qml (modules/sidebar/NotifDockList.qml): overlapping upstream and local edits
- [ ] qml/modules/sidebar/NotifGroup.qml (modules/sidebar/NotifGroup.qml): removed or moved upstream but still listed in the Ryoku adapter qml/modules/sidebar/qmldir; update both by hand
- [ ] qml/modules/sidebar/NotifGroupList.qml (modules/sidebar/NotifGroupList.qml): add/delete conflicts with local contribution
- [ ] qml/modules/windowinfo/Buttons.qml (modules/windowinfo/Buttons.qml): overlapping upstream and local edits
- [ ] qml/services/Colours.qml (services/Colours.qml): add/delete conflicts with local contribution
- [ ] qml/services/InternalIpc.qml (services/InternalIpc.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/services/NotifData.qml (services/NotifData.qml): removed or moved upstream but still listed in the Ryoku adapter qml/services/qmldir; update both by hand
- [ ] qml/services/Wallpapers.qml (services/Wallpapers.qml): add/delete conflicts with local contribution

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

### Adopted upstream files

- qml/components/annotation/Annotation.qml
- qml/components/annotation/AnnotationSubmenu.qml
- qml/components/annotation/AnnotationToolbar.qml
- qml/components/annotation/AnnotationWindow.qml
- qml/components/annotation/ToolbarButton.qml
- qml/components/controls/ColourPicker.qml
- qml/components/controls/TextAreaBase.qml
- qml/components/controls/TextCursor.qml
- qml/components/effects/InvertedCorners.qml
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

### Review and acceptance

- [ ] Verify independent/full/mixed entry loading and complete unload.
- [ ] Verify Settings palette and Ryoku/authored design modes.
- [ ] Review keybinding ports and announce remaps/exclusions.
- [ ] Capture changed UI and run version-matched resource measurements.
- [ ] Owner review; downloads stay paused until accepted.

### Ryoku platform shortcuts

Items never bind these chords; Ryoku routes them to the selected component.

| Shortcut | Ryoku command |
| --- | --- |
| SUPER+W | `ryogami wallpaper ui` |
| SUPER+V | `ryoku-shell clipboard` |
| SUPER+ESCAPE | `ryoku-shell quicksettings` |
| SUPER+COMMA | `ryoku-shell hub open` |
| SUPER+PERIOD | `ryoku-shell subshell-settings` |
| SUPER+SPACE | `ryoku-shell launcher` |
| SUPER+K | `ryoku-shell cheatsheet` |
| SUPER+TAB | `ryoku-shell overview` |
| SUPER+L | `ryoku-shell lock` |

The item’s `data/KEYBINDINGS.md` records each port, remap, exclusion and outstanding definition. Compositor keymaps are excluded automatically; only global shortcut and IPC definitions need a decision.

### Affected files and components

| Source | Port | Components | Result |
| --- | --- | --- | --- |
| .envrc | outside port | shared | outside port |
| .github/actions/verify-checks/action.yml | outside port | shared | outside port |
| .github/scopes.txt | outside port | shared | outside port |
| .github/workflows/build.yml | outside port | shared | outside port |
| .github/workflows/check-format.yml | outside port | shared | outside port |
| .github/workflows/check-issue-title.yml | outside port | shared | outside port |
| .github/workflows/check-pr-title.yml | outside port | shared | outside port |
| .github/workflows/detect-changes.yml | outside port | shared | outside port |
| .github/workflows/lint.yml | outside port | shared | outside port |
| .github/workflows/release.yml | outside port | shared | outside port |
| .github/workflows/update-flake-inputs.yml | outside port | shared | outside port |
| .github/workflows/update-image.yml | outside port | shared | outside port |
| .github/zizmor.yml | outside port | shared | outside port |
| CMakeLists.txt | outside port | shared | outside port |
| README.md | outside port | shared | outside port |
| components/AnimLoader.qml | qml/components/AnimLoader.qml | shared | merged; local changes preserved |
| components/Logo.qml | qml/components/Logo.qml | shared | merged; local changes preserved |
| components/MaterialIcon.qml | qml/components/MaterialIcon.qml | shared | merged; local changes preserved |
| components/StateLayer.qml | qml/components/StateLayer.qml | shared | merged; local changes preserved |
| components/StyledText.qml | qml/components/StyledText.qml | shared | merged; local changes preserved |
| components/annotation/Annotation.qml | qml/components/annotation/Annotation.qml | shared | adopted |
| components/annotation/AnnotationSubmenu.qml | qml/components/annotation/AnnotationSubmenu.qml | shared | adopted |
| components/annotation/AnnotationToolbar.qml | qml/components/annotation/AnnotationToolbar.qml | bar | adopted |
| components/annotation/AnnotationWindow.qml | qml/components/annotation/AnnotationWindow.qml | shared | adopted |
| components/annotation/ToolbarButton.qml | qml/components/annotation/ToolbarButton.qml | bar | adopted |
| components/containers/StyledWindow.qml | qml/components/containers/StyledWindow.qml | shared | conflict |
| components/controls/ButtonBase.qml | qml/components/controls/ButtonBase.qml | shared | merged; local changes preserved |
| components/controls/CircularIndicator.qml | qml/components/controls/CircularIndicator.qml | shared | merged; local changes preserved |
| components/controls/CircularProgress.qml | qml/components/controls/CircularProgress.qml | shared | merged; local changes preserved |
| components/controls/ColourPicker.qml | qml/components/controls/ColourPicker.qml | shared | adopted |
| components/controls/FilledSlider.qml | qml/components/controls/FilledSlider.qml | shared | merged; local changes preserved |
| components/controls/IconButton.qml | qml/components/controls/IconButton.qml | shared | merged; local changes preserved |
| components/controls/IconTextButton.qml | qml/components/controls/IconTextButton.qml | shared | merged; local changes preserved |
| components/controls/LoadingIndicator.qml | qml/components/controls/LoadingIndicator.qml | shared | merged; local changes preserved |
| components/controls/Menu.qml | qml/components/controls/Menu.qml | shared | merged; local changes preserved |
| components/controls/SearchBar.qml | qml/components/controls/SearchBar.qml | bar | merged; local changes preserved |
| components/controls/SplitButton.qml | qml/components/controls/SplitButton.qml | shared | merged; local changes preserved |
| components/controls/StyledProgressBar.qml | qml/components/controls/StyledProgressBar.qml | bar | merged; local changes preserved |
| components/controls/StyledRadioButton.qml | qml/components/controls/StyledRadioButton.qml | shared | merged; local changes preserved |
| components/controls/StyledScrollBar.qml | qml/components/controls/StyledScrollBar.qml | bar | merged; local changes preserved |
| components/controls/StyledSlider.qml | qml/components/controls/StyledSlider.qml | shared | merged; local changes preserved |
| components/controls/StyledSpinBox.qml | qml/components/controls/StyledSpinBox.qml | shared | merged; local changes preserved |
| components/controls/StyledSwitch.qml | qml/components/controls/StyledSwitch.qml | shared | merged; local changes preserved |
| components/controls/StyledTextField.qml | qml/components/controls/StyledTextField.qml | shared | merged; local changes preserved |
| components/controls/TextAreaBase.qml | qml/components/controls/TextAreaBase.qml | shared | adopted |

All 640 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- components/filedialog/FolderContents.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- components/widgets/ExtraIndicator.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- components/widgets/WavyTopRect.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- daemons/GameMode.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- daemons/IdleInhibit.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- daemons/Shortcuts.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- modules/dashboard/media/BackgroundShapes.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/lock/Lock.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- modules/notifications/Content.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Audio.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- services/Brightness.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- services/Hypr.qml: 1 added/changed, 2 removed/changed definitions, listed in the report.
- services/InternalIpc.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- services/NotifData.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Notifs.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- services/Players.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- services/Wallpapers.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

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
- [567814da9271](https://github.com/caelestia-dots/cli/commit/567814da9271772869e4d19cc3c06f37e70566b5) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [4f895548b3e1](https://github.com/caelestia-dots/cli/commit/4f895548b3e1b4b86aed18ac91a74c68fafa5f6f) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [86d44cad45a5](https://github.com/caelestia-dots/cli/commit/86d44cad45a50c8bb210659d4aef75f36f7cf136) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [686e9c08cc1b](https://github.com/caelestia-dots/cli/commit/686e9c08cc1bb3b01becc9daa2520d3acabb3179) — 2 * r + 2 * t: ci: add workflow to generate CI image (#196)
- [e4ab3b834cc8](https://github.com/caelestia-dots/cli/commit/e4ab3b834cc8bcb58e620fd447b144481b9e328f) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [1f428513a797](https://github.com/caelestia-dots/cli/commit/1f428513a79742df2365f297a089b96821e96b61) — 2 * r + 2 * t: feat!: rewrite in C++ backed by lib (#189)
- [979a5e79299c](https://github.com/caelestia-dots/cli/commit/979a5e79299cbd4144f59435c1754093f85f9a8b) — github-actions[bot]: chore(nix): update flake inputs [CI]

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
