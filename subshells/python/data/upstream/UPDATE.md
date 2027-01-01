## Upstream update: python

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): [496ab4543fcb → 790b6ea37faa](https://github.com/ilyamiro/serpantinum/compare/496ab4543fcb83d07ff4200b2b774bd08b4b3155...790b6ea37faa65ae5cb457fbb5d1e3a17034390d)

**0 things Ryoku does not ship, 1 decision, 3 places to merge by hand in 3 files.** 46 port files touched, 1 overlap settled by the bot.

### Needs something Ryoku does not ship

Nothing new: no QML module, Quickshell configuration, program, Python package or service this port did not already use.

### What changes for people

- draw the widget editor look previews like the real editors
- bring back the classic widget editor as a choice in the settings and the plain empty state text
- add 2.8.4 release notes
- let plugins show a color setting as a row of color squares
- give the lock screen editor the zoomed-out view and the widget editor&#x27;s sidebar
- give the widget editor sidebar separate tabs, compact controls and previews on the wallpaper
- zoom the desktop out in the widget editor and show live widget previews in a sidebar
- keep lock screen widgets of listed plugins only
- allow plugin widgets on the lock screen
- Plus 9 fixes, such as: load web covers of a selected player through the shell&#x27;s downloader instead of Qt

### Decide

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `qml/singletons/audio/Lyrics.qml`: upstream changed the source of Ryoku adapter qml/singletons/audio/Lyrics.qml since 1fc3d8456e88: 1 line added, 1 line removed

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve python <file>`; it takes the paths of the decisions too.

- [ ] `qml/bar/faces/media/MediaFace.qml`: line 85
- [ ] `qml/plugins/ShellApi.qml`: line 14
- [ ] `qml/widgets/faces/visualizer/VisualizerFace.qml`: line 42

<details>
<summary>What upstream changed at each place</summary>

`qml/bar/faces/media/MediaFace.qml`

Line 85:

```diff
-    property string rawArtUrl: {
-        if (!targetPlayer) return "";
-        if (targetPlayer === MprisController.activePlayer) {
-            return MprisController.artUrl;
-        }
-        return targetPlayer.trackArtUrl || "";
-    }
+    property string rawArtUrl: MprisController.targetArtUrl
```

`qml/plugins/ShellApi.qml`

Line 14:

```diff
-    readonly property bool locked: ShellRouter.sessionLocked
+    readonly property bool locked: ShellRouter.sessionLocked && !root._onLockScreen
```

`qml/widgets/faces/visualizer/VisualizerFace.qml`

Line 42:

```diff
-        active: spectrumGate.active
+        active: spectrumGate.active || root.previewDemo
+        previewDemo: root.previewDemo
```


</details>


<details>
<summary>What upstream changed behind each adapter</summary>

`qml/singletons/audio/Lyrics.qml` (1fc3d8456e88)

```diff
@@ -479,7 +479,7 @@
             "title": root.trackTitle,
             "artist": root.trackArtist,
             "album": String((player && (player.trackAlbum || (player.metadata && player.metadata["xesam:album"]))) || ""),
-            "length": Number(player && player.length) || 0
+            "length": Number(MprisController.trackLength(player)) || 0
         };
     }
 
```


</details>

<details>
<summary>1 overlap settled by the bot</summary>

**upstream edited only lines that are gone from the port; Ryoku&#x27;s text stays**

- qml/bar/faces/media/MediaFace.qml:449


</details>

<details>
<summary>2 new files</summary>

- qml/guide/display/WidgetEditorPreview.qml
- qml/guide/display/WidgetEditorStyleCard.qml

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
<summary>Contributor credit: 23 upstream commits</summary>

- [6f3b72119637](https://github.com/ilyamiro/serpantinum/commit/6f3b72119637e2dd64f73532d0255a84ff6a3f8b) — ilyamiro: fix(inputs): draw Arabic, Hebrew, Indic, Thai, East Asian text and emoji correctly in text fields
- [26eefc898f8c](https://github.com/ilyamiro/serpantinum/commit/26eefc898f8cd1d26fc2fa0caa7a10e7c332eef0) — ilyamiro: feat(lock): allow plugin widgets on the lock screen
- [c3a1838525a5](https://github.com/ilyamiro/serpantinum/commit/c3a1838525a5766ce4ae61310a6e465693ddf82b) — ilyamiro: docs(plugins): describe widgets on the lock screen
- [5ce3dfc63ecb](https://github.com/ilyamiro/serpantinum/commit/5ce3dfc63ecbcb734cc8bf9a590f94fce93149e1) — ilyamiro: feat(presets-worker): keep lock screen widgets of listed plugins only
- [845ee667538d](https://github.com/ilyamiro/serpantinum/commit/845ee667538dbcdabc39c85f1993cc13338cc886) — ilyamiro: fix(widgets): wrap the settings of a widget in the editors when they do not fit on the screen
- [38251d7d0f7f](https://github.com/ilyamiro/serpantinum/commit/38251d7d0f7f9870e219ad26770cb8fc56062e4c) — ilyamiro: fix(lock): keep plugin settings, clicks and keyboard focus from breaking the lock screen and its editor
- [2f92e18cebd4](https://github.com/ilyamiro/serpantinum/commit/2f92e18cebd4912095c93610fb543eb3d115ad1b) — ilyamiro: fix(presets): wait for slow widgets before taking the preview picture
- [351f5206bc08](https://github.com/ilyamiro/serpantinum/commit/351f5206bc08d3c255b297f2211342bda9b11a83) — ilyamiro: chore: pin serpantinum-core 0.13.6
- [b6e5d29c3e74](https://github.com/ilyamiro/serpantinum/commit/b6e5d29c3e74c66660785e33fa9e444302f378af) — ilyamiro: chore(plugins): check marketplace plugins with core 0.13.6
- [e9397c37e703](https://github.com/ilyamiro/serpantinum/commit/e9397c37e703b56cec6b03d491c82d4cf6e04f30) — ilyamiro: feat(widgets): zoom the desktop out in the widget editor and show live widget previews in a sidebar
- [c06219ebaf2d](https://github.com/ilyamiro/serpantinum/commit/c06219ebaf2df6d1d9e89646f5290bee984afd4a) — ilyamiro: feat(widgets): give the widget editor sidebar separate tabs, compact controls and previews on the wallpaper
- [c1ab5df46a76](https://github.com/ilyamiro/serpantinum/commit/c1ab5df46a76cf8b702a4ddbda1bc15150b33794) — ilyamiro: fix(widgets): enlarge the widget editor sidebar and its controls
- [26fe7267a332](https://github.com/ilyamiro/serpantinum/commit/26fe7267a332ab2e07c4fc7ff4ca859dbddc6b92) — ilyamiro: feat(lock): give the lock screen editor the zoomed-out view and the widget editor&#x27;s sidebar
- [957e74225a1f](https://github.com/ilyamiro/serpantinum/commit/957e74225a1f58252e8ad9051a49417b8da06a8e) — ilyamiro: fix(lock): keep the lock screen editor&#x27;s buttons readable with liquid glass
- [7a2c7e6f84d9](https://github.com/ilyamiro/serpantinum/commit/7a2c7e6f84d9fc31b421e1a56cbd48937a1e1286) — ilyamiro: feat(plugins): let plugins show a color setting as a row of color squares
- [6f6b92664114](https://github.com/ilyamiro/serpantinum/commit/6f6b92664114d2674ac39e9ff2c8c84d5ccd9427) — ilyamiro: fix(plugins): center the ring of the color squares in the widget editor and give them the bar&#x27;s shape
- [3a5f32734790](https://github.com/ilyamiro/serpantinum/commit/3a5f32734790b4ef0d9d49dde4b7310e856a771e) — ilyamiro: chore(install): raise the system revision for the Qt image formats package
- [242c98606c5d](https://github.com/ilyamiro/serpantinum/commit/242c98606c5d527797555f31de77321541a039a6) — ilyamiro: feat(whatsnew): add 2.8.4 release notes
- [6dd3cd611f21](https://github.com/ilyamiro/serpantinum/commit/6dd3cd611f2165669217b1d5bc5effbda54c6bc4) — ilyamiro: chore: release 2.8.4
- [342a71e69534](https://github.com/ilyamiro/serpantinum/commit/342a71e69534b403d9242194f7114ef911154db4) — ilyamiro: fix(media): show an unknown length as --:-- instead of a huge number and don&#x27;t seek on it (#760)
- [228ead9a467c](https://github.com/ilyamiro/serpantinum/commit/228ead9a467cfc1739fbf2cef1d201cbd813f029) — ilyamiro: feat(widgets): bring back the classic widget editor as a choice in the settings and the plain empty state text
- [248ce7043473](https://github.com/ilyamiro/serpantinum/commit/248ce7043473cf8fd5bfc4dc6730ba2c0c479613) — ilyamiro: feat(widgets): draw the widget editor look previews like the real editors
- [790b6ea37faa](https://github.com/ilyamiro/serpantinum/commit/790b6ea37faa65ae5cb457fbb5d1e3a17034390d) — ilyamiro: fix(media): load web covers of a selected player through the shell&#x27;s downloader instead of Qt

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
