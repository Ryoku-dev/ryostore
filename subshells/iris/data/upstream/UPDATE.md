## Upstream update: iris

- [snowarch/iNiR](https://github.com/snowarch/iNiR): [b0f97e4d744c → b0f97e4d744c](https://github.com/snowarch/iNiR/compare/b0f97e4d744cab89ca1be4244d8e125082c2fca9...b0f97e4d744cab89ca1be4244d8e125082c2fca9)
- [snowarch/inir-hub](https://github.com/snowarch/inir-hub): [edfd44bcd7a6 → 1c38f0d80301](https://github.com/snowarch/inir-hub/compare/edfd44bcd7a6761308c28aaae3155e9fa5177c11...1c38f0d803016833e197d0c8b1555ef2e7de7252)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve iris <file>`.

- [ ] qml/inir/assets/wallpapers/120523661_p0.jpg (assets/wallpapers/120523661_p0.jpg): Mapped file missing from verified archive: assets/wallpapers/120523661_p0.jpg
- [ ] qml/inir/modules/common/Directories.qml (modules/common/Directories.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/ThemePresets.qml (modules/common/ThemePresets.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/functions/Session.qml (modules/common/functions/Session.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/functions/ShellExec.qml (modules/common/functions/ShellExec.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/widgets/GlyphAtlas.qml (modules/common/glyph/GlyphAtlas.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/common/widgets/qmldir; update both by hand
- [ ] qml/inir/modules/common/widgets/GlyphLookGrid.qml (modules/common/glyph/GlyphLookGrid.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/common/widgets/qmldir; update both by hand
- [ ] qml/inir/modules/common/widgets/GlyphWord.qml (modules/common/glyph/GlyphWord.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/common/widgets/qmldir; update both by hand
- [ ] qml/inir/modules/common/models/quickToggles/CloudflareWarpToggle.qml (modules/common/models/quickToggles/CloudflareWarpToggle.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/models/quickToggles/ScreenSnipToggle.qml (modules/common/models/quickToggles/ScreenSnipToggle.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/widgets/CavaSpectrum.qml (modules/common/widgets/CavaSpectrum.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/widgets/CircularProgress.qml (modules/common/widgets/CircularProgress.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/widgets/ContextMenu.qml (modules/common/widgets/ContextMenu.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/widgets/GlyphArt.qml (modules/common/widgets/GlyphArt.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/common/widgets/qmldir; update both by hand
- [ ] qml/inir/modules/common/widgets/LiveWindowCapture.qml (modules/common/widgets/LiveWindowCapture.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/widgets/LiveWindowCaptureView.qml (modules/common/widgets/LiveWindowCaptureView.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/widgets/LiveWindowCropView.qml (modules/common/widgets/LiveWindowCropView.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/widgets/ThumbnailImage.qml (modules/common/widgets/ThumbnailImage.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/common/widgets/WallpaperGlyphs.qml (modules/common/widgets/WallpaperGlyphs.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/common/widgets/qmldir; update both by hand
- [ ] qml/inir/modules/common/widgets/WallpaperVideoTransition.qml (modules/common/widgets/WallpaperVideoTransition.qml): not allowed by the store&#x27;s checks: &#x27;Qt.resolvedUrl(&quot;wallpaperTransitions/&quot; + shaderName + &quot;.frag.qsb&quot;)&#x27; may load each of qml/inir/modules/common/widgets/wallpaperTransitions/Doom.frag.qsb, qml/inir/modules/common/widgets/wallpaperTransitions/Peel.frag.qsb, qml/inir/modules/common/widgets/wallpaperTransitions/circlePit.frag.qsb and 22 more, which part &#x27;bar&#x27;, &#x27;bar&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;colorscheme/iris-angel&#x27;, &#x27;colorscheme/iris-angel-light&#x27;, &#x27;colorscheme/iris-ayu&#x27;, ...
- [ ] qml/inir/modules/mediaControls/MediaControls.qml (modules/shared/mediaControls/MediaControls.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/regionSelector/RegionSelectorRouter.qml (modules/shared/regionSelector/RegionSelectorRouter.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/ShellIrisPanelsImpl.qml (snowarch/inir-hub:families/iris/ShellIrisPanelsImpl.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/background/IrisDesktopActions.qml (snowarch/inir-hub:families/iris/background/IrisDesktopActions.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/bar/IrisBar.qml (snowarch/inir-hub:families/iris/bar/IrisBar.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/inir/modules/iris/bar/IrisIsland.qml (snowarch/inir-hub:families/iris/bar/IrisIsland.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/bar/island/IslandActivityPage.qml (snowarch/inir-hub:families/iris/bar/island/IslandActivityPage.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/bar/island/IslandBarZones.qml (snowarch/inir-hub:families/iris/bar/island/IslandBarZones.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/bar/island/IslandDesktopPage.qml (snowarch/inir-hub:families/iris/bar/island/IslandDesktopPage.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/bar/island/IslandLiveGrid.qml (snowarch/inir-hub:families/iris/bar/island/IslandLiveGrid.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/bar/island/IslandShelfPage.qml (snowarch/inir-hub:families/iris/bar/island/IslandShelfPage.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/bar/island/designs/ledger/Desktop.qml (snowarch/inir-hub:families/iris/bar/island/designs/ledger/Desktop.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/bar/island/designs/tiles/Desktop.qml (snowarch/inir-hub:families/iris/bar/island/designs/tiles/Desktop.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/components/IrisArtwork.qml (snowarch/inir-hub:families/iris/components/IrisArtwork.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/components/IrisColumnStrip.qml (snowarch/inir-hub:families/iris/components/IrisColumnStrip.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/components/IrisGlassEdge.qml (snowarch/inir-hub:families/iris/components/IrisGlassEdge.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/control/IrisControlGrid.qml (snowarch/inir-hub:families/iris/control/IrisControlGrid.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/control/IrisControlOptions.qml (snowarch/inir-hub:families/iris/control/IrisControlOptions.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/control/IrisQuickPanel.qml (snowarch/inir-hub:families/iris/control/IrisQuickPanel.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/dock/IrisDock.qml (snowarch/inir-hub:families/iris/dock/IrisDock.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/edit/IrisEditBar.qml (snowarch/inir-hub:families/iris/edit/IrisEditBar.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/edit/IrisEditRows.qml (snowarch/inir-hub:families/iris/edit/IrisEditRows.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/edit/IrisShelfOptions.qml (snowarch/inir-hub:families/iris/edit/IrisShelfOptions.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/iris/edit/qmldir; update both by hand
- [ ] qml/inir/modules/iris/edit/IrisWidgetSheet.qml (snowarch/inir-hub:families/iris/edit/IrisWidgetSheet.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/iris/edit/qmldir; update both by hand
- [ ] qml/inir/modules/iris/edit/IrisWidgetShelf.qml (snowarch/inir-hub:families/iris/edit/IrisWidgetShelf.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/iris/edit/qmldir; update both by hand
- [ ] qml/inir/modules/iris/notificationPopup/IrisBanners.qml (snowarch/inir-hub:families/iris/notificationPopup/IrisBanners.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/notificationPopup/IrisNotificationPopup.qml (snowarch/inir-hub:families/iris/notificationPopup/IrisNotificationPopup.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/onScreenDisplay/IrisOSD.qml (snowarch/inir-hub:families/iris/onScreenDisplay/IrisOSD.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/orbit/IrisOrbitThumb.qml (snowarch/inir-hub:families/iris/orbit/IrisOrbitThumb.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/palette/IrisPalette.qml (snowarch/inir-hub:families/iris/palette/IrisPalette.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/pieces/IrisPieces.qml (snowarch/inir-hub:families/iris/pieces/IrisPieces.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/preview/IrisGroupPreview.qml (snowarch/inir-hub:families/iris/preview/IrisGroupPreview.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/preview/scenes/BarZonesScene.qml (snowarch/inir-hub:families/iris/preview/scenes/BarZonesScene.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/prism/controls/PrismDesigns.qml (snowarch/inir-hub:families/iris/prism/controls/PrismDesigns.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/iris/prism/controls/qmldir; update both by hand
- [ ] qml/inir/modules/iris/prism/controls/PrismModes.qml (snowarch/inir-hub:families/iris/prism/controls/PrismModes.qml): not allowed by the store&#x27;s checks: relative import &#x27;root:modules/common/glyph/GlyphArt.js&#x27; must be relative to the item
- [ ] qml/inir/modules/iris/prism/fx/PrismRefraction.qml (snowarch/inir-hub:families/iris/prism/fx/PrismRefraction.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/iris/prism/fx/qmldir; update both by hand
- [ ] qml/inir/modules/iris/prism/model/PrismModel.qml (snowarch/inir-hub:families/iris/prism/model/PrismModel.qml): overlapping upstream and local edits
- [ ] qml/inir/modules/iris/prism/parts/PrismHeading.qml (snowarch/inir-hub:families/iris/prism/parts/PrismHeading.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/iris/prism/parts/qmldir; update both by hand
- [ ] qml/inir/modules/iris/prism/parts/PrismHero.qml (snowarch/inir-hub:families/iris/prism/parts/PrismHero.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/iris/prism/parts/qmldir; update both by hand
- [ ] qml/inir/modules/iris/prism/parts/PrismHomeDeck.qml (snowarch/inir-hub:families/iris/prism/parts/PrismHomeDeck.qml): removed or moved upstream but still listed in the Ryoku adapter qml/inir/modules/iris/prism/parts/qmldir; update both by hand
- All 99 conflicts are retained in `data/upstream/report.json`.

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/iris/qml/inir/modules/common/widgets/GlyphArt.qml:158: &#x27;GlyphForms.frag.qsb&#x27; may load one of qml/inir/modules/common/glyph/GlyphForms.frag.qsb, which part &#x27;bar&#x27;, &#x27;bar&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;colorscheme/iris-angel&#x27;, &#x27;colorscheme/iris-angel-light&#x27;, &#x27;colorscheme/iris-ayu&#x27;, &#x27;colorscheme/iris-catppuccin-frappe&#x27;, &#x27;colorscheme/iris-catppuccin-latte&#x27;, &#x27;colorscheme/iris-catppuccin-macchiato&#x27;, &#x27;colorscheme/iris-catppuccin-mocha&#x27;, &#x27;colorscheme/iris-cobalt2&#x27;, &#x27;colors...
- [ ] subshells/iris/qml/inir/modules/common/widgets/GlyphArt.qml:191: &#x27;GlyphStats.frag.qsb&#x27; may load one of qml/inir/modules/common/glyph/GlyphStats.frag.qsb, which part &#x27;bar&#x27;, &#x27;bar&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;colorscheme/iris-angel&#x27;, &#x27;colorscheme/iris-angel-light&#x27;, &#x27;colorscheme/iris-ayu&#x27;, &#x27;colorscheme/iris-catppuccin-frappe&#x27;, &#x27;colorscheme/iris-catppuccin-latte&#x27;, &#x27;colorscheme/iris-catppuccin-macchiato&#x27;, &#x27;colorscheme/iris-catppuccin-mocha&#x27;, &#x27;colorscheme/iris-cobalt2&#x27;, &#x27;colors...
- [ ] subshells/iris/qml/inir/modules/common/widgets/GlyphArt.qml:227: &#x27;GlyphCompose.frag.qsb&#x27; may load one of qml/inir/modules/common/glyph/GlyphCompose.frag.qsb, which part &#x27;bar&#x27;, &#x27;bar&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;colorscheme/iris-angel&#x27;, &#x27;colorscheme/iris-angel-light&#x27;, &#x27;colorscheme/iris-ayu&#x27;, &#x27;colorscheme/iris-catppuccin-frappe&#x27;, &#x27;colorscheme/iris-catppuccin-latte&#x27;, &#x27;colorscheme/iris-catppuccin-macchiato&#x27;, &#x27;colorscheme/iris-catppuccin-mocha&#x27;, &#x27;colorscheme/iris-cobalt2&#x27;, &#x27;co...
- [ ] subshells/iris/qml/inir/modules/common/widgets/GlyphArt.qml:250: &#x27;GlyphArt.frag.qsb&#x27; may load one of qml/inir/modules/common/glyph/GlyphArt.frag.qsb, which part &#x27;bar&#x27;, &#x27;bar&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;colorscheme/iris-angel&#x27;, &#x27;colorscheme/iris-angel-light&#x27;, &#x27;colorscheme/iris-ayu&#x27;, &#x27;colorscheme/iris-catppuccin-frappe&#x27;, &#x27;colorscheme/iris-catppuccin-latte&#x27;, &#x27;colorscheme/iris-catppuccin-macchiato&#x27;, &#x27;colorscheme/iris-catppuccin-mocha&#x27;, &#x27;colorscheme/iris-cobalt2&#x27;, &#x27;colorschem...
- [ ] subshells/iris/qml/inir/modules/iris/prism/model/PrismModel.qml:110: &#x27;Qt.resolvedUrl(&quot;../../settings/&quot; + dress.view)&#x27; may load each of qml/inir/modules/iris/settings/IrisBarArrangement.qml, qml/inir/modules/iris/settings/IrisDisplayFacts.qml, qml/inir/modules/iris/settings/IrisMouseMap.qml and 3 more, which part &#x27;bar&#x27;, &#x27;bar&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;cheatsheet/iris-cheatsheet&#x27;, &#x27;colorscheme/iris-angel&#x27;, &#x27;colorscheme/iris-angel-light&#x27;, &#x27;colorscheme/iris-ayu&#x27;, &#x27;colorscheme/iris-catppuccin-frappe&#x27;, &#x27;...

### Warnings

- Derive on upstream head failed: snowarch/inir-hub:families/iris/settings/IrisThemes.qml: sources from a second upstream are read offline only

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
| snowarch/inir-hub:components/video-editor/README.md | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/controls/CropOverlay.qml | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/hub.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/icon.svg | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/pages/EditorPage.qml | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/plugin.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/scripts/open_with.py | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/scripts/test_backend.py | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/scripts/test_filters.py | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/scripts/test_probe.py | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/scripts/video_backend.py | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/scripts/video_images.py | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/scripts/video_probe.py | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/scripts/video_recorder.py | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/state/EditorSession.qml | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/state/IrisActivity.qml | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/state/RecordingBridge.qml | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/state/VideoBackend.qml | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/state/qmldir | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/ar_SA.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/de_DE.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/en_US.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/es_419.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/fr_FR.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/he_HE.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/hi_IN.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/id_ID.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/it_IT.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/ja_JP.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/kl_GL.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/ko_KR.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/pt_BR.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/ru_RU.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/tr_TR.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/uk_UA.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/vi_VN.json | outside port | shared | outside port |
| snowarch/inir-hub:components/video-editor/translations/zh_CN.json | outside port | shared | outside port |
| snowarch/inir-hub:families/iris/prism/controls/PrismModes.qml | qml/inir/modules/iris/prism/controls/PrismModes.qml | shared | conflict |
| snowarch/inir-hub:families/iris/screens/IrisRest.qml | qml/inir/modules/iris/screens/IrisRest.qml | shared | conflict |
| snowarch/inir-hub:families/iris/settings/IrisWindowRules.qml | qml/inir/modules/iris/settings/IrisWindowRules.qml | settings | conflict |

### Contributor credit

Upstream commits (original authors and links):

- [1c38f0d80301](https://github.com/snowarch/inir-hub/commit/1c38f0d803016833e197d0c8b1555ef2e7de7252) — ruiya: video-editor: enable Open With via desktop entry overrides (#75)

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
