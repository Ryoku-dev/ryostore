## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [3ea055a040c9 → 381bccffd27f](https://github.com/basecamp/omarchy/compare/3ea055a040c9dc3ebec37f5dd8cba709b38cd486...381bccffd27ffa099110e7ef86c0b56b2042d188)

**2 things Ryoku does not ship, 8 decisions, 3 places to merge by hand in 2 files.** 116 port files touched, 0 overlaps settled by the bot.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] programs `omarchy-user-add`, `omarchy-user-status`, used by qml/plugins/panels/people/Panel.qml

### What changes for people

- Keep other tests&#x27; Hyprland events out of the polling test (#26173)
- Update translations (#26179)
- Don&#x27;t offer or start Omi with less than 4GB of memory (#26157)
- Update translations (#26159)
- Update translations (#26158)
- Bind Copilot key to Omi instead of Omarchy menu (#26081)
- Avoid clipboard sensitive test pipe race (#23570)
- Order the first-login notifications by importance (#26152)
- Update translations (#26151)
- Share a computer, with your password saying who you are (#24764)
- Update translations (#26138)
- Update translations (#26136)
- Measure the alias dispatch test in processor time (#26122)
- Let the tour run with a window on a hidden workspace (#26134)
- Keep a session program&#x27;s STOPPING=1 from ending the session (#23492)
- ... and 23 more. The full list is in `data/upstream/report.json`.

### Decide

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `bin/omarchy`: upstream changed the source of Ryoku adapter bin/omarchy since 3ea055a040c9: 1 line added, 0 lines removed
- [ ] `bin/omarchy-bar-text-color`: upstream changed the source of Ryoku adapter bin/omarchy-bar-text-color since 9bc01e7ce6f1: 1 line added, 1 line removed
- [ ] `bin/omarchy-font-list`: upstream changed the source of Ryoku adapter bin/omarchy-font-list since 9bc01e7ce6f1: 2 lines added, 1 line removed
- [ ] `bin/omarchy-font-set`: upstream changed the source of Ryoku adapter bin/omarchy-font-set since 93063398379c: 8 lines added, 1 line removed
- [ ] `bin/omarchy-system-sleep-lock`: upstream changed the source of Ryoku adapter bin/omarchy-system-sleep-lock since 93063398379c: 3 lines added, 2 lines removed
- [ ] `data/config/omarchy/shell.json`: upstream changed the source of Ryoku adapter data/config/omarchy/shell.json since 93063398379c: 3 lines added, 0 lines removed
- [ ] `data/default/omarchy/omarchy-menu.jsonc`: upstream changed the source of Ryoku adapter data/default/omarchy/omarchy-menu.jsonc since 3ea055a040c9: 7 lines added, 13 lines removed
- [ ] `qml/Host.qml`: upstream changed the source of Ryoku adapter qml/Host.qml since 3ea055a040c9: 1 line added, 1 line removed

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve nomarchy <file>`; it takes the paths of the decisions too.

- [ ] `qml/plugins/bar/widgets/KeyboardLayout.qml`: line 35, 51
- [ ] `qml/plugins/menu/Menu.qml`: line 402

<details>
<summary>What upstream changed at each place</summary>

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
<summary>2 new files</summary>

- qml/plugins/panels/people/Panel.qml
- qml/plugins/panels/people/manifest.json

</details>

### Pictures, sounds, fonts and themes

The maker has 1430 of them and 113 are here.

New since the last update and not here. Take each one along if its licence allows it:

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
<summary>Contributor credit: 38 upstream commits</summary>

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

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
