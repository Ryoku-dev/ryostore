## Upstream update: hakuspace

- [hakuimaku/hakuspace](https://github.com/hakuimaku/hakuspace): [1cc1afbb7ba2 → fcb46beca559](https://github.com/hakuimaku/hakuspace/compare/1cc1afbb7ba2812cb84eac2f104396769de30f50...fcb46beca559fbddfebed23571cb3cdf872f676e)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve hakuspace <file>`.

- [ ] qml/hakuspace/components/NavigationPanel.qml (src/home/.config/quickshell/hakuspace/components/NavigationPanel.qml): overlapping upstream and local edits
- [ ] qml/hakuspace/components/actionmenu/pages/ClipboardPage.qml (src/home/.config/quickshell/hakuspace/components/actionmenu/pages/ClipboardPage.qml): overlapping upstream and local edits
- [ ] qml/hakuspace/components/actionmenu/pages/ExitPage.qml (src/home/.config/quickshell/hakuspace/components/actionmenu/pages/ExitPage.qml): overlapping upstream and local edits
- [ ] qml/hakuspace/components/actionmenu/pages/ThemeAccentPage.qml (src/home/.config/quickshell/hakuspace/components/actionmenu/pages/ThemeAccentPage.qml): overlapping upstream and local edits
- [ ] qml/hakuspace/components/sidebar/SidebarControlCenter.qml (src/home/.config/quickshell/hakuspace/components/hakumenu/ControlCenter.qml): overlapping upstream and local edits
- [ ] qml/hakuspace/components/hakumenu/ThemeList.qml (src/home/.config/quickshell/hakuspace/components/hakumenu/ThemeList.qml): overlapping upstream and local edits
- [ ] qml/hakuspace/components/lock/LockSurface.qml (src/home/.config/quickshell/hakuspace/components/lock/LockSurface.qml): overlapping upstream and local edits
- [ ] qml/hakuspace/components/sidebar/SidebarClipboard.qml (src/home/.config/quickshell/hakuspace/components/sidebar/SidebarClipboard.qml): overlapping upstream and local edits
- [ ] qml/hakuspace/config/UiCatalog.js (src/home/.config/quickshell/hakuspace/config/UiCatalog.js): overlapping upstream and local edits
- [ ] qml/hakuspace/services/HyprlandWindowActions.qml (src/home/.config/quickshell/hakuspace/services/HyprlandWindowActions.qml): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/hakuspace&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/hakuspace/services/HyprlandWindowActions.qml&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/hakuspace/services/UiState.qml (src/home/.config/quickshell/hakuspace/services/UiState.qml): overlapping upstream and local edits
- [ ] qml/hakuspace/services/WindowModeSettings.qml (src/home/.config/quickshell/hakuspace/services/WindowModeSettings.qml): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/hakuspace&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/hakuspace/services/WindowModeSettings.qml&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/hakuspace/services/DockApps.qml (src/home/.config/quickshell/hakuspace/services/DockApps.qml): the Ryoku adapter lacks what merged files now use: activateWindow (used by qml/hakuspace/services/AppBarPreviewService.qml); activeWindow (used by qml/hakuspace/services/AppBarPreviewService.qml); canMinimize (used by qml/hakuspace/components/appbar/AppBarMenuContent.qml, qml/hakuspace/components/appbar/AppBarWindowCard.qml); captureSource (used by qml/hakuspace/components/appbar/AppBarWindowCard.qml); closeWindow (used by qml/hakuspace/services/AppBarPreviewService.qml); cycleWindow (used by qml/hakuspa...
- [ ] qml/hakuspace/services/Env.qml (src/home/.config/quickshell/hakuspace/services/Env.qml): the Ryoku adapter lacks what merged files now use: stateDesktopIconsEnabled (used by qml/hakuspace/services/DesktopWidgetService.qml); stateDesktopWidgetsLayout (used by qml/hakuspace/services/DesktopWidgetService.qml)
- [ ] qml/hakuspace/services/ShellSettingsStore.qml (src/home/.config/quickshell/hakuspace/services/ShellSettingsStore.qml): the Ryoku adapter lacks what merged files now use: agentOpenTrigger (used by qml/hakuspace/components/agent/AgentTrigger.qml); barVisibilityMode (used by qml/hakuspace/components/LeftBar.qml, qml/hakuspace/components/Taskbar.qml, qml/hakuspace/components/TopBar.qml and more); clock24h (used by qml/hakuspace/components/dashboard/DashboardClockCard.qml, qml/hakuspace/components/desktop/widgets/DesktopClockFramelessWidget.qml, qml/hakuspace/components/desktop/widgets/DesktopClockWidget.qml and more); clockS...
- [ ] qml/hakuspace/services/SysStats.qml (src/home/.config/quickshell/hakuspace/services/SysStats.qml): the Ryoku adapter lacks what merged files now use: hasCpu (used by qml/hakuspace/components/desktop/widgets/DesktopPerformanceWidget.qml)
- [ ] qml/hakuspace/services/Theme.qml (src/home/.config/quickshell/hakuspace/services/Theme.qml): the Ryoku adapter lacks what merged files now use: agentPanelHeightRatio (used by qml/hakuspace/components/AgentPanel.qml); agentPanelMinHeight (used by qml/hakuspace/components/AgentPanel.qml); agentPanelMinWidth (used by qml/hakuspace/components/AgentPanel.qml); agentPanelWidthRatio (used by qml/hakuspace/components/AgentPanel.qml); agentTriggerHeight (used by qml/hakuspace/components/agent/AgentTrigger.qml); agentTriggerWidthRatio (used by qml/hakuspace/components/agent/AgentTrigger.qml); borderFocus ...

### Warnings

- Upstream changed the source of Ryoku adapter qml/hakuspace/components/actionmenu/pages/ThemeFontPage.qml: src/home/.config/quickshell/hakuspace/components/actionmenu/pages/ThemeFontPage.qml (Ryoku seam: HakuSpace&#x27;s font family and size are the item&#x27;s own settings, so the Theme page&#x27;s font rows open them in Hub instead of listing fc-list&#x27;s fonts.)
- Upstream changed the source of Ryoku adapter qml/hakuspace/components/actionmenu/pages/ThemeFontSizePage.qml: src/home/.config/quickshell/hakuspace/components/actionmenu/pages/ThemeFontSizePage.qml (Ryoku seam: HakuSpace&#x27;s font family and size are the item&#x27;s own settings, so the Theme page&#x27;s font rows open them in Hub instead of listing fc-list&#x27;s fonts.)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Audio.qml: src/home/.config/quickshell/hakuspace/services/Audio.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Brightness.qml: src/home/.config/quickshell/hakuspace/services/Brightness.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Cava.qml: src/home/.config/quickshell/hakuspace/services/Cava.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/DeviceHubService.qml: src/home/.config/quickshell/hakuspace/services/DeviceHubService.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/DockApps.qml: src/home/.config/quickshell/hakuspace/services/DockApps.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Env.qml: src/home/.config/quickshell/hakuspace/services/Env.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/LockState.qml: src/home/.config/quickshell/hakuspace/services/LockState.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Notifications.qml: src/home/.config/quickshell/hakuspace/services/Notifications.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/PowerProfile.qml: src/home/.config/quickshell/hakuspace/services/PowerProfile.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Recorder.qml: src/home/.config/quickshell/hakuspace/services/Recorder.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/ShellSettingsStore.qml: src/home/.config/quickshell/hakuspace/services/ShellSettingsStore.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/SysStats.qml: src/home/.config/quickshell/hakuspace/services/SysStats.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/TaskManagerService.qml: src/home/.config/quickshell/hakuspace/services/TaskManagerService.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/Theme.qml: src/home/.config/quickshell/hakuspace/services/Theme.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/UserIdentity.qml: src/home/.config/quickshell/hakuspace/services/UserIdentity.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/WallpaperLibrary.qml: src/home/.config/quickshell/hakuspace/services/WallpaperLibrary.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/WindowNavigator.qml: src/home/.config/quickshell/hakuspace/services/WindowNavigator.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/qmldir: src/home/.config/quickshell/hakuspace/services/qmldir (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Derive on upstream head failed: src/home/.config/quickshell/hakuspace/config/UiCatalog.js: line 443: unterminated expression

### Adopted upstream files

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
- All 128 adopted files are retained in `data/upstream/report.json`.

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
| .gitignore | outside port | shared | excluded: Repository metadata. |
| README.md | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| assets/screenshot/hikai-3.webp | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| docs/core/hyprland-floating.md | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| docs/core/settings-schema.md | outside port | settings | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| docs/core/util.md | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| docs/hikai.md | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| docs/management.md | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| docs/vietnamese/VN_management.md | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| docs/vietnamese/hikai.md | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| rollback.sh | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/core.sh | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/core_metadata.py | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/desktop_defaults.sh | outside port | desktop | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/directories.sh | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/doctor.sh | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/migrate.py | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/migrations/v27.01.json | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/registry.sh | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/unlink.sh | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/variables.sh | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| src/core/.hakuspace-core.json | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/.hakuspace-settings-owner.json | outside port | settings | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/.hakuspace-settings-providers.json | outside port | settings | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/.hakuspace-settings.json | outside port | settings | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/README.md | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/appbar_ctl.sh | outside port | bar | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/appbar_layer.py | outside port | bar | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/appbar_preview.py | outside port | bar | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/backend_rofi.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/cava_layer.py | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/classic_palette.py | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/clipboard_rofi.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/display_share_rofi.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/exit_rofi.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/hakumenu_rofi.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/hm_general.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/hm_general_rofi.py | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/hm_setting.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/launcher_rofi.sh | outside port | launcher | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/niri_animation_rofi.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/power_rofi.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/record_rofi.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/shell_rofi.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/classic/shortcut_rofi.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |

All 570 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- src/home/.config/hypr/config/keybinding.lua: 74 added/changed, 0 removed/changed definitions, listed in the report.
- src/home/.config/mango/bind.conf: 77 added/changed, 0 removed/changed definitions, listed in the report.
- src/home/.config/niri/keybinds.kdl: 92 added/changed, 0 removed/changed definitions, listed in the report.
- src/home/.config/quickshell/hakuspace/components/NavigationPanel.qml: 1 added/changed, 1 removed/changed definitions, listed in the report.
- src/home/.config/quickshell/hakuspace/components/hakumenu/HakuMenuRoot.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/home/.config/quickshell/hakuspace/components/wallpaper/WallpaperBrowser.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- src/home/.config/quickshell/hakuspace/ipc/UtilityIpc.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- src/home/.config/quickshell/hakuspace/services/WindowNavigator.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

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
- [74c0e949795d](https://github.com/hakuimaku/hakuspace/commit/74c0e949795dd74965afa8548a23f3e7bd383f18) — Daffa Maulana Satria: fix(screenshot): guard against overlapping capture sessions (#44)
- [cc83357e7d9d](https://github.com/hakuimaku/hakuspace/commit/cc83357e7d9d452053f9c64226ae4f6b554e0c8e) — hakuimaku: docs(readme): credit Arucaden for all merged contributions
- [8b14912cbc5d](https://github.com/hakuimaku/hakuspace/commit/8b14912cbc5d3c6b8eb7a6c8ee11a21c0e83617b) — hakuimaku: fix(agent): enhance setup card with scrolling logs and dynamic messages
- [1376199a7aa4](https://github.com/hakuimaku/hakuspace/commit/1376199a7aa4dd641533b3344a33e61b59570e3d) — hakuimaku: fix(agent): restore the last selected mode when reopening the panel
- [f7ed9d273fdc](https://github.com/hakuimaku/hakuspace/commit/f7ed9d273fdcbf289b5b1563812f095e5a056797) — hakuimaku: feat(hakumenu): move sidebar controls into the Hub tab
- [fc307d2cefe6](https://github.com/hakuimaku/hakuspace/commit/fc307d2cefe65a4381873618061ae52fb7a48ab3) — hakuimaku: core(record): include source labels, ports, and default state in json
- [df6a946e14d7](https://github.com/hakuimaku/hakuspace/commit/df6a946e14d742da8072f23e2c2bb6bfa10de4a6) — hakuimaku: hikai(record): display human-readable microphone labels and default state
- [9b48bbc76706](https://github.com/hakuimaku/hakuspace/commit/9b48bbc767065fc08e6eb969f078cbb73e1c2f8d) — hakuimaku: feat(session): unify autostart across compositors
- [728fb7cce1ed](https://github.com/hakuimaku/hakuspace/commit/728fb7cce1ede25c81090f58da6f33747efc5d8d) — hakuimaku: hikai: add workarea edge border and shadow for frame and flare surfaces
- [fd8613c6ef6c](https://github.com/hakuimaku/hakuspace/commit/fd8613c6ef6c6f18d96711d3ec28a362d7fd70ba) — hakuimaku: hikai: replace flare MultiEffect shadows with zero-FBO vector strokes
- [64292ac9dc1b](https://github.com/hakuimaku/hakuspace/commit/64292ac9dc1b015e77e9a72c8e7ee1450861724b) — hakuimaku: hikai: reduce idle surface footprint and standardize tooltip policy
- [20e1e66572df](https://github.com/hakuimaku/hakuspace/commit/20e1e66572dfdf95bd0f12d23b545daea411ac4a) — hakuimaku: feat(hyprland): add opt-in floating window mode
- [47ad4b2ab227](https://github.com/hakuimaku/hakuspace/commit/47ad4b2ab227263ba3b0c8786449d271880ee9de) — hakuimaku: hikai(theme): add window titlebar button color tokens
- [519b35c8238f](https://github.com/hakuimaku/hakuspace/commit/519b35c8238fbd621a52486242dea38315b20bc5) — hakuimaku: core(hyprland): refine floating mode titlebar, snap, maximize, and geometry
- [227a845996b3](https://github.com/hakuimaku/hakuspace/commit/227a845996b34147ff57bdc1f43cc09fee49730e) — hakuimaku: hikai(settings): remove routine autosave status messages
- [217d28fe054c](https://github.com/hakuimaku/hakuspace/commit/217d28fe054c097533b8cf7a54fa1eb1d62ac872) — hakuimaku: hikai(dock): expand dockbar full width on maximized windows
- [d62edd60c954](https://github.com/hakuimaku/hakuspace/commit/d62edd60c954ae4d5af1f3d0dd2000d20b2cc495) — hakuimaku: hikai(leftbar): align side flares and modules to bottom inset
- [b10afa4a034b](https://github.com/hakuimaku/hakuspace/commit/b10afa4a034b98d5301a8d3565c8997b32d6048b) — hakuimaku: hikai(navigator): speed up alt-tab focus and activation
- [5df8a2f7dc9e](https://github.com/hakuimaku/hakuspace/commit/5df8a2f7dc9ec10a25b76478ae51618a155117f2) — hakuimaku: hyprland: cache shell backend in window navigator keybind
- [c88bba461820](https://github.com/hakuimaku/hakuspace/commit/c88bba4618206aa9de98b8ceaead81c9c59b9a08) — hakuimaku: core(hyprland): add floating mode policy and titlebar unit tests
- [ac92aef823f1](https://github.com/hakuimaku/hakuspace/commit/ac92aef823f1e54854f447a4b00846f973a2926d) — hakuimaku: hikai(settings): update preference schema version in protocol test
- [716dc4a503c9](https://github.com/hakuimaku/hakuspace/commit/716dc4a503c95ceac2196400ac43b998e54d5c30) — hakuimaku: core(hyprland): keep titlebars on all floating windows and fix minimize button
- [967c9cb6059d](https://github.com/hakuimaku/hakuspace/commit/967c9cb6059d44e9bf0dc9e8b6d210ae5ddfe4e6) — hakuimaku: classic(appbar): add window preview popover, hover-to-peek and nav
- [33d1342424e1](https://github.com/hakuimaku/hakuspace/commit/33d1342424e16b4cf39e07b7d32cb50b40651a23) — hakuimaku: hikai(appbar): add floating window previews, hover-to-peek and nav
- [a96d68624cab](https://github.com/hakuimaku/hakuspace/commit/a96d68624cab66bfd68f81f28adb0e7e0012e08a) — hakuimaku: hikai(windownav): add thumbnails to alt-tab and flush textures
- [12c8a684966e](https://github.com/hakuimaku/hakuspace/commit/12c8a684966e6ece52ff0eb4715d5cdeb125a364) — hakuimaku: core(hyprland): add drag-to-edge snap and restore titlebar on refloat
- [be8402f764d6](https://github.com/hakuimaku/hakuspace/commit/be8402f764d6cf573ae1084c04665f636f4931fe) — hakuimaku: hikai(hakumenu): suppress top-edge trigger during window drags
- [8ea0825688d9](https://github.com/hakuimaku/hakuspace/commit/8ea0825688d91b82ee6ae4d225d34d3221290b3f) — hakuimaku: hikai(navigator): enlarge switcher grid and broaden alt release
- [3e7db6be282d](https://github.com/hakuimaku/hakuspace/commit/3e7db6be282dbe98776b04d303614d189e985198) — hakuimaku: hyprland: add titlebar toggle keybind and alt-release watchdog
- [d55abef8fb71](https://github.com/hakuimaku/hakuspace/commit/d55abef8fb711b181e8e10d59b257b4b3fcb7056) — hakuimaku: README: document hyprland floating mode features and keybinds
- [84ee66c3c9f4](https://github.com/hakuimaku/hakuspace/commit/84ee66c3c9f42e81cd652d909789a3b18d50dfc9) — hakuimaku: core(hyprland): suspend and restore sibling fullscreen on focus
- [c0effb522e53](https://github.com/hakuimaku/hakuspace/commit/c0effb522e53dad4a8f63b098c108a34bcd74cd2) — hakuimaku: hikai(windownav): preserve client fullscreen state on switch
- [f8748eae4151](https://github.com/hakuimaku/hakuspace/commit/f8748eae41511ca8aea246ffdeb59996e14ebf1c) — hakuimaku: hikai(dock): keep autohide dock compact when maximized
- [dd972a78f96d](https://github.com/hakuimaku/hakuspace/commit/dd972a78f96d07aaabb1ed7cd8d97e688d0aa968) — hakuimaku: core(hyprland): expand floating windows when Hyprbar is hidden
- [64a6f71495d7](https://github.com/hakuimaku/hakuspace/commit/64a6f71495d7c52bd008a073d793f86454885a1a) — hakuimaku: core(appearance): add per-mode visual ecosystem toggle
- [aa83b73347c1](https://github.com/hakuimaku/hakuspace/commit/aa83b73347c1868655903a1bffd3ff0adb75d821) — hakuimaku: hikai: make settings and agent layers persistent across overlays
- [2ce018d63a8f](https://github.com/hakuimaku/hakuspace/commit/2ce018d63a8fdd135aa8a8b1c7945ee4459b5a20) — hakuimaku: hikai(settings): add wifi, bluetooth, sound, display and accent controls
- [f2ed2ab6c465](https://github.com/hakuimaku/hakuspace/commit/f2ed2ab6c465f09a6ed478e8f738f19b3e66eba0) — hakuimaku: test(settings): update expected preference schema value in schema backend test
- [cffa9441f5e6](https://github.com/hakuimaku/hakuspace/commit/cffa9441f5e67d6cd031a5c8911e50356d6ff9d9) — hakuimaku: core(appearance): add per-component visual ecosystem and manual theme setters
- [d0eb76cd7586](https://github.com/hakuimaku/hakuspace/commit/d0eb76cd7586ad6cd15d71fab6efd5f917189e25) — hakuimaku: classic(theme): add visual ecosystem component toggles to rofi menu
- [554133826523](https://github.com/hakuimaku/hakuspace/commit/554133826523a60e9a65d898a0717d594abe5b19) — hakuimaku: hikai(settings): add ecosystem and wm tabs, polish controls and dropdown token
- [dd2450dd0da4](https://github.com/hakuimaku/hakuspace/commit/dd2450dd0da4581953e5abd95abfaa05f42aabc3) — hakuimaku: hikai(hakumenu): add performance tab pin button to keep menu open on exit
- [c1249e63110f](https://github.com/hakuimaku/hakuspace/commit/c1249e63110f307162fcacc33e80c6298a4353a9) — hakuimaku: hyprland: enable blur xray and reduce haze passes and size
- [0c8feb3a73ab](https://github.com/hakuimaku/hakuspace/commit/0c8feb3a73ab63f2deec3e766dfde5e64c103e64) — hakuimaku: fix(tests): update expected preference schema value in SettingsProtocolTests
- [40e6473e97c6](https://github.com/hakuimaku/hakuspace/commit/40e6473e97c6bbd9863805e61b1d1d523347121c) — hakuimaku: hikai: scope workarea edge border and shadow to RoundedScreen
- [a98bf09fb4bd](https://github.com/hakuimaku/hakuspace/commit/a98bf09fb4bd549434b3e65d560e40bba764ae7f) — hakuimaku: hikai(notifications): show red notification dot on all status bars
- [e1a818314ea0](https://github.com/hakuimaku/hakuspace/commit/e1a818314ea02bc75058dd7ddace91498b05df7d) — hakuimaku: hikai(settings): add hyprbar color mode option in wm tab
- [703db9c0bbf3](https://github.com/hakuimaku/hakuspace/commit/703db9c0bbf364e38be4510d008b1ead62be2c2d) — hakuimaku: core(theme): cap HLS saturation by seed chroma
- [cf1ecc0b8299](https://github.com/hakuimaku/hakuspace/commit/cf1ecc0b8299271bbe594de0136aefc7ae2a0c44) — hakuimaku: core(hyprland): use neutral ink tokens for hikai titlebar text
- [db9f3cc244ec](https://github.com/hakuimaku/hakuspace/commit/db9f3cc244ec56dcd8be2e94c86dfa33646dd888) — hakuimaku: hikai(theme): update workarea border properties to use color values instead of opacity
- The complete commit/author list is in `data/upstream/credits.json` and the report.

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
