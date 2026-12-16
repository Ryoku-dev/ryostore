## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [7c74bf74c666 → 71f8737a9c6f](https://github.com/basecamp/omarchy/compare/7c74bf74c666b9d7b8f35ee1f89394e381b014fa...71f8737a9c6fae9e7cf809201a5d71a7cace5cfa)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve nomarchy <file>`.

- [ ] data/default/input-methods/indicator.py (default/input-methods/indicator.py): overlapping upstream and local edits
- [ ] qml/nomarchy/Commons/Util.qml (shell/Commons/Util.qml): overlapping upstream and local edits
- [ ] qml/plugins/README.md (shell/plugins/README.md): overlapping upstream and local edits
- [ ] qml/plugins/agents/Panel.qml (shell/plugins/agents/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/bar/indicators/PasswordlessLogin.qml (shell/plugins/bar/indicators/PasswordlessLogin.qml): overlapping upstream and local edits
- [ ] qml/plugins/bar/widgets/KeyboardLayout.qml (shell/plugins/bar/widgets/KeyboardLayout.qml): overlapping upstream and local edits
- [ ] qml/plugins/bar/widgets/SystemUpdate.qml (shell/plugins/bar/widgets/SystemUpdate.qml): add/delete conflicts with local contribution
- [ ] qml/plugins/clipboard/Clipboard.qml (shell/plugins/clipboard/Clipboard.qml): overlapping upstream and local edits
- [ ] qml/plugins/dock/Dock.qml (shell/plugins/dock/Dock.qml): overlapping upstream and local edits
- [ ] qml/plugins/dock/DockWindow.qml (shell/plugins/dock/DockWindow.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/bluetooth/Panel.qml (shell/plugins/panels/bluetooth/Panel.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/dropbox/Service.qml (shell/plugins/panels/dropbox/Service.qml): overlapping upstream and local edits
- [ ] qml/plugins/panels/fingerprint/Panel.qml (shell/plugins/panels/fingerprint/Panel.qml): overlapping upstream and local edits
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
- [ ] qml/plugins/bar/indicators/PasswordlessSudo.qml (shell/plugins/bar/indicators/PasswordlessSudo.qml): overlapping upstream and local edits

### Warnings

- Upstream changed the source of Ryoku adapter bin/omarchy: bin/omarchy (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter data/default/omarchy/omarchy-menu.jsonc: default/omarchy/omarchy-menu.jsonc (Ryoku adapter (protected in schema 1).)
- Derive on upstream head failed: default/hypr/looknfeel.lua: unrecognised Lua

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
| bin/omarchy | bin/omarchy | shared | Ryoku adapter |
| bin/omarchy-agent-browser | outside port | shared | outside port |
| bin/omarchy-agent-computer | outside port | shared | outside port |
| bin/omarchy-apply-high-memory | outside port | shared | outside port |
| bin/omarchy-computer | outside port | shared | outside port |
| bin/omarchy-hyprland-window-gaps-toggle | outside port | shared | outside port |
| bin/omarchy-language | outside port | shared | outside port |
| bin/omarchy-security-secure-boot | outside port | shared | outside port |
| bin/omarchy-system-sleep-brcmfmac | outside port | shared | outside port |
| bin/omarchy-system-stats-memory | outside port | shared | outside port |
| bin/omarchy-update-memory | outside port | shared | outside port |
| bin/omarchy-update-system-pkgs | outside port | shared | outside port |
| bin/omarchy-voice | outside port | shared | outside port |
| default/agents/skills/omarchy-browser/SKILL.md | outside port | shared | outside port |
| default/agents/skills/omarchy-computer/SKILL.md | outside port | shared | outside port |
| default/bash/fns/rsyncing | outside port | shared | outside port |
| default/computer/omarchy_computer/a11y.py | outside port | shared | outside port |
| default/computer/omarchy_computer/browser.py | outside port | shared | outside port |
| default/computer/omarchy_computer/browserd.py | outside port | shared | outside port |
| default/computer/omarchy_computer/capture.py | outside port | shared | outside port |
| default/computer/omarchy_computer/cli.py | outside port | shared | outside port |
| default/computer/omarchy_computer/desktop.lua | outside port | desktop | outside port |
| default/computer/omarchy_computer/desktop.py | outside port | desktop | outside port |
| default/computer/omarchy_computer/hypr.py | outside port | shared | outside port |
| default/computer/omarchy_computer/keyboard.py | outside port | shared | outside port |
| default/computer/omarchy_computer/page.js | outside port | shared | outside port |
| default/computer/omarchy_computer/pointer.py | outside port | shared | outside port |
| default/computer/omarchy_computer/text.py | outside port | shared | outside port |
| default/computer/omarchy_computer/workspace.py | outside port | shared | outside port |
| default/hypr/apps.lua | outside port | shared | outside port |
| default/hypr/apps/agent.lua | outside port | shared | outside port |
| default/i18n/ar/cli.json | outside port | shared | outside port |
| default/i18n/ar/menu.json | data/default/i18n/ar/menu.json | shared | merged; local changes preserved |
| default/i18n/ar/shell.json | data/default/i18n/ar/shell.json | shared | merged; local changes preserved |
| default/i18n/bg/cli.json | outside port | shared | outside port |
| default/i18n/bg/menu.json | data/default/i18n/bg/menu.json | shared | merged; local changes preserved |
| default/i18n/bg/shell.json | data/default/i18n/bg/shell.json | shared | merged; local changes preserved |
| default/i18n/bn/cli.json | outside port | shared | outside port |
| default/i18n/bn/menu.json | data/default/i18n/bn/menu.json | shared | merged; local changes preserved |
| default/i18n/bn/shell.json | data/default/i18n/bn/shell.json | shared | merged; local changes preserved |
| default/i18n/ca/cli.json | outside port | shared | outside port |
| default/i18n/ca/menu.json | data/default/i18n/ca/menu.json | shared | merged; local changes preserved |
| default/i18n/ca/shell.json | data/default/i18n/ca/shell.json | shared | merged; local changes preserved |
| default/i18n/cs/cli.json | outside port | shared | outside port |
| default/i18n/cs/menu.json | data/default/i18n/cs/menu.json | shared | merged; local changes preserved |

All 336 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- shell/Commons/Util.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/image-picker/ImagePicker.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/notifications/Service.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/panels/elsewhen/Panel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [120cfe66aeb9](https://github.com/basecamp/omarchy/commit/120cfe66aeb97028c6c3fd531f23276654c741ed) — Omabot: Follow the desktop language for Voice wave 1
- [1de929bf0bdd](https://github.com/basecamp/omarchy/commit/1de929bf0bdd5b9a82559236962f9dd7362bd371) — Omabot: Recognize localized stop phrases followed by Unicode punctuation
- [d250395ecdfa](https://github.com/basecamp/omarchy/commit/d250395ecdfa3ace94c3ee9272e62dc72af65ac7) — Omabot: Keep localized Voice text replies fully readable
- [08c13c7be7d6](https://github.com/basecamp/omarchy/commit/08c13c7be7d6efefa15a221a8f8c95ef9a1d8cbc) — Omabot: Show the localized question during silent confirmation
- [627589422803](https://github.com/basecamp/omarchy/commit/6275894228039977e8c75057bba54ae28a5b854a) — Omabot: Require localized speech plugins to declare their languages
- [094880232d85](https://github.com/basecamp/omarchy/commit/094880232d85bf4978525dd65c35b7d35847b81b) — David Heinemeier Hansson: Move omarchy computer to omarchy agent computer and fix hidden Qt focus + agent-workspace bugs (#23259)
- [1033753dc59f](https://github.com/basecamp/omarchy/commit/1033753dc59f6daf6d5ec4c324d7da77be9f6dbd) — Omarchybot: Keep Chrome and other self-scoped apps under the high-memory cap (#23257)
- [ebedbb79dbbd](https://github.com/basecamp/omarchy/commit/ebedbb79dbbdd26a852eff4121b19f546509a12d) — Omarchybot: Cancel hibernation before unloading Broadcom Wi-Fi another module holds (#23279)
- [cac15c00c40d](https://github.com/basecamp/omarchy/commit/cac15c00c40d8b6bc1c8290f617088b71a2cc401) — Omabot: Merge quattro into localized Voice
- [a180ac1747c4](https://github.com/basecamp/omarchy/commit/a180ac1747c41cf288d68e9c6634c9fdfde1f098) — Omabot: Keep localized Voice replies intact and clean up replaced voices
- [a829579d3e2f](https://github.com/basecamp/omarchy/commit/a829579d3e2f3e772a84e078e8bac298b07ca23e) — Omabot: Defer busy voice cleanup and keep fallback conversation read-only
- [43b24d4f084a](https://github.com/basecamp/omarchy/commit/43b24d4f084ae83deaa90c1c5f5713bc72463072) — Omarchybot: Give 12 and 16 GiB machines the compressed-swap profile from their next boot (#23256)
- [8119d967ef63](https://github.com/basecamp/omarchy/commit/8119d967ef639db82ac980b6c871cf8167b37675) — Omarchybot: Add omarchy agent browser: the agent&#x27;s own Chromium on its hidden workspace, driven over DevTools (#23216)
- [efb352ec91f8](https://github.com/basecamp/omarchy/commit/efb352ec91f8b10f92c801542afc095e8f45702e) — Omabot: Merge remote-tracking branch &#x27;origin/quattro&#x27; into fix23238b
- [4b3fdfa51d3f](https://github.com/basecamp/omarchy/commit/4b3fdfa51d3fb7939571798aa8396fe1e0956b68) — Omabot: Offer to install missing voices from a desktop notification
- [70087b69c785](https://github.com/basecamp/omarchy/commit/70087b69c785b9200f128660c14253f9800d5e7a) — Omarchybot: Merge pull request #23238 from omacom/voice-lang1
- [94fa1d4cb1bc](https://github.com/basecamp/omarchy/commit/94fa1d4cb1bc004a31efebff38b32771f43fc4f0) — Omarchybot: Update translations (#23326)
- [bcbb90cb8908](https://github.com/basecamp/omarchy/commit/bcbb90cb89088fbfcc02ee12eedf18bd46701f20) — David Heinemeier Hansson: Send the shell&#x27;s own notifications in-process (#23043)
- [a8b244a7d2e3](https://github.com/basecamp/omarchy/commit/a8b244a7d2e336232fd9eefafec8e4d722adde05) — Omarchybot: Update translations (#23330)
- [748159d4ab31](https://github.com/basecamp/omarchy/commit/748159d4ab31b82ba526ccf4ed070dda125bad7b) — Omarchybot: Scale zram, swappiness, and kswapd watermarks proportionally to RAM (#23331)
- [c77ba594d27d](https://github.com/basecamp/omarchy/commit/c77ba594d27d8034ade8f9aa5f9f943799e8a49c) — Omarchybot: Update translations (#23345)
- [c6757fd28858](https://github.com/basecamp/omarchy/commit/c6757fd28858ecf54c705e399f2dfa3ee341e701) — Omabot: Localize Omarchy Voice for the remaining desktop languages
- [25aef5e353d9](https://github.com/basecamp/omarchy/commit/25aef5e353d9848f7e4a692a3b944d8db918ffdf) — Omarchybot: Point computer agents at the command that recovers, find controls by row, show a combo box&#x27;s choice (#23314)
- [78c29314185c](https://github.com/basecamp/omarchy/commit/78c29314185cbd00766d8befba313031c51e9936) — Omarchybot: Make hidden computer and browser use reliable: windows keep drawing, launches stay hidden, no secret typed (#23322)
- [2ddeb691a804](https://github.com/basecamp/omarchy/commit/2ddeb691a80461c233759516d9ae3ecc971b6d36) — Omarchybot: Let the agent borrow the screen when its hidden workspace cannot do a job (#23324)
- [f9e9a9ad737f](https://github.com/basecamp/omarchy/commit/f9e9a9ad737f9e01cb8966d522550d4415b08175) — Omarchybot: Give the agent a desktop of its own (#23352)
- [dc65c43f7925](https://github.com/basecamp/omarchy/commit/dc65c43f792529b2bf25e8a7eab67dc96e15fa31) — Omarchybot: Read Chromium&#x27;s accessibility tree afresh, not from its cached snapshot (#23325)
- [b0009dea5226](https://github.com/basecamp/omarchy/commit/b0009dea5226ca11944feb45d9069f4ffc66b24a) — Omarchybot: Merge pull request #23315 from omacom/voice-lang2
- [aff38787bdad](https://github.com/basecamp/omarchy/commit/aff38787bdad51ee9c45995f01a0dc7130a14043) — Omarchybot: Keep the agent&#x27;s desktop from ending the person&#x27;s session (#23373)
- [753aae68f8c2](https://github.com/basecamp/omarchy/commit/753aae68f8c21d69e7e3cdc2818ce3ed3f5e529a) — Brett Tegart: Enroll Secure Boot keys on Audit-only firmware (#21745)
- [fc85e1b3a640](https://github.com/basecamp/omarchy/commit/fc85e1b3a640baea07b0afdd8d11ae8c4aec62e9) — Omarchybot: Update translations (#23376)
- [9bb32c87fe2c](https://github.com/basecamp/omarchy/commit/9bb32c87fe2c82c8a26203db9d90114c3d28765e) — Omarchybot: Pull in .NET 10 for Pinta when the update moves dotnet-runtime to 11 (#23375)
- [b0d88036de29](https://github.com/basecamp/omarchy/commit/b0d88036de295150b5030ed6a185a115c1af6477) — Omarchybot: Keep the stand-in desktop processes&#x27; arguments for the whole test (#23377)
- [3c7cb85298c2](https://github.com/basecamp/omarchy/commit/3c7cb85298c270093dc8aeea6563d4f2c99d72fd) — Omarchybot: Update translations (#23379)
- [df3ae583acca](https://github.com/basecamp/omarchy/commit/df3ae583accabd8b0ab2072f7ee75afb4388bbd9) — Jake Roberts: Tell MSI users to enable maximum security mode (#21723)
- [410b1be8f6c8](https://github.com/basecamp/omarchy/commit/410b1be8f6c8629a1b5541f8f3d334b8a7c02997) — Omarchybot: Update translations (#23391)
- [92e60c268022](https://github.com/basecamp/omarchy/commit/92e60c2680222f391ee4629d181c130d0381dd2a) — ThePrimeagen: Report window gaps correctly when toggling them
- [01b90212b50e](https://github.com/basecamp/omarchy/commit/01b90212b50e59696a713f41d6ffa14ecd006923) — ThePrimeagen: Reject rsw when the source is not a directory
- [e68875891f31](https://github.com/basecamp/omarchy/commit/e68875891f31ca4939129e9def58b07e2430dede) — ThePrimeagen: Merge pull request #21142 from ThePrimeagen/fix/6323ca78-4af2-4abe-9045-a54c35bfaab8
- [ccfcac0fcf75](https://github.com/basecamp/omarchy/commit/ccfcac0fcf752ad2e4c14bbd8d8bcff3bc5881b7) — Omarchybot: Update translations (#23400)
- [cc35ce89e56e](https://github.com/basecamp/omarchy/commit/cc35ce89e56e7676ba8f9f0ac267282c3602fc41) — Emir Beganović: Leave NVMe disks on the kernel default I/O scheduler (#23398)
- [71f8737a9c6f](https://github.com/basecamp/omarchy/commit/71f8737a9c6fae9e7cf809201a5d71a7cace5cfa) — ThePrimeagen: Merge pull request #20849 from ThePrimeagen/fix/97aa4ec5-e7c4-4514-ba9c-fe7919f4f94b

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
