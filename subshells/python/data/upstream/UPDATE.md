## Upstream update: python

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): [496ab4543fcb → b6e5d29c3e74](https://github.com/ilyamiro/serpantinum/compare/496ab4543fcb83d07ff4200b2b774bd08b4b3155...b6e5d29c3e74c66660785e33fa9e444302f378af)

**0 things Ryoku does not ship, 0 decisions, 1 place to merge by hand in 1 file.** 31 port files touched, 0 overlaps settled by the bot.

### Needs something Ryoku does not ship

Nothing new: no QML module, Quickshell configuration, program, Python package or service this port did not already use.

### What changes for people

- keep lock screen widgets of listed plugins only
- allow plugin widgets on the lock screen
- Plus 4 fixes, such as: wait for slow widgets before taking the preview picture

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve python <file>`; it takes the paths of the decisions too.

- [ ] `qml/plugins/ShellApi.qml`: line 14

<details>
<summary>What upstream changed at each place</summary>

`qml/plugins/ShellApi.qml`

Line 14:

```diff
-    readonly property bool locked: ShellRouter.sessionLocked
+    readonly property bool locked: ShellRouter.sessionLocked && !root._onLockScreen
```


</details>

### Pictures, sounds, fonts and themes

The maker has 258 of them and 142 are here.

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review. Once merged, unstable users get this version; stable users when `stable.json` names it.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 9 upstream commits</summary>

- [6f3b72119637](https://github.com/ilyamiro/serpantinum/commit/6f3b72119637e2dd64f73532d0255a84ff6a3f8b) — ilyamiro: fix(inputs): draw Arabic, Hebrew, Indic, Thai, East Asian text and emoji correctly in text fields
- [26eefc898f8c](https://github.com/ilyamiro/serpantinum/commit/26eefc898f8cd1d26fc2fa0caa7a10e7c332eef0) — ilyamiro: feat(lock): allow plugin widgets on the lock screen
- [c3a1838525a5](https://github.com/ilyamiro/serpantinum/commit/c3a1838525a5766ce4ae61310a6e465693ddf82b) — ilyamiro: docs(plugins): describe widgets on the lock screen
- [5ce3dfc63ecb](https://github.com/ilyamiro/serpantinum/commit/5ce3dfc63ecbcb734cc8bf9a590f94fce93149e1) — ilyamiro: feat(presets-worker): keep lock screen widgets of listed plugins only
- [845ee667538d](https://github.com/ilyamiro/serpantinum/commit/845ee667538dbcdabc39c85f1993cc13338cc886) — ilyamiro: fix(widgets): wrap the settings of a widget in the editors when they do not fit on the screen
- [38251d7d0f7f](https://github.com/ilyamiro/serpantinum/commit/38251d7d0f7f9870e219ad26770cb8fc56062e4c) — ilyamiro: fix(lock): keep plugin settings, clicks and keyboard focus from breaking the lock screen and its editor
- [2f92e18cebd4](https://github.com/ilyamiro/serpantinum/commit/2f92e18cebd4912095c93610fb543eb3d115ad1b) — ilyamiro: fix(presets): wait for slow widgets before taking the preview picture
- [351f5206bc08](https://github.com/ilyamiro/serpantinum/commit/351f5206bc08d3c255b297f2211342bda9b11a83) — ilyamiro: chore: pin serpantinum-core 0.13.6
- [b6e5d29c3e74](https://github.com/ilyamiro/serpantinum/commit/b6e5d29c3e74c66660785e33fa9e444302f378af) — ilyamiro: chore(plugins): check marketplace plugins with core 0.13.6

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
