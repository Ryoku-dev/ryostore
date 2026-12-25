## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [9bc01e7ce6f1 → fea278329ffa](https://github.com/basecamp/omarchy/compare/9bc01e7ce6f1b1f30fde9605acc64a86fe11b08b...fea278329ffaf72ca67fe2d3f967f874de1effc7)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve nomarchy <file>`.

- [ ] data/default/input-methods/indicator.py (default/input-methods/indicator.py): overlapping upstream and local edits
- [ ] qml/nomarchy/Commons/PulseAudio.qml (shell/Commons/PulseAudio.qml): not allowed by the store&#x27;s checks: onExited restarts it through Timer reconnect with no condition but its exit status; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/nomarchy&quot;, &quot;check&quot;: &quot;process&quot;, &quot;file&quot;: &quot;qml/nomarchy/Commons/PulseAudio.qml&quot;, &quot;key&quot;: &quot;events&quot;} with a reason in tools/behaviour-allowlist.json (Process events)
- [ ] qml/nomarchy/Commons/Util.qml (shell/Commons/Util.qml): overlapping upstream and local edits
- [ ] qml/plugins/README.md (shell/plugins/README.md): overlapping upstream and local edits
- [ ] qml/plugins/agents/Panel.qml (shell/plugins/agents/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/agents/README.md (shell/plugins/agents/README.md): overlapping upstream and local edits
- [ ] qml/plugins/bar/indicators/PasswordlessLogin.qml (shell/plugins/bar/indicators/PasswordlessLogin.qml): overlapping upstream and local edits
- [ ] qml/plugins/bar/indicators/PasswordlessSudo.qml (shell/plugins/bar/indicators/PasswordlessSudo.qml): overlapping upstream and local edits
- [ ] qml/plugins/bar/widgets/KeyboardLayout.qml (shell/plugins/bar/widgets/KeyboardLayout.qml): overlapping upstream and local edits
- [ ] qml/plugins/bar/widgets/SystemUpdate.qml (shell/plugins/bar/widgets/SystemUpdate.qml): add/delete conflicts with local contribution
- [ ] qml/plugins/clipboard/Clipboard.qml (shell/plugins/clipboard/Clipboard.qml): overlapping upstream and local edits
- [ ] qml/plugins/dock/Dock.qml (shell/plugins/dock/Dock.qml): overlapping upstream and local edits
- [ ] qml/plugins/dock/DockWindow.qml (shell/plugins/dock/DockWindow.qml): overlapping upstream and local edits
- [ ] qml/plugins/image-picker/ImagePicker.qml (shell/plugins/image-picker/ImagePicker.qml): overlapping upstream and local edits
- [ ] qml/plugins/menu/Menu.qml (shell/plugins/menu/Menu.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/audio/Panel.qml (shell/plugins/panels/audio/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/bluetooth/Panel.qml (shell/plugins/panels/bluetooth/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/dropbox/Service.qml (shell/plugins/panels/dropbox/Service.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/fingerprint/Panel.qml (shell/plugins/panels/fingerprint/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/monitor/Panel.qml (shell/plugins/panels/monitor/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/network/Panel.qml (shell/plugins/panels/network/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/power/Panel.qml (shell/plugins/panels/power/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/tailscale/Panel.qml (shell/plugins/panels/tailscale/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/tailscale/Service.qml (shell/plugins/panels/tailscale/Service.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/weather/Panel.qml (shell/plugins/panels/weather/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/services/battery/Service.qml (shell/plugins/services/battery/Service.qml): overlapping upstream and local edits
- [ ] qml/plugins/voice/effects/HaloEffect.qml (shell/plugins/voice/effects/HaloEffect.qml): not allowed by the store&#x27;s checks: QML module &#x27;nomarchy.plugins.voice.effects&#x27; is not a platform module, a folder under one of [shell] modules, or listed in requires.qmlModules
- [ ] qml/plugins/voice/effects/RibbonsEffect.qml (shell/plugins/voice/effects/RibbonsEffect.qml): not allowed by the store&#x27;s checks: QML module &#x27;nomarchy.plugins.voice.effects&#x27; is not a platform module, a folder under one of [shell] modules, or listed in requires.qmlModules
- [ ] qml/covers/StartupCover.qml (shell/startup-cover.qml): overlapping upstream and local edits
- [ ] qml/plugins/services/remote-session/Service.qml (shell/plugins/services/remote-session/Service.qml): not allowed by the store&#x27;s checks: calls hyprland directly (hyprctl); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/nomarchy&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/plugins/services/remote-session/Service.qml&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json

### Warnings

- Upstream changed the source of Ryoku adapter bin/omarchy: bin/omarchy (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent: bin/omarchy-agent (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-add: bin/omarchy-agent-account-add (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-exec: bin/omarchy-agent-account-exec (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-list: bin/omarchy-agent-account-list (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-remove: bin/omarchy-agent-account-remove (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-rename: bin/omarchy-agent-account-rename (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-state: bin/omarchy-agent-account-state (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-use: bin/omarchy-agent-account-use (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-instructions: bin/omarchy-agent-instructions (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-make: bin/omarchy-agent-make (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-usage-update: bin/omarchy-agent-usage-update (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-audio-output-volume: bin/omarchy-audio-output-volume (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-bar: bin/omarchy-bar (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-battery-low: bin/omarchy-battery-low (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-battery-status: bin/omarchy-battery-status (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-brightness-display: bin/omarchy-brightness-display (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-camera: bin/omarchy-camera (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-camera-tuning: bin/omarchy-camera-tuning (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-capture-screenrecording: bin/omarchy-capture-screenrecording (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-default-agent: bin/omarchy-default-agent (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-default-browser: bin/omarchy-default-browser (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-default-editor: bin/omarchy-default-editor (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-default-terminal: bin/omarchy-default-terminal (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-dock: bin/omarchy-dock (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-font-set: bin/omarchy-font-set (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-hyprland-window-minimize: bin/omarchy-hyprland-window-minimize (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-hyprland-workspace-layout-toggle: bin/omarchy-hyprland-workspace-layout-toggle (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-install-ai-cli: bin/omarchy-install-ai-cli (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-browser: bin/omarchy-launch-browser (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-editor: bin/omarchy-launch-editor (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-floating-terminal-with-presentation: bin/omarchy-launch-floating-terminal-with-presentation (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-or-focus: bin/omarchy-launch-or-focus (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-terminal: bin/omarchy-launch-terminal (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-webapp: bin/omarchy-launch-webapp (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-menu-images: bin/omarchy-menu-images (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-menu-keybindings: bin/omarchy-menu-keybindings (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-menu-plugin: bin/omarchy-menu-plugin (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-menu-select: bin/omarchy-menu-select (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-menu-timezone: bin/omarchy-menu-timezone (Ryoku adapter (protected in schema 1).)
- All 87 warnings are retained in `data/upstream/report.json`.

### Adopted upstream files

- qml/plugins/agents/assets/meta-light.svg
- qml/plugins/agents/assets/meta.svg
- qml/plugins/panels/disklock/Bond.qml
- qml/plugins/panels/disklock/Panel.qml
- qml/plugins/panels/disklock/manifest.json
- qml/plugins/panels/recoverykey/Panel.qml
- qml/plugins/panels/recoverykey/manifest.json
- qml/plugins/services/system-update/BarWidget.qml
- qml/plugins/services/system-update/Service.qml
- qml/plugins/services/system-update/manifest.json
- qml/plugins/voice/Voice.qml
- qml/plugins/voice/VoiceModel.js
- qml/plugins/voice/effects/Mist.qml
- qml/plugins/voice/manifest.json
- data/themes/afterglow/preview.png
- qml/plugins/bar/indicators/RemoteSession.qml
- qml/plugins/dock/manifest.json
- qml/plugins/local-models/manifest.json
- qml/plugins/panels/camera/manifest.json
- qml/plugins/panels/fingerprint/manifest.json
- qml/plugins/panels/mv7plus/manifest.json
- qml/plugins/services/remote-session/RemoteSessionModel.js
- qml/plugins/services/remote-session/manifest.json
- qml/plugins/services/remote-session/probe.sh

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
| .github/CODEOWNERS | outside port | shared | outside port |
| .github/dependabot.yml | outside port | shared | outside port |
| .github/workflows/actions.lock | outside port | shared | outside port |
| .github/workflows/ci-qemu-image.yml | outside port | shared | outside port |
| .github/workflows/i18n-check.yml | outside port | shared | outside port |
| .github/workflows/i18n-sync.yml | outside port | shared | outside port |
| .github/workflows/test.yml | outside port | shared | outside port |
| .greptile/config.json | outside port | shared | outside port |
| .greptile/files.json | outside port | shared | outside port |
| AGENTS.md | outside port | shared | outside port |
| README.md | outside port | shared | outside port |
| agents/skills/command-metadata.md | outside port | shared | outside port |
| agents/skills/install-scripts.md | outside port | shared | outside port |
| agents/skills/mise-tools.md | outside port | shared | outside port |
| agents/skills/shell-dev.md | outside port | shared | outside port |
| agents/skills/snapdragon-power-tuning.md | outside port | shared | outside port |
| agents/skills/visual-verification.md | outside port | shared | outside port |
| applications/Theme Studio.desktop | outside port | desktop | outside port |
| applications/icons/omarchy-theme-studio.png | outside port | shared | outside port |
| applications/omarchy-launch-editor.desktop | outside port | desktop | outside port |
| bin/omarchy | bin/omarchy | shared | Ryoku adapter |
| bin/omarchy-agent | bin/omarchy-agent | shared | Ryoku adapter |
| bin/omarchy-agent-account-add | bin/omarchy-agent-account-add | shared | Ryoku adapter |
| bin/omarchy-agent-account-dispatch | outside port | shared | outside port |
| bin/omarchy-agent-account-exec | bin/omarchy-agent-account-exec | shared | Ryoku adapter |
| bin/omarchy-agent-account-list | bin/omarchy-agent-account-list | shared | Ryoku adapter |
| bin/omarchy-agent-account-remove | bin/omarchy-agent-account-remove | shared | Ryoku adapter |
| bin/omarchy-agent-account-rename | bin/omarchy-agent-account-rename | shared | Ryoku adapter |
| bin/omarchy-agent-account-state | bin/omarchy-agent-account-state | shared | Ryoku adapter |
| bin/omarchy-agent-account-threshold | outside port | shared | outside port |
| bin/omarchy-agent-account-transfer | outside port | shared | outside port |
| bin/omarchy-agent-account-use | bin/omarchy-agent-account-use | shared | Ryoku adapter |
| bin/omarchy-agent-browser | outside port | shared | outside port |
| bin/omarchy-agent-computer | outside port | shared | outside port |
| bin/omarchy-agent-cpu-supported | outside port | shared | outside port |
| bin/omarchy-agent-instructions | bin/omarchy-agent-instructions | shared | Ryoku adapter |
| bin/omarchy-agent-look-screensaver | outside port | shared | outside port |
| bin/omarchy-agent-look-theme | outside port | shared | outside port |
| bin/omarchy-agent-make | bin/omarchy-agent-make | shared | Ryoku adapter |
| bin/omarchy-agent-resume | outside port | shared | outside port |
| bin/omarchy-agent-usage-agy | outside port | shared | outside port |
| bin/omarchy-agent-usage-cursor | outside port | shared | outside port |
| bin/omarchy-agent-usage-grokbot | outside port | shared | outside port |
| bin/omarchy-agent-usage-update | bin/omarchy-agent-usage-update | shared | Ryoku adapter |
| bin/omarchy-apply-app-setup | outside port | shared | outside port |

All 6433 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- bin/omarchy-bar: 0 added/changed, 0 removed/changed definitions, listed in the report.
- bin/omarchy-menu-keybindings: 0 added/changed, 0 removed/changed definitions, listed in the report.
- bin/omarchy-menu-select: 0 added/changed, 0 removed/changed definitions, listed in the report.
- bin/omarchy-plugin-enable: 0 added/changed, 0 removed/changed definitions, listed in the report.
- default/hypr/bindings/dictation.lua: 1 added/changed, 0 removed/changed definitions, listed in the report.
- default/hypr/bindings/media.lua: 33 added/changed, 0 removed/changed definitions, listed in the report.
- default/hypr/bindings/tiling.lua: 79 added/changed, 0 removed/changed definitions, listed in the report.
- default/hypr/bindings/utilities.lua: 67 added/changed, 0 removed/changed definitions, listed in the report.
- shell/Commons/Util.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/agents/Main.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/agents/Panel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/bar/Bar.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/bar/widgets/Indicators.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/image-picker/ImagePicker.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/menu/Menu.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/menu/MenuModel.js: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/notifications/Service.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/panels/audio/Panel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/panels/bluetooth/Panel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/panels/elsewhen/Model.js: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/panels/elsewhen/Panel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/panels/monitor/Panel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/panels/network/Panel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/panels/tailscale/Panel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/services/media/Service.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/services/AppLibrary.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/services/PluginRegistry.qml: 0 added/changed, 9 removed/changed definitions, listed in the report.
- shell/shell.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- test/shell.d/shell-shortcuts-test.sh: 14 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [263b01d615ce](https://github.com/basecamp/omarchy/commit/263b01d615cec814d8e6da523cde3d32f657635e) — Scott Jones: Keep EDID color to Apple displays on Apple Silicon
- [85425688da28](https://github.com/basecamp/omarchy/commit/85425688da280d9134d52fae144aea859694e5b8) — Scott Jones: Recheck Apple port rules on hotplug and keep a global cm
- [c98497f78768](https://github.com/basecamp/omarchy/commit/c98497f78768469169bf0e02ac834cb46298cb8c) — Scott Jones: Give description rules EDID color and keep merged rules intact
- [644be5d99088](https://github.com/basecamp/omarchy/commit/644be5d99088b3c23b7ac6f455419483b3573437) — Scott Jones: Keep one display&#x27;s cm off a broader description rule
- [931a4be0b0e3](https://github.com/basecamp/omarchy/commit/931a4be0b0e315f32200799a59eb1096939ea1bb) — Scott Jones: Test the description-rule recheck on hotplug
- [e74d5af5819b](https://github.com/basecamp/omarchy/commit/e74d5af5819bd6c6749499f1aedf1ed3ece14dea) — Scott Jones: Name Hyprland&#x27;s default sRGB instead of a PC
- [aa116846a4f6](https://github.com/basecamp/omarchy/commit/aa116846a4f6de4c662989bc1a88e91eb53dfc0e) — Scott Jones: Keep a rule for every monitor a fallback for the panel
- [3989b9894114](https://github.com/basecamp/omarchy/commit/3989b9894114b1a9685c7d4ca08836b07308d0b0) — Scott Jones: Give the Studio XDR EDID color too
- [840caacc4f22](https://github.com/basecamp/omarchy/commit/840caacc4f22f06651584e14dc0745dec878cc46) — Scott Jones: Keep EDID color from signalling a wide gamut
- [fad5e8629f07](https://github.com/basecamp/omarchy/commit/fad5e8629f07e8ecd1d30562adaaa12da9134cc3) — Scott Jones: Read a spaced desc: rule as Hyprland does
- [7d04ac682094](https://github.com/basecamp/omarchy/commit/7d04ac6820944cf8b54fb3ba5281952988047710) — Scott Jones: Keep user desc: rules off the copies&#x27; names
- [80d88d53c86a](https://github.com/basecamp/omarchy/commit/80d88d53c86af26582562923fc387c9be05fe257) — Emir Beganović: Insert Secure Boot kernel switches before -- (#21252)
- [c663ef47a39c](https://github.com/basecamp/omarchy/commit/c663ef47a39c1cfab841ae44f09cbdede913bbba) — Scott Jones: Cite how the panel gets its copy at startup
- [fee8d50faca6](https://github.com/basecamp/omarchy/commit/fee8d50faca6a896e2f52b0ccc25eeff502abb6d) — Scott Jones: Cite Hyprland&#x27;s auto default and unescape test comments
- [76f4d033440e](https://github.com/basecamp/omarchy/commit/76f4d033440e1649cff1f537a11fc1b6a495f7cf) — Scott Jones: Pin a description rule that matches mixed monitors
- [f0dc841c9926](https://github.com/basecamp/omarchy/commit/f0dc841c9926b495d07fe6abfa725425179f903f) — Emir Beganović: Keep trial entry in BootOrder and finalize on stale BootCurrent (#21261)
- [3563cc9e028f](https://github.com/basecamp/omarchy/commit/3563cc9e028fa088c5b4e2b8931abb2ac52429ca) — Marcelo Alcantara: Enable Apple Silicon GPU support in btop (#21186)
- [d6497e8f1dc4](https://github.com/basecamp/omarchy/commit/d6497e8f1dc4cfefe5936dc11dd6d138c5592fc6) — Omarchybot: Dual boot Windows on systemd-boot with Omarchy&#x27;s images on an XBOOTLDR partition (#21250)
- [35a994f32124](https://github.com/basecamp/omarchy/commit/35a994f32124d84be5633a7d731f96bc94daebfb) — Yinan Zhou: Fix boot-sync signing with ukify 262 (#21084)
- [8210b67b7f0d](https://github.com/basecamp/omarchy/commit/8210b67b7f0d59d8944e60382fe652d77dcd9061) — Omarchybot: Make the dock glassy by default, set like the bar&#x27;s background (#21224)
- [952b9dd31159](https://github.com/basecamp/omarchy/commit/952b9dd3115968358154d1a0ed71a9eb24c6c8e2) — David Heinemeier Hansson: Tag Proton games launched outside Steam, and keep every game from idling (#21283)
- [be7119ce1966](https://github.com/basecamp/omarchy/commit/be7119ce19664c8fbd5dee17afb709d0c775c479) — Omarchybot: Update translations (#21297)
- [765a40cc43b6](https://github.com/basecamp/omarchy/commit/765a40cc43b69d7ce83683554e7511097a32d6e3) — Omarchybot: Give a KEYMAP-only console its XKB layout while the splash&#x27;s hooks wait on a .pacnew (#21290)
- [b918a78db076](https://github.com/basecamp/omarchy/commit/b918a78db0764ee1d215d66a609f8bc3df49517e) — David Heinemeier Hansson: Quit Steam before removing it (#21309)
- [b1170260ce80](https://github.com/basecamp/omarchy/commit/b1170260ce80826fc8287bd02dd5d77a404a82d3) — Omarchybot: Call the Cursor editor Grok Build, with Grok&#x27;s mark (#21307)
- [e6079f6725af](https://github.com/basecamp/omarchy/commit/e6079f6725aff883ffec14d965e3b0b9c6da476c) — Omarchybot: Update translations (#21317)
- [a900c1f706e4](https://github.com/basecamp/omarchy/commit/a900c1f706e4b87bc901044e5e15c02fd521e720) — David Heinemeier Hansson: Make agent notifications consistent: ready again, title and description, agent logos (#21128)
- [5742de23cc30](https://github.com/basecamp/omarchy/commit/5742de23cc307c79b37f25e5b6b5134882035ba3) — David Heinemeier Hansson: Add Auto Dock: a glassy shelf only once the workspace has a window (#21145)
- [b6127f6c0914](https://github.com/basecamp/omarchy/commit/b6127f6c0914cd48a83ccea000af2d5e72c39332) — Emir Beganović: Fix T2 repo migration for providers and included files (#21281)
- [70a06cf45b6b](https://github.com/basecamp/omarchy/commit/70a06cf45b6b4d53529478ea4b0d7a40aaeb8ebb) — Emir Beganović: Quiet T2 Mac fan curve under bursty loads (#21316)
- [639b13a5c1b6](https://github.com/basecamp/omarchy/commit/639b13a5c1b6359f8f79316d705ed2de5ec7aed3) — Omarchybot: Update translations (#21318)
- [b06379149f71](https://github.com/basecamp/omarchy/commit/b06379149f71ddf04210418c4128732a5d282b4a) — Emir Beganović: Keep agent dispatchers out of the package tree (#21109)
- [10fd49cba371](https://github.com/basecamp/omarchy/commit/10fd49cba37102cd8daf991ccd5ad0e17fa20dc6) — Emir Beganović: Skip NVIDIA DRM devices in omarchy-splash-hold (#21280)
- [10fcf81879d6](https://github.com/basecamp/omarchy/commit/10fcf81879d6a640bc28c5fbad7100c3f0a7e2d5) — Jaša Šonc: Retry mounting a freshly unlocked drive until UDisks2 allows it (#21151)
- [ead317fb5461](https://github.com/basecamp/omarchy/commit/ead317fb5461efe10f349606b6c7ed85fc0181d5) — Omarchybot: Update translations (#21319)
- [4ec0b8c8dc51](https://github.com/basecamp/omarchy/commit/4ec0b8c8dc510fccbce3af9c4033d4dedfa225ba) — Emir Beganović: Wait for a connected native display before leaving firmware splash (#21279)
- [a072450ce493](https://github.com/basecamp/omarchy/commit/a072450ce49391bfbdcfd0a609c99dca1fd8e207) — Birk Skyum: Keep KillMode=process intact and wait for network in omarchy-agent-resume (#21296)
- [0985624a956d](https://github.com/basecamp/omarchy/commit/0985624a956de9330661d7371f0bbbe4c2af7d13) — Birk Skyum: Keep terminals alive when a child process hits the OOM cap (#21315)
- [9cbb9068269b](https://github.com/basecamp/omarchy/commit/9cbb9068269bf3c5db79b8a6e34c9db561e7d0b8) — Birk Skyum: Give the HP OmniBook Ultra 14 working speakers and microphones (#21328)
- [2ac6b0f9450d](https://github.com/basecamp/omarchy/commit/2ac6b0f9450d79c765b2213f57c137db0b36e15d) — Omarchybot: Update translations (#21331)
- [4d0085be3422](https://github.com/basecamp/omarchy/commit/4d0085be342243ad8c67a902b73c50ffe05d8b87) — Birk Skyum: Defer app-graphical.slice MemorySwapMax cap from #21315 (#21332)
- [dbc2c902f532](https://github.com/basecamp/omarchy/commit/dbc2c902f5322caf933469c38120215b421b55da) — Alexander Holbreich: Recover device trees a snapshot restore left behind (#20861)
- [874548a37e5b](https://github.com/basecamp/omarchy/commit/874548a37e5b0da0846db7f80f3f3011a6f9bcd4) — Jake Potrebic: Wait for the next track&#x27;s title before showing the media skip OSD (#19556)
- [73d9734780be](https://github.com/basecamp/omarchy/commit/73d9734780be44073226235e3848efcc54638dbc) — Vishal Agrawal: Keep Antigravity usage refreshes from opening sign-in tabs (#21313)
- [149315c3e686](https://github.com/basecamp/omarchy/commit/149315c3e686334de462043a89abeed0f358df21) — Omarchybot: Add --local-model, --provider, and --every-login to omarchy agent resume (#21372)
- [2847263b515d](https://github.com/basecamp/omarchy/commit/2847263b515d2a1871aaf200c247ff21d4bca3dd) — David Heinemeier Hansson: Add Tiny: lean Hyprland session and Ctrl+Reboot menu variant (#20674)
- [f21ee8558720](https://github.com/basecamp/omarchy/commit/f21ee8558720871b39fb51070cb3afe66bb9c426) — Omarchybot: Update translations (#21379)
- [7783a2466660](https://github.com/basecamp/omarchy/commit/7783a2466660e66fc3a107d81631f292d20c7bf5) — Birk Skyum: Fix multi-kernel ESP exhaustion and duplicate hook rebuilds during systemd-boot sync and switch finalize (#21377)
- [157f6a4a9d4e](https://github.com/basecamp/omarchy/commit/157f6a4a9d4e17eef69de6b55392183aca96e63d) — Birk Skyum: Keep 95-omarchy-boot-trial.hook on disk until pacman -U finishes (#21383)
- [38a148313902](https://github.com/basecamp/omarchy/commit/38a1483139022390eaee2b95cb60a3f79de81b80) — David Heinemeier Hansson: Add omarchy system stats memory for real memory and model headroom (#21385)
- [44b06cf9dd64](https://github.com/basecamp/omarchy/commit/44b06cf9dd6484fb60754124602d3844038c8234) — David Heinemeier Hansson: Start the document portal only where Flatpak or Snap is installed (#21387)
- [6bf049bc9171](https://github.com/basecamp/omarchy/commit/6bf049bc9171a6746b2cb1a98d0c2d002a407904) — David Heinemeier Hansson: Count per-CPU free pagesets as free in omarchy system stats memory (#21388)
- [d75c48196a64](https://github.com/basecamp/omarchy/commit/d75c48196a648e1de1197a6b60ee765cbafcf03d) — David Heinemeier Hansson: Keep dictation and the crash watcher off in Tiny (#21386)
- [322523c11279](https://github.com/basecamp/omarchy/commit/322523c11279ed36451049859d56d5b9c048b9ad) — Emir Beganović: Keep weather units accurate when wttr.in is unavailable (#21397)
- [87788b5d532b](https://github.com/basecamp/omarchy/commit/87788b5d532b6aa42ea76d9f5a95264f03e6198b) — Omarchybot: Update translations (#21398)
- [625fb3828922](https://github.com/basecamp/omarchy/commit/625fb38289229b5f797e5fd95d96be9258fe8f90) — Birk Skyum: Select V4L2 video decoder in Chromium on Snapdragon laptops (#21353)
- [12955d194b66](https://github.com/basecamp/omarchy/commit/12955d194b6634b047d2e776c6a0ed6cf231d158) — Birk Skyum: Enable s2idle deep sleep and USB power management on HP OmniBook Ultra 14 (#21408)
- [a454c84ce6b8](https://github.com/basecamp/omarchy/commit/a454c84ce6b8f7e960ca76503888d6d504927631) — David Heinemeier Hansson: Stub omarchy-theme-set-splash in platform-setup-test (#21450)
- [de46768fbcee](https://github.com/basecamp/omarchy/commit/de46768fbcee21d3dbe97088f15242f126a3fa15) — Emir Beganović: Harden Greptile review config (#21453)
- [dcdb27440dd9](https://github.com/basecamp/omarchy/commit/dcdb27440dd9f86917729a4b453e7144debc59df) — Omarchybot: Migrate existing IPU7 installs to the signed kernel modules (#21357)
- [951a765f644d](https://github.com/basecamp/omarchy/commit/951a765f644d298b4eaa294eb4750b68764980c5) — David Heinemeier Hansson: Add o alias for omarchy (#21462)
- [9a1ed02c9aaf](https://github.com/basecamp/omarchy/commit/9a1ed02c9aaf65b25e0e7ec268739600458f187f) — Emir Beganović: Lock GitHub Actions dependencies with actions.lock (#21465)
- [48de021e50e3](https://github.com/basecamp/omarchy/commit/48de021e50e36855fabacb17d66a84b39dc955ca) — Emir Beganović: Wait for WirePlumber to persist speaker tuning as default sink (#21392)
- [861c2cf1cafc](https://github.com/basecamp/omarchy/commit/861c2cf1cafc901d18f5b2bc5358736ec913a17f) — Emir Beganović: Add Dependabot config for GitHub Actions with 7-day cooldown (#21467)
- [b4619be0d866](https://github.com/basecamp/omarchy/commit/b4619be0d86675e76629b26179d8c00794e67f9b) — Emir Beganović: Add CODEOWNERS for workflow and CI paths (#21468)
- [66392e2e34ef](https://github.com/basecamp/omarchy/commit/66392e2e34ef25010491709b512ed9faa649aa7b) — Emir Beganović: Ship omarchy-boot-secure by default on x86_64 (#21472)
- [b1641276aee9](https://github.com/basecamp/omarchy/commit/b1641276aee9a277741a852c0f401af96169ffa7) — Omarchybot: Install xpadneo prebuilt and signed on linux-omarchy (#21448)
- [1bdef8e0501a](https://github.com/basecamp/omarchy/commit/1bdef8e0501a8cb6d6fa93167b3f76be61bc33fe) — David Heinemeier Hansson: Enable intel-lpmd on Arrow Lake-H Intel laptops (#21457)
- [eeffd6df51eb](https://github.com/basecamp/omarchy/commit/eeffd6df51ebec6fe95c72c7f876ed7eb63de039) — Emir Beganović: Stub _package_dir_modes_repair in passwordless grant lifecycle test (#21484)
- [676214259f99](https://github.com/basecamp/omarchy/commit/676214259f999387261897e981833b2a465c2065) — Emir Beganović: Keep Intel i915 on DRM in kmscon (#21460)
- [28d0d073d1ec](https://github.com/basecamp/omarchy/commit/28d0d073d1ec12e2c3080222c3677108de0ad225) — Emir Beganović: Discover packaged commands in dev-linked omarchy CLI (#21478)
- [e169d6e77e38](https://github.com/basecamp/omarchy/commit/e169d6e77e38089b9b770f92148b5904e9fa2381) — David Heinemeier Hansson: Stream thinking, activity, and network models in Game Vibes Studio (#21489)
- [cdded80de520](https://github.com/basecamp/omarchy/commit/cdded80de5203a62793cb7dfa08aaa6c2b65805a) — Chris: Keep wired Xbox controllers working with xpadneo (#8489)
- [4c13dc3e0709](https://github.com/basecamp/omarchy/commit/4c13dc3e0709dde5eaf3244b34441f8b3e774d76) — Tim auf der Landwehr: Don&#x27;t add controller users to the input group (#12895)
- [76efc8148cc0](https://github.com/basecamp/omarchy/commit/76efc8148cc015824c7d150c23542407cee8c4af) — David Heinemeier Hansson: Enable battery-only Wi-Fi power save for verified low-latency radios (#21495)
- [dfe16c262730](https://github.com/basecamp/omarchy/commit/dfe16c262730173e07173e5a20068534e35476b7) — Omarchybot: Ask pacman whether the kernel is pinned before moving xpadneo off DKMS (#21486)
- [6d8561992659](https://github.com/basecamp/omarchy/commit/6d856199265924f9a44b2e4c711ea56d46bba2e5) — Torgny Bjers: Enable Bluetooth privacy so BLE Xbox controllers keep their pairing (#21258)
- [6c4485ae1634](https://github.com/basecamp/omarchy/commit/6c4485ae1634cdf1e4f956a2a81f99df38c10454) — Omarchybot: Make Bluetooth Xbox controllers work out of the box on linux-omarchy (#21477)
- [13c9bbf45ead](https://github.com/basecamp/omarchy/commit/13c9bbf45ead91a1659575a8f8f1549231eca785) — David Heinemeier Hansson: Run zoxide add and herdr tab rename asynchronously on cd (#21510)
- [15a2294c645f](https://github.com/basecamp/omarchy/commit/15a2294c645f4726d03354e2a4add8f4f7c5915a) — David Heinemeier Hansson: Tab-complete theme, font, and icon names (#21511)
- [b05efe0395d8](https://github.com/basecamp/omarchy/commit/b05efe0395d8f60e8c335b8519b3fa3918736f99) — David Heinemeier Hansson: Show a tiny status bar in Tiny (#21517)
- [48daa9bd84ce](https://github.com/basecamp/omarchy/commit/48daa9bd84cea85b19757a349646e5d87fa7fa04) — Jaša Šonc: Recognize the boot splash&#x27;s processes beside a cgroup v1 hierarchy (#20609)
- [7e4aeb1df27c](https://github.com/basecamp/omarchy/commit/7e4aeb1df27c5c55c142d50f37548b6339f398d4) — David Heinemeier Hansson: Don&#x27;t start the shell when restarting it in Tiny (#21526)
- [85c690eb623e](https://github.com/basecamp/omarchy/commit/85c690eb623ecea8c8402e57b60a8879015c81a6) — David Heinemeier Hansson: Show Tiny&#x27;s background in the theme&#x27;s colors (#21521)
- [b230c1667128](https://github.com/basecamp/omarchy/commit/b230c1667128774c4ead8db4f90b0d5e04d5e627) — David Heinemeier Hansson: Add omarchy bluetooth start and stop (#21522)
- [2d89c7b355ac](https://github.com/basecamp/omarchy/commit/2d89c7b355accd7819f9ad292b903cf76c420dc8) — David Heinemeier Hansson: Park audio on sockets and stop Bluetooth and shell units in Tiny (#21523)
- [cb2febca749b](https://github.com/basecamp/omarchy/commit/cb2febca749b1d5d73f1186b7c44c18696c69893) — Oscar Madera: fix(chromium): exclude runtime singleton directories from tmpfiles cleanup (#20811)
- [a170818a2d08](https://github.com/basecamp/omarchy/commit/a170818a2d08f6141d714e24f5ddfd44ccaad8ba) — Jaša Šonc: Stop asking for a volume another unlock agent opened (#20638)
- [82d87a99d18f](https://github.com/basecamp/omarchy/commit/82d87a99d18f8862860c5ca1544626cf66cbd807) — David Heinemeier Hansson: Drop notifications quietly in Tiny instead of failing their caller (#21534)
- [65affab8454e](https://github.com/basecamp/omarchy/commit/65affab8454e80d0b148ee9fdcfdffdc63683b96) — David Heinemeier Hansson: Keep uwsm app-daemon, gvfs/dconf, and drive automount off in Tiny (#21525)
- [d5ef00596b7f](https://github.com/basecamp/omarchy/commit/d5ef00596b7f42bf7c181a5b8b3f69aaf260c2d3) — David Heinemeier Hansson: Add omarchy drive mount and unmount (#21530)
- [39809aa71199](https://github.com/basecamp/omarchy/commit/39809aa71199042ece06dfa439ca83d73c332cda) — David Heinemeier Hansson: Open apps and run commands in Tiny with a tiny launcher on Super+Space (#21536)
- [ee7dfbc1c15f](https://github.com/basecamp/omarchy/commit/ee7dfbc1c15f95ccabe7767d0bb13074ddb1a9e5) — David Heinemeier Hansson: Don&#x27;t launch a terminal by default in Tiny (#21542)
- [c2cbb5f06d44](https://github.com/basecamp/omarchy/commit/c2cbb5f06d446dc9a85449a0bfc2404d7391e1da) — David Heinemeier Hansson: Rename omarchy system reboot tiny to omarchy system tiny (#21545)
- [e52b69d3b3b6](https://github.com/basecamp/omarchy/commit/e52b69d3b3b6991ccdd434e1ef6e6f02ed62bb1a) — Omarchybot: Update translations (#21548)
- [cb15b75c4fa5](https://github.com/basecamp/omarchy/commit/cb15b75c4fa5bd18455b0d95198c510543cedc37) — Birk Skyum: Add Microsoft Surface Pro 12th Edition hardware setup (#21559)
- [577bb369a6ed](https://github.com/basecamp/omarchy/commit/577bb369a6edc91f371afb827f02ebbb89863fee) — Marcelo Alcantara: Swap stock Mesa/vulkan-asahi to mesa-aurora/vulkan-aurora on linux-aurora 7.3+ updates (#21454)
- [75c3a62bf896](https://github.com/basecamp/omarchy/commit/75c3a62bf896e627594651584759400a3e814a6f) — Marcelo Alcantara: Migrate legacy Apple Silicon voxtype and share-picker AUR builds to Omarchy packages (#21456)
- [932f3e138621](https://github.com/basecamp/omarchy/commit/932f3e138621e4359f39cce245d224e04a3712d0) — Omarchybot: Update translations (#21564)
- [30796ff2ab1c](https://github.com/basecamp/omarchy/commit/30796ff2ab1c1eb20c98287c2f4244e0c07466de) — Marcelo Alcantara: Warn during omarchy update when legacy Omarchy Mac repos are configured (#21455)
- The complete commit/author list is in `data/upstream/credits.json` and the report.

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
