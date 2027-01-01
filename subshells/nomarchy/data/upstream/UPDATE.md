## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [3ea055a040c9 → 088484af3d96](https://github.com/basecamp/omarchy/compare/3ea055a040c9dc3ebec37f5dd8cba709b38cd486...088484af3d9669b5d64d06a357d91425c838a0ed)

**2 things Ryoku does not ship, 12 decisions, 6 places to merge by hand in 4 files.** 138 port files touched, 0 overlaps settled by the bot.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] program `omarchy-user-add`, used by qml/plugins/panels/adduser/Panel.qml, qml/plugins/panels/people/Panel.qml
- [ ] program `omarchy-user-status`, used by qml/plugins/panels/people/Panel.qml

### What changes for people

- Update translations (#26244)
- Update translations (#26204)
- Harden multi-user login screen isolation, handoff, and UX (#26189)
- Update translations (#26203)
- Add full-screen Add User panel (#26187)
- Fall back to /usr/share/omarchy when dev-linked checkout is unreachable (#26188)
- Keep the Omi tour from crashing on special and named workspaces (#25982)
- Prefer the requested region when local Omi voices are equally ready (#25656)
- Use the same recognition language for Voice previews and final turns (#25077)
- Keep decimal precision in Voice arithmetic replies (#24918)
- Control media in Voice with the shell instead of playerctl (#23776)
- Update translations (#26201)
- Recognize systemd-networkd Ethernet in first-run and network bar panel (#26185)
- Open Grok Build&#x27;s agents window rather than Grok Bot for Grok (#26186)
- Update translations (#26193)
- ... and 54 more. The full list is in `data/upstream/report.json`.

### Decide

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `bin/omarchy`: upstream changed the source of Ryoku adapter bin/omarchy since 3ea055a040c9: 1 line added, 0 lines removed
- [ ] `bin/omarchy-bar-text-color`: upstream changed the source of Ryoku adapter bin/omarchy-bar-text-color since 9bc01e7ce6f1: 1 line added, 1 line removed
- [ ] `bin/omarchy-font-list`: upstream changed the source of Ryoku adapter bin/omarchy-font-list since 9bc01e7ce6f1: 2 lines added, 1 line removed
- [ ] `bin/omarchy-font-set`: upstream changed the source of Ryoku adapter bin/omarchy-font-set since 93063398379c: 8 lines added, 1 line removed
- [ ] `bin/omarchy-install-ai-cli`: upstream changed the source of Ryoku adapter bin/omarchy-install-ai-cli since 93063398379c: 5 lines added, 1 line removed
- [ ] `bin/omarchy-launch-browser`: upstream changed the source of Ryoku adapter bin/omarchy-launch-browser since 93063398379c: 1 line added, 1 line removed
- [ ] `bin/omarchy-reminder`: upstream changed the source of Ryoku adapter bin/omarchy-reminder since 93063398379c: 2 lines added, 1 line removed
- [ ] `bin/omarchy-system-sleep-lock`: upstream changed the source of Ryoku adapter bin/omarchy-system-sleep-lock since 93063398379c: 3 lines added, 2 lines removed
- [ ] `data/config/omarchy/shell.json`: upstream changed the source of Ryoku adapter data/config/omarchy/shell.json since 93063398379c: 3 lines added, 0 lines removed
- [ ] `data/default/omarchy/omarchy-menu.jsonc`: upstream changed the source of Ryoku adapter data/default/omarchy/omarchy-menu.jsonc since 3ea055a040c9: 7 lines added, 13 lines removed
- [ ] `qml/nomarchy/Commons/Color.qml`: upstream changed the source of Ryoku adapter qml/nomarchy/Commons/Color.qml since 93063398379c: 4 lines added, 0 lines removed
- [ ] `qml/Host.qml`: upstream changed the source of Ryoku adapter qml/Host.qml since 3ea055a040c9: 1 line added, 1 line removed

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve nomarchy <file>`; it takes the paths of the decisions too.

- [ ] `qml/plugins/agents/README.md`: line 6
- [ ] `qml/plugins/bar/widgets/KeyboardLayout.qml`: line 35, 51
- [ ] `qml/plugins/menu/Menu.qml`: line 402
- [ ] `qml/plugins/panels/network/Panel.qml`: line 78, 560

<details>
<summary>What upstream changed at each place</summary>

`qml/plugins/agents/README.md`

Line 6:

```diff
   `omarchy agent desktop` (Claude, ChatGPT for Codex,
-  Antigravity, Grok Bot, Cursor, Hermes, OpenCode), passing Make prompts via
+  Antigravity, Grok Build's agents window for Grok, Cursor, Grok Bot, Hermes, OpenCode), passing Make prompts via
   deep link (`claude://code/new`, `codex://threads/new`, `antigravity://open`,
```

`qml/plugins/bar/widgets/KeyboardLayout.qml`

Line 35:

```diff
+  readonly property bool pollingPaused: !root.bar || root.bar.sessionLocked || root.bar.barHidden
+  property bool refreshDeferred: false
+
   // A query already in flight was started before this event, so it may read the
   function refresh() {
+    if (pollingPaused) {
+      refreshDeferred = true
+      return
+    }
+    refreshDeferred = false
     if (queryProc.running) {
     queryProc.running = true
+  }
+
+  onPollingPausedChanged: {
+    if (pollingPaused) {
+      if (refreshTimer.running) {
+        refreshTimer.stop()
+        refreshDeferred = true
+      }
+      return
+    }
+    if (refreshDeferred || !keyboardName || keyboardUnresolved || !InputDevices.healthy) {
+      refresh()
+    }
   }
       stallTimer.stop()
-      if (root.refreshPending) root.refresh()
+      if (root.refreshPending) {
+        root.refreshPending = false
+        root.refresh()
+      }
     }
```

Line 51:

```diff
       queryProc.running = false
-      refreshTimer.restart()
+      if (root.pollingPaused) root.refreshDeferred = true
+      else refreshTimer.restart()
     }
     interval: 10000
-    running: !root.keyboardName || root.keyboardUnresolved || !InputDevices.healthy
+    running: !root.pollingPaused && (!root.keyboardName || root.keyboardUnresolved || !InputDevices.healthy)
     repeat: true
```

`qml/plugins/menu/Menu.qml`

Line 402:

```diff
       actionFor: function(value) { return "omarchy-language " + Util.shellQuote(value) }
+    },
+    "users": {
+      script: "me=$(id -un); omarchy-user-list | while read -r u; do printf '%s\\t%s\\t%s\\n' \"$u\" \"$u\" \"$me\"; done",
+      icon: "\uf007",
+      volatile: true,
+      actionFor: function(value) { return "omarchy-user-manage " + Util.shellQuote(value) }
```

`qml/plugins/panels/network/Panel.qml`

Line 78:

```diff
-  readonly property bool needsWifiHardwareCheck: kind === "disconnected" && !wifiDevice
+  readonly property bool needsWifiHardwareCheck: networkManagerAvailable && kind === "disconnected" && !wifiDevice
```

Line 560:

```diff
     if (wifiDevice && wifiDevice.connected) return "wifi"
+    // Cloud VMs and other systemd-networkd hosts run without NetworkManager,
+    // so fall back to the active wired route reported by omarchy-network-status.
+    if (!networkManagerAvailable && info.type === "ethernet" && info.iface) return "ethernet"
     return "disconnected"
```


</details>


<details>
<summary>What upstream changed behind each adapter</summary>

`bin/omarchy` (3ea055a040c9)

```diff
@@ -106,6 +106,7 @@
 GROUP_DESCRIPTIONS[tour]="Tour of the basics with Omi"
 GROUP_DESCRIPTIONS[tui]="Terminal UI launchers"
 GROUP_DESCRIPTIONS[update]="Omarchy and system updates"
+GROUP_DESCRIPTIONS[user]="People who use this computer"
 GROUP_DESCRIPTIONS[version]="Version and channel information"
 GROUP_DESCRIPTIONS[vm]="Virtual Omarchy VMs via Omamox"
 GROUP_DESCRIPTIONS[voice]="Talk to Omarchy and hear it talk back"
```

`bin/omarchy-bar-text-color` (9bc01e7ce6f1)

```diff
@@ -133,7 +133,7 @@
 # below then fails into the fallback colour. Let JPEG decode at about canvas size
 # and box-scale to the canvas, so a 6K or 8K photo fits the limit without a
 # second full-size resize buffer. Do not let an oversized image spill its pixel
-# cache into a memory map or /tmp (a tmpfs on Omarchy); fall back to the
+# cache into a memory map or /tmp; fall back to the
 # configured text color when the bounded sample cannot finish cheaply.
 #
 # Point-sample a prime grid coprime to the strip dimensions rather than averaging
```

`bin/omarchy-font-list` (9bc01e7ce6f1)

```diff
@@ -1,6 +1,6 @@
 #!/bin/bash
 
-# omarchy:summary=List available monospace fonts
+# omarchy:summary=List monospace fonts, installed or ready to download
 # omarchy:examples=omarchy font list | omarchy font set "CaskaydiaMono Nerd Font"
 
 # Dual-width fonts (spacing 90) are monospace too: their Latin glyphs are one
@@ -8,4 +8,5 @@
 {
   fc-list :spacing=100 -f "%{family[0]}\n"
   fc-list :spacing=90 -f "%{family[0]}\n"
+  cut -f1 "$OMARCHY_PATH/default/omarchy/fonts.tsv"
 } | grep -v -i -E 'emoji|signwriting|omarchy' | sort -u
```

`bin/omarchy-font-set` (93063398379c)

```diff
@@ -1,6 +1,6 @@
 #!/bin/bash
 
-# omarchy:summary=Set the system monospace font
+# omarchy:summary=Set the system monospace font, downloading it first if needed
 # omarchy:args=<font-name>
 # omarchy:complete=omarchy-font-list
 # omarchy:examples=omarchy font list | omarchy font set "CaskaydiaMono Nerd Font"
@@ -27,6 +27,13 @@
 [[ ${OMARCHY_FONT_HEADLESS:-} == "1" ]] && headless=true
 
 if ! fc-list | grep -Fqi -- "$font_name"; then
+  package=$(awk -F'\t' -v font="$font_name" '$1 == font { print $2 }' "$OMARCHY_PATH/default/omarchy/fonts.tsv")
+
+  # The install comes back here once the font is in place.
+  if ! $headless && [[ -n $package ]] && omarchy-pkg-missing "$package"; then
+    exec omarchy-install-font "$font_name" "$package" "$font_name"
+  fi
+
   echo "Font '$font_name' not found."
   exit 1
 fi
```

`bin/omarchy-install-ai-cli` (93063398379c)

```diff
@@ -63,7 +63,11 @@
 # agent the user's own mise config asks for. An account dispatcher isn't the CLI
 # itself, this home's or not.
 installed() {
-  type -aP "$agent" | grep -vFm1 /omarchy/agent-accounts/bin/
+  local skip=/omarchy/agent-accounts/bin/
+  # A mise shim with no active version behind it can't run, such as one for an
+  # agent installed with npm under a Node version since replaced.
+  mise which "$agent" &>/dev/null || skip+=$'\n/mise/shims/'
+  type -aP "$agent" | grep -vFm1 "$skip"
 }
 
 if location=$(installed); then
```

`bin/omarchy-launch-browser` (93063398379c)

```diff
@@ -70,7 +70,7 @@
 done
 
 if ! omarchy-cmd-browser-handoff "$browser_exec" "${launch_args[@]}"; then
-  systemd-run --user --quiet --collect --unit="omarchy-browser-$(date +%s%N)" \
+  systemd-run --user --quiet --collect --expand-environment=no --unit="omarchy-browser-$(date +%s%N)" \
     --property=StandardOutput=null --property=StandardError=null \
     omarchy-launch-app -- "$browser_exec" "${launch_args[@]}"
 fi
```

`bin/omarchy-reminder` (93063398379c)

```diff
@@ -194,7 +194,8 @@
   confirmation_title=$(omarchy-i18n --count "$minutes" reminder.customInMinutes "$custom_message" "$minutes")
 fi
 
-systemd-run --user --quiet --collect --on-active="${minutes}m" --unit="$unit" \
+# systemd-run would take a $ in the message for a variable and drop the text.
+systemd-run --user --quiet --collect --expand-environment=no --on-active="${minutes}m" --unit="$unit" \
   bash -c 'omarchy-notification-send -g 󰢌 "$(omarchy-i18n reminder.title)" "$1"; rm -f "$2"; omarchy-shell -q omarchy.indicators refresh >/dev/null 2>&1 || true' bash "$message" "$message_file"
 
 refresh_indicator
```

`bin/omarchy-system-sleep-lock` (93063398379c)

```diff
@@ -150,8 +150,9 @@
 
 # When passwordless login is active, waking from sleep should also stay
 # passwordless: skip locking, still reconcile clamshell state, and release the
-# sleep inhibitor immediately.
-if omarchy-security-passwordless-login --active; then
+# sleep inhibitor immediately. With several people (/etc/omarchy/people) it
+# locks all the same, or anyone waking it would get this desktop.
+if [[ ! -e /etc/omarchy/people ]] && omarchy-security-passwordless-login --active; then
   sync_clamshell
   exit 0
 fi
```

`data/config/omarchy/shell.json` (93063398379c)

```diff
@@ -70,6 +70,9 @@
         },
         {
           "id": "omarchy.power"
+        },
+        {
+          "id": "omarchy.people"
         }
       ]
     }
```

`data/default/omarchy/omarchy-menu.jsonc` (3ea055a040c9)

```diff
@@ -77,14 +77,6 @@
   "appearance.background.intros.on": {"icon":"󰐊","label":"On","localSearch":true,"checked":"omarchy-theme-bg-intro status","action":"omarchy-theme-bg-intro enable"},
   "appearance.background.intros.off": {"icon":"󰏤","label":"Off","localSearch":true,"checked":"! omarchy-theme-bg-intro status","action":"omarchy-theme-bg-intro disable"},
   "appearance.font": {"icon":"","label":"Font","searchTerms":["change"],"provider":"fonts"},
-  "appearance.font.install": {"icon":"󰉉","label":"Install","title":"Install Font","belowList":true},
-  "appearance.font.install.cascadia": {"icon":"","label":"Cascadia Mono","action":"omarchy-install-font 'Cascadia Mono' ttf-cascadia-mono-nerd 'CaskaydiaMono Nerd Font'"},
-  "appearance.font.install.meslo": {"icon":"","label":"Meslo LG Mono","action":"omarchy-install-font 'Meslo LG Mono' ttf-meslo-nerd 'MesloLGL Nerd Font'"},
-  "appearance.font.install.fira": {"icon":"","label":"Fira Code","action":"omarchy-install-font 'Fira Code' ttf-firacode-nerd 'FiraCode Nerd Font'"},
-  "appearance.font.install.victor": {"icon":"","label":"Victor Code","action":"omarchy-install-font 'Victor Code' ttf-victor-mono-nerd 'VictorMono Nerd Font'"},
-  "appearance.font.install.bitstream": {"icon":"","label":"Bitstream Vera Mono","action":"omarchy-install-font 'Bitstream Vera Code' ttf-bitstream-vera-mono-nerd 'BitstromWera Nerd Font'"},
-  "appearance.font.install.iosevka": {"icon":"","label":"Iosevka","action":"omarchy-install-font Iosevka ttf-iosevka-nerd 'Iosevka Nerd Font Mono'"},
-  "appearance.font.install.maple": {"icon":"","label":"Maple Mono CN","disabled":"omarchy-pkg-present maplemono-nf-cn-basic || omarchy-pkg-present maplemono-nf-cn","action":"omarchy-install-font 'Ma
   "appearance.cursors": {"icon":"󰍽","label":"Cursors","searchTerms":["mouse","pointer"]},
   "appearance.cursors.choose": {"icon":"󰍽","label":"Choose","searchTerms":["change"],"action":"cursor=$(omarchy-cursors switcher); [[ -n $cursor ]] && omarchy-cursors set \"$cursor\""},
   "appearance.cursors.install": {"icon":"󰉉","label":"Install","action":"omarchy-launch-floating-terminal-with-presentation omarchy-cursors install"},
@@ -171,6 +163,8 @@
   "appearance.voice-effect.bars": {"icon":"󰍬","label":"Bars","localSearch":true,"checked":"[[ \"$(omarchy-voice effect --current)\" == \"bars\" ]]","action":"omarchy-voice effect bars"},
   "appearance.voice-effect.blocks": {"icon":"󰍬","label":"Blocks","localSearch":true,"checked":"[[ \"$(omarchy-voice effect --current)\" == \"blocks\" ]]","action":"omarchy-voice effect blocks"},
   "appearance.voice-effect.orb": {"icon":"󰍬","label":"Orb","localSearch":true,"checked":"[[ \"$(omarchy-voice effect --current)\" == \"orb\" ]]","action":"omarchy-voice effect orb"},
+  "appearance.voice-effect.clippy": {"icon":"󰍬","label":"Clippy","localSearch":true,"checked":"[[ \"$(omarchy-voice effect --current)\" == \"clippy\" ]]","action":"omarchy-voice effect clippy"},
+  "appearance.voice-effect.omi": {"icon":"󰍬","label":"Omi","localSearch":true,"checked":"[[ \"$(omarchy-voice effect --current)\" == \"omi\" ]]","action":"omarchy-voice effect omi"},
   "appearance.branding": {"icon":"","iconFont":"omarchy","label":"Branding"},
   "appearance.branding.screensaver": {"icon":"󱄄","label":"Screensaver"},
   "appearance.branding.about": {"icon":"","label":"About"},
@@ -276,7 +270,6 @@
   "setup.dictation": {"icon":"","label":"Dictation"},
   "setup.dictation.words": {"icon":"","label":"Words","searchTerms":["vocabulary","names","spelling"],"when":"[[ \"$(omarchy-default-dictation)\" == \"dictate\" ]]","action":"omarchy-dictation-words
   "setup.dictation.engine": {"icon":"","label":"Engine","title":"Dictation Engine"},
-  "setup.dictation.engine.hex": {"icon":"","label":"Hex","checked":"[[ \"$(omarchy-default-dictation)\" == \"hex\" ]]","action":"omarchy-default-dictation hex"},
   "setup.dictation.engine.dictate": {"icon":"","label":"Omarchy","checked":"[[ \"$(omarchy-default-dictation)\" == \"dictate\" ]]","action":"omarchy-default-dictation dictate"},
   "setup.dictation.engine.superwhisper": {"icon":"","label":"Superwhisper","checked":"[[ \"$(omarchy-default-dictation)\" == \"superwhisper\" ]]","action":"omarchy-default-dictation superwhisper"},
   "setup.dictation.live": {"icon":"","label":"Live","searchTerms":["type","speak"],"when":"[[ \"$(omarchy-default-dictation)\" == \"dictate\" ]]","checked":"omarchy-toggle-enabled dictation-live","a
@@ -286,6 +279,8 @@
   "setup.plugin.add": {"icon":"󰖟","label":"Add","action":"omarchy-launch-floating-terminal-with-presentation 'omarchy-plugin-add'"},
   "setup.plugin.clone": {"icon":"󰆏","label":"Clone","action":"omarchy-menu-plugin clone"},
   "setup.plugin.remove": {"icon":"󰭌","label":"Remove","when":"compgen -G \"$HOME/.config/omarchy/plugins/*/manifest.json\"","action":"omarchy-menu-plugin remove"},
+  "setup.users": {"icon":"","label":"Users","searchTerms":["accounts","people","family"],"when":"[[ \" $(id -nG) \" == *' wheel '* ]]","provider":"users"},
+  "setup.users.add": {"icon":"","label":"Add","when":"[[ \" $(id -nG) \" == *' wheel '* ]]","action":"omarchy-user-add"},
   "setup.security": {"icon":"","label":"Security"},
   "setup.git": {"icon":"","label":"Git","action":"omarchy-launch-floating-terminal-with-presentation omarchy-setup-git"},
...
```

`qml/nomarchy/Commons/Color.qml` (93063398379c)

```diff
@@ -37,6 +37,8 @@
   property color muted: _paletteDefaults.muted
   property color cyan: _paletteDefaults.accent
   property color magenta: _paletteDefaults.accent
+  // The theme's red, green, yellow, blue, magenta and cyan, without the ones it leaves out.
+  property var hues: []
 
   // Flat dictionary of "section.key" -> raw string from shell.toml.
   // Reassigning this whole property is what makes surface bindings below
@@ -217,6 +219,8 @@
     muted = named.muted || named.color8 || foreground
     cyan = named.cyan || named.color6 || accent
     magenta = named.magenta || named.color5 || accent
+    hues = ["red", "green", "yellow", "blue", "magenta", "cyan"]
+      .map((name, index) => named[name] || named["color" + (index + 1)]).filter(value => value)
   }
 
   // Last theme-supplied and user-supplied shell.toml dicts, kept separate so
```

`qml/Host.qml` (3ea055a040c9)

```diff
@@ -806,7 +806,7 @@
       }
     })
     if (!api) return null
-    if (barCapabilities)
+    if (barCapabilities || shell.manifestHasKind(manifest, "service"))
       api.sessionLocked = Qt.binding(function() { return shell.sessionLocked })
 
     var next = ({})
```


</details>

### Warnings

- Derive on upstream head failed: default/hypr/looknfeel.lua: unrecognised Lua

<details>
<summary>6 new files</summary>

- qml/plugins/panels/adduser/AddUserModel.js
- qml/plugins/panels/adduser/Panel.qml
- qml/plugins/panels/adduser/Vault.qml
- qml/plugins/panels/adduser/manifest.json
- qml/plugins/panels/people/Panel.qml
- qml/plugins/panels/people/manifest.json

</details>

### Pictures, sounds, fonts and themes

The maker has 1430 of them and 113 are here.

New since the last update and not here. Take each one along if its licence allows it:

- manual/images/install-config.webp: no place in the port yet
- themes/omarchy-95/theme.toml: Part of the window layout Bound and Ristretto bring (title bars, bottom bar, desktop widgets, their own fonts and cursors). It is not in Ryoku&#x27;s port yet; only a theme&#x27;s colours, window borders and pictures come over.

<details>
<summary>Files with changed shortcut definitions</summary>

- default/hypr/bindings/utilities.lua: 67 added or changed, 0 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review. Once merged, unstable users get this version; stable users when `stable.json` names it.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 70 upstream commits</summary>

- [a23bc0e47a53](https://github.com/basecamp/omarchy/commit/a23bc0e47a530e6d511cb1395da7d74c6edc51e9) — Zhongyue Lin: Document 2011 13-inch MacBook Pro (A1278) in Mac support table
- [c2260c3ddd37](https://github.com/basecamp/omarchy/commit/c2260c3ddd377a6a0566a7c8f0cd27c64b03207e) — David Heinemeier Hansson: Install Muse web app without opening a terminal (#26083)
- [5c321fe1a0a9](https://github.com/basecamp/omarchy/commit/5c321fe1a0a931194e80bbe36603adfba7303093) — David Heinemeier Hansson: Keep /tmp on disk instead of in memory (#24521)
- [e8e0d2dc7e97](https://github.com/basecamp/omarchy/commit/e8e0d2dc7e97891cda859ba26b78a997b9540b13) — David Heinemeier Hansson: Open the theme browser with an empty search and close it after an install (#26098)
- [9e57289cee89](https://github.com/basecamp/omarchy/commit/9e57289cee89ee7f92e47328183b7618981f6ff0) — David Heinemeier Hansson: Mix downloadable fonts into the main font list (#26097)
- [8b3e21fbdf68](https://github.com/basecamp/omarchy/commit/8b3e21fbdf68fca28f75512d18d93f09e4960230) — Omarchybot: Update translations (#26101)
- [9425e04bdbbc](https://github.com/basecamp/omarchy/commit/9425e04bdbbcf6c4e0f78f5125ff5548a1309a45) — David Heinemeier Hansson: Stop offering Hex for dictation (#26063)
- [c5c0bf592927](https://github.com/basecamp/omarchy/commit/c5c0bf592927991f975a1651de3c78d9ce41ae75) — Omarchybot: Update translations (#26105)
- [994ddf7c8ccf](https://github.com/basecamp/omarchy/commit/994ddf7c8ccfbb893b6a1d1acc24979242b4b0ab) — David Heinemeier Hansson: Have Omi greet you when you say nothing (#26099)
- [93643a3d39a9](https://github.com/basecamp/omarchy/commit/93643a3d39a9c65ccc525402ff4a320133d3d76b) — Omarchybot: Update translations (#26109)
- [7cc07c0209ad](https://github.com/basecamp/omarchy/commit/7cc07c0209ada9b0cabef23ad8910e3f80521bde) — David Heinemeier Hansson: Open the tour&#x27;s apps as Omi names them (#26100)
- [74e6efe03ded](https://github.com/basecamp/omarchy/commit/74e6efe03ded960a986c792f31ee77b69ab01ad9) — David Heinemeier Hansson: Add a Clippy effect for Omi, and use it in Omarchy 95 (#26103)
- [f0a9106f1bdf](https://github.com/basecamp/omarchy/commit/f0a9106f1bdfbe52f9ae150adb26a41dd5a28df6) — Omarchybot: Update translations (#26110)
- [fed44368af3e](https://github.com/basecamp/omarchy/commit/fed44368af3e6dc4c3dbb010aedf6d13a10361aa) — Omarchybot: Update translations (#26111)
- [3be3a61d7c8a](https://github.com/basecamp/omarchy/commit/3be3a61d7c8a4cf581d4d7d8fdee86f71c4933ba) — z8: Keep VM commands running when their monitor disconnects (#25759)
- [a218f044b051](https://github.com/basecamp/omarchy/commit/a218f044b051a20b7022c5d33371ee0fc7d67f1d) — David Heinemeier Hansson: Give Omi a command model that comes with Omarchy (#26102)
- [5416d775eb51](https://github.com/basecamp/omarchy/commit/5416d775eb5189c1ab6182e987cf9296035e034a) — Omarchybot: Update translations (#26114)
- [b59c597d95f8](https://github.com/basecamp/omarchy/commit/b59c597d95f8bf060618ef7c5518aac128395e96) — David Heinemeier Hansson: Give existing machines Omi&#x27;s command model (#26112)
- [b78e9704bfb5](https://github.com/basecamp/omarchy/commit/b78e9704bfb5fbf9ba3d1e02e1aaf249cb0a212d) — David Heinemeier Hansson: Add an Omi effect that puts a face on the Omarchy logo (#26113)
- [6f062cf0755a](https://github.com/basecamp/omarchy/commit/6f062cf0755a084afe8c2bfe597e7f560207b2ce) — Omarchybot: Update translations (#26118)
- [021345e3c0a8](https://github.com/basecamp/omarchy/commit/021345e3c0a838a54405ce6a12239236a1d4d9ff) — Sedmio: Pause system-update, notification clock, keyboard layout, and VM polling while locked (#26038)
- [e7b3252e505c](https://github.com/basecamp/omarchy/commit/e7b3252e505c4eaf1d29081de67393843bad2721) — David Heinemeier Hansson: Pick a full theme in Theme Studio with a switch instead of a checkbox (#26119)
- [1dba76eeedfa](https://github.com/basecamp/omarchy/commit/1dba76eeedfa642565b3cbcd1a66459601796df3) — David Heinemeier Hansson: Open Omi&#x27;s conversation in a terminal with a double-click (#26129)
- [e7f703ca4d8b](https://github.com/basecamp/omarchy/commit/e7f703ca4d8ba83cec14e3a4107975647f522092) — David Heinemeier Hansson: Keep Theme Studio&#x27;s preview in view while you change the theme (#26130)
- [c33254e497f2](https://github.com/basecamp/omarchy/commit/c33254e497f2b088f3aa04c703881e6311235136) — grantfriday: Keep a session program&#x27;s STOPPING=1 from ending the session (#23492)
- [edc2f6fb6872](https://github.com/basecamp/omarchy/commit/edc2f6fb6872a4c698270ea4b6c271bd609b918e) — David Heinemeier Hansson: Let the tour run with a window on a hidden workspace (#26134)
- [653ecc6c8631](https://github.com/basecamp/omarchy/commit/653ecc6c8631f418f19319177c40bd0998f5b738) — David Heinemeier Hansson: Measure the alias dispatch test in processor time (#26122)
- [c713b3509a99](https://github.com/basecamp/omarchy/commit/c713b3509a99435f2c7660c12a798c5f26c40dee) — Omarchybot: Update translations (#26136)
- [05d494f764fb](https://github.com/basecamp/omarchy/commit/05d494f764fb564ce453b76a620f837c852ed929) — Omarchybot: Update translations (#26138)
- [aa3be0302ddd](https://github.com/basecamp/omarchy/commit/aa3be0302ddd65a44ded6f51877370b555e0aae7) — David Heinemeier Hansson: Share a computer, with your password saying who you are (#24764)
- [3bffed87f5cc](https://github.com/basecamp/omarchy/commit/3bffed87f5cca1204ec7edf08c4d7e9c82163e70) — Omarchybot: Update translations (#26151)
- [ceabec84eafe](https://github.com/basecamp/omarchy/commit/ceabec84eafeb3dd6d1424b98ddbdc5000ab0cfc) — David Heinemeier Hansson: Order the first-login notifications by importance (#26152)
- [d7b08224bad3](https://github.com/basecamp/omarchy/commit/d7b08224bad389297951b320ba7b6b2560b343d1) — Alessio Attilio: Avoid clipboard sensitive test pipe race (#23570)
- [b7817c76681d](https://github.com/basecamp/omarchy/commit/b7817c76681dfe8440e03dec3d703d1b88aae926) — David Heinemeier Hansson: Bind Copilot key to Omi instead of Omarchy menu (#26081)
- [675a50d92064](https://github.com/basecamp/omarchy/commit/675a50d92064b0d43fa33229a2036b8c9b6f53a2) — Omarchybot: Update translations (#26158)
- [117c15e8abf8](https://github.com/basecamp/omarchy/commit/117c15e8abf8ff0cc14af9081588a9c27c5c60f9) — Omarchybot: Update translations (#26159)
- [592d4952c096](https://github.com/basecamp/omarchy/commit/592d4952c09693532127b7b1e059f4748a4374ef) — David Heinemeier Hansson: Don&#x27;t offer or start Omi with less than 4GB of memory (#26157)
- [c1e238c9945f](https://github.com/basecamp/omarchy/commit/c1e238c9945fae84b78787d2130b9667684fbc85) — Omarchybot: Update translations (#26179)
- [381bccffd27f](https://github.com/basecamp/omarchy/commit/381bccffd27ffa099110e7ef86c0b56b2042d188) — David Heinemeier Hansson: Keep other tests&#x27; Hyprland events out of the polling test (#26173)
- [76fc4196f8dd](https://github.com/basecamp/omarchy/commit/76fc4196f8ddcb5f5a00d7dbfd9f975a2d9eb1b6) — David Heinemeier Hansson: Run Omi as an app, outside the desktop&#x27;s protected memory (#26176)
- [fe6f1a83638d](https://github.com/basecamp/omarchy/commit/fe6f1a83638ddc954657da6111ba2f40763d1bf8) — Taha: Polish the Omi voice effect and its animation (#26155)
- [56eeccf8c138](https://github.com/basecamp/omarchy/commit/56eeccf8c138222c91bb659a1f102d16ad5d6788) — David Heinemeier Hansson: Sign back in to a lone expired agent account instead of naming another (#26177)
- [2e426fcc3e10](https://github.com/basecamp/omarchy/commit/2e426fcc3e10c3f90ad9396390b257f5f9f7d235) — David Heinemeier Hansson: Don&#x27;t count a dead mise shim as an installed agent CLI (#26184)
- [afb2f75f447d](https://github.com/basecamp/omarchy/commit/afb2f75f447d09c7bf945a39fdee55f97cb5dd2f) — David Heinemeier Hansson: Manual updates after the rewrite (#21839)
- [cba39d5dc141](https://github.com/basecamp/omarchy/commit/cba39d5dc14156157235c8f5ae64f4c566aff2c1) — TechLuddite: Keep Omi&#x27;s speech worker on fast physical cores (#25664)
- [ad243436e944](https://github.com/basecamp/omarchy/commit/ad243436e944c062dc2ea7379179b10e7891c919) — Tommy Martin: Keep Omi&#x27;s glow in the theme&#x27;s own colors (#26059)
- [50e8d4fe7d36](https://github.com/basecamp/omarchy/commit/50e8d4fe7d3692df7366670444f34d80b834f05f) — Rico Christensen: Keep joined letters together in spaced labels (#25661)
- [d0b8f43b992d](https://github.com/basecamp/omarchy/commit/d0b8f43b992d8ea300dc351b95acb02e465373d8) — Alexander Polle: Keep a dollar sign in reminders, prompts and file names (#24225)
- [2c293ade8bf0](https://github.com/basecamp/omarchy/commit/2c293ade8bf0e04428f783fa67f7fa1f434f5c90) — Ivan Nuić: Keep voice status readable when state or brain selection is empty (#24803)
- [6aaa2e37b960](https://github.com/basecamp/omarchy/commit/6aaa2e37b9604e5547abdbe26217241c2792c59d) — Rico Christensen: Show a command with many escapes at once when Omi asks about it (#25652)
- [faa29ae24ce5](https://github.com/basecamp/omarchy/commit/faa29ae24ce5d59640fb8272a4f26159b0e63879) — Ivan Nuić: Resolve Voice launch requests against XDG apps and preserve URL targets (#24855)
- [7399871b1b97](https://github.com/basecamp/omarchy/commit/7399871b1b97ad67e0a0aafaabb06c2daa2570ac) — Ivan Nuić: Keep speaking after a code fence closes in the same chunk (#25058)
- [2d4e9dee00e4](https://github.com/basecamp/omarchy/commit/2d4e9dee00e43dd24ceb7d8a1a6cd76c250f70af) — Ivan Nuić: Encode Wikipedia titles as a single path segment in Voice (#25059)
- [6c394ffa2a3f](https://github.com/basecamp/omarchy/commit/6c394ffa2a3f765b3dfbdffb6ea6f6c5ef40dd11) — W3: Recognize German and Greek requests to start a new Omi conversation (#26087)
- [289195fdff65](https://github.com/basecamp/omarchy/commit/289195fdff65dc462f4b265c50e53bdd7bf4b997) — Omarchybot: Update translations (#26193)
- [0d1f111b69bc](https://github.com/basecamp/omarchy/commit/0d1f111b69bc63e619d74c8036e7ccb5eebe306c) — David Heinemeier Hansson: Open Grok Build&#x27;s agents window rather than Grok Bot for Grok (#26186)
- [996132ae6928](https://github.com/basecamp/omarchy/commit/996132ae692888dd33a56469bf82e6b7b9754d73) — David Heinemeier Hansson: Recognize systemd-networkd Ethernet in first-run and network bar panel (#26185)
- [7208690ac539](https://github.com/basecamp/omarchy/commit/7208690ac539da7d13a1b8beaa30889602b36773) — Omarchybot: Update translations (#26201)
- [8381aa75d21a](https://github.com/basecamp/omarchy/commit/8381aa75d21a16749e1e9b64239cbb376da66d15) — bjarneo: Control media in Voice with the shell instead of playerctl (#23776)
- [6fc2d85a6c24](https://github.com/basecamp/omarchy/commit/6fc2d85a6c24f2db9e1f16ec08417c85359612d1) — Ivan Nuić: Keep decimal precision in Voice arithmetic replies (#24918)
- [7bbd0d61ef09](https://github.com/basecamp/omarchy/commit/7bbd0d61ef09650ac7ee1862b2198e21a261f9a8) — Ivan Nuić: Use the same recognition language for Voice previews and final turns (#25077)
- [c333ae1dbbf5](https://github.com/basecamp/omarchy/commit/c333ae1dbbf51c9461e5aa79468a5af3eb20d3d4) — Zane Ramsey: Prefer the requested region when local Omi voices are equally ready (#25656)
- [343a11ed2b3c](https://github.com/basecamp/omarchy/commit/343a11ed2b3cf35311ae1f34fac2bc7d46c9c974) — Mikhail Turov: Keep the Omi tour from crashing on special and named workspaces (#25982)
- [6392e3c75e47](https://github.com/basecamp/omarchy/commit/6392e3c75e47d96179e6b87ed1c5b25667cac6cf) — David Heinemeier Hansson: Fall back to /usr/share/omarchy when dev-linked checkout is unreachable (#26188)
- [da9395cddccd](https://github.com/basecamp/omarchy/commit/da9395cddccd4abd2df69a4ad9c392c9333730f0) — David Heinemeier Hansson: Add full-screen Add User panel (#26187)
- [3340ccc38887](https://github.com/basecamp/omarchy/commit/3340ccc388878f287c1b5b59b6a76cd5ed3b85b9) — Omarchybot: Update translations (#26203)
- [d35051ae7e53](https://github.com/basecamp/omarchy/commit/d35051ae7e53e7d7461f69f1772e1fe9412a642d) — David Heinemeier Hansson: Harden multi-user login screen isolation, handoff, and UX (#26189)
- [655b135fd15f](https://github.com/basecamp/omarchy/commit/655b135fd15ff7cdd7dca7e68aae21f6b127df46) — Omarchybot: Update translations (#26204)
- [4053d4963d18](https://github.com/basecamp/omarchy/commit/4053d4963d18a0f1657d78196ee000d1cb95c5ac) — Marcelo Alcantara: Merge pull request #26085 from LeoLin990405/docs/mac-support-a1278-2011
- [088484af3d96](https://github.com/basecamp/omarchy/commit/088484af3d9669b5d64d06a357d91425c838a0ed) — Omarchybot: Update translations (#26244)

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
