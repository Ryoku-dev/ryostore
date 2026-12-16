## Upstream update: hakuspace

- [hakuimaku/hakuspace](https://github.com/hakuimaku/hakuspace): [91f28c2e9e42 → 1376199a7aa4](https://github.com/hakuimaku/hakuspace/compare/91f28c2e9e4244e5065c5acc3f525092e51a3bca...1376199a7aa4dd641533b3344a33e61b59570e3d)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve hakuspace <file>`.

- [ ] qml/hakuspace/services/AgentService.qml (src/home/.config/quickshell/hakuspace/services/AgentService.qml): not allowed by the store&#x27;s checks: repeating 200 ms Timer whose running (!!root.settingsPreview) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/hakuspace&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/hakuspace/services/AgentService.qml&quot;, &quot;key&quot;: &quot;Timer@​3&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​3)
- [ ] qml/hakuspace/services/UiState.qml (src/home/.config/quickshell/hakuspace/services/UiState.qml): overlapping upstream and local edits
- [ ] qml/hakuspace/services/ShellSettingsStore.qml (src/home/.config/quickshell/hakuspace/services/ShellSettingsStore.qml): the Ryoku adapter lacks what merged files now use: agentOpenTrigger (used by qml/hakuspace/components/agent/AgentTrigger.qml); barVisibilityMode (used by qml/hakuspace/components/LeftBar.qml, qml/hakuspace/components/Taskbar.qml, qml/hakuspace/components/TopBar.qml and more); hakuMenuAnimation (used by qml/hakuspace/components/hakumenu/HakuMenuAttachedFlare.qml); soundControls (used by qml/hakuspace/services/SoundEffects.qml); soundEnabled (used by qml/hakuspace/services/SoundEffects.qml); soundHover (us...
- [ ] qml/hakuspace/services/SysStats.qml (src/home/.config/quickshell/hakuspace/services/SysStats.qml): the Ryoku adapter lacks what merged files now use: hasCpu (used by qml/hakuspace/components/agent/AgentSurface.qml)
- [ ] qml/hakuspace/services/Theme.qml (src/home/.config/quickshell/hakuspace/services/Theme.qml): the Ryoku adapter lacks what merged files now use: agentPanelHeightRatio (used by qml/hakuspace/components/AgentPanel.qml); agentPanelMinHeight (used by qml/hakuspace/components/AgentPanel.qml); agentPanelMinWidth (used by qml/hakuspace/components/AgentPanel.qml); agentPanelWidthRatio (used by qml/hakuspace/components/AgentPanel.qml); agentTriggerHeight (used by qml/hakuspace/components/agent/AgentTrigger.qml); agentTriggerWidthRatio (used by qml/hakuspace/components/agent/AgentTrigger.qml)

### Warnings

- Upstream changed the source of Ryoku adapter qml/hakuspace/services/ShellSettingsStore.qml: src/home/.config/quickshell/hakuspace/services/ShellSettingsStore.qml (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)
- Upstream changed the source of Ryoku adapter qml/hakuspace/services/qmldir: src/home/.config/quickshell/hakuspace/services/qmldir (Ryoku seam: replaces the upstream file with Ryoku services (see its header comment).)

### Adopted upstream files

- qml/hakuspace/components/agent/AgentBackground.qml
- qml/hakuspace/components/agent/CharacterPose.qml
- qml/hakuspace/components/agent/WelcomeCharacter.qml
- qml/hakuspace/components/agent/assets/background/cloud.svg
- qml/hakuspace/components/agent/assets/background/poses/confused.svg
- qml/hakuspace/components/agent/assets/background/poses/head-static.svg
- qml/hakuspace/components/agent/assets/background/poses/head.svg
- qml/hakuspace/components/agent/assets/background/poses/listening.svg
- qml/hakuspace/components/agent/assets/background/poses/responding.svg
- qml/hakuspace/components/agent/assets/background/poses/resting.svg
- qml/hakuspace/components/agent/assets/background/poses/thinking.svg
- qml/hakuspace/components/agent/assets/background/welcome.svg
- qml/hakuspace/components/agent/assets/background/welcome/ahoge.svg
- qml/hakuspace/components/agent/assets/background/welcome/bangs.svg
- qml/hakuspace/components/agent/assets/background/welcome/body.svg
- qml/hakuspace/components/agent/assets/background/welcome/hair-back.svg
- qml/hakuspace/components/agent/assets/background/welcome/hair-left.svg
- qml/hakuspace/components/agent/assets/background/welcome/hair-right.svg
- qml/hakuspace/services/ChromeSettingsState.qml
- qml/hakuspace/services/GeometrySettingsState.qml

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
| README.md | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| docs/core/settings-schema.md | outside port | settings | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| scripts/core.sh | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/core_metadata.py | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/registry.sh | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| scripts/variables.sh | outside port | shared | excluded: Installer, updater and packaging; the Ryoku store installs the item. |
| src/core/.hakuspace-core.json | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/.hakuspace-settings-owner.json | outside port | settings | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/.hakuspace-settings-providers.json | outside port | settings | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/.hakuspace-settings.json | outside port | settings | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/hikai/hikai_agent_settings_ctl.py | outside port | settings | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/hikai/hikai_runtime_state_ctl.py | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/hikai/hikai_settings_ctl.py | outside port | settings | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/hikai/hikai_wallpaper_settings_ctl.py | outside port | settings | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/shared/screenshot.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/shared/setting_ctl.py | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/shared/theme_settings_ctl.py | outside port | settings | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/core/shared/wallpaper_set.sh | outside port | shared | excluded: Headless backend scripts behind upstream&#x27;s QML. Ryoku&#x27;s daemon and shell services supply the data, and the adapters under adapters/ call them; the item ships no scripts. |
| src/home/.config/niri/keybinds.kdl | outside port | shared | excluded: Compositor configuration and keymaps; Ryoku never installs an upstream keymap or compositor config. |
| src/home/.config/quickshell/hakuspace/components/AgentPanel.qml | qml/hakuspace/components/AgentPanel.qml | shared | merged; local changes preserved |
| src/home/.config/quickshell/hakuspace/components/LeftBar.qml | qml/hakuspace/components/LeftBar.qml | bar | merged; local changes preserved |
| src/home/.config/quickshell/hakuspace/components/RoundedScreen.qml | qml/hakuspace/components/RoundedScreen.qml | shared | merged; local changes preserved |
| src/home/.config/quickshell/hakuspace/components/Taskbar.qml | qml/hakuspace/components/Taskbar.qml | bar | merged; local changes preserved |
| src/home/.config/quickshell/hakuspace/components/TopBar.qml | qml/hakuspace/components/TopBar.qml | bar | merged; local changes preserved |
| src/home/.config/quickshell/hakuspace/components/agent/AgentBackground.qml | qml/hakuspace/components/agent/AgentBackground.qml | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/AgentSurface.qml | qml/hakuspace/components/agent/AgentSurface.qml | shared | merged; local changes preserved |
| src/home/.config/quickshell/hakuspace/components/agent/CharacterPose.qml | qml/hakuspace/components/agent/CharacterPose.qml | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/WelcomeCharacter.qml | qml/hakuspace/components/agent/WelcomeCharacter.qml | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/cloud.svg | qml/hakuspace/components/agent/assets/background/cloud.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/poses/confused.svg | qml/hakuspace/components/agent/assets/background/poses/confused.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/poses/head-static.svg | qml/hakuspace/components/agent/assets/background/poses/head-static.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/poses/head.svg | qml/hakuspace/components/agent/assets/background/poses/head.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/poses/listening.svg | qml/hakuspace/components/agent/assets/background/poses/listening.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/poses/responding.svg | qml/hakuspace/components/agent/assets/background/poses/responding.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/poses/resting.svg | qml/hakuspace/components/agent/assets/background/poses/resting.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/poses/thinking.svg | qml/hakuspace/components/agent/assets/background/poses/thinking.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/welcome.svg | qml/hakuspace/components/agent/assets/background/welcome.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/welcome/ahoge.svg | qml/hakuspace/components/agent/assets/background/welcome/ahoge.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/welcome/bangs.svg | qml/hakuspace/components/agent/assets/background/welcome/bangs.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/welcome/body.svg | qml/hakuspace/components/agent/assets/background/welcome/body.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/welcome/hair-back.svg | qml/hakuspace/components/agent/assets/background/welcome/hair-back.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/welcome/hair-left.svg | qml/hakuspace/components/agent/assets/background/welcome/hair-left.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/agent/assets/background/welcome/hair-right.svg | qml/hakuspace/components/agent/assets/background/welcome/hair-right.svg | shared | adopted |
| src/home/.config/quickshell/hakuspace/components/appbar/AppBarContent.qml | qml/hakuspace/components/appbar/AppBarContent.qml | bar | merged; local changes preserved |
| src/home/.config/quickshell/hakuspace/components/bar/LeftStatusModules.qml | qml/hakuspace/components/bar/LeftStatusModules.qml | bar | merged; local changes preserved |

All 68 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- src/home/.config/niri/keybinds.kdl: 92 added/changed, 0 removed/changed definitions, listed in the report.
- src/home/.config/quickshell/hakuspace/components/hakumenu/HakuMenuRoot.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [238736b4843a](https://github.com/hakuimaku/hakuspace/commit/238736b4843a01dc3eaa4a94a7105bf8c7423329) — hakuimaku: feat: integrate attested Settings providers for Tensey V6 (#43)
- [06b327f48486](https://github.com/hakuimaku/hakuspace/commit/06b327f4848631ac258523fc8c5a341cc1a404c5) — hakuimaku: fix(wallpaper): detect Niri from the current session
- [0baa1bdc0746](https://github.com/hakuimaku/hakuspace/commit/0baa1bdc074603fbd0124eacbe629a0e40fadfc2) — hakuimaku: fix(hikai): append agent messages incrementally and reuse transcript delegates
- [74c0e949795d](https://github.com/hakuimaku/hakuspace/commit/74c0e949795dd74965afa8548a23f3e7bd383f18) — Daffa Maulana Satria: fix(screenshot): guard against overlapping capture sessions (#44)
- [cc83357e7d9d](https://github.com/hakuimaku/hakuspace/commit/cc83357e7d9d452053f9c64226ae4f6b554e0c8e) — hakuimaku: docs(readme): credit Arucaden for all merged contributions
- [8b14912cbc5d](https://github.com/hakuimaku/hakuspace/commit/8b14912cbc5d3c6b8eb7a6c8ee11a21c0e83617b) — hakuimaku: fix(agent): enhance setup card with scrolling logs and dynamic messages
- [1376199a7aa4](https://github.com/hakuimaku/hakuspace/commit/1376199a7aa4dd641533b3344a33e61b59570e3d) — hakuimaku: fix(agent): restore the last selected mode when reopening the panel

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
