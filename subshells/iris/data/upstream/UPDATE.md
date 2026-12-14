## Upstream update: iris

- [snowarch/iNiR](https://github.com/snowarch/iNiR): [28365436c2a0 → 0493dc993e41](https://github.com/snowarch/iNiR/compare/28365436c2a00d083d29503aacfc0b5b321d67c6...0493dc993e41f72093e629474df803cd523ecea4)
- [snowarch/inir-hub](https://github.com/snowarch/inir-hub): [295acfaca01c → edfd44bcd7a6](https://github.com/snowarch/inir-hub/compare/295acfaca01cc44e3bd1994f3e9f4a5001424e1f...edfd44bcd7a6761308c28aaae3155e9fa5177c11)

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
- Upstream changed the source of Ryoku adapter qml/inir/services/Booru.qml: services/Booru.qml (Ryoku adapter (protected in schema 1).)
- All 130 warnings are retained in `data/upstream/report.json`.

### Adopted upstream files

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
- All 544 adopted files are retained in `data/upstream/report.json`.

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
| .github/CONTRIBUTING.md | outside port | shared | outside port |
| .github/ISSUE_TEMPLATE/bug_report.yml | outside port | shared | outside port |
| .github/ISSUE_TEMPLATE/config.yml | outside port | shared | outside port |
| .github/ISSUE_TEMPLATE/feature_request.yml | outside port | shared | outside port |
| .github/ISSUE_TEMPLATE/question.yml | outside port | shared | outside port |
| .github/scripts/issue_maintenance.py | outside port | shared | outside port |
| .github/scripts/test_issue_maintenance.py | outside port | shared | outside port |
| .github/workflows/issue-maintenance.yml | outside port | shared | outside port |
| .gitignore | outside port | shared | outside port |
| .shellcheckrc | outside port | shared | outside port |
| CHANGELOG.md | outside port | shared | outside port |
| GlobalStates.qml | qml/inir/GlobalStates.qml | shared | Ryoku adapter |
| Makefile | outside port | shared | outside port |
| README.md | outside port | shared | outside port |
| VERSION | outside port | shared | outside port |
| assets/icons/aerynos-symbolic.svg | qml/inir/assets/icons/aerynos-symbolic.svg | shared | adopted |
| assets/sounds/README.md | qml/inir/assets/sounds/README.md | shared | adopted |
| assets/sounds/arcade/batteryCritical.oga | qml/inir/assets/sounds/arcade/batteryCritical.oga | shared | adopted |
| assets/sounds/arcade/batteryFull.oga | qml/inir/assets/sounds/arcade/batteryFull.oga | shared | adopted |
| assets/sounds/arcade/batteryLow.oga | qml/inir/assets/sounds/arcade/batteryLow.oga | shared | adopted |
| assets/sounds/arcade/boot.oga | qml/inir/assets/sounds/arcade/boot.oga | shared | adopted |
| assets/sounds/arcade/close.oga | qml/inir/assets/sounds/arcade/close.oga | shared | adopted |
| assets/sounds/arcade/deviceAdded.oga | qml/inir/assets/sounds/arcade/deviceAdded.oga | shared | adopted |
| assets/sounds/arcade/deviceRemoved.oga | qml/inir/assets/sounds/arcade/deviceRemoved.oga | shared | adopted |
| assets/sounds/arcade/error.oga | qml/inir/assets/sounds/arcade/error.oga | shared | adopted |
| assets/sounds/arcade/lock.oga | qml/inir/assets/sounds/arcade/lock.oga | shared | adopted |
| assets/sounds/arcade/login.oga | qml/inir/assets/sounds/arcade/login.oga | shared | adopted |
| assets/sounds/arcade/navigate.oga | qml/inir/assets/sounds/arcade/navigate.oga | shared | adopted |
| assets/sounds/arcade/notification.oga | qml/inir/assets/sounds/arcade/notification.oga | shared | adopted |
| assets/sounds/arcade/notificationCritical.oga | qml/inir/assets/sounds/arcade/notificationCritical.oga | shared | adopted |
| assets/sounds/arcade/open.oga | qml/inir/assets/sounds/arcade/open.oga | shared | adopted |
| assets/sounds/arcade/pomodoroDone.oga | qml/inir/assets/sounds/arcade/pomodoroDone.oga | shared | adopted |
| assets/sounds/arcade/powerPlug.oga | qml/inir/assets/sounds/arcade/powerPlug.oga | shared | adopted |
| assets/sounds/arcade/powerUnplug.oga | qml/inir/assets/sounds/arcade/powerUnplug.oga | shared | adopted |
| assets/sounds/arcade/screenshot.oga | qml/inir/assets/sounds/arcade/screenshot.oga | shared | adopted |
| assets/sounds/arcade/select.oga | qml/inir/assets/sounds/arcade/select.oga | shared | adopted |
| assets/sounds/arcade/timerDone.oga | qml/inir/assets/sounds/arcade/timerDone.oga | shared | adopted |
| assets/sounds/arcade/toggleOff.oga | qml/inir/assets/sounds/arcade/toggleOff.oga | shared | adopted |
| assets/sounds/arcade/toggleOn.oga | qml/inir/assets/sounds/arcade/toggleOn.oga | shared | adopted |
| assets/sounds/arcade/volume.oga | qml/inir/assets/sounds/arcade/volume.oga | shared | adopted |
| assets/sounds/aurora/batteryCritical.oga | qml/inir/assets/sounds/aurora/batteryCritical.oga | shared | adopted |
| assets/sounds/aurora/batteryFull.oga | qml/inir/assets/sounds/aurora/batteryFull.oga | shared | adopted |
| assets/sounds/aurora/batteryLow.oga | qml/inir/assets/sounds/aurora/batteryLow.oga | shared | adopted |
| assets/sounds/aurora/boot.oga | qml/inir/assets/sounds/aurora/boot.oga | shared | adopted |
| assets/sounds/aurora/close.oga | qml/inir/assets/sounds/aurora/close.oga | shared | adopted |

All 2819 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- GlobalStates.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- modules/common/Config.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/Directories.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/functions/ColorUtils.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/functions/StringUtils.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/widgets/CavaSpectrum.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/widgets/SettingsSearchRegistry.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/widgets/WallpaperCrossfader.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/shared/cheatsheet/CheatsheetKeybinds.qml: 2 added/changed, 0 removed/changed definitions, listed in the report.
- modules/shared/regionSelector/RegionSelectorRouter.qml: 0 added/changed, 6 removed/changed definitions, listed in the report.
- services/AppSearch.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Audio.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Booru.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Brightness.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- services/CavaTheme.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/CompositorService.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/CustomWidgets.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/DesktopWidgetLayout.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/DesktopWidgetStacks.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/DeviceEvents.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/GameMode.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/GlobalActions.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Hub.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/HyprlandModel.js: 1 added/changed, 0 removed/changed definitions, listed in the report.
- services/Idle.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- services/LivePins.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Lume.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/MaterialThemeLoader.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/MinimizedWindows.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/MprisController.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Network.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Notifications.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/ScreenTime.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/TimerService.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Vpn.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Wallhaven.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/WallpaperLuma.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Wallpapers.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Weather.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/WidgetPowerManager.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/WorldClock.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/YtMusic.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/deferred/CavaService.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/deferred/Cliphist.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/deferred/EasyEffects.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/deferred/LauncherSearch.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/deferred/PackageSearch.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/bar/IrisBar.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/control/IrisControlCenter.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/dock/IrisDock.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/edit/IrisEditBar.qml: 2 added/changed, 0 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/edit/IrisEditStage.qml: 10 added/changed, 0 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/edit/IrisWidgetBar.qml: 4 added/changed, 3 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/lock/IrisLockRehearsal.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/orbit/IrisOrbit.qml: 0 added/changed, 2 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/palette/IrisPalette.qml: 0 added/changed, 2 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/prism/PrismPanel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/session/IrisSessionScreen.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/settings/IrisSettings.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- snowarch/inir-hub:families/iris/sidebar/IrisSidebar.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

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
- [e9020f25fa14](https://github.com/snowarch/iNiR/commit/e9020f25fa1490802f358e467ee7888a01d12d45) — snowarch: fix(setup): compare setup copies without cmp
- [4d73a8c16cb7](https://github.com/snowarch/iNiR/commit/4d73a8c16cb72208c266f3a0fb2ef84d4c18e1dd) — snowarch: fix(setup): clock and reading fonts on aerynos and void
- [40c6a6b85eff](https://github.com/snowarch/iNiR/commit/40c6a6b85eff64b1f471db703e352f1d45deed7e) — snowarch: feat(setup): umbriel built on aerynos
- [0783d11eae03](https://github.com/snowarch/iNiR/commit/0783d11eae033f3b08c454e63895298772b17446) — snowarch: feat(setup): umbriel with its portal on void and aerynos
- [86e3b93feea5](https://github.com/snowarch/iNiR/commit/86e3b93feea55957a0ed7a4c21b4dbcf490691c9) — snowarch: docs(setup): umbriel and its portal on void and aerynos
- [e8bdf637c47e](https://github.com/snowarch/iNiR/commit/e8bdf637c47eb4e61ca287954e205a29b4cc6ed0) — snowarch: fix(hub): a component says the families it works in
- [425a10147610](https://github.com/snowarch/iNiR/commit/425a10147610c6cd1464154bd5093851a03ec7b5) — snowarch: fix(setup): kde-cli-tools on debian, ubuntu and fedora
- [314e4fe07419](https://github.com/snowarch/iNiR/commit/314e4fe074198186476e644cb62e10f5a7119919) — snowarch: fix(umbriel): prism settings glass on umbriel
- [62c7782becaf](https://github.com/snowarch/iNiR/commit/62c7782becafdb254e48117928fc90dd4ea53a12) — snowarch: chore(i18n): strings moved to their catalogs
- [72a6d837a0d1](https://github.com/snowarch/iNiR/commit/72a6d837a0d179383ff9731ebf3d478bbc8af434) — snowarch: fix(git): plugins linked into modules are each person&#x27;s own
- [b51abb9c8243](https://github.com/snowarch/iNiR/commit/b51abb9c82430566c4751bdfc520b0dc40e23ece) — snowarch: fix(hub): an item linked from a folder reads installed
- [66aa458e4acf](https://github.com/snowarch/iNiR/commit/66aa458e4acf3ca86160b31a1467981c56ab4098) — snowarch: fix(rules): say when niri&#x27;s config can&#x27;t be read
- [678b2c76fa85](https://github.com/snowarch/iNiR/commit/678b2c76fa85557e72b33da7e95825016ce2f663) — snowarch: feat(iris): defaults for modular prism widget aspects
- [74a6f9e68f47](https://github.com/snowarch/iNiR/commit/74a6f9e68f4747aa6ae0c3aeb55e46d9134ad694) — snowarch: fix(security): outside text never enters a shell script
- [36f6eb84f58e](https://github.com/snowarch/iNiR/commit/36f6eb84f58e373da71a0344186029845771c5d9) — snowarch: fix(config): drop the prism widget aspect defaults
- [04def69901dc](https://github.com/snowarch/iNiR/commit/04def69901dc43fab8f529957c97ed55097b4be3) — snowarch: fix(setup): a stopped files step fails the install
- [46b15b5bc604](https://github.com/snowarch/iNiR/commit/46b15b5bc604454f354933d20ce0effd3e5f4a9b) — snowarch: fix(backdrop): no blurred copy over umbriel&#x27;s wallpaper
- [c977315e8e98](https://github.com/snowarch/iNiR/commit/c977315e8e989bbaf1cbc921d0c7759f3fc75e9e) — snowarch: feat(config): prism settings look defaults to folders
- [a04202eabe41](https://github.com/snowarch/iNiR/commit/a04202eabe41464ba5b9f04edf4565af2bbcdd81) — snowarch: fix(config): drop prismLook, a default nothing reads
- [2ce49341d6e0](https://github.com/snowarch/iNiR/commit/2ce49341d6e0a8bf9452b63f14a38a288738c604) — snowarch: feat(nihil): the config slot, IPC and setup&#x27;s family picker for NiHiL
- [4e3c20631e3a](https://github.com/snowarch/iNiR/commit/4e3c20631e3a257622327df2130420c95bfffbe4) — snowarch: fix(config): prismLook back in the defaults, Prism&#x27;s Look row and the iRiS schema read it
- [3d486bd4e97c](https://github.com/snowarch/iNiR/commit/3d486bd4e97c50ee0b119ca212ea4a1c3303664b) — snowarch: feat(shared): region toolbar and square overlay plates for nihil
- [a6ba7e7677ba](https://github.com/snowarch/iNiR/commit/a6ba7e7677ba5ad3cbd27c0b52ee3c6141889382) — snowarch: chore(ipc): registry with the nihil family
- [1c7aa88361ca](https://github.com/snowarch/iNiR/commit/1c7aa88361ca1a01e3224c00de4ce7e5c3ac643f) — snowarch: chore(ipc): registry script with the nihil family
- [e18e29a8e3cb](https://github.com/snowarch/iNiR/commit/e18e29a8e3cb973d5684a807ad9bb4130b6cbd3c) — snowarch: chore(nihil): remove the family from the base
- [33a85c860d8e](https://github.com/snowarch/iNiR/commit/33a85c860d8eb94dfde13755939ea17ae438f602) — snowarch: feat(defaults): Prism Home keys: its blocks, head art and greeting
- [5b70a4f7f85b](https://github.com/snowarch/iNiR/commit/5b70a4f7f85be6d2629609732a056205dada280d) — snowarch: feat(nihil): the config slot, IPC and setup&#x27;s family picker for NiHiL
- [c0268654aa92](https://github.com/snowarch/iNiR/commit/c0268654aa92904957397ffd26a17a957aa63c6e) — snowarch: chore(ipc): nihil surfaces in the registry
- [ff3b829f7b89](https://github.com/snowarch/iNiR/commit/ff3b829f7b89fcf61d872e3687b3a3fa090063dd) — snowarch: chore(ipc): nihil deck pages in the registry
- [e3ef49399bef](https://github.com/snowarch/iNiR/commit/e3ef49399bef1ac365b916b67215147bddf28294) — snowarch: chore(ipc): nihil dashboard docs in the registry
- [ccf59079c4a3](https://github.com/snowarch/iNiR/commit/ccf59079c4a390f7dce2c427e3623c91cf81b53a) — snowarch: fix(apps): identity rules without writes in bindings
- [463027b2098f](https://github.com/snowarch/iNiR/commit/463027b2098f26a73ceb5f0bb24f4af03e9ab6b0) — snowarch: chore(nihil): remove the family from the base
- [674dacc0ed4a](https://github.com/snowarch/iNiR/commit/674dacc0ed4a1d0ce6b9977a8c92b2e2cfd39bd6) — snowarch: perf(apps): the compositor starts every app
- [e3b784f160f8](https://github.com/snowarch/iNiR/commit/e3b784f160f83241b4dfb57ab96410c0f874c2b2) — snowarch: fix(update): give older installs the java variable
- [be027f0c4a85](https://github.com/snowarch/iNiR/commit/be027f0c4a85f1c08ef67eb1513bdb30576e052c) — snowarch: fix(update): java line goes under the block header
- [8cf1a21bb3bf](https://github.com/snowarch/iNiR/commit/8cf1a21bb3bfd1fe228007ac4c2946bc5be4e8a1) — snowarch: fix(polkit): the password prompt gets the keys
- [23105fe02374](https://github.com/snowarch/iNiR/commit/23105fe023745a25268a0d772e6d2f4f00de3070) — snowarch: feat(defaults): prism side column keys
- [6c8e17afd28a](https://github.com/snowarch/iNiR/commit/6c8e17afd28a38aaf95e88e4bfa6de52e17f2610) — snowarch: feat(widgets): add expressive m3 widgets and palette fade
- [7ebdb01a2290](https://github.com/snowarch/iNiR/commit/7ebdb01a2290657a45d62c8e767b09cdef0d2c6a) — snowarch: fix(widgets): sync iris widget defaults and choice button ink
- [6110d275e2b9](https://github.com/snowarch/iNiR/commit/6110d275e2b9be5fb3292e40c2d7c44ccd110ae0) — snowarch: feat(edit): undo, revert and sheets for bar and dock
- [4d63ed82bbcc](https://github.com/snowarch/iNiR/commit/4d63ed82bbccbcaf1098843a558460c2213bb093) — snowarch: feat(defaults): dock lift and notch return keys
- [07fe7bf50d34](https://github.com/snowarch/iNiR/commit/07fe7bf50d341e99421de49b2087f367cd7e389f) — snowarch: fix(i18n): translate new widget strings in the base
- [cadf89fdf926](https://github.com/snowarch/iNiR/commit/cadf89fdf92672b67b47c47a88b8ed89bd389593) — snowarch: feat(config): migrate widget vibrance to intensity
- [b38c92d333d0](https://github.com/snowarch/iNiR/commit/b38c92d333d066631edd3312b66c832370f9db87) — snowarch: feat(sounds): sound packs for every shell event
- [f95072529421](https://github.com/snowarch/iNiR/commit/f9507252942166ab53e133109f4f2e1ce9d2b46d) — snowarch: fix(wallpapers): desktop path follows family wallpaper
- [d842895763c5](https://github.com/snowarch/iNiR/commit/d842895763c57a3b718e8334e5e5dc6dee0b1710) — snowarch: feat(rest): rest screen and welcome ipc
- [bb0870b34c6e](https://github.com/snowarch/iNiR/commit/bb0870b34c6e13b908baf0511be8e70c151672b8) — snowarch: feat(defaults): iris accent swap key
- [b27fae64b58e](https://github.com/snowarch/iNiR/commit/b27fae64b58e2652c981939fcc5744a0ee8070b4) — snowarch: feat(theme): swap accent and tertiary in the shell
- [6d506fd7986b](https://github.com/snowarch/iNiR/commit/6d506fd7986b9fb8768994b781452fbbb3ff007a) — snowarch: refactor(audio): one owner for the event sound label
- [fb7e8d30ca92](https://github.com/snowarch/iNiR/commit/fb7e8d30ca9200cb6d88a189227acd0a4b84656e) — snowarch: fix(rest): empty mask item, until in the base
- The complete commit/author list is in `data/upstream/credits.json` and the report.

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
