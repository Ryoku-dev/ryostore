## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [71f8737a9c6f → d815d7bcb95b](https://github.com/basecamp/omarchy/compare/71f8737a9c6fae9e7cf809201a5d71a7cace5cfa...d815d7bcb95b1631a2a7545b6619d6b6f4cccb0d)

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
- [ ] qml/nomarchy/Commons/PulseAudio.qml (shell/Commons/PulseAudio.qml): not allowed by the store&#x27;s checks: onExited restarts it through Timer reconnect with no condition but its exit status; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/nomarchy&quot;, &quot;check&quot;: &quot;process&quot;, &quot;file&quot;: &quot;qml/nomarchy/Commons/PulseAudio.qml&quot;, &quot;key&quot;: &quot;events&quot;} with a reason in tools/behaviour-allowlist.json (Process events)
- [ ] qml/plugins/panels/audio/Panel.qml (shell/plugins/panels/audio/Panel.qml): overlapping upstream and local edits

### Warnings

- Upstream changed the source of Ryoku adapter bin/omarchy: bin/omarchy (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-audio-output-volume: bin/omarchy-audio-output-volume (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-hyprland-window-minimize: bin/omarchy-hyprland-window-minimize (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-menu-images: bin/omarchy-menu-images (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-network-band: bin/omarchy-network-band (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-osd: bin/omarchy-osd (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-toggle-nightlight: bin/omarchy-toggle-nightlight (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-toggle-notification-silencing: bin/omarchy-toggle-notification-silencing (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-toggle-screensaver: bin/omarchy-toggle-screensaver (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-update-available: bin/omarchy-update-available (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter data/default/omarchy/omarchy-menu.jsonc: default/omarchy/omarchy-menu.jsonc (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/nomarchy/Commons/qmldir: shell/Commons/qmldir (Ryoku adapter (protected in schema 1).)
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
| AGENTS.md | outside port | shared | outside port |
| agents/skills/shell-dev.md | outside port | shared | outside port |
| bin/omarchy | bin/omarchy | shared | Ryoku adapter |
| bin/omarchy-agent-browser | outside port | shared | outside port |
| bin/omarchy-agent-computer | outside port | shared | outside port |
| bin/omarchy-audio-output-volume | bin/omarchy-audio-output-volume | shared | Ryoku adapter |
| bin/omarchy-crash-watch | outside port | shared | outside port |
| bin/omarchy-hyprland-window-minimize | bin/omarchy-hyprland-window-minimize | shared | Ryoku adapter |
| bin/omarchy-install-camera | outside port | shared | outside port |
| bin/omarchy-install-editor-emacs | outside port | shared | outside port |
| bin/omarchy-install-editor-helix | outside port | shared | outside port |
| bin/omarchy-install-editor-vscode | outside port | shared | outside port |
| bin/omarchy-install-editor-zed | outside port | shared | outside port |
| bin/omarchy-install-phone | outside port | shared | outside port |
| bin/omarchy-install-terminal | outside port | shared | outside port |
| bin/omarchy-launch-phone | outside port | shared | outside port |
| bin/omarchy-menu-images | bin/omarchy-menu-images | shared | Ryoku adapter |
| bin/omarchy-network-band | bin/omarchy-network-band | shared | Ryoku adapter |
| bin/omarchy-osd | bin/omarchy-osd | shared | Ryoku adapter |
| bin/omarchy-phone-apps | outside port | shared | outside port |
| bin/omarchy-phone-controls | outside port | shared | outside port |
| bin/omarchy-phone-key | outside port | shared | outside port |
| bin/omarchy-phone-open | outside port | shared | outside port |
| bin/omarchy-phone-press | outside port | shared | outside port |
| bin/omarchy-phone-read | outside port | shared | outside port |
| bin/omarchy-phone-screenshot | outside port | shared | outside port |
| bin/omarchy-phone-scroll | outside port | shared | outside port |
| bin/omarchy-phone-status | outside port | shared | outside port |
| bin/omarchy-phone-swipe | outside port | shared | outside port |
| bin/omarchy-phone-tap | outside port | shared | outside port |
| bin/omarchy-phone-type | outside port | shared | outside port |
| bin/omarchy-pkg-add-curated | outside port | shared | outside port |
| bin/omarchy-refresh-limine | outside port | shared | outside port |
| bin/omarchy-remove-phone | outside port | shared | outside port |
| bin/omarchy-restart-terminal | outside port | shared | outside port |
| bin/omarchy-setup-git | outside port | shared | outside port |
| bin/omarchy-setup-phone | outside port | shared | outside port |
| bin/omarchy-toggle-crash-capture | outside port | shared | outside port |
| bin/omarchy-toggle-nightlight | bin/omarchy-toggle-nightlight | shared | Ryoku adapter |
| bin/omarchy-toggle-notification-silencing | bin/omarchy-toggle-notification-silencing | shared | Ryoku adapter |
| bin/omarchy-toggle-screensaver | bin/omarchy-toggle-screensaver | shared | Ryoku adapter |
| bin/omarchy-toggle-suspend | outside port | shared | outside port |
| bin/omarchy-toggle-theme-sync | outside port | shared | outside port |
| bin/omarchy-update-available | bin/omarchy-update-available | shared | Ryoku adapter |
| bin/omarchy-update-restart | outside port | shared | outside port |

All 238 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- default/hypr/bindings/utilities.lua: 67 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/notifications/Service.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- shell/plugins/panels/audio/Panel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.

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
- [c663ef47a39c](https://github.com/basecamp/omarchy/commit/c663ef47a39c1cfab841ae44f09cbdede913bbba) — Scott Jones: Cite how the panel gets its copy at startup
- [fee8d50faca6](https://github.com/basecamp/omarchy/commit/fee8d50faca6a896e2f52b0ccc25eeff502abb6d) — Scott Jones: Cite Hyprland&#x27;s auto default and unescape test comments
- [76f4d033440e](https://github.com/basecamp/omarchy/commit/76f4d033440e1649cff1f537a11fc1b6a495f7cf) — Scott Jones: Pin a description rule that matches mixed monitors
- [8ba17ec2d45e](https://github.com/basecamp/omarchy/commit/8ba17ec2d45e00e594e171d1bb5197727c7a5ff2) — Scott Jones: Stop the power key opening the system menu behind the lock
- [40039d04c5e8](https://github.com/basecamp/omarchy/commit/40039d04c5e894b3baf9ea31c814aac68fc7a104) — Scott Jones: Document Hyprland 0.57.2 rule ordering and desc: caveats in wide-gamut.lua
- [f39e0e0bf948](https://github.com/basecamp/omarchy/commit/f39e0e0bf9482de289edd35de56409f3a6c65692) — Omarchybot: Reject monitor rules with no output on Apple Silicon
- [3ff5a2f5c27e](https://github.com/basecamp/omarchy/commit/3ff5a2f5c27e997304a0f249b81310bd8c847b53) — Omarchybot: Use the monitor description from the hotplug event
- [031abc96ba8c](https://github.com/basecamp/omarchy/commit/031abc96ba8c3270a4309252c8a5af6f1a3a62e3) — Satya Benson: Resume lock fingerprint on compositor input activity
- [b610b2b05c47](https://github.com/basecamp/omarchy/commit/b610b2b05c478772ea855b28ccea6e8d1b37e588) — Omarchybot: Keep fingerprint wake coverage in the handler test
- [4f2a358797dc](https://github.com/basecamp/omarchy/commit/4f2a358797dcb49d70bb63b829d3733a9dc5a142) — Omabot: Control an Android phone from the desktop with scrcpy
- [043aa3429fdc](https://github.com/basecamp/omarchy/commit/043aa3429fdc41412df728e861788d9a3f155353) — Omabot: Add omarchy phone, so an agent can operate an Android phone
- [6a360794c715](https://github.com/basecamp/omarchy/commit/6a360794c7152bbb8421c48a4b60b66d23b99655) — Omabot: Let a phone window finish before the next case, and count waits rather than seconds
- [d6ff4fbcc0b4](https://github.com/basecamp/omarchy/commit/d6ff4fbcc0b40f0357567e20d4b2f2dd6a4f6a79) — Omabot: Name a row by the row, scroll the way a list runs, and open any app link
- [ae696de7f204](https://github.com/basecamp/omarchy/commit/ae696de7f2047113612987135a581dc1cac180ed) — Omabot: Install the phone server as omarchy-android-control
- [1097b2e3ad61](https://github.com/basecamp/omarchy/commit/1097b2e3ad61e387676f84c26ed716b856dc2776) — Omabot: Merge branch &#x27;android-phone-scrcpy&#x27; into phone-agent
- [87bf8f996a16](https://github.com/basecamp/omarchy/commit/87bf8f996a169ead1f78570cf1ddd710ed18b724) — Omabot: Tell agents which links open and which way a list scrolls
- [2f8512287552](https://github.com/basecamp/omarchy/commit/2f85122875526b98a5950710649cb9e31e9ae8e1) — Omarchybot: Let touch and pen scroll the app launcher
- [6fbd698ed2f7](https://github.com/basecamp/omarchy/commit/6fbd698ed2f79de86c919be1ec0dd253c6a8ae5c) — Omarchybot: Retry notification state writes after a FileView failure
- [11e790203ecb](https://github.com/basecamp/omarchy/commit/11e790203ecb9c324c9680d736c484dbd4fc15ae) — ivan nuic: Refuse Wi-Fi band pinning on NetworkManager&#x27;s iwd backend
- [07b4d7b68a30](https://github.com/basecamp/omarchy/commit/07b4d7b68a3022f39b812f49d83a486a32f69638) — Omarchybot: Honor the active keyboard layout in Game Vibes shortcuts
- [2b00ffa2c337](https://github.com/basecamp/omarchy/commit/2b00ffa2c337154cfc659eb96923a1b0046830de) — Omarchybot: Keep a held Game Vibes binding through auto-repeat
- [fc1dfd30d289](https://github.com/basecamp/omarchy/commit/fc1dfd30d289b6919972f3ca9bb191c89269279e) — Omarchybot: Reflect the active analog audio port in the shell
- [d7002288fdd9](https://github.com/basecamp/omarchy/commit/d7002288fdd9b3e0541887454f5b730a15e6da54) — Omarchybot: Show the active line-out label on multi-port sinks
- [b1f701195dd7](https://github.com/basecamp/omarchy/commit/b1f701195dd7288fce4325e1a61bbf2d9160676e) — Omarchybot: Use the controlled output&#x27;s port in volume displays
- [7ee190c906b1](https://github.com/basecamp/omarchy/commit/7ee190c906b15f0a2ad000d91c8d4d16c1d9481c) — Omarchybot: Show the silent glyph for headphones at zero volume
- [c3ea9aa22b07](https://github.com/basecamp/omarchy/commit/c3ea9aa22b07a81e9ab1743e0f8a9efc1461212b) — Omarchybot: Keep blur off in Glassy mode when animations are off
- [c0f72f583a6c](https://github.com/basecamp/omarchy/commit/c0f72f583a6c1dd7c488dbaf0698e71643a35faf) — Omarchybot: Preserve Ghostty SSH sessions when reloading terminals
- [fb7b25acb8e3](https://github.com/basecamp/omarchy/commit/fb7b25acb8e327e0310cd3858be356bd4a8569e3) — Omarchybot: Let T3 Code frame attached composer banners
- [aaa2d0d71849](https://github.com/basecamp/omarchy/commit/aaa2d0d718496b0b303eb5894ca8161ab64d84e8) — Omarchybot: Keep the pointer in place when minimizing windows
- [95d5d250caac](https://github.com/basecamp/omarchy/commit/95d5d250caac2004fb87495272ba74895d9b881a) — Omarchybot: Assert that minimize refocuses after moving the window
- [787c631d832a](https://github.com/basecamp/omarchy/commit/787c631d832ae90a29bd60daa152c3751983d535) — ivan nuic: fix: detect live iwd Wi-Fi connections
- [f3fb3bba2796](https://github.com/basecamp/omarchy/commit/f3fb3bba27966b471c8cede692b62eb2842b2a33) — Omarchybot: Keep Herdr tab names in sync under noclobber
- [459751dd5ab3](https://github.com/basecamp/omarchy/commit/459751dd5ab387b83e3ffc38a5f85cc17783cf0b) — Omarchybot: Keep tiled windows in cycle order when focused from the dock
- [08ba8be09df7](https://github.com/basecamp/omarchy/commit/08ba8be09df7ec5326eaa2c4b940a7de2618b6b1) — Omarchybot: Keep tiled window positions when floating at fractional scale
- [9a9e9115611d](https://github.com/basecamp/omarchy/commit/9a9e9115611dd793daf981fb741c5a111685acd0) — Omabot: Ask for fresh confirmation before irreversible destruction
- [aa2b653588ad](https://github.com/basecamp/omarchy/commit/aa2b653588ad8841eebd558bbbcf59ad50dc27ce) — Omabot: Merge remote-tracking branch &#x27;origin/quattro&#x27; into computer-amazing-confirm-destruction
- [34bf663759ce](https://github.com/basecamp/omarchy/commit/34bf663759cecef8191836773d151f987dc20c06) — Omabot: Skip redundant waits and script setup in browser presses
- [099f447d4599](https://github.com/basecamp/omarchy/commit/099f447d459900a3b3bb868decd48ac2123a99ea) — Omabot: Read Hyprland state without spawning hyprctl
- [addb60dc61aa](https://github.com/basecamp/omarchy/commit/addb60dc61aa44c0fec37e321591b0c4bb255a34) — Omabot: Merge remote-tracking branch &#x27;origin/quattro&#x27; into computer-amazing-confirm-destruction
- [b9fe5b41bdc8](https://github.com/basecamp/omarchy/commit/b9fe5b41bdc8855621785706079a0eb6e335abd0) — Omabot: Save browser downloads to a named folder
- [b2ecd8720a92](https://github.com/basecamp/omarchy/commit/b2ecd8720a927e9880fe53e39f8f26448364de26) — Omabot: Choose a desktop combo box option by name
- [8aca33a11ec7](https://github.com/basecamp/omarchy/commit/8aca33a11ec785150f6fb524a64e784ba3821e98) — Omabot: Map clicks from zoomed window screenshots
- [1eb5eb28499a](https://github.com/basecamp/omarchy/commit/1eb5eb28499a7349fc25ed65abdaa94054facef1) — Omabot: Find and reveal offscreen desktop controls
- [ada549e88f0a](https://github.com/basecamp/omarchy/commit/ada549e88f0a312c1320c00a4551155c211ad3c5) — Omabot: Scroll to controls clipped inside a browser container
- [92bc89868270](https://github.com/basecamp/omarchy/commit/92bc89868270effa293cbfef5596fe0e03e9b5b3) — Omabot: Revalidate screenshot geometry and window coverage before a click
- [c7aea2bc48c1](https://github.com/basecamp/omarchy/commit/c7aea2bc48c1adb59242b329829206b62f7683a8) — Omabot: Save downloads across filesystems and recheck the final click target
- [9207950300ed](https://github.com/basecamp/omarchy/commit/9207950300eda5e109ca5cbcc0bcc752fbd6e149) — Omabot: Reveal clipped controls whose centers lie inside the window
- [62103bb4809b](https://github.com/basecamp/omarchy/commit/62103bb4809b84167b8ab302bd56517169537895) — Omabot: Cover successful, ambiguous and unreported combo box choices
- [769f9c068258](https://github.com/basecamp/omarchy/commit/769f9c068258b263fe4577c3b6685854b71947e0) — Omabot: Move file naming out of the browser relay event loop
- [de76e9363f72](https://github.com/basecamp/omarchy/commit/de76e9363f72d17d2524e663aea7322ec01416e3) — Omarchybot: Skip crash notifications for CMake runtime probes
- [fdc6e286eff7](https://github.com/basecamp/omarchy/commit/fdc6e286eff7574f2ffff691369e31c41d5105ed) — Scott Jones: Inherit port-rule cm in last-rule-wins desc: order
- [8e36e816fd42](https://github.com/basecamp/omarchy/commit/8e36e816fd4209629379f03c0d7573a4ef1dc061) — Omarchybot: Share the first-update marker across accounts
- [43339cde3d79](https://github.com/basecamp/omarchy/commit/43339cde3d79a696472c5df5a3d3aebc64e52b82) — ThePrimeagen: Show prefix help when --help follows a command prefix
- [2e1eb5096954](https://github.com/basecamp/omarchy/commit/2e1eb50969546f7b3a8a2a1fd43455dc917b9e9a) — ThePrimeagen: Stop omarchy-refresh-limine when sudo fails or is cancelled
- [cfd88bb5217c](https://github.com/basecamp/omarchy/commit/cfd88bb5217cb1b6e10383199e958d0ea66cfe9b) — ThePrimeagen: Handle help and reject invalid arguments in argumentless toggles and nightlight
- [2d733b48ffbb](https://github.com/basecamp/omarchy/commit/2d733b48ffbbb5b123ab0dba763d7b79625568f4) — ThePrimeagen: Exit 1 from omarchy-menu-images when the image picker is cancelled
- [3c4bbcb90023](https://github.com/basecamp/omarchy/commit/3c4bbcb90023403ff80cdd4ce79f498a0973f301) — ThePrimeagen: Translate Esc in git setup prompts to exit 130
- [4a442bb87b6d](https://github.com/basecamp/omarchy/commit/4a442bb87b6d79381236de2a695b12e8748ca4e8) — ThePrimeagen: Stop a failed terminal or editor install from changing the default
- [eb7c9b0872c5](https://github.com/basecamp/omarchy/commit/eb7c9b0872c55ae3a4a1331f1db71b3de88fe528) — Omarchybot: Test both monitor rule orders in one Lua process
- [f6bbe1b87040](https://github.com/basecamp/omarchy/commit/f6bbe1b8704043f9998b565468f397f042a2e45b) — Omarchybot: Keep Limine refresh cases in the boot-backend suite
- [a3f0af38d654](https://github.com/basecamp/omarchy/commit/a3f0af38d654fcaffbf28be32a9bcd096dc2c481) — Omarchybot: Merge pull request #23378 from omacom/computer-amazing-confirm-destruction
- [523f21dbe518](https://github.com/basecamp/omarchy/commit/523f21dbe518fc3e2368f43e1b6a9862db9db53f) — Omarchybot: Merge pull request #23380 from omacom/computer-amazing-browser-speed
- [4b8441eaa62b](https://github.com/basecamp/omarchy/commit/4b8441eaa62be13e4bbadcb1d572f7b06142603b) — Omarchybot: Merge pull request #23381 from omacom/computer-amazing-hypr-ipc
- [4a75acb54bc7](https://github.com/basecamp/omarchy/commit/4a75acb54bc7dc734e74657bfebe018343c5e2de) — Omarchybot: Merge pull request #23382 from omacom/computer-amazing-desktop-choice
- [41f57833ecad](https://github.com/basecamp/omarchy/commit/41f57833ecad4ae48d97450ef030ccff62d7e45c) — Omarchybot: Merge pull request #23385 from omacom/computer-amazing-desktop-capture
- [2bb165d07cec](https://github.com/basecamp/omarchy/commit/2bb165d07cecc8df997238983ed13900014e346a) — Omabot: Merge quattro to preserve desktop row reveal and combo help
- [72f9d96beb36](https://github.com/basecamp/omarchy/commit/72f9d96beb36e1e2acc1b8c49e27c5ab0c983b80) — Omabot: Merge quattro to preserve fast presses and recheck named downloads
- [efbc2219234a](https://github.com/basecamp/omarchy/commit/efbc2219234ab56f505e9cab16fc3f65febafbee) — Omarchybot: Merge pull request #23383 from omacom/computer-amazing-desktop-rows
- [58d480eb77e8](https://github.com/basecamp/omarchy/commit/58d480eb77e86707e58415b51144bfde0207b408) — Omarchybot: Merge pull request #23384 from omacom/computer-amazing-browser-download
- [d5d3e8ce914b](https://github.com/basecamp/omarchy/commit/d5d3e8ce914b05a09b70f72fd78d2318ebbb30c8) — Marcelo Alcantara: Merge pull request #23310 from crkva/fix/refuse-iwd-wifi-band-pinning
- [66a2a08c0902](https://github.com/basecamp/omarchy/commit/66a2a08c0902bdd3e0b1287287072ce5bc6bc6e9) — Omarchybot: Merge pull request #23397 from omacom/fix/issue-23396
- [942634a45c58](https://github.com/basecamp/omarchy/commit/942634a45c58cde99c24de962201ab85df9531fc) — Omarchybot: Merge pull request #23389 from omacom/fix/issue-23387
- [348b65c3e77d](https://github.com/basecamp/omarchy/commit/348b65c3e77db7ac8b19d57e34a79d046fa8bbfa) — Omarchybot: Merge pull request #23366 from omacom/fix/issue-23364
- [229138e07dbe](https://github.com/basecamp/omarchy/commit/229138e07dbe4efa072b3c341331b641e46f1101) — Omarchybot: Merge pull request #23361 from omacom/fix/issue-23356
- [747b3771bbbe](https://github.com/basecamp/omarchy/commit/747b3771bbbe7d8f2fff64062a3fc1362ffd970c) — Omarchybot: Merge pull request #23360 from omacom/fix/issue-23358
- [05f0bbd05c01](https://github.com/basecamp/omarchy/commit/05f0bbd05c01d21d9ee6f3f153651829d20bc8c9) — Omarchybot: Merge pull request #23346 from omacom/fix/issue-23344
- [299a6beb3052](https://github.com/basecamp/omarchy/commit/299a6beb3052e06c90a0eda43a7465abff9855c7) — Omarchybot: Merge pull request #23342 from omacom/fix/issue-23335
- [e86869c21d2c](https://github.com/basecamp/omarchy/commit/e86869c21d2c19a780355c46353bf187cdbf670e) — Omarchybot: Merge pull request #23341 from omacom/fix/issue-23321
- [869d3c3a926a](https://github.com/basecamp/omarchy/commit/869d3c3a926a7ae9d70486c2943ba894f31c865d) — Omarchybot: Merge pull request #23313 from omacom/fix/issue-23312
- [cf0f33b76601](https://github.com/basecamp/omarchy/commit/cf0f33b766010598d65f07c8022db56fe0ea6fb6) — Omarchybot: Merge pull request #23306 from omacom/fix/issue-23298
- [b6e7127649e6](https://github.com/basecamp/omarchy/commit/b6e7127649e6953b654b21357f502cb39e107fb2) — Omarchybot: Merge pull request #23297 from omacom/fix/issue-23296
- [e9889d4d5538](https://github.com/basecamp/omarchy/commit/e9889d4d55387c118d1fc7f66629649d5070c8fa) — Omarchybot: Merge pull request #23215 from omacom/fix/issue-23214
- [2a88aa63b393](https://github.com/basecamp/omarchy/commit/2a88aa63b393d9561bda9a92566a5c3fd5a31090) — Omarchybot: Merge pull request #23213 from omacom/fix/issue-23208
- [6b9387d5afc3](https://github.com/basecamp/omarchy/commit/6b9387d5afc33a3471265b28ac0222a3a0695848) — Omarchybot: Merge pull request #23129 from omacom/android-phone-scrcpy
- [b79779de24b2](https://github.com/basecamp/omarchy/commit/b79779de24b2952cc4dd477587216ae0a0c31a8f) — Omarchybot: Merge pull request #23138 from omacom/phone-agent
- [3b78e4ce0d10](https://github.com/basecamp/omarchy/commit/3b78e4ce0d10684ea9e9e256ad77f4709e8819bd) — Omarchybot: Update translations (#23435)
- [3f085b49afda](https://github.com/basecamp/omarchy/commit/3f085b49afda8f9c016938fdc3117a09f069f4ca) — Marcelo Alcantara: Merge pull request #19660 from scottjones/fix/wide-gamut-apple-only
- [39de843f6c3a](https://github.com/basecamp/omarchy/commit/39de843f6c3af01c31681e16232188355bc19dd6) — Marcelo Alcantara: Merge pull request #19439 from scottjones/fix/power-key-no-menu-while-locked
- [4a30c49d92c3](https://github.com/basecamp/omarchy/commit/4a30c49d92c3fbd31baa91575831c8e1c4d8628b) — Marcelo Alcantara: Merge pull request #19336 from satchlj/lock-wake-on-any-input
- The complete commit/author list is in `data/upstream/credits.json` and the report.

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
