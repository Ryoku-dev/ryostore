## Upstream update: ii-p3drovfx

- [P3DROVFX/ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx): [b72962513c8a → 3eba68abad3c](https://github.com/P3DROVFX/ii-p3drovfx/compare/b72962513c8abd42add38139e1837ddd20915fac...3eba68abad3c02b56f55e3919fb1854369ad6d0c)
- [end-4/rounded-polygon-qmljs](https://github.com/end-4/rounded-polygon-qmljs): [e31ec4cb4ebf → e31ec4cb4ebf](https://github.com/end-4/rounded-polygon-qmljs/compare/e31ec4cb4ebf6a46b267f5c42eabf6874916fa16...e31ec4cb4ebf6a46b267f5c42eabf6874916fa16)

**2 things Ryoku does not ship, 0 decisions, 0 places to merge by hand in 0 files, 1 problem to fix.** 12 port files touched, 0 overlaps settled by the bot.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] programs `steam-native`, `steam-runtime`, used by data/scripts/filemanager/games_helper.py

### What changes for people

- Plus 6 fixes, such as: clear stale quiet state on reconnect

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/ii-p3drovfx/data/scripts/ai/settings_source_index.json: source files changed

### Warnings

- Derive on upstream head failed: modules/ii/background/widgets/WidgetsRegistry.qml: builtinWidgets[180]: expected an object

### Pictures, sounds, fonts and themes

The maker has 786 of them and 747 are here.

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review. Once merged, unstable users get this version; stable users when `stable.json` names it.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 6 upstream commits</summary>

- [d91336672224](https://github.com/P3DROVFX/ii-p3drovfx/commit/d91336672224b3b9edec67e57dbdcca032e96f78) — P3DROVFX: fix(lock): land the unlock blur on zero so the depth effect comes back
- [0e66c412732c](https://github.com/P3DROVFX/ii-p3drovfx/commit/0e66c412732c5ff60518fe9730d3a91bdc4dd1e8) — P3DROVFX: fix(lock): keep lock-only widgets off the neural expressive lock screen
- [e2fce6965b0f](https://github.com/P3DROVFX/ii-p3drovfx/commit/e2fce6965b0f14832d9815b8063da7ed27f059fe) — P3DROVFX: fix(filemanager): resolve Steam launcher fallbacks and surface launch errors
- [2098725d2068](https://github.com/P3DROVFX/ii-p3drovfx/commit/2098725d20688f9a994c7eadefff744039b0f07f) — P3DROVFX: fix(hyprland): persist shortcut edits to custom/keybinds.lua and release moved stock keys
- [4e8d2d0cf3fc](https://github.com/P3DROVFX/ii-p3drovfx/commit/4e8d2d0cf3fc2cb94458966b341980cf72cb6303) — P3DROVFX: fix(background): keep liquid glass and depth cutout active during parallax
- [3eba68abad3c](https://github.com/P3DROVFX/ii-p3drovfx/commit/3eba68abad3c02b56f55e3919fb1854369ad6d0c) — P3DROVFX: fix(iiLink): clear stale quiet state on reconnect

</details>

Local port contributors: carlos, neur0map.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
