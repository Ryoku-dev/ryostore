## Upstream update: minflair

- [t4lentles5/minflair](https://github.com/t4lentles5/minflair): [0410b148eb8d → ac28d2657c29](https://github.com/t4lentles5/minflair/compare/0410b148eb8dc314ae428e2906251966839e0fb9...ac28d2657c29c64c06b1b5d1c4d9945cb8196b97)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve minflair <file>`.

- [ ] qml/Core/Services/CompositorService.qml (config/quickshell/Core/Services/CompositorService.qml): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/minflair&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/Core/Services/CompositorService.qml&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/Core/Services/Compositors/HyprlandBackend.qml (config/quickshell/Core/Services/Compositors/HyprlandBackend.qml): not allowed by the store&#x27;s checks: calls hyprland directly (import Quickshell.Hyprland); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/minflair&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/Core/Services/Compositors/HyprlandBackend.qml&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/Core/Services/Compositors/HyprlandPanelFocusGrab.qml (config/quickshell/Core/Services/Compositors/HyprlandPanelFocusGrab.qml): not allowed by the store&#x27;s checks: calls hyprland directly (import Quickshell.Hyprland); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/minflair&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/Core/Services/Compositors/HyprlandPanelFocusGrab.qml&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/Core/Services/Compositors/NiriBackend.qml (config/quickshell/Core/Services/Compositors/NiriBackend.qml): not allowed by the store&#x27;s checks: calls niri directly (niri msg); declare requires.windowManager = &quot;niri&quot;, gate the part that reaches it on niri and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/minflair&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/Core/Services/Compositors/NiriBackend.qml&quot;, &quot;key&quot;: &quot;niri&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/Core/Windows/DeploymentNotice.qml (config/quickshell/Core/Windows/DeploymentNotice.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/Core/Windows/WidgetLoader.qml (config/quickshell/Core/Windows/WidgetLoader.qml): overlapping upstream and local edits
- [ ] qml/Modules/Bar/BarOverlayWindow.qml (config/quickshell/Modules/Bar/BarOverlayWindow.qml): overlapping upstream and local edits
- [ ] qml/Modules/Bar/Components/Workspaces.qml (config/quickshell/Modules/Bar/Components/Workspaces.qml): overlapping upstream and local edits
- [ ] qml/Modules/Bar/Styles/Convex/ConvexDesktop.qml (config/quickshell/Modules/Bar/Styles/Convex/ConvexDesktop.qml): overlapping upstream and local edits
- [ ] qml/Modules/KeybindsCheatSheet/KeybindsCheatSheet.qml (config/quickshell/Modules/KeybindsCheatSheet/KeybindsCheatSheet.qml): overlapping upstream and local edits
- [ ] qml/Modules/Launcher/LauncherContent.qml (config/quickshell/Modules/Launcher/LauncherContent.qml): overlapping upstream and local edits
- [ ] qml/Modules/PowerMenu/PowerMenuContent.qml (config/quickshell/Modules/PowerMenu/PowerMenuContent.qml): overlapping upstream and local edits
- [ ] qml/Modules/ScreenCapture/ScreenCaptureContent.qml (config/quickshell/Modules/ScreenCapture/ScreenCaptureContent.qml): overlapping upstream and local edits
- [ ] qml/Modules/Settings/EffectsSettings/EffectsSettings.qml (config/quickshell/Modules/Settings/EffectsSettings/EffectsSettings.qml): overlapping upstream and local edits
- [ ] qml/Modules/Settings/InputAndClipboardSettings/InputAndClipboardSettings.qml (config/quickshell/Modules/Settings/InputAndClipboardSettings/InputAndClipboardSettings.qml): overlapping upstream and local edits
- [ ] qml/Core/Services/DisplayProfileService.qml (config/quickshell/Core/Services/DisplayProfileService.qml): the Ryoku adapter lacks what merged files now use: appliedNiriProfile (used by qml/Modules/Settings/Components/NiriSettings.qml); applyNiriProfile (used by qml/Modules/ControlCenter/Widgets/QuickSettings/Components/GameModeControl.qml, qml/Modules/Settings/Components/NiriSettings.qml); niriProfileError (used by qml/Modules/ControlCenter/Widgets/QuickSettings/Components/GameModeControl.qml, qml/Modules/Settings/Components/NiriSettings.qml)
- [ ] qml/Core/Services/SettingsService.qml (config/quickshell/Core/Services/SettingsService.qml): the Ryoku adapter lacks what merged files now use: niriShellAnimationSpeed (used by qml/Modules/Settings/Components/NiriSettings.qml); niriShellShadow (used by qml/Modules/Settings/Components/NiriSettings.qml); niriShellShadowRange (used by qml/Modules/Settings/Components/NiriSettings.qml); niriShellShadowSpread (used by qml/Modules/Settings/Components/NiriSettings.qml)
- [ ] qml/Core/Theme.qml (config/quickshell/Core/Theme.qml): the Ryoku adapter lacks what merged files now use: saveScheme (used by qml/Modules/Settings/Components/NiriSettings.qml)

### Warnings

- Upstream changed the source of Ryoku adapter qml/Core/Services/DisplayProfileService.qml: config/quickshell/Core/Services/DisplayProfileService.qml (Ryoku adapter: night light, keep-awake and game mode through Ryoku&#x27;s Nightlight and Flags.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/HyprlandService.qml: config/quickshell/Core/Services/HyprlandService.qml (Ryoku adapter: compositor state through the Wm facade; compositor configuration is Hub&#x27;s, look switches stay minflair&#x27;s.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/RecorderService.qml: config/quickshell/Core/Services/RecorderService.qml (Ryoku adapter: recording state and control through Ryoku.Recorder.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/SettingsService.qml: config/quickshell/Core/Services/SettingsService.qml (Ryoku adapter: preferences in ~/.config/ryoku/subshells/minflair/settings.json (Hub&#x27;s Subshell settings), legacy file migrated without touching it; fonts, cursor, layouts and scale read from Ryoku.)
- Upstream changed the source of Ryoku adapter qml/Core/Services/SystemStats.qml: config/quickshell/Core/Services/SystemStats.qml (Ryoku adapter: readings from Ryoku.Sysinfo and StatsFeed, claimed only while shown.)
- Upstream changed the source of Ryoku adapter qml/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml: config/quickshell/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml (Ryoku adapter: upstream&#x27;s floating overlay style from fb80e9a, removed upstream in 0529875 while OverlayWindow still selects it; the parts Ryoku offers beside another bar open in it.)

### Adopted upstream files

- qml/Core/Components/SurfaceBlurRegion.qml
- qml/Core/Windows/DeploymentNoticeContent.qml
- qml/Modules/Bar/Components/PanelFocusGrab.qml
- qml/Modules/Settings/Components/NiriSettings.qml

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
| .github/FUNDING.yml | outside port | shared | excluded: Upstream CI. |
| CHANGELOG.md | outside port | shared | excluded: Upstream changelog. |
| Cargo.lock | outside port | shared | excluded: CLI build file. |
| README.md | outside port | shared | excluded: Upstream readme; this item&#x27;s README credits it. |
| cli/Cargo.toml | outside port | shared | excluded: The minflair CLI installer; Ryoku installs nothing from an item. |
| cli/src/doctor.rs | outside port | shared | excluded: The minflair CLI installer; Ryoku installs nothing from an item. |
| cli/src/install.rs | outside port | shared | excluded: The minflair CLI installer; Ryoku installs nothing from an item. |
| cli/src/update.rs | outside port | shared | excluded: The minflair CLI installer; Ryoku installs nothing from an item. |
| cli/tests/cli.rs | outside port | shared | excluded: The minflair CLI installer; Ryoku installs nothing from an item. |
| config/hypr/windowrules.lua | outside port | shared | excluded: Compositor configuration and keymaps stay in Ryoku&#x27;s provider catalogue. |
| config/niri/config.kdl | outside port | shared | outside port |
| config/niri/hardware-keys.sh | outside port | shared | outside port |
| config/niri/pick-color.sh | outside port | shared | outside port |
| config/niri/swayidle.conf | outside port | shared | outside port |
| config/nvim/lua/plugins/lsp.lua | outside port | shared | excluded: Dotfiles Ryoku does not install. |
| config/quickshell/Core/Components/AnimatedMinflair.qml | qml/Core/Components/AnimatedMinflair.qml | shared | merged; local changes preserved |
| config/quickshell/Core/Components/Card.qml | qml/Core/Components/Card.qml | shared | merged; local changes preserved |
| config/quickshell/Core/Components/PageTransitionView.qml | qml/Core/Components/PageTransitionView.qml | shared | merged; local changes preserved |
| config/quickshell/Core/Components/SurfaceBlurRegion.qml | qml/Core/Components/SurfaceBlurRegion.qml | shared | adopted |
| config/quickshell/Core/Components/ThemedShadow.qml | qml/Core/Components/ThemedShadow.qml | shared | merged; local changes preserved |
| config/quickshell/Core/Components/ThemedSlider.qml | qml/Core/Components/ThemedSlider.qml | shared | merged; local changes preserved |
| config/quickshell/Core/Components/ThemedText.qml | qml/Core/Components/ThemedText.qml | shared | merged; local changes preserved |
| config/quickshell/Core/Constants.qml | qml/Core/Constants.qml | shared | merged; local changes preserved |
| config/quickshell/Core/Services/CompositorService.qml | qml/Core/Services/CompositorService.qml | services | conflict |
| config/quickshell/Core/Services/Compositors/HyprlandBackend.qml | qml/Core/Services/Compositors/HyprlandBackend.qml | services | conflict |
| config/quickshell/Core/Services/Compositors/HyprlandPanelFocusGrab.qml | qml/Core/Services/Compositors/HyprlandPanelFocusGrab.qml | services | conflict |
| config/quickshell/Core/Services/Compositors/NiriBackend.qml | qml/Core/Services/Compositors/NiriBackend.qml | services | conflict |
| config/quickshell/Core/Services/DisplayProfileService.qml | qml/Core/Services/DisplayProfileService.qml | services | Ryoku adapter |
| config/quickshell/Core/Services/HyprlandService.qml | qml/Core/Services/HyprlandService.qml | services | Ryoku adapter |
| config/quickshell/Core/Services/RecorderService.qml | qml/Core/Services/RecorderService.qml | services | Ryoku adapter |
| config/quickshell/Core/Services/SettingsService.qml | qml/Core/Services/SettingsService.qml | settings, services | Ryoku adapter |
| config/quickshell/Core/Services/SystemStats.qml | qml/Core/Services/SystemStats.qml | services | Ryoku adapter |
| config/quickshell/Core/Windows/AppWindow.qml | qml/Core/Windows/AppWindow.qml | shared | merged; local changes preserved |
| config/quickshell/Core/Windows/DeploymentNotice.qml | qml/Core/Windows/DeploymentNotice.qml | shared | shortcut review |
| config/quickshell/Core/Windows/DeploymentNoticeContent.qml | qml/Core/Windows/DeploymentNoticeContent.qml | shared | adopted |
| config/quickshell/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml | qml/Core/Windows/OverlayStyles/FloatingOverlayStyle.qml | shared | Ryoku adapter |
| config/quickshell/Core/Windows/OverlayStyles/IslandOverlayStyle.qml | qml/Core/Windows/OverlayStyles/IslandOverlayStyle.qml | shared | merged; local changes preserved |
| config/quickshell/Core/Windows/OverlayWindow.qml | qml/Core/Windows/OverlayWindow.qml | shared | merged; local changes preserved |
| config/quickshell/Core/Windows/ShellModules.qml | outside port | shared | excluded: Its loaders became separate Ryoku contributions (launcher, clipboard, wallpaper picker, keybinds, lock) and the bar entry. |
| config/quickshell/Core/Windows/SidebarWindow.qml | qml/Core/Windows/SidebarWindow.qml | bar | merged; local changes preserved |
| config/quickshell/Core/Windows/WidgetLoader.qml | qml/Core/Windows/WidgetLoader.qml | shared | conflict |
| config/quickshell/Modules/Bar/BarOverlayWindow.qml | qml/Modules/Bar/BarOverlayWindow.qml | bar | conflict |
| config/quickshell/Modules/Bar/Components/MediaButton.qml | qml/Modules/Bar/Components/MediaButton.qml | bar | merged; local changes preserved |
| config/quickshell/Modules/Bar/Components/PanelFocusGrab.qml | qml/Modules/Bar/Components/PanelFocusGrab.qml | bar | adopted |
| config/quickshell/Modules/Bar/Components/RecordingIndicator.qml | qml/Modules/Bar/Components/RecordingIndicator.qml | bar | merged; local changes preserved |

All 115 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- config/quickshell/Core/Windows/DeploymentNotice.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- config/quickshell/Core/Windows/DeploymentNoticeContent.qml: 2 added/changed, 0 removed/changed definitions, listed in the report.
- config/quickshell/Modules/KeybindsCheatSheet/KeybindsCheatSheet.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- config/quickshell/Modules/Settings/Settings.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- config/quickshell/shell.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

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

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
