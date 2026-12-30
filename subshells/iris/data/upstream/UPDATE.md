## Upstream update: iris

- [snowarch/iNiR](https://github.com/snowarch/iNiR): [38c686f53069 → 6960beea3580](https://github.com/snowarch/iNiR/compare/38c686f530695a143e4345338fa119705c1bbfd0...6960beea35803e8cdd7a9015da1f7b765dee15b5)
- [snowarch/inir-hub](https://github.com/snowarch/inir-hub): [934a56fa572e → 5beb1e7441b5](https://github.com/snowarch/inir-hub/compare/934a56fa572e5b8dd3864fa8a251a85bea2f5325...5beb1e7441b538a0bbf4b58b53d3f40bc6b933e4)

**0 things Ryoku does not ship, 2 decisions, 5 places to merge by hand in 4 files.** 221 port files touched, 2 overlaps settled by the bot.

### Needs something Ryoku does not ship

Nothing new: no QML module, program, Python package or service this port did not already use.

### What changes for people

- 1.0.3 — native ANSi family support and lifecycle hardening (#120)
- a press on vpn opens its list
- 1.2.0 — 5 families, 5 hardware decks, positions &amp; 12 locales
- launchers that open as a list of apps
- choose a vpn from the quick controls
- the update in each one&#x27;s own look
- the list opens from anywhere
- a plain list of apps, most used first
- every profile one step away, with its state
- what comes in, in plain words, and how far
- Plus 17 fixes, such as: 1.0.7 — auto-wire NixOS GIO TLS modules and fallback on GOA status 0 (#123)

### Decide

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/inir/services/ShellUpdates.qml` lacks actionLabel, canUpdate, details, headline, highlights, newsRows, notices, opensTerminal, progressText, standing, trouble, updateDetail, updateProgress, updateStage

**New option paths: give each a row in `data/settings-map.json`**

- [ ] `data/settings-map.json`: overview.appList (from modules/common/ConfigOptions.qml)

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve iris <file>`; it takes the paths of the decisions too.

- [ ] `qml/inir/modules/shared/shellUpdate/ShellUpdateOverlay.qml`: line 322, 566
- [ ] `qml/inir/modules/ii/bar/ShellUpdateIndicator.qml`: line 121
- [ ] `qml/inir/modules/iris/stage/IrisCardContent.qml`: line 1089
- [ ] `qml/inir/modules/nihil/control/ControlList.qml`: line 67

<details>
<summary>What upstream changed at each place</summary>

`qml/inir/modules/shared/shellUpdate/ShellUpdateOverlay.qml`

Line 322:

```diff
-
-                        // Subtitle info row
-                        RowLayout {
-                            spacing: 8
-
-                            // Version pill
-                            Rectangle {
-                                visible: ShellUpdates.localVersion.length > 0
-                                implicitWidth: versionRow.implicitWidth + 20
-                                implicitHeight: versionRow.implicitHeight + 10
-                                radius: root.pillRadius
-                                color: root.surfaceColor
-                                border.width: Appearance.inirEverywhere ? 1 : 0
-                                border.color: Appearance.inirEverywhere ? root.borderColor : "transparent"
-
-                                RowLayout {
-                                    id: versionRow
-                                    anchors.centerIn: parent
-                                    spacing: 6
-
-                                    StyledText {
-                                        text: "v" + ShellUpdates.localVersion
-                                        font {
-                                            pixelSize: Appearance.font.pixelSize.smaller
-                                            family: root._editorial ? Appearance.font.family.numbers : Appearance.font.family.monospace
-                                            weight: root._editorial ? Font.DemiBold : Font.Normal
-                                        }
-                                        color: root.subtextColor
-                                    }
-                                    MaterialSymbol {
-                                        text: "arrow_forward"
-                                        iconSize: Appearance.font.pixelSize.smaller
-                                        color: root.accentColor
-                                        visible: root.hasUpdate && ShellUpdates.remoteVersion.length > 0 && ShellUpdates.remoteVersion !== ShellUpdates.localVersion
-                                    }
-                                    StyledText {
-                                        visible: root.hasUpdate && ShellUpdates.remoteVersion.length > 0 && ShellUpdates.remoteVersion !== ShellUpdates.localVersion
-                                        text: "v" + ShellUpdates.remoteVersion
-                                        font {
-                                            pixelSize: Appearance.font.pixelSize.smaller
...
```

Line 566:

```diff
-                                            text: ShellUpdates.localVersion.length > 0 ? ("v" + ShellUpdates.localVersion) : "\u2014"
-                                            font {
-                                                pixelSize: Appearance.font.pixelSize.small
-                                                family: root._editorial ? Appearance.font.family.numbers : Appearance.font.family.monospace
-                                                weight: Font.Medium
-                                            }
-                                            color: root.textColor
-                                        }
-
-                                    // Repository commit (git HEAD)
-                                    StyledText {
-                                        text: Translation.tr("Repository")
-                                        font.pixelSize: Appearance.font.pixelSize.small
-                                        color: root.subtextColor
-                                        Layout.alignment: Qt.AlignVCenter
-                                    }
-                                    Rectangle {
-                                        implicitWidth: headHashLabel.implicitWidth + 20
-                                        implicitHeight: headHashLabel.implicitHeight + 10
-                                        radius: root.pillRadius
-                                        color: ColorUtils.transparentize(root.accentColor, 0.88)
-
-                                            StyledText {
-                                                id: headHashLabel
-                                                anchors.centerIn: parent
-                                                text: ShellUpdates.localCommit.length > 0 ? ShellUpdates.localCommit : "\u2014"
-                                                font {
-                                                    pixelSize: Appearance.font.pixelSize.smaller
-                                                    family: Appearance.font.family.monospace
-                                                    weight: Font.Medium
-                                                }
-                                                color: root.accentColor
-                                            }
-                                        }
-
-                                    // Installed commit (from manifest)
-                                    StyledText {
-                                        visible: ShellUpdates.installedCommit.length > 0
-                                        text: Translation.tr("Installed commit")
-                                        font.pixelSize: Appearance.font.pixelSize.small
...
```

`qml/inir/modules/ii/bar/ShellUpdateIndicator.qml`

Line 121:

```diff
-
-        // Wrapper caps implicitWidth so StyledPopup doesn't grow unbounded
-        // (monospace hashes + branch names exceed the visual area otherwise)
-        Item {
-            readonly property real minW: 220
-            readonly property real maxW: 280
-            anchors.centerIn: parent
-            width: Math.min(Math.max(columnContent.implicitWidth, minW), maxW)
-            height: columnContent.implicitHeight
-            implicitWidth: width
-            implicitHeight: height
-            clip: true
-
-            ColumnLayout {
-                id: columnContent
-                width: parent.width
-                spacing: 6
-
-                // Header row
-                Row {
-                    spacing: 5
-
-                    MaterialSymbol {
-                        anchors.verticalCenter: parent.verticalCenter
-                        fill: 0
-                        font.weight: Font.Medium
-                        text: ShellUpdates.isUpdating ? "progress_activity" : "deployed_code_update"
-                        iconSize: Appearance.font.pixelSize.large
-                        color: Appearance.colors.colOnSurfaceVariant
-
-                        RotationAnimation on rotation {
-                            loops: Animation.Infinite
-                            running: ShellUpdates.isUpdating && updatePopup.active
-                            from: 0
-                            to: 360
-                            duration: 1200
-                        }
-                    }
-
-                    StyledText {
...
```

`qml/inir/modules/iris/stage/IrisCardContent.qml`

Line 1089:

```diff
-                title: ShellUpdates.remoteVersion.length > 0
-                    ? Translation.tr("Shima %1").arg(ShellUpdates.remoteVersion) : Translation.tr("New Shima")
-                detail: ShellUpdates.repoDiverged
-                    ? Translation.tr("Upstream history changed; your local work is kept")
-                    : ShellUpdates.commitsBehind > 0
-                        ? Translation.tr("%1 commits behind").arg(ShellUpdates.commitsBehind)
-                        : Translation.tr("Ready to update")
+                title: ShellUpdates.headline
+                detail: ShellUpdates.repoDiverged && !ShellUpdates.isUpdating
+                    ? Translation.tr("Upstream history changed; your local work is kept") : ShellUpdates.standing
```

`qml/inir/modules/nihil/control/ControlList.qml`

Line 67:

```diff
         + Math.max(1, root.streams.length) * NihilStyle.s(38) : 0
+    // Under the VPNs: what went wrong, and the way to add one.
+    readonly property real footHeight: root.vpn ? vpnFoot.implicitHeight + NihilStyle.s(10) : root.wifi ? vpnKey.height + NihilStyle.s(10) : 0
```


</details>

<details>
<summary>2 overlaps settled by the bot</summary>

**both sides changed different words**

- qml/inir/modules/ansi/bar/PartLoader.qml:255
- qml/inir/modules/nihil/ShellNihilPanelsImpl.qml:68


</details>

<details>
<summary>18 new files</summary>

- qml/inir/modules/common/widgets/UpdateMark.qml
- qml/inir/modules/ansi/modules/VpnPane.qml
- qml/inir/modules/ii/bar/ShellUpdateSummary.qml
- qml/inir/modules/ii/barM3/ShellUpdate.qml
- qml/inir/modules/ii/sidebarRight/quickToggles/androidStyle/AndroidVpnToggle.qml
- qml/inir/modules/ii/sidebarRight/quickToggles/classicStyle/VpnToggle.qml
- qml/inir/modules/ii/sidebarRight/vpn/VpnDialog.qml
- qml/inir/modules/ii/sidebarRight/vpn/VpnItem.qml
- qml/inir/modules/ii/sidebarRight/vpn/qmldir
- qml/inir/modules/iris/components/IrisVpnList.qml
- qml/inir/modules/nihil/shellUpdate/NihilShellUpdate.qml
- qml/inir/modules/nihil/shellUpdate/qmldir
- qml/inir/modules/waffle/actionCenter/vpn/VpnControl.qml
- qml/inir/modules/waffle/actionCenter/vpn/WVpnItem.qml
- qml/inir/modules/waffle/actionCenter/vpn/qmldir
- qml/inir/modules/waffle/bar/ShellUpdateButton.qml
- qml/inir/modules/waffle/shellUpdate/WaffleShellUpdate.qml
- qml/inir/modules/waffle/shellUpdate/qmldir

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- services/Vpn.qml: 1 added or changed, 0 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 41 upstream commits</summary>

- [00e95bc9b312](https://github.com/snowarch/iNiR/commit/00e95bc9b312d544e6ddd1cf14596d79e8707cdd) — snowarch: fix(media): no cover from a file that is gone
- [4b43e193e5e4](https://github.com/snowarch/iNiR/commit/4b43e193e5e43c1b1a97aa824d5813942efaaf93) — snowarch: fix(news): open only http and https article links
- [251013a3f35b](https://github.com/snowarch/iNiR/commit/251013a3f35b80cb349ebeff674f94b049b7b1e8) — snowarch: merge(news): integrate article checks with local changes
- [4d6a3e2b1a0c](https://github.com/snowarch/iNiR/commit/4d6a3e2b1a0c6c227767196a2c0e1192000db838) — snowarch: feat(update): what comes in, in plain words, and how far
- [bc512cd96f40](https://github.com/snowarch/iNiR/commit/bc512cd96f405461777a1a7c748d53838b63206c) — snowarch: docs(install): one line to install
- [0e3fa9b662b6](https://github.com/snowarch/iNiR/commit/0e3fa9b662b602863f2d4d26c0d0d14b64d9b2d7) — snowarch: fix(update): why it failed stays, checks start at once
- [6148312f8e18](https://github.com/snowarch/iNiR/commit/6148312f8e18ae366680165941ced64b731130be) — snowarch: feat(vpn): every profile one step away, with its state
- [a0dcf49dc6cd](https://github.com/snowarch/iNiR/commit/a0dcf49dc6cd6c42cc270fa8b688b8f04334aafd) — snowarch: feat(launcher): a plain list of apps, most used first
- [90d8457a4ea0](https://github.com/snowarch/iNiR/commit/90d8457a4ea0fea48b393b753ed9abb9abde5f89) — snowarch: feat(vpn): the list opens from anywhere
- [fee6b4d6737c](https://github.com/snowarch/iNiR/commit/fee6b4d6737cc6535acfc716989cb2a8467e8cbc) — snowarch: fix(update): escape closes it after moving with tab
- [d4cee2c4534b](https://github.com/snowarch/iNiR/commit/d4cee2c4534b8afd19a811622eb1bf9f42e6f631) — snowarch: chore(l10n): two words the vinyl player shares
- [93aa9622040f](https://github.com/snowarch/iNiR/commit/93aa9622040f15ab8017247b8412fd463377a4b4) — snowarch: chore(version): 3.3.4, the base the families need
- [39a6848dbe1a](https://github.com/snowarch/iNiR/commit/39a6848dbe1a03d0558908ac17f70870765b080e) — snowarch: build(prebuilt): pin released parts
- [7d5b6971f5a1](https://github.com/snowarch/iNiR/commit/7d5b6971f5a1aa56de821d7d22023e485c58c979) — Tony Li: fix(nixos): libva missing from buildInputs
- [991e64200c14](https://github.com/snowarch/iNiR/commit/991e64200c143866656e36d5af39a959d9d5fe8e) — snowarch: ci(nix): build the pinned binaries as nixos does
- [0a79627f0aca](https://github.com/snowarch/iNiR/commit/0a79627f0acabbc650e5a38ff74dca4c9a054762) — snowarch: fix(wallpaper): never refilter a picture already uploaded
- [d466c69b4672](https://github.com/snowarch/iNiR/commit/d466c69b4672fb87e9a92e39c4b25bdc4921ff9a) — snowarch: fix(wallpapers): filter every source and fill the grids
- [6960beea3580](https://github.com/snowarch/iNiR/commit/6960beea35803e8cdd7a9015da1f7b765dee15b5) — snowarch: chore(pins): qs-rs 0.1.25
- [4e17eed4ba39](https://github.com/snowarch/inir-hub/commit/4e17eed4ba39bc8e06753d5cb3180e969340d2a9) — snowarch: feat(families): the update in each one&#x27;s own look
- [0cf90d37e822](https://github.com/snowarch/inir-hub/commit/0cf90d37e82206b3408a7b8be96f6cd1b3cab75f) — snowarch: fix(families): a failed update says why, whole
- [8a1f03215c02](https://github.com/snowarch/inir-hub/commit/8a1f03215c02c886dc1f6c9e447ba46f316e0eba) — snowarch: feat(families): choose a vpn from the quick controls
- [d4699186f42c](https://github.com/snowarch/inir-hub/commit/d4699186f42c7a823cdb252d31783c7663edc4bd) — snowarch: fix(material): the connected row reads in every style
- [fdae15433cb9](https://github.com/snowarch/inir-hub/commit/fdae15433cb98f1207ed8db27ce963fc3330b4e2) — snowarch: feat(families): launchers that open as a list of apps
- [2ad629b61a43](https://github.com/snowarch/inir-hub/commit/2ad629b61a43f1c93cfeda913dd2bbdc1962f800) — L T A R: feat(vinyl-player): 1.2.0 — 5 families, 5 hardware decks, positions &amp; 12 locales
- [e6563eccf2cd](https://github.com/snowarch/inir-hub/commit/e6563eccf2cdf8173833069da956800d16ff0c48) — SnowF: Merge pull request #116 from LATAR-web/feat/vinyl-player-1.2.0
- [840ac1cd9fc7](https://github.com/snowarch/inir-hub/commit/840ac1cd9fc7b10bed1d58fd153f34ac2a34c9dc) — snowarch: feat(families): a press on vpn opens its list
- [41f612744f7e](https://github.com/snowarch/inir-hub/commit/41f612744f7e56ecba508516a22bd3643211f90a) — snowarch: chore(hub): take what was merged on github
- [03f06619a2b6](https://github.com/snowarch/inir-hub/commit/03f06619a2b6168cc6ebcaf62fdaaa7ed6534d4e) — snowarch: fix(nihil): the update&#x27;s details key shows whole
- [1c2800650422](https://github.com/snowarch/inir-hub/commit/1c2800650422a955786c8e3978bc3aed872082b5) — snowarch: chore(families): updates, vpn and app lists, on 3.3.4
- [37f855d32cd7](https://github.com/snowarch/inir-hub/commit/37f855d32cd74bca2ec764ad745c11e48ef0002a) — snowarch: chore(l10n): words shared with the vinyl player
- [f86721e36d2f](https://github.com/snowarch/inir-hub/commit/f86721e36d2fec1c85c5eaf811aaeac2ef79bf51) — snowarch: fix(families): list the update views, shorter vpn note
- [d6607bf1cb97](https://github.com/snowarch/inir-hub/commit/d6607bf1cb97e00f6b5618c3ad5b58b3ade19609) — Jeffer: feat(inir-cast): 1.0.3 — native ANSi family support and lifecycle hardening (#120)
- [7ae2bcddf8fa](https://github.com/snowarch/inir-hub/commit/7ae2bcddf8fa5627f1b06ee05f47462e02ec5c7d) — snowarch: fix(settings): a closing gallery no longer hangs the shell
- [9da98abb0c2b](https://github.com/snowarch/inir-hub/commit/9da98abb0c2b964805e48f041dda6230d193a4c2) — snowarch: fix(iris): cap the window title by the bar&#x27;s room
- [0ac3f81cfc5e](https://github.com/snowarch/inir-hub/commit/0ac3f81cfc5ea77cb2dd706ec4ec4c028fc57fe1) — snowarch: Merge remote-tracking branch &#x27;origin/prerelease&#x27; into prerelease
- [235dfad11196](https://github.com/snowarch/inir-hub/commit/235dfad11196569e1de4488e7bd05dbab1d62b42) — snowarch: chore(families): iris 2.33.191 and waffle 2.34.66
- [d7fb9c7d9ad5](https://github.com/snowarch/inir-hub/commit/d7fb9c7d9ad517ba92ae3dd0a0ac597905244aa1) — snowarch: fix(families): fuller and cleaner online wallpapers
- [1470001f93ac](https://github.com/snowarch/inir-hub/commit/1470001f93acfe5ab12ffc7f7929f53d36f4a3be) — snowarch: fix(families): fuller and cleaner online wallpapers
- [9eaf969b6e4c](https://github.com/snowarch/inir-hub/commit/9eaf969b6e4cbd26d81f5125cfad2cd2810ddec3) — snowarch: Merge remote-tracking branch &#x27;origin/main&#x27; into prerelease
- [300bac5942a4](https://github.com/snowarch/inir-hub/commit/300bac5942a456916ddc6cf29ab066a3f09fc281) — L T A R: fix(inircalendar): 1.0.6 — avoid Mesa vdrm noise in GOA sign-in and bound toast text (#122)
- [5beb1e7441b5](https://github.com/snowarch/inir-hub/commit/5beb1e7441b538a0bbf4b58b53d3f40bc6b933e4) — L T A R: fix(inircalendar): 1.0.7 — auto-wire NixOS GIO TLS modules and fallback on GOA status 0 (#123)

</details>

Local port contributors: Sayan Pal, carlos, methos28.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
