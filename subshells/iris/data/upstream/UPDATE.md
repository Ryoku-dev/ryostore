## Upstream update: iris

- [snowarch/iNiR](https://github.com/snowarch/iNiR): [6960beea3580 → d4e20ca783e8](https://github.com/snowarch/iNiR/compare/6960beea35803e8cdd7a9015da1f7b765dee15b5...d4e20ca783e8545d8e404f2c17dc149a19ef64d9)
- [snowarch/inir-hub](https://github.com/snowarch/inir-hub): [5beb1e7441b5 → 1bdf51fde0fb](https://github.com/snowarch/inir-hub/compare/5beb1e7441b538a0bbf4b58b53d3f40bc6b933e4...1bdf51fde0fbc71295e1aba85352486db411baf4)

**1 thing Ryoku does not ship, 1 decision, 1 place to merge by hand in 1 file.** 179 port files touched, 0 overlaps settled by the bot.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] program `attention`, used by qml/inir/services/CompositorRules.qml, qml/inir/modules/ansi/settings/LiveRows.qml, qml/inir/modules/ii/settings/AppRulesCard.qml and 2 more

### What changes for people

- add iNiRVoice v1.0.0 component
- 1.0.4 — universal TV plug-and-play (webOS/Tizen/DLNA/PIN), ANSi theme, and HDMI/stream fixes (#121)
- what niri 26.12 brings
- 1.0.4 — universal TV plug-and-play (webOS/Tizen/DLNA/PIN), ANSi theme, and HDMI/stream fixes (#121)
- online wallpapers in each own design
- wpa-enterprise sign-in in every wi-fi list
- a battery menu always at hand
- what 26.12 brings
- an online gallery each family draws
- sign in to wpa-enterprise wi-fi
- battery at hand on a fresh iris
- Plus 17 fixes, such as: names that hid the base widget&#x27;s own

### Decide

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `qml/inir/services/CompositorConfig.qml`: upstream changed the source of Ryoku adapter qml/inir/services/CompositorConfig.qml since 3e49a31bd70d: 2 lines added, 0 lines removed

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve iris <file>`; it takes the paths of the decisions too.

- [ ] `qml/inir/modules/nihil/critical/NihilVerbs.qml`: line 26

<details>
<summary>What upstream changed at each place</summary>

`qml/inir/modules/nihil/critical/NihilVerbs.qml`

Line 26:

```diff
+            search: text => NihilState.searchFor(text, "all"),
```


</details>


<details>
<summary>What upstream changed behind each adapter</summary>

`qml/inir/services/CompositorConfig.qml` (3e49a31bd70d)

```diff
@@ -254,6 +254,8 @@
             return root.hypr.has(section, key)
         }
         const entry = root.entryOf(section, key)
+        // Written by the same helper that keeps niri 26.12's rules: an older one knows neither.
+        if (key === "super-tap") return root.niri && Persistent.states.niri.rulesFor === "26.12"
         if (root.niri) return !entry?.only && !root.hyprlandOnly.includes(section + ":" + key)
         if (!entry) return false
         root.revision
```


</details>

<details>
<summary>19 new files</summary>

- qml/inir/modules/shared/overview/OverviewTyping.qml
- qml/inir/modules/shared/wallpaperSelector/CatalogMosaic.qml
- qml/inir/modules/shared/wallpaperSelector/CatalogPicture.qml
- qml/inir/modules/shared/wallpaperSelector/OnlineWallpapersContent.qml
- qml/inir/services/network/WifiSignIn.qml
- qml/inir/modules/ansi/modules/SignInForm.qml
- qml/inir/modules/ii/kit/PowerModes.qml
- qml/inir/modules/ii/pill/LinkWifiSignIn.qml
- qml/inir/modules/ii/sidebarRight/wifiNetworks/WifiSignInForm.qml
- qml/inir/modules/iris/components/IrisSignInForm.qml
- qml/inir/modules/iris/stage/IrisBatteryCard.qml
- qml/inir/modules/iris/wallpaper/IrisOnlineGallery.qml
- qml/inir/modules/nihil/control/SignInForm.qml
- qml/inir/modules/nihil/wallpapers/NihilOnlineGallery.qml
- qml/inir/modules/waffle/actionCenter/battery/BatteryControl.qml
- qml/inir/modules/waffle/actionCenter/battery/qmldir
- qml/inir/modules/waffle/actionCenter/wifi/WWifiSignInForm.qml
- qml/inir/modules/waffle/gallery/WOnlineGallery.qml
- qml/inir/modules/waffle/gallery/qmldir

</details>

### Pictures, sounds, fonts and themes

The maker has 961 of them and 732 are here.

New since the last update and not here. Take each one along if its licence allows it:

- snowarch/inir-hub:components/inirvoice/icon.svg: no place in the port yet
- snowarch/inir-hub:components/inirvoice/preview.webp: no place in the port yet

<details>
<summary>Files with changed shortcut definitions</summary>

- defaults/niri/config.d/70-binds.kdl: 119 added or changed, 0 removed or changed
- modules/shared/wallpaperSelector/CatalogPicture.qml: 2 added or changed, 0 removed or changed
- modules/shared/wallpaperSelector/OnlineWallpapers.qml: 3 added or changed, 2 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review. Once merged, unstable users get this version; stable users when `stable.json` names it.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 46 upstream commits</summary>

- [311f8dde7b84](https://github.com/snowarch/iNiR/commit/311f8dde7b84f6c5d12b896f760a6b448ca33718) — yeggis: fix(brightness): detect monitors after the welcome
- [04dce87fcdaf](https://github.com/snowarch/iNiR/commit/04dce87fcdaf48a934c2eb9067118244efc9c555) — snowarch: feat(defaults): battery at hand on a fresh iris
- [5fc53aa08f4b](https://github.com/snowarch/iNiR/commit/5fc53aa08f4b4e3996386109e18fd1454fcc0698) — snowarch: fix(wallpapers): ask again for a dropped thumbnail
- [709a4434532d](https://github.com/snowarch/iNiR/commit/709a4434532d27d81d6318d1a16f9c3bf1bd2a6b) — snowarch: feat(network): sign in to wpa-enterprise wi-fi
- [6c26c84e9ad3](https://github.com/snowarch/iNiR/commit/6c26c84e9ad3f439d26b5aa2347db7d6bb0c22a4) — snowarch: chore(version): 3.3.5, the base the families need
- [2491fe40c8a1](https://github.com/snowarch/iNiR/commit/2491fe40c8a1cef7cca3959d5bf689138259a05d) — snowarch: Merge branch &#x27;prerelease&#x27; into w/wifi-login
- [a51b10354022](https://github.com/snowarch/iNiR/commit/a51b10354022f0eb8108a06ac24fd4f7dc89a97d) — snowarch: feat(wallpapers): an online gallery each family draws
- [061fa0bc2e0d](https://github.com/snowarch/iNiR/commit/061fa0bc2e0d044ad6f97fb1d6e1dcbd260ca210) — snowarch: Merge branch &#x27;prerelease&#x27; into w/gallery
- [7b38dfb1a2a5](https://github.com/snowarch/iNiR/commit/7b38dfb1a2a54358540a0a820f48108d107b5adf) — snowarch: fix(wallpapers): pickers take the keys from a panel
- [9146985a0b24](https://github.com/snowarch/iNiR/commit/9146985a0b2470c509067dfc47b91fdb74c662fe) — 0x0A6K1A2G_I: fix(icons): no size snapping on smart app icons
- [69d2771c765b](https://github.com/snowarch/iNiR/commit/69d2771c765bdc079905e3c425b8cdce789d8b95) — snowarch: Merge pull request #429 from snowarch/iNiR into w/niri2612
- [5bfeda0f1889](https://github.com/snowarch/iNiR/commit/5bfeda0f188942c326ad9ea8de970899f64814f4) — snowarch: Merge pull request #431 from snowarch/iNiR into w/niri2612
- [fe5380a62587](https://github.com/snowarch/iNiR/commit/fe5380a6258788baa2da6c330a7edc9182a47bad) — snowarch: fix(capture): offer only the windows on screen
- [adeaedfa28ba](https://github.com/snowarch/iNiR/commit/adeaedfa28baff35cbce4c429199709402ff41e3) — snowarch: fix(niri): media keys while locked, and the stop key
- [acdc5ff9b652](https://github.com/snowarch/iNiR/commit/acdc5ff9b6524b3a36ea76d63763f77ad9d4268d) — snowarch: feat(niri): what 26.12 brings
- [99a371e9a304](https://github.com/snowarch/iNiR/commit/99a371e9a304b93c87fb22902d533561b467f151) — snowarch: fix(niri): the launcher tap waits for its helper
- [ac8f454c0933](https://github.com/snowarch/iNiR/commit/ac8f454c0933ed1d2653ec8931789f6235898932) — snowarch: fix(debian): build niri 26.12
- [4f5c50e38274](https://github.com/snowarch/iNiR/commit/4f5c50e382747731c91416191b1472765570f48d) — snowarch: chore(pins): accel 0.1.16 and cli 0.2.37
- [d4e20ca783e8](https://github.com/snowarch/iNiR/commit/d4e20ca783e8545d8e404f2c17dc149a19ef64d9) — snowarch: fix(niri): going back to an older niri always heals
- [ac3887bad25b](https://github.com/snowarch/inir-hub/commit/ac3887bad25b5dcaa7de18a36dbb5b972237f1e5) — snowarch: fix(families): reach the empty last workspace
- [b08e978a9e90](https://github.com/snowarch/inir-hub/commit/b08e978a9e90b03012b1af5cb909fb9a45b84ef3) — snowarch: feat(families): a battery menu always at hand
- [73921e744f50](https://github.com/snowarch/inir-hub/commit/73921e744f509aeddae0d78587d1d5a5c86053e5) — snowarch: fix(families): recover a dropped online thumbnail
- [a5cb8116ee56](https://github.com/snowarch/inir-hub/commit/a5cb8116ee56df15562879798ef8646cf55db838) — snowarch: feat(families): wpa-enterprise sign-in in every wi-fi list
- [24edbdaeedbe](https://github.com/snowarch/inir-hub/commit/24edbdaeedbe90310e29f03ad2836f74efb86da2) — snowarch: chore(families): versions for the wi-fi sign-in
- [07182322b9d0](https://github.com/snowarch/inir-hub/commit/07182322b9d0ff3b0d3df5bbfad52c208448cd27) — snowarch: Merge branch &#x27;prerelease&#x27; into w/wifi-login
- [6f7891acf812](https://github.com/snowarch/inir-hub/commit/6f7891acf8126f9aa5d00c036d9323f4dfeecacf) — snowarch: feat(families): online wallpapers in each own design
- [71525af8831a](https://github.com/snowarch/inir-hub/commit/71525af8831a6c2da17c3665ccacdb3fa86272d4) — snowarch: Merge branch &#x27;prerelease&#x27; into w/gallery
- [4bf9117bb009](https://github.com/snowarch/inir-hub/commit/4bf9117bb0096f37b992d08072c0b0d90b2cf391) — snowarch: chore(families): versions for the online gallery
- [d2b9c4223164](https://github.com/snowarch/inir-hub/commit/d2b9c4223164015db46edfafe653356fb7c6ff23) — snowarch: fix(nihil): shorten a version note
- [d1f525091dc4](https://github.com/snowarch/inir-hub/commit/d1f525091dc479a76bcf76c9f6f70ccb0b41823f) — snowarch: fix(families): panels yield the keys to a picker
- [8a907cf3c3d0](https://github.com/snowarch/inir-hub/commit/8a907cf3c3d0cb806f78ff14c7a02c2f87867b49) — snowarch: chore(families): versions for the keyboard fix
- [d5d441c50ccf](https://github.com/snowarch/inir-hub/commit/d5d441c50ccfdbbb79313420344794d234a4a8bb) — Jeffer: feat(inir-cast): 1.0.4 — universal TV plug-and-play (webOS/Tizen/DLNA/PIN), ANSi theme, and HDMI/stream fixes (#121)
- [faf21a4bc465](https://github.com/snowarch/inir-hub/commit/faf21a4bc4652f112734a12e8adbe4b51b9516e6) — snowarch: fix(waffle): a preview&#x27;s click brings its window
- [b585788ddc51](https://github.com/snowarch/inir-hub/commit/b585788ddc513fb830c89283997c74382b61c263) — snowarch: fix(iris): dock slots always end at full size
- [8e69c973681f](https://github.com/snowarch/inir-hub/commit/8e69c973681f9672e3432f5198dafe95aee25a6b) — snowarch: fix(wallpapers): the online gallery keeps its place
- [17eee847bbe8](https://github.com/snowarch/inir-hub/commit/17eee847bbe836822c353d29b8a61e5191fa8571) — snowarch: feat(families): what niri 26.12 brings
- [9861e39a9c7f](https://github.com/snowarch/inir-hub/commit/9861e39a9c7fab0783c31ddef1dfee88d37ff7d6) — snowarch: chore(settings): search finds the launcher tap
- [80bdb184fc10](https://github.com/snowarch/inir-hub/commit/80bdb184fc103ca163eaa48e724c498fe6185f68) — snowarch: Merge commit &#x27;d5d441c50ccfdbbb79313420344794d234a4a8bb&#x27; into w/niri2612
- [5adf9c4c64d1](https://github.com/snowarch/inir-hub/commit/5adf9c4c64d10a7b2f0183005ff37268641f39ae) — snowarch: chore(hub): take what was merged on github
- [7c1bdec7d9e9](https://github.com/snowarch/inir-hub/commit/7c1bdec7d9e9ee1a36729cd274afd05a57a631b7) — snowarch: chore(families): versions for niri 26.12
- [989b7d870872](https://github.com/snowarch/inir-hub/commit/989b7d8708727f3a7df1dd5455689b1991c8ff6e) — Jeffer: feat(inir-cast): 1.0.4 — universal TV plug-and-play (webOS/Tizen/DLNA/PIN), ANSi theme, and HDMI/stream fixes (#121)
- [949aaf15c22a](https://github.com/snowarch/inir-hub/commit/949aaf15c22a045601ab53932e748d342ef78a1b) — snowarch: chore(hub): take what was merged on github
- [93e72060b36d](https://github.com/snowarch/inir-hub/commit/93e72060b36dab6c13658c76a7a5c28a11be9dfc) — snowarch: chore(families): shorter version notes
- [238a02dee60f](https://github.com/snowarch/inir-hub/commit/238a02dee60f5b62329ac0b8d966ab594f1fe0a3) — snowarch: fix(widgets): names that hid the base widget&#x27;s own
- [01da3c53be30](https://github.com/snowarch/inir-hub/commit/01da3c53be309f01ac580a511f340e45a87a15b9) — L T A R: feat(inirvoice): add iNiRVoice v1.0.0 component
- [1bdf51fde0fb](https://github.com/snowarch/inir-hub/commit/1bdf51fde0fbc71295e1aba85352486db411baf4) — SnowF: Merge pull request #125 from LATAR-web/feat/inirvoice-1.0.0

</details>

Local port contributors: Sayan Pal, carlos, methos28.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
