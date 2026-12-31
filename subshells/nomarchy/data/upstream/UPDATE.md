## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [93063398379c → 3ea055a040c9](https://github.com/basecamp/omarchy/compare/93063398379c01d5b9fa3e21bb6b31f39112235f...3ea055a040c9dc3ebec37f5dd8cba709b38cd486)

**0 things Ryoku does not ship, 10 decisions, 5 places to merge by hand in 4 files.** 81 port files touched, 5 overlaps settled by the bot.

### Needs something Ryoku does not ship

Nothing new: no QML module, Quickshell configuration, program, Python package or service this port did not already use.

### What changes for people

- Automatically resolve Go via mise when building dev Go cores (#26076)
- Add Snapdragon laptop compatibility and bring-up guide (#26070)
- Update translations (#26071)
- Add Lenovo IdeaPad Slim 5 15Q8Y11 hardware support (#26036)
- Update translations (#26035)
- Drop Voxtype, and leave it working for those who set it up their own way (#26032)
- Resync every WallClock on wake, timezone change, and unlock (#26026)
- Update translations (#26027)
- Keep what users lay over a stock theme.toml (#26021)
- Update translations (#26025)
- Update translations (#26023)
- Update supported Snapdragon models in manual (#26022)
- Keep Codex and Gemini open between Omi&#x27;s questions (#26019)
- Update translations (#26020)
- Dell XPS 13 9345: front camera relay and 4-speaker crossover tuning (#26015)
- ... and 50 more. The full list is in `data/upstream/report.json`.

### Decide

**The upstream licence or notice changed**

- [ ] `themes/bound/fonts/LICENSE`: upstream licence/notice changed

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `bin/omarchy`: upstream changed the source of Ryoku adapter bin/omarchy since 93063398379c: 1 line added, 1 line removed
- [ ] `bin/omarchy-restart-shell`: upstream changed the source of Ryoku adapter bin/omarchy-restart-shell since 93063398379c: 1 line added, 1 line removed
- [ ] `bin/omarchy-update`: upstream changed the source of Ryoku adapter bin/omarchy-update since 93063398379c: 11 lines added, 5 lines removed
- [ ] `bin/omarchy-voxtype-config`: upstream changed the source of Ryoku adapter bin/omarchy-voxtype-config since 93063398379c: 0 lines added, 8 lines removed
- [ ] `data/default/omarchy/omarchy-menu.jsonc`: upstream changed the source of Ryoku adapter data/default/omarchy/omarchy-menu.jsonc since 93063398379c: 5 lines added, 4 lines removed
- [ ] `data/default/themed/shell.toml.tpl`: upstream changed the source of Ryoku adapter data/default/themed/shell.toml.tpl since 93063398379c: 1 line added, 1 line removed
- [ ] `qml/services/ThemeLayout.js`: upstream changed the source of Ryoku adapter qml/services/ThemeLayout.js since 93063398379c: 43 lines added, 1 line removed
- [ ] `qml/Host.qml`: upstream changed the source of Ryoku adapter qml/Host.qml since 93063398379c: 1 line added, 0 lines removed

**Not allowed by the store's checks**

- [ ] `qml/plugins/visible-hotkeys/VisibleHotkeys.qml`: calls hyprland directly (import Quickshell.Hyprland)

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve nomarchy <file>`; it takes the paths of the decisions too.

- [ ] `qml/plugins/dock/DockWindow.qml`: line 78
- [ ] `qml/plugins/panels/clock/BarWidget.qml`: line 156
- [ ] `qml/plugins/panels/network/Panel.qml`: line 1064, 2006
- [ ] `qml/plugins/services/battery/Service.qml`: line 29

<details>
<summary>What upstream changed at each place</summary>

`qml/plugins/dock/DockWindow.qml`

Line 78:

```diff
-  readonly property bool autohide: !!dock && (dock.visibility === "hidden" || fullscreenMode === 1 || (dock.visibility === "first-app" && occupied))
+  readonly property bool autohide: !!dock && !inBar && (dock.visibility === "hidden" || fullscreenMode === 1 || (dock.visibility === "first-app" && occupied))
```

`qml/plugins/panels/clock/BarWidget.qml`

Line 156:

```diff
-    function refresh(): void { root.broadcast("refresh") }
+    function refresh(): void {
+      ClockSync.resync()
+      root.broadcast("refresh")
+    }
     function resync(): void {
-      root.broadcast("resync")
+      ClockSync.resync()
       timezoneDelay.restart()
```

`qml/plugins/panels/network/Panel.qml`

Line 1064:

```diff
-    runNetworkAction("connect", networkForSsid(ssid), function(network) {
+    runNetworkAction("connect", networkForSsid(ssid) || { name: ssid }, function(network) {
       runWifiCli(network.name || ssid, wifiConnectCommand(network.name || ssid, ["--password-stdin"]), passphrase)
```

Line 2006:

```diff
               fontFamily: root.bar.fontFamily
-              height: visible ? implicitHeight : 0
```

`qml/plugins/services/battery/Service.qml`

Line 29:

```diff
   // battery check below and saved when the hour, power source, screen or
-  // whole-percent level changes (or every 5 minutes), so a compositor tear-down
-  // on shutdown does not drop an unfinished hour of charging or usage.
+  // whole-percent level changes. It also saves on clock jumps and every five
+  // minutes to preserve the unfinished hour across shutdown.
   // omarchy-brightness-display reports the screen turning off and on.
```


</details>


<details>
<summary>What upstream changed behind each adapter</summary>

`bin/omarchy` (93063398379c)

```diff
@@ -103,12 +103,12 @@
 GROUP_DESCRIPTIONS[tailscale]="Tailscale helpers"
 GROUP_DESCRIPTIONS[theme]="Theme management"
 GROUP_DESCRIPTIONS[toggle]="Toggle Omarchy features"
+GROUP_DESCRIPTIONS[tour]="Tour of the basics with Omi"
 GROUP_DESCRIPTIONS[tui]="Terminal UI launchers"
 GROUP_DESCRIPTIONS[update]="Omarchy and system updates"
 GROUP_DESCRIPTIONS[version]="Version and channel information"
 GROUP_DESCRIPTIONS[vm]="Virtual Omarchy VMs via Omamox"
 GROUP_DESCRIPTIONS[voice]="Talk to Omarchy and hear it talk back"
-GROUP_DESCRIPTIONS[voxtype]="Voxtype dictation"
 GROUP_DESCRIPTIONS[weather]="Weather status"
 GROUP_DESCRIPTIONS[webapp]="Web app launchers"
 GROUP_DESCRIPTIONS[windows]="Windows VM management"
```

`bin/omarchy-restart-shell` (93063398379c)

```diff
@@ -269,7 +269,7 @@
   fi
 fi
 
-# Invitation toasts (like Voxtype/fingerprint setup) die with the old
+# Invitation toasts (like fingerprint setup) die with the old
 # shell, and their notify-send waiters hang forever: the dying server
 # never emits NotificationClosed. A still-running omarchy-*-invitation
 # unit is therefore an unanswered invitation — re-run it so its toast
```

`bin/omarchy-update` (93063398379c)

```diff
@@ -106,6 +106,11 @@
   exit "$status"
 }
 
+# Opening the transcript truncates the log a running update still needs.
+if ! omarchy-update-lock held; then
+  exec omarchy-update-lock run "$0" "$@"
+fi
+
 if [[ -z ${OMARCHY_UPDATE_LOGGED:-} ]]; then
   # Keep an untrapped shell as the PTY session leader. If script disappears,
   # its hangup must reach the foreground prompt, not wait on our signal traps.
@@ -118,10 +123,6 @@
   fi
   script_command+="$(printf '%q ' "$0" "$@"); exit \$?"
   exec env OMARCHY_UPDATE_LOGGED=1 SHELL=/usr/bin/bash script -qefc "$script_command" "/tmp/omarchy-update.log"
-fi
-
-if ! omarchy-update-lock held; then
-  exec omarchy-update-lock run "$0" "$@"
 fi
 
 trap 'echo ""; echo -e "\033[0;31m$(omarchy-i18n update.failed)\n\n$(omarchy-i18n update.failedReview)\n\n$(omarchy-i18n update.failedHelp https://omarchy.org/discord)\033[0m"' ERR
@@ -221,11 +222,16 @@
   # The last sudo-capable step: the boot files every package step left, AUR
   # packages' initramfs rebuilds included, must be shown to boot the updated
   # system. Until it passes, the update neither finishes nor offers a reboot.
-  if [[ -n $(omarchy-lifecycle-dispatch --resolve update-verify 2>/dev/null || true) ]]; then
+  if [[ -n $(omarchy-lifecycle-dispatch --resolve update-verify 2>/dev/null || true) ]] ||
+    omarchy-boot-backend --managed 2>/dev/null | grep -qx 'systemd-boot'; then
     ensure_update_authorization
   fi
   boot_verified=1
   omarchy-update-boot || boot_verified=0
+  # Channel and region switches can fail a same-version rebuild before handing off to us.
+  if [[ -f /tmp/omarchy-update.log ]] && grep -Eq '^omarchy-boot-(rebuild: pacman install|sync-initcpio: pacman) hook failed' /tmp/omarchy-update.log; then
+    boot_verified=0
+  fi
   resume_keyring_wkd_sync
   end_update_authorization
...
```

`bin/omarchy-voxtype-config` (93063398379c)

```diff
@@ -1,8 +0,0 @@
-#!/bin/bash
-
-# omarchy:summary=Open Voxtype configuration
-
-set -e
-
-omarchy-launch-floating-terminal-with-presentation "voxtype configure"
-omarchy-restart-shell
```

`data/default/omarchy/omarchy-menu.jsonc` (93063398379c)

```diff
@@ -52,6 +52,7 @@
   "system.shutdown": {"icon":"󰐥","label":"Shutdown","searchTerms":["power-off"],"action":"omarchy-system shutdown"},
 
   // Learn
+  "learn.tour": {"icon":"󰍬","label":"Tour with Omi","searchTerms":["tutorial"],"action":"omarchy-tour"},
   "learn.keybindings": {"icon":"","label":"Keybindings","searchTerms":["shortcuts","hotkeys"],"action":"omarchy-shell shell summon omarchy.menu '{\"mode\":\"keybindings\"}'"},
   "learn.omarchy": {"icon":"","label":"Omarchy","searchTerms":["manual","docs","help"],"action":"omarchy-launch-manual"},
   "learn.hyprland": {"icon":"","label":"Hyprland","action":"omarchy-launch-webapp 'https://wiki.hypr.land/'"},
@@ -163,7 +164,7 @@
   "appearance.windows.transparency.glassy": {"icon":"󰂵","label":"Glassy","checked":"[[ $(omarchy-hyprland-window-transparency) == \"glassy\" ]]","action":"omarchy-hyprland-window-transparency glassy"
   "appearance.windows.one-window-ratio-on": {"icon":"","label":"1-Window Ratio On","when":"! omarchy-hyprland-toggle-enabled single-window-aspect-ratio","action":"omarchy-hyprland-window-single-squa
   "appearance.windows.one-window-ratio-off": {"icon":"","label":"1-Window Ratio Off","when":"omarchy-hyprland-toggle-enabled single-window-aspect-ratio","action":"omarchy-hyprland-window-single-squa
-  "appearance.voice-effect": {"icon":"󰍬","label":"Omi Effect"},
+  "appearance.voice-effect": {"icon":"󰍬","label":"Omi","searchTerms":["effect"]},
   "appearance.voice-effect.auto": {"icon":"󰏘","label":"Theme","localSearch":true,"checked":"[[ \"$(omarchy-voice effect --current)\" == \"auto\" ]]","action":"omarchy-voice effect auto"},
   "appearance.voice-effect.halo": {"icon":"󰍬","label":"Eclipse Halo","checked":"[[ \"$(omarchy-voice effect --current)\" == \"halo\" ]]","action":"omarchy-voice effect halo"},
   "appearance.voice-effect.ribbons": {"icon":"󰍬","label":"Harmonic Ribbons","checked":"[[ \"$(omarchy-voice effect --current)\" == \"ribbons\" ]]","action":"omarchy-voice effect ribbons"},
@@ -196,6 +197,8 @@
   "trigger.toggle.nightlight-off": {"icon":"󰔎","label":"Nightlight Off","when":"[[ $(omarchy-toggle-nightlight --status) == *'\"enabled\":true'* ]]","action":"omarchy-toggle-nightlight"},
   "trigger.toggle.screensaver-on": {"icon":"󱄄","label":"Screensaver On","when":"omarchy-toggle-enabled screensaver-off","action":"omarchy-toggle-screensaver"},
   "trigger.toggle.screensaver-off": {"icon":"󱄄","label":"Screensaver Off","when":"! omarchy-toggle-enabled screensaver-off","action":"omarchy-toggle-screensaver"},
+  "trigger.toggle.visible-hotkeys-on": {"icon":"󰌌","label":"Visible Hotkeys On","searchTerms":["show hotkeys","screencast","screenkey","keys"],"when":"! omarchy-hyprland-toggle-enabled visible-hotkey
+  "trigger.toggle.visible-hotkeys-off": {"icon":"󰌌","label":"Visible Hotkeys Off","searchTerms":["show hotkeys","screencast","screenkey","keys"],"when":"omarchy-hyprland-toggle-enabled visible-hotkey
   "trigger.toggle.crash-capture-on": {"icon":"󱚡","label":"Crash Capture On","when":"omarchy-toggle-enabled crash-capture-off","action":"omarchy-toggle-crash-capture"},
   "trigger.toggle.crash-capture-off": {"icon":"󱚡","label":"Crash Capture Off","when":"! omarchy-toggle-enabled crash-capture-off","action":"omarchy-toggle-crash-capture"},
   "trigger.emoji": {"icon":"","label":"Emoji","aliases":["emoji","emojis"],"action":"omarchy-menu-emoji"},
@@ -276,7 +279,6 @@
   "setup.dictation.engine.hex": {"icon":"","label":"Hex","checked":"[[ \"$(omarchy-default-dictation)\" == \"hex\" ]]","action":"omarchy-default-dictation hex"},
   "setup.dictation.engine.dictate": {"icon":"","label":"Omarchy","checked":"[[ \"$(omarchy-default-dictation)\" == \"dictate\" ]]","action":"omarchy-default-dictation dictate"},
   "setup.dictation.engine.superwhisper": {"icon":"","label":"Superwhisper","checked":"[[ \"$(omarchy-default-dictation)\" == \"superwhisper\" ]]","action":"omarchy-default-dictation superwhisper"},
-  "setup.dictation.engine.voxtype": {"icon":"","label":"Voxtype","checked":"[[ \"$(omarchy-default-dictation)\" == \"voxtype\" ]]","action":"omarchy-default-dictation voxtype"},
   "setup.dictation.live": {"icon":"","label":"Live","searchTerms":["type","speak"],"when":"[[ \"$(omarchy-default-dictation)\" == \"dictate\" ]]","checked":"omarchy-toggle-enabled dictation-live","a
   "setup.plugin": {"icon":"󰐱","label":"Plugins","aliases":["plugin","plugins"],"searchTerms":["extensions","widgets"]},
   "setup.plugin.enable": {"icon":"󰄬","label":"Enable","action":"omarchy-menu-plugin enable"},
@@ -478,7 +480,7 @@
   "remove.ai.desktop": {"icon":"󰍹","label":"Desktop","title":"Remove"},
   "remove.ai.cli": {"icon":"","label":"CLI","title":"Remove"},
   "remove.ai.service": {"icon":"","label":"Service","title":"Remove"},
-  "remove.dictation": {"icon":"","label":"Dictation","when":"omarchy-pkg-present voxtype-bin || omarchy-pkg-present superwhisper-bin || omarchy-pkg-present hex-bin || omarchy-pkg-present omarchy-dic
+  "remove.dictation": {"icon":"","label":"Dictation","when":"omarchy-pkg-present superwhisper-bin || omarchy-pkg-present hex-bin || omarchy-pkg-present omarchy-dictation"},
...
```

`data/default/themed/shell.toml.tpl` (93063398379c)

```diff
@@ -7,7 +7,7 @@
 background       = "{{ background }}"
 background-alpha = 1.0
 text             = "{{ foreground }}"
-# Modules calling attention to themselves (recording, voxtype, alerts, updates)
+# Modules calling attention to themselves (recording, dictation, alerts, updates)
 active           = "{{ red }}"
 # An edge around a solid bar, and lines over its background. Both are off
 # unless set, and are written as under [controls] and [popups].
```

`qml/services/ThemeLayout.js` (93063398379c)

```diff
@@ -31,6 +31,42 @@
   return shown
 }
 
+// A dock the theme puts in the bar takes its middle. The user's widgets there are
+// shown on the right, the very center, such as the clock, last, and go back to
+// the middle before a change is saved.
+var ASIDE = ["centerBegin", "centerEnd", "right", "center"]
+
+function dockInBar(theme, edits) {
+  return Object.assign({}, theme.dock, plain(edits).dock).position === "bar" && !plain(theme.bar).layout
+}
+
+function setAside(layout) {
+  var right = ASIDE.reduce(function(all, section) { return all.concat(layout[section] || []) }, [])
+  return Object.assign({}, layout, { centerBegin: [], center: [], centerEnd: [], right: right })
+}
+
+// Cuts the right back into sections in the order shown, so that as few widgets as
+// can be leave the one they were in: a widget moved between others joins theirs.
+function putBack(layout, own) {
+  var back = Object.assign({}, layout, { right: [] })
+  var right = layout.right || []
+  var id = function(widget) { return widget && (widget.id || widget) }
+  var cuts = ASIDE.map(function() { return { moved: 0, sections: [] } })
+  right.forEach(function(widget) {
+    var best = null
+    var homes = ASIDE.filter(function(section) { return (own[section] || []).some(function(mine) { return id(mine) === id(widget) }) })
+    if (!homes.length) homes = ["right"]
+    cuts = ASIDE.map(function(section, i) {
+      if (!best || cuts[i].moved < best.moved) best = cuts[i]
+      return { moved: best.moved + (homes.indexOf(section) < 0 ? 1 : 0), sections: best.sections.concat(section) }
+    })
+  })
+  var cut = cuts.reduce(function(best, cut) { return cut.moved < best.moved ? cut : best })
+  right.forEach(function(widget, i) { back[cut.sections[i]] = (back[cut.sections[i]] || []).concat([widget]) })
+  ASIDE.forEach(function(section) { if (!own[section] && back[section] && !back[section].length) delete back[section] })
+  return back
+}
+
...
```

`qml/Host.qml` (93063398379c)

```diff
@@ -111,6 +111,7 @@
   property bool pluginReloadPending: false
   property bool localPluginNeedsReload: false
   property bool sessionLocked: false
+  onSessionLockedChanged: if (!sessionLocked) ClockSync.resync()
   property string _sessionLockPublisherId: ""
 
   Timer {
```


</details>

### Warnings

- Derive on upstream head failed: default/hypr/looknfeel.lua: unrecognised Lua

<details>
<summary>5 overlaps settled by the bot</summary>

**upstream only added lines beside the ones Ryoku changed; both are in**

- qml/plugins/dock/DockWindow.qml:205

**upstream edited only lines that are gone from the port; Ryoku&#x27;s text stays**

- qml/plugins/dock/DockWindow.qml:214

**both sides changed different words**

- qml/plugins/services/battery/Service.qml:35

**the qmldir has upstream&#x27;s new lines**

- qml/nomarchy/Commons/qmldir
- qml/nomarchy/Ui/qmldir


</details>

<details>
<summary>7 new files</summary>

- qml/nomarchy/Commons/ClockSync.qml
- qml/nomarchy/Ui/KeyCap.qml
- qml/nomarchy/Ui/KeyCaps.qml
- qml/plugins/visible-hotkeys/manifest.json
- data/themes/bound/preview.png
- data/themes/giants/colors.toml
- data/themes/giants/preview.png

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- default/hypr/bindings/dictation.lua: 1 added or changed, 0 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 65 upstream commits</summary>

- [cce27cc97007](https://github.com/basecamp/omarchy/commit/cce27cc970072d4ce3c7fadcbd8b51e1b1cc5964) — Omarchybot: Update translations (#25908)
- [1d2e5248b2bf](https://github.com/basecamp/omarchy/commit/1d2e5248b2bf5d21181cdead98e6f73efde58594) — David Heinemeier Hansson: Let dictation get the names in the focused window right (#25827)
- [82ab691fd7cf](https://github.com/basecamp/omarchy/commit/82ab691fd7cf7d4f282251b414093d6382c3b208) — Omarchybot: Update translations (#25944)
- [4164b6d5882e](https://github.com/basecamp/omarchy/commit/4164b6d5882efba7a34fc094cac3f72ec048e1b4) — David Heinemeier Hansson: Install Superwhisper the first time it&#x27;s used (#25938)
- [977900972f90](https://github.com/basecamp/omarchy/commit/977900972f9012f07defde2331da6a39b492aa9d) — Omarchybot: Update translations (#25945)
- [7179d79cde07](https://github.com/basecamp/omarchy/commit/7179d79cde0703f586bbb883932c4b5f267f9a37) — David Heinemeier Hansson: Add Bound as a default theme (#25940)
- [6b2641d917b6](https://github.com/basecamp/omarchy/commit/6b2641d917b68ac0c6de3092c03851b94d27dfa4) — Omarchybot: Update translations (#25947)
- [2de947f82f97](https://github.com/basecamp/omarchy/commit/2de947f82f97b83ac4ff55edd090ccfdfb886034) — David Heinemeier Hansson: Put Bound&#x27;s bar at the bottom (#25946)
- [d054cb8f9dec](https://github.com/basecamp/omarchy/commit/d054cb8f9dec488eddff71b655afc709a7bac4b8) — Emir Beganović: Stop boot switch and revert on invalid cmdline backup (#25917)
- [3cc0f043e1fd](https://github.com/basecamp/omarchy/commit/3cc0f043e1fd0ef59e880fae7b4487ea3df1fddb) — David Heinemeier Hansson: Run cryptsetup status under LC_ALL=C in luks_workqueue.py (#25941)
- [7317beb18413](https://github.com/basecamp/omarchy/commit/7317beb18413a3a3a668f1743685c1e871a4d7d2) — ThePrimeagen: Ignore empty or blank Voice confirmation payloads (#25942)
- [f9b39636956e](https://github.com/basecamp/omarchy/commit/f9b39636956e20291ab9c6a4cead118c9056b782) — Emir Beganović: Keep unverified LUKS keyslots during TPM2 enroll and rotate (#25918)
- [3725310305a5](https://github.com/basecamp/omarchy/commit/3725310305a5663fbbbcfc47bfd5eae9cc68de23) — David Heinemeier Hansson: Add the Giants theme (#25934)
- [a4d0bf90266b](https://github.com/basecamp/omarchy/commit/a4d0bf90266bec41162d5336ed03434a68a6e33d) — Omarchybot: Update translations (#25950)
- [f24a5ffeaec1](https://github.com/basecamp/omarchy/commit/f24a5ffeaec1083e9cb10aaa689ce425b33c6a9f) — Emir Beganović: Keep Secure Boot previous kernel modules bootable across upgrades (#25921)
- [2da635d4b025](https://github.com/basecamp/omarchy/commit/2da635d4b025cf71a5752dd7231eb527595beb52) — David Heinemeier Hansson: Let a theme put the dock in the bar, and do so in Bound (#25949)
- [a3d7bb05cda1](https://github.com/basecamp/omarchy/commit/a3d7bb05cda1f837904f19340841e32f82e8050b) — David Heinemeier Hansson: Fix Go boot sync, switch, TPM2, and hook edge cases (#25939)
- [50148d638f7c](https://github.com/basecamp/omarchy/commit/50148d638f7c0296b5dd5787bdaa2b7b6592c420) — David Heinemeier Hansson: Call Omi&#x27;s looks Appearance &gt; Omi (#25821)
- [b98646fedd53](https://github.com/basecamp/omarchy/commit/b98646fedd5307f4cdc42326f7bc269df3f97363) — Omarchybot: Update translations (#25951)
- [1a3a72474d9f](https://github.com/basecamp/omarchy/commit/1a3a72474d9f375ccd178eacf877703e526ec68e) — David Heinemeier Hansson: Show off the wallpaper in the Giants preview (#25953)
- [46d52fabb064](https://github.com/basecamp/omarchy/commit/46d52fabb064939c38bf833352c371c31f946d42) — Zane Ramsey: Stop ARM package selection when the x86-only list cannot be read (#25412)
- [d5c99510250f](https://github.com/basecamp/omarchy/commit/d5c99510250fee65f552ae574d21fa70b26b14b2) — Zane Ramsey: Preserve uki.conf when a Qualcomm device tree block is unfinished (#25422)
- [e5b9a55bafc5](https://github.com/basecamp/omarchy/commit/e5b9a55bafc537648a66a2ad9cb4ea132db1b2fd) — Zane Ramsey: Preserve browser flags when Snapdragon video setup cannot read them (#25449)
- [eac31c1b84b2](https://github.com/basecamp/omarchy/commit/eac31c1b84b2c0813c745f67ee9e9821c2fe80b9) — David Heinemeier Hansson: Verify systemd-boot images during omarchy update before offering reboot (#25943)
- [deba4518e324](https://github.com/basecamp/omarchy/commit/deba4518e324725549f5be53cb806601edc17d2d) — David Heinemeier Hansson: Load zram after restoring stashed previous-kernel modules (#25962)
- [e0d982ee8b61](https://github.com/basecamp/omarchy/commit/e0d982ee8b61cc8bfafe9e1d2fa59569540fd779) — David Heinemeier Hansson: Have every Omi voice say Omarchy as oh-mah-chee (#25964)
- [ae740ff854c4](https://github.com/basecamp/omarchy/commit/ae740ff854c4fc774b41644ca884433ca79ca0e9) — Phuc Nhu Nguyen: Keep Wi-Fi rows and the passphrase prompt in place while scans come in (#24571)
- [045aa1b5eb28](https://github.com/basecamp/omarchy/commit/045aa1b5eb28bf2b31ced8caa776730c8ae97c2c) — David Heinemeier Hansson: Add a welcome tour of the desktop with Omi (#25965)
- [ca52f2b46433](https://github.com/basecamp/omarchy/commit/ca52f2b4643337196279b219faa3cc170864103c) — David Heinemeier Hansson: List omarchy tour in the help (#25972)
- [33bad82dcbd5](https://github.com/basecamp/omarchy/commit/33bad82dcbd5bd748a56c61ddb014e4baa0e5abd) — Omarchybot: Update translations (#25973)
- [340db6b23ea4](https://github.com/basecamp/omarchy/commit/340db6b23ea46c6676f6b8dc34717b6eab6edc71) — David Heinemeier Hansson: Make Bound&#x27;s icons a set any theme can use (#25977)
- [191c2b526957](https://github.com/basecamp/omarchy/commit/191c2b5269575bca7fd6d33b5dcdd760d0ea85b2) — David Heinemeier Hansson: Include qcom-va-driver in Snapdragon default packages (#25980)
- [66c87aec3883](https://github.com/basecamp/omarchy/commit/66c87aec388377f797bdb1128fa18f7674d9632f) — David Heinemeier Hansson: Add visible hotkeys for screencasts (#25976)
- [763a33507388](https://github.com/basecamp/omarchy/commit/763a33507388b591ae28fbaaf1df9558c8cff9ae) — Omarchybot: Update translations (#25986)
- [d1d1735864c5](https://github.com/basecamp/omarchy/commit/d1d1735864c5306879298cfc4461e8ecde041c24) — Omarchybot: Update translations (#25987)
- [bc5dba38bc0b](https://github.com/basecamp/omarchy/commit/bc5dba38bc0b80b5c6b941e175f01d691d21968d) — Emir Beganović: Install packaged browsers directly from Omarchy repos (#23261)
- [546b07df7bef](https://github.com/basecamp/omarchy/commit/546b07df7bef77727d4bc9304d655d520f94e0fb) — Omarchybot: Update translations (#25991)
- [e95a03c9bd6c](https://github.com/basecamp/omarchy/commit/e95a03c9bd6ce960de55a81896b6c4135bd0aac7) — Omarchybot: Update translations (#26005)
- [b86d2df9df39](https://github.com/basecamp/omarchy/commit/b86d2df9df3971f312563c5c9c6552edde939dd4) — David Heinemeier Hansson: Acer Swift Spin 14 AI (SFSP14-Q51T): boot, webcam, audio, and sleep setup (#25966)
- [91d1f93b4595](https://github.com/basecamp/omarchy/commit/91d1f93b45956d9c722c04488adf615d6a09c77c) — David Heinemeier Hansson: Keep the voice test&#x27;s notifications off the desktop (#25985)
- [0f93b159b462](https://github.com/basecamp/omarchy/commit/0f93b159b4624c835269777e4c3726464ae4ba25) — David Heinemeier Hansson: Let people add their own spoken commands to Omi (#25983)
- [ccd22d368c31](https://github.com/basecamp/omarchy/commit/ccd22d368c31472ad45b08ae35388946a2177de4) — David Heinemeier Hansson: Let the Claude Code service reconnect after a crash or power loss (#25957)
- [02d2ac686cc3](https://github.com/basecamp/omarchy/commit/02d2ac686cc3cf9e4839b9d568d94086baaa7cad) — David Heinemeier Hansson: Enable Turbo permissions for the Antigravity remote-control service (#25793)
- [741639e8edb1](https://github.com/basecamp/omarchy/commit/741639e8edb17fea822c11ca565c3f821722d7a3) — David Heinemeier Hansson: Ramp up Neon Swarm and redraw the arena, ship and enemies (#24443)
- [e902707eaf16](https://github.com/basecamp/omarchy/commit/e902707eaf16e3a6ef689d43d923bebb3721cd6b) — David Heinemeier Hansson: Ignore wall-clock jumps in battery usage history (#24142)
- [9c30a0400c18](https://github.com/basecamp/omarchy/commit/9c30a0400c18e7dbcf2ff89afa816647917c50f3) — David Heinemeier Hansson: Start XWayland lazily on first X11 client (#23553)
- [1bffebb3ecc6](https://github.com/basecamp/omarchy/commit/1bffebb3ecc64b4ba6b5c4cf18a55ebf80bff12b) — David Heinemeier Hansson: Turn on WebRTC noise suppression for Omarchy Voice&#x27;s mic (#22886)
- [2767fadd160a](https://github.com/basecamp/omarchy/commit/2767fadd160a48c10aa74418690f4d26a3f5db3d) — David Heinemeier Hansson: Wake straight up from idle when passwordless login is on (#23511)
- [a863f07893af](https://github.com/basecamp/omarchy/commit/a863f07893af4d1fb37889ed4bbe08eabd0c4bd7) — Omarchybot: Update translations (#26018)
- [11f7e1daa2f4](https://github.com/basecamp/omarchy/commit/11f7e1daa2f48a66b61a839030b4cbdeb04804f7) — David Heinemeier Hansson: Keep Omi&#x27;s conversation in one saved Claude session (#26014)
- [d94589b59dd2](https://github.com/basecamp/omarchy/commit/d94589b59dd269ce02166cb666a85fe3302c3da7) — David Heinemeier Hansson: Dell XPS 13 9345: front camera relay and 4-speaker crossover tuning (#26015)
- [b94c08f243dc](https://github.com/basecamp/omarchy/commit/b94c08f243dc9364513d78be4e86b571c10d386c) — Omarchybot: Update translations (#26020)
- [dcd60db044bf](https://github.com/basecamp/omarchy/commit/dcd60db044bf9b67a01f044a3751afe0e3b5bedd) — David Heinemeier Hansson: Keep Codex and Gemini open between Omi&#x27;s questions (#26019)
- [3c2b491feca0](https://github.com/basecamp/omarchy/commit/3c2b491feca02bbb7112609b44f9326c01309abf) — David Heinemeier Hansson: Update supported Snapdragon models in manual (#26022)
- [300873161e13](https://github.com/basecamp/omarchy/commit/300873161e13791ae202c251f9228ad1a212b5dd) — Omarchybot: Update translations (#26023)
- [abc07cd206c8](https://github.com/basecamp/omarchy/commit/abc07cd206c873d04577cfed7f16fba32e8be1af) — Omarchybot: Update translations (#26025)
- [ed9dd1f7ed58](https://github.com/basecamp/omarchy/commit/ed9dd1f7ed58b499132ee4df4b642fe8e3da3445) — David Heinemeier Hansson: Keep what users lay over a stock theme.toml (#26021)
- [30888e05f70e](https://github.com/basecamp/omarchy/commit/30888e05f70eed66c561207bf613fbc6005c50f4) — Omarchybot: Update translations (#26027)
- [27e56f9f58af](https://github.com/basecamp/omarchy/commit/27e56f9f58af099fab542b051e166cf5d7f143c3) — David Heinemeier Hansson: Resync every WallClock on wake, timezone change, and unlock (#26026)
- [42b69bd17e69](https://github.com/basecamp/omarchy/commit/42b69bd17e6975c73c4c7c67c9dcb09ef0ba8e90) — David Heinemeier Hansson: Drop Voxtype, and leave it working for those who set it up their own way (#26032)
- [a5ff70448c7a](https://github.com/basecamp/omarchy/commit/a5ff70448c7a0481b89f8b3e0070ba987bcbdc1e) — Omarchybot: Update translations (#26035)
- [3348f6fd768d](https://github.com/basecamp/omarchy/commit/3348f6fd768d1930dce529fe48a5ec2a462ea6b3) — David Heinemeier Hansson: Add Lenovo IdeaPad Slim 5 15Q8Y11 hardware support (#26036)
- [867b61a7ec6e](https://github.com/basecamp/omarchy/commit/867b61a7ec6e7a011cf00cb73d5b0ffe18b71ccd) — Omarchybot: Update translations (#26071)
- [79f3a4a32cc6](https://github.com/basecamp/omarchy/commit/79f3a4a32cc65881325a022ef0558289ddd72fb1) — David Heinemeier Hansson: Add Snapdragon laptop compatibility and bring-up guide (#26070)
- [3ea055a040c9](https://github.com/basecamp/omarchy/commit/3ea055a040c9dc3ebec37f5dd8cba709b38cd486) — David Heinemeier Hansson: Automatically resolve Go via mise when building dev Go cores (#26076)

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
