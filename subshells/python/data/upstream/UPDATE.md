## Upstream update: python

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): [492ed93fbf57 → b7a5dbccc7ac](https://github.com/ilyamiro/serpantinum/compare/492ed93fbf57f8d4d0cf8a30ff07c51e97010511...b7a5dbccc7ac7a46183e669310bd9b82f13116f7)

**3 things Ryoku does not ship, 12 decisions, 177 places to merge by hand in 83 files, 5 problems to fix.** 361 port files touched, 33 overlaps settled by the bot.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] programs `audio_ctl`, `serpantinum-audio`, used by qml/media/equalizer.sh
- [ ] program `serpantinum-core`, used by qml/notifications/NotificationManager.qml, qml/singletons/audio/Lyrics.qml

### What changes for people

- style and accent color settings for the privacy indicator
- privacy indicator module showing which apps use the camera and microphone (#741)
- show download progress in the preset install popup
- show caps lock, num lock, airplane mode and keyboard layout in the vertical OSD
- describe the temperature slider as night warmth in auto mode in every language
- keep the temperature slider visible in auto mode so the night temperature can be adjusted
- show a compact Serpantinum logo in the fastfetch theme
- delete user presets on ban and add admin ban UI
- add 2.7.4 release notes
- add translated --help to every command that never runs the command
- add timer, stopwatch and pomodoro CLI commands
- add hand-drawn Christmas decorations to the homepage logo
- ... and 55 more. The full list is in `data/upstream/report.json`.
- Plus 154 fixes, such as: refresh the GitHub widget when it comes into view with data over an hour old

### Decide

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target updater in src/quickshell/singletons/system/Updater.qml
- [ ] IPC target timer in qml/singletons/system/FocusTimer.qml

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/singletons/info/SysData.qml` lacks formatGb
- [ ] `qml/singletons/system/Brightness.qml` lacks available, isBacklight
- [ ] `qml/singletons/system/Caching.qml` lacks fileUrl, qsDir, serpantinumDir
- [ ] `qml/singletons/system/Updater.qml` lacks errorCode, errorMessage, formatReason, kind, openLog, openTerminalUpdate, progress, reasons, restartToUpdate, retry, state, terminalMissing
- [ ] `qml/singletons/theme/ThemeBackend.qml` lacks accentColor, isAccentValue

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/singletons/audio/LyricsMatch.js`

**Not allowed by the store's checks**

- [ ] `qml/assets/languages/en.json`, `qml/assets/themes/Nightfox.json`, `qml/widgets/WidgetRegistry.qml`: Ryoku&#x27;s themes and widgets can no longer be read from it: src/quickshell/widgets/WidgetRegistry.qml: types.visualizer: unrecognised key &#x27;defaultWidthRatio&#x27;
- [ ] `qml/reusables/display/GlassFill.qml`: repeating 450 ms Timer whose running (!rt.ready &amp;&amp; rt.resolveAttempts &lt; 24) is not bound to visibility or activity

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve python <file>`; it takes the paths of the decisions too.

- [ ] `qml/assets/languages/de.json`: line 613
- [ ] `qml/assets/languages/es.json`: line 613
- [ ] `qml/assets/languages/fr.json`: line 613
- [ ] `qml/assets/languages/it.json`: line 613
- [ ] `qml/assets/languages/nl.json`: line 613
- [ ] `qml/assets/languages/pl.json`: line 1957
- [ ] `qml/assets/languages/pt.json`: line 613
- [ ] `qml/assets/languages/ru.json`: line 613
- [ ] `qml/assets/languages/ua.json`: line 613
- [ ] `qml/bar/Bar.qml`: line 188, 364
- [ ] `qml/bar/BarModuleRegistry.qml`: line 381
- [ ] `qml/bar/faces/bat/BatFace.qml`: line 45, 58
- [ ] `qml/bar/faces/focus/FocusFace.qml`: line 20
- [ ] `qml/bar/faces/info/InfoFace.qml`: line 26, 104
- [ ] `qml/bar/faces/kb/KbFace.qml`: line 23
- [ ] `qml/bar/faces/media/MediaFace.qml`: line 106
- [ ] `qml/bar/faces/sysmon/SysMonFace.qml`: line 98
- [ ] `qml/bar/faces/timedate/MaterialFace.qml`: line 24
- [ ] `qml/bar/faces/vis/VisFace.qml`: line 19
- [ ] `qml/bar/faces/vol/VolFace.qml`: line 22
- [ ] `qml/bar/faces/wifi/WifiFace.qml`: line 34
- [ ] `qml/calendar/CalendarPopup.qml`: 5 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/dock/PythonDock.qml`: line 35, 40, 858
- [ ] `qml/guide/AboutTab.qml`: line 86, 429, 445, 449, 462
- [ ] `qml/guide/GuidePopup.qml`: line 840, 846, 1259
- [ ] `qml/guide/OnScreenDisplayTab.qml`: 5 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/guide/WelcomeTab.qml`: line 83
- [ ] `qml/guide/bar/general/BarGeneralState.qml`: line 233
- [ ] `qml/guide/bar/modules/BarModuleStyleCard.qml`: line 54
- [ ] `qml/guide/general/GeneralLocationSection.qml`: line 64
- [ ] `qml/guide/general/GeneralTab.qml`: line 31, 40
- [ ] `qml/guide/notifications/NotificationPositionRow.qml`: 5 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/guide/notifications/SoundPicker.qml`: line 120
- [ ] `qml/guide/theme/ThemeAppearanceSection.qml`: line 72
- [ ] `qml/guide/theme/ThemePresetsSection.qml`: line 136
- [ ] `qml/guide/theme/ThemeTab.qml`: line 31
- [ ] `qml/guide/theme/ThemeTabState.qml`: line 171, 204, 211
- [ ] `qml/guide/wellbeing/WellbeingBottomPanel.qml`: line 221
- [ ] `qml/guide/wellbeing/WellbeingMidRow.qml`: line 207
- [ ] `qml/guide/wellbeing/WellbeingState.qml`: line 355, 362
- [ ] `qml/media/MusicBottomHeader.qml`: line 201
- [ ] `qml/media/MusicCover.qml`: line 150, 296
- [ ] `qml/media/MusicEqView.qml`: line 145, 179, 340, 367, 444
- [ ] `qml/media/MusicEqualizerState.qml`: line 62, 66, 128, 141, 151, 161, 175, 180, 184, 236
- [ ] `qml/media/art_fetch.sh`: line 3
- [ ] `qml/media/equalizer.sh`: line 3, 26, 48, 313, 316
- [ ] `qml/network/NetworkCardLayer.qml`: line 241
- [ ] `qml/network/NetworkCoreLayer.qml`: 4 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/network/NetworkPopup.qml`: line 288, 441, 1078, 1087, 1752
- [ ] `qml/notifications/Notification.qml`: 6 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/notifications/NotificationManager.qml`: line 420, 602
- [ ] `qml/popouts/Osd.qml`: line 417
- [ ] `qml/quickactions/Floating.qml`: line 155
- [ ] `qml/quickactions/actions/DrawAction.qml`: line 1105, 1259
- [ ] `qml/reusables/behavior/Draggable.qml`: 3 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/reusables/display/FlipIcon.qml`: line 40
- [ ] `qml/reusables/display/MarqueeText.qml`: 1 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/reusables/display/NotificationBox.qml`: 4 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/reusables/display/WallpaperBlur.qml`: line 33, 36, 38, 42, 67, 72, 156, 169, 178, 208, 218, 238, 287, 352
- [ ] `qml/reusables/display/focustimer/FocusPomodoroPanel.qml`: line 73
- [ ] `qml/reusables/guide/SettingsRow.qml`: line 488
- [ ] `qml/reusables/inputs/LyricsPicker.qml`: 3 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/reusables/inputs/NumberSelector.qml`: 1 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/reusables/media/LyricsView.qml`: line 45
- [ ] `qml/reusables/media/Visualizer.qml`: line 90
- [ ] `qml/singletons/system/I18n.qml`: line 10
- [ ] `qml/singletons/widgetcontrols/DockAppMenuController.qml`: line 36, 58, 62
- [ ] `qml/singletons/widgetcontrols/OsdController.qml`: line 118
- [ ] `qml/singletons/widgetcontrols/ShellRouter.qml`: line 59
- [ ] `qml/volume/VolumePopup.qml`: 7 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/widgets/faces/battery/BatteryFace.qml`: line 100
- [ ] `qml/widgets/faces/clock/ClockFaceMaterialLumen.qml`: line 81
- [ ] `qml/widgets/faces/github/GithubFace.qml`: 3 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/widgets/faces/image/ImageFaceBase.qml`: line 52
- [ ] `qml/widgets/faces/music/MusicFace.qml`: line 46
- [ ] `qml/widgets/faces/music/MusicFaceLyrics.qml`: line 87, 99
- [ ] `qml/widgets/faces/music/MusicFaceLyricsSimple.qml`: line 38, 106
- [ ] `qml/widgets/faces/music/MusicFaceRound.qml`: line 202
- [ ] `qml/widgets/faces/notes/NotesFace.qml`: line 526, 752
- [ ] `qml/widgets/faces/text/TextFace.qml`: line 35, 50
- [ ] `qml/widgets/faces/usage/UsageFaceBase.qml`: line 42
- [ ] `qml/widgets/faces/usage/UsageFaceCircleBase.qml`: line 40
- [ ] `qml/widgets/faces/user/UserFaceMaterial.qml`: line 28, 61

<details>
<summary>What upstream changed at each place</summary>

`qml/assets/languages/de.json`

Line 613:

```diff
-        "usage": "Systemauslastung"
+        "usage": "Systemauslastung",
+        "microphone": "Mikrofon",
+        "dock": "Dock",
+        "privacy": "Datenschutzanzeige"
```

`qml/assets/languages/es.json`

Line 613:

```diff
-        "usage": "Uso del sistema"
+        "usage": "Uso del sistema",
+        "microphone": "Micrófono",
+        "dock": "Dock",
+        "privacy": "Indicador de privacidad"
```

`qml/assets/languages/fr.json`

Line 613:

```diff
-        "usage": "Utilisation du système"
+        "usage": "Utilisation du système",
+        "microphone": "Microphone",
+        "dock": "Dock",
+        "privacy": "Indicateur de confidentialité"
```

`qml/assets/languages/it.json`

Line 613:

```diff
-        "usage": "Utilizzo del sistema"
+        "usage": "Utilizzo del sistema",
+        "microphone": "Microfono",
+        "dock": "Dock",
+        "privacy": "Indicatore della privacy"
```

`qml/assets/languages/nl.json`

Line 613:

```diff
-        "usage": "Systeemgebruik"
+        "usage": "Systeemgebruik",
+        "microphone": "Microfoon",
+        "dock": "Dock",
+        "privacy": "Privacy-indicator"
```

`qml/assets/languages/pl.json`

Line 1957:

```diff
-        "usage": "Użycie systemu"
+        "usage": "Użycie systemu",
+        "microphone": "Mikrofon",
+        "dock": "Dok",
+        "privacy": "Wskaźnik prywatności"
```

`qml/assets/languages/pt.json`

Line 613:

```diff
-        "usage": "Uso do sistema"
+        "usage": "Uso do sistema",
+        "microphone": "Microfone",
+        "dock": "Dock",
+        "privacy": "Indicador de privacidade"
```

`qml/assets/languages/ru.json`

Line 613:

```diff
-        "usage": "Использование системы"
+        "usage": "Использование системы",
+        "microphone": "Микрофон",
+        "dock": "Док",
+        "privacy": "Индикатор приватности"
```

`qml/assets/languages/ua.json`

Line 613:

```diff
-        "usage": "Використання системи"
+        "usage": "Використання системи",
+        "microphone": "Мікрофон",
+        "dock": "Док",
+        "privacy": "Індикатор приватності"
```

`qml/bar/Bar.qml`

Line 188:

```diff
                         readonly property bool trayMenuHovered: TrayMenuController.isVisible && TrayMenuController.menuHovered && TrayMenuController.screen === barWindowRoot.screen
-                        readonly property bool pointerInside: barHover.hovered || trayMenuHovered
+                        readonly property bool privacyMenuHovered: PrivacyMenuController.isVisible && PrivacyMenuController.menuHovered && PrivacyMenuController.screen === barWindowRoot.screen
+                        readonly property bool barDockMenuOpen: DockAppMenuController.isVisible && DockAppMenuController.source === "bardock" && (!DockAppMenuController.screen || !barWindowRoot.scree
+                        readonly property bool pointerInside: barHover.hovered || trayMenuHovered || privacyMenuHovered || barDockMenuOpen
```

Line 364:

```diff
                             watchChanges: true
+                            printErrors: false
                             onFileChanged: reload()
```

`qml/bar/BarModuleRegistry.qml`

Line 381:

```diff
+        "wellbeing": {
+            name: I18n.t("guide.bar.modules.wellbeing", "Wellbeing"),
+            icon: "󰄉",
+            defaultVariant: "pill",
+            styleKey: "wellbeingStyle",
+            accent: "teal",
+            z: 1,
+            aliases: [],
+            groupable: true,
+            defaultZone: "right",
+            expandGroupCross: true,
+            face: "faces/wellbeing/WellbeingFace.qml",
+            variants: {
+                "pill": {
+                    id: "pill",
+                    name: I18n.t("guide.bar.wellbeing.style.name.pill", "Pill"),
+                    desc: I18n.t("guide.bar.wellbeing.style.pill", "Screen time with a progress line on a pill"),
+                    icon: "󰄉",
+                    face: "faces/wellbeing/WellbeingFace.qml"
+                },
+                "text": {
+                    id: "text",
+                    name: I18n.t("guide.bar.wellbeing.style.name.text", "Text"),
+                    desc: I18n.t("guide.bar.wellbeing.style.text", "Screen time with a progress line, no background"),
+                    icon: "󰄉",
+                    face: "faces/wellbeing/WellbeingFace.qml"
+                },
+                "circle": {
+                    id: "circle",
+                    name: I18n.t("guide.bar.wellbeing.style.name.circle", "Circle"),
+                    desc: I18n.t("guide.bar.wellbeing.style.circle", "Progress ring around the screen time icon"),
+                    icon: "󰄉",
+                    face: "faces/wellbeing/WellbeingFace.qml"
+                },
+                "wave": {
+                    id: "wave",
+                    name: I18n.t("guide.bar.wellbeing.style.name.wave", "Wave"),
+                    desc: I18n.t("guide.bar.wellbeing.style.wave", "Wavy progress ring around the screen time icon"),
+                    icon: "󰄉",
+                    face: "faces/wellbeing/WellbeingFace.qml"
...
```

`qml/bar/faces/bat/BatFace.qml`

Line 45:

```diff
 
+    readonly property bool waveAllowed: root.visible && !root.isDesktop && !root.isChristmasStyle && root.batStyle !== "text" && (typeof batPill !== "undefined" && batPill ? (batPill.fillRatio > 0.0 
+
     NumberAnimation {
```

Line 58:

```diff
         loops: Animation.Infinite
-        running: root.visible && (!root.isDesktop) && root.batStyle !== "text" && (typeof batPill !== "undefined" && batPill ? (batPill.fillRatio > 0.0 && batPill.fillRatio < 1.0) : false) && root.is
+        running: root.waveAllowed && root.isActivelyCharging
     }
     onIsChargingChanged: {
-        if (isCharging && visible && !isDesktop && root.batStyle !== "text" && typeof batPill !== "undefined" && batPill && batPill.fillRatio > 0.0 && batPill.fillRatio < 1.0) {
+        if (isCharging && root.waveAllowed) {
             waveAnimation.start();
 
-    onVisibleChanged: {
-        if (!visible) {
+    onWaveAllowedChanged: {
+        if (!root.waveAllowed) {
             waveAnimation.stop();
             waveSettleTimer.stop();
-        } else if (isActivelyCharging && !isDesktop && root.batStyle !== "text" && typeof batPill !== "undefined" && batPill && batPill.fillRatio > 0.0 && batPill.fillRatio < 1.0) {
+        } else if (root.isActivelyCharging) {
             waveAnimation.start();
```

`qml/bar/faces/focus/FocusFace.qml`

Line 20:

```diff
         target: CurrentFocus
-        wanted: root.moduleActive
+        wanted: !root.isPreview && root.moduleActive
     }
 
-    readonly property string displayText: CurrentFocus.displayText
-    readonly property bool isFocused: CurrentFocus.isFocused
+    readonly property string displayText: isPreview ? "Serpantinum" : CurrentFocus.displayText
+    readonly property string appClass: isPreview ? "serpantinum" : CurrentFocus.appClass
+    readonly property bool isFocused: isPreview ? true : CurrentFocus.isFocused
```

`qml/bar/faces/info/InfoFace.qml`

Line 26:

```diff
-    readonly property color greenColor: (typeof ThemeBackend !== "undefined" && ThemeBackend.green !== undefined) ? ThemeBackend.green : Qt.rgba(166/255, 227/255, 161/255, 1.0)
+    readonly property color greenColor: (ThemeBackend.green !== undefined) ? ThemeBackend.green : Qt.rgba(166/255, 227/255, 161/255, 1.0)
```

Line 104:

```diff
-                        running: root.isRecording
+                        running: root.isRecording && root.visible && root.moduleActive && root.barShown
```

`qml/bar/faces/kb/KbFace.qml`

Line 23:

```diff
+    readonly property bool skipIntroAnim: root.isPreview || (activeTarget ? activeTarget.skipIntroAnim === true : false)
     readonly property string kbLayout: KeyboardLayout.layout
```

`qml/bar/faces/media/MediaFace.qml`

Line 106:

```diff
+    readonly property string miniTimeText: {
+        if (isPreview) return showRemaining ? "-02:18" : "01:24";
+        if (!isMediaActive || !progressPlayer) return "--:--";
+        let pos = MprisController.livePosition;
+        let len = progressPlayer.length;
+        if (showRemaining && len > 0) return "-" + MprisController.formatTime(len - pos);
+        return MprisController.formatTime(pos);
+    }
+
+    TextMetrics {
+        id: miniTimeMetrics
+        font.family: ThemeBackend.fontFamily
+        font.weight: Font.Bold
+        font.pixelSize: root.miniFontSize
+        text: root.miniTimeText.replace(/[0-9]/g, "0")
+    }
+
     property real colWidth: s(configuredWidth - (isCompact ? 4 : 0))
```

`qml/bar/faces/sysmon/SysMonFace.qml`

Line 98:

```diff
-        property real animValue: initAnimTrigger ? value : 0
-        Behavior on animValue { NumberAnimation { duration: 600; easing.type: Easing.OutQuint } }
+        readonly property real targetValue: initAnimTrigger ? value : 0
+        property real animValue: 0
+
+        function isSettled() {
+            return Math.abs(targetValue - animValue) * Math.PI * root.circleSize < 0.05;
+        }
+
+        NumberAnimation {
+            id: valueAnim
+            target: circleRoot
+            property: "animValue"
+            duration: 600
+            easing.type: Easing.OutQuint
+        }
+
+        onTargetValueChanged: {
+            valueAnim.stop();
+            if (isSettled()) {
+                animValue = targetValue;
+                return;
+            }
+            valueAnim.to = targetValue;
+            valueAnim.start();
+        }
+
+        onAnimValueChanged: {
+            if (valueAnim.running && isSettled()) valueAnim.complete();
+        }
+
+        Component.onCompleted: {
+            valueAnim.stop();
+            animValue = targetValue;
+        }
```

`qml/bar/faces/timedate/MaterialFace.qml`

Line 24:

```diff
         id: clockFontLoader
-        source: (typeof Caching !== "undefined" && Caching.serpantinumDir && Caching.serpantinumDir !== "")
+        source: (Caching.serpantinumDir && Caching.serpantinumDir !== "")
             ? ("file://" + Caching.serpantinumDir + "/assets/fonts/GoogleSansFlex.ttf")
```

`qml/bar/faces/vis/VisFace.qml`

Line 19:

```diff
-    property bool isVisVisible: moduleActive && showLayout
+    property bool isVisVisible: moduleActive && showLayout && root.visible
     property bool isFaceVisible: showLayout
```

`qml/bar/faces/vol/VolFace.qml`

Line 22:

```diff
-    property string volStyle: String(readSetting("volStyle", "vol.style", "button"))
-    property bool showIcon: Boolean(readSetting("volShowIcon", "vol.showIcon", true))
-    property bool showPercent: Boolean(readSetting("volShowPercent", "vol.showPercent", true))
+    readonly property color moduleAccent: themeAccent(moduleKey)
+
+    property string volStyle: String(readSetting(moduleKey + "Style", moduleKey + ".style", "button"))
+    property bool showIcon: Boolean(readSetting(moduleKey + "ShowIcon", moduleKey + ".showIcon", true))
+    property bool showPercent: Boolean(readSetting(moduleKey + "ShowPercent", moduleKey + ".showPercent", true))
+    property real lineThickness: Number(readSetting(moduleKey + "LineThickness", moduleKey + ".lineThickness", 2))
+    readonly property bool isWaveStyle: volStyle === "wave"
+    readonly property bool isCircleStyle: volStyle === "circle" || isWaveStyle
```

The other places are in `data/upstream/conflicts.json`.

</details>

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] tools/behaviour-allowlist.json: entry subshells/python timer qml/widgets/faces/notes/NotesFace.qml Timer@​1 matches nothing
- [ ] subshells/python/qml/guide/display/DisplayWidgetsState.qml:159: &#x27;Qt.resolvedUrl(&quot;../../widgets/&quot; + v.file)&#x27; may load each of qml/widgets/faces/calendar/CalendarCookie.qml, qml/widgets/faces/calendar/CalendarFace.qml and 19 more, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27; and 8 more does not hold
- [ ] subshells/python/qml/guide/display/DisplayWidgetsState.qml:164: &#x27;Qt.resolvedUrl(&quot;../../widgets/faces/&quot; + cap + &quot;Face.qml&quot;)&#x27; may load each of qml/widgets/faces/calendar/CalendarFace.qml, qml/widgets/faces/uptime/UptimeFace.qml and 1 more, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27; and 8 more does not hold
- [ ] subshells/python/qml/guide/display/SavePresetPopup.qml:117: &#x27;Qt.resolvedUrl(&quot;../../widgets/&quot; + v.file)&#x27; may load each of qml/widgets/faces/calendar/CalendarCookie.qml, qml/widgets/faces/calendar/CalendarFace.qml and 19 more, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27; and 8 more does not hold
- [ ] subshells/python/qml/guide/display/SavePresetPopup.qml:122: &#x27;Qt.resolvedUrl(&quot;../../widgets/faces/&quot; + cap + &quot;Face.qml&quot;)&#x27; may load each of qml/widgets/faces/calendar/CalendarFace.qml, qml/widgets/faces/uptime/UptimeFace.qml and 1 more, which part &#x27;bar&#x27;, &#x27;clipboard/python-clipboard&#x27; and 8 more does not hold

### Warnings

- Upstream changed the source of Ryoku adapter qml/panels/Host.qml: src/quickshell/Main.qml (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/dock/qmldir: src/quickshell/bar/faces/dock/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/focus/qmldir: src/quickshell/bar/faces/focus/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/vol/qmldir: src/quickshell/bar/faces/vol/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/workspaces/qmldir: src/quickshell/bar/faces/workspaces/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/guide/bar/modules/qmldir: src/quickshell/guide/bar/modules/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/qmldir: src/quickshell/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/reusables/qmldir: src/quickshell/reusables/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/singletons/audio/Spectrum.qml: src/quickshell/singletons/audio/Spectrum.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/environment/Gamma.qml: src/quickshell/singletons/environment/Gamma.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/environment/Location.qml: src/quickshell/singletons/environment/Location.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/environment/Weather.qml: src/quickshell/singletons/environment/Weather.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/info/SysData.qml: src/quickshell/singletons/info/SysData.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Brightness.qml: src/quickshell/singletons/system/Brightness.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Caching.qml: src/quickshell/singletons/system/Caching.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Compositor.qml: src/quickshell/singletons/system/Compositor.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Config.qml: src/quickshell/singletons/system/Config.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Connectivity.qml: src/quickshell/singletons/system/Connectivity.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Updater.qml: src/quickshell/singletons/system/Updater.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/theme/ThemeBackend.qml: src/quickshell/singletons/theme/ThemeBackend.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/calendar/qmldir: src/quickshell/widgets/faces/calendar/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/christmas/qmldir: src/quickshell/widgets/faces/christmas/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/github/qmldir: src/quickshell/widgets/faces/github/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/music/qmldir: src/quickshell/widgets/faces/music/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/qmldir: src/quickshell/widgets/faces/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/uptime/qmldir: src/quickshell/widgets/faces/uptime/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/video/qmldir: src/quickshell/widgets/faces/video/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/weather/qmldir: src/quickshell/widgets/faces/weather/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/wellbeing/qmldir: src/quickshell/widgets/faces/wellbeing/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/caching.sh: src/scripts/caching.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/cli_help.sh: src/scripts/cli_help.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/config.sh: src/scripts/config.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/gamma.sh: src/scripts/gamma.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/i18n.sh: src/scripts/i18n.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/migrate_cliphist.sh: src/scripts/migrate_cliphist.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/migrate_easyeffects.sh: src/scripts/migrate_easyeffects.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/migrate_niri_overview.sh: src/scripts/migrate_niri_overview.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/qs_manager.sh: src/scripts/qs_manager.sh (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/system/camera_watch.py: src/scripts/system/camera_watch.py (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/scripts/system/power.sh: src/scripts/system/power.sh (Ryoku adapter (protected in schema 1).)
- ... and 20 more. The full list is in `data/upstream/report.json`.

<details>
<summary>33 overlaps settled by the bot</summary>

**upstream edited lines Ryoku had removed; they stay out**

- qml/bar/Bar.qml:102
- qml/guide/theme/ThemeTabState.qml:294
- qml/network/NetworkPopup.qml:612
- qml/reusables/display/MaterialDigitGrid.qml:151
- qml/reusables/display/WallpaperBlur.qml:58
- qml/reusables/inputs/MonitorSelector.qml:123
- qml/singletons/widgetcontrols/OsdController.qml:54

**both sides changed different words**

- qml/guide/AboutTab.qml:490
- qml/guide/AboutTab.qml:573
- qml/media/MusicAudioView.qml:211
- qml/media/MusicAudioView.qml:287
- qml/media/MusicCover.qml:143
- qml/media/MusicEqView.qml:252
- qml/media/MusicPlayerState.qml:195
- qml/notifications/styles/MaterialDecor.qml:107
- qml/notifications/types/Screenshot.qml:29
- qml/quickactions/actions/DrawAction.qml:805
- qml/reusables/display/WallpaperBlur.qml:114
- qml/reusables/display/WallpaperBlur.qml:124
- qml/reusables/inputs/Dropdown.qml:402
- qml/reusables/inputs/Dropdown.qml:725
- qml/reusables/inputs/Input.qml:267
- qml/widgets/faces/battery/BatteryFace.qml:121
- qml/widgets/faces/music/MusicFace.qml:97
- qml/widgets/faces/music/MusicFaceLyrics.qml:219
- qml/widgets/faces/user/UserFace.qml:32
- qml/widgets/faces/weather/WeatherFaceCompact.qml:40
- qml/widgets/faces/weather/WeatherFaceFull.qml:168
- qml/widgets/faces/weather/WeatherFaceRound.qml:60

**only the spacing differs**

- qml/guide/wellbeing/WellbeingBottomPanel.qml:280
- qml/notifications/styles/MaterialDecor.qml:97
- qml/reusables/inputs/Input.qml:348

**both sides&#x27; import changes are in**

- qml/notifications/NotificationManager.qml:6


</details>

<details>
<summary>42 new files</summary>

- qml/assets/languages/bn.json
- qml/assets/shaders/widgets/focus_prism.frag
- qml/assets/shaders/widgets/focus_prism.frag.qsb
- qml/bar/faces/dock/BarDockButton.qml
- qml/bar/faces/dock/BarDockFace.qml
- qml/bar/faces/focus/DefaultFace.qml
- qml/bar/faces/focus/PrismFace.qml
- qml/bar/faces/mic/MicFace.qml
- qml/bar/faces/privacy/PrivacyFace.qml
- qml/bar/faces/wellbeing/WellbeingFace.qml
- qml/bar/faces/workspaces/SteppedMotion.qml
- qml/guide/bar/modules/BarDockAppPicker.qml
- qml/guide/bar/modules/BarDockAppsEditor.qml
- qml/guide/bar/modules/BarDockCard.qml
- qml/guide/bar/modules/BarWellbeingCard.qml
- qml/notifications/types/Bluetooth.qml
- qml/popouts/PrivacyPopout.qml
- qml/reusables/display/WallpaperLayerProvider.qml
- qml/reusables/inputs/AccentSelector.qml
- qml/reusables/inputs/ColorPicker.qml
- qml/reusables/inputs/ColorPickerPopup.qml
- qml/singletons/info/ScreenTime.qml
- qml/singletons/system/DirState.js
- qml/singletons/system/Privacy.qml
- qml/singletons/widgetcontrols/PrivacyMenuController.qml
- qml/widgets/faces/calendar/CalendarCookie.qml
- qml/widgets/faces/calendar/CalendarFace.qml
- qml/widgets/faces/calendar/CalendarFaceMonth.qml
- qml/widgets/faces/christmas/WidgetCardDecor.qml
- qml/widgets/faces/github/GithubData.qml
- qml/widgets/faces/github/GithubFaceCompact.qml
- qml/widgets/faces/music/MusicFaceCover.qml
- qml/widgets/faces/uptime/UptimeFace.qml
- qml/widgets/faces/video/VideoFaceBase.qml
- qml/widgets/faces/video/VideoFaceRect.qml
- qml/widgets/faces/video/VideoFaceRound.qml
- qml/widgets/faces/video/VideoFaceRounded.qml
- qml/widgets/faces/weather/WeatherFaceMaterial.qml
- qml/widgets/faces/wellbeing/WellbeingFace.qml
- qml/widgets/faces/wellbeing/WellbeingFaceCircle.qml
- qml/widgets/faces/wellbeing/WellbeingFaceCompact.qml
- qml/widgets/faces/wellbeing/WellbeingFaceWeek.qml

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- src/quickshell/reusables/inputs/TimeSelector.qml: 4 added or changed, 4 removed or changed
- src/quickshell/singletons/system/FocusTimer.qml: 1 added or changed, 0 removed or changed
- src/quickshell/singletons/system/Updater.qml: 1 added or changed, 0 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 348 upstream commits</summary>

- [decff4a8f1a7](https://github.com/ilyamiro/serpantinum/commit/decff4a8f1a75095ed26449d7cc7ea2a9aeaa86a) — ilyamiro: feat(widgets): opacity slider fades only the widget background
- [e1a1776fa254](https://github.com/ilyamiro/serpantinum/commit/e1a1776fa254bd8b578341f3a13c84ae894dd86f) — ilyamiro: feat(bar): microphone module, circle volume style and ring thickness setting
- [755e159602b3](https://github.com/ilyamiro/serpantinum/commit/755e159602b3b0cd30a7639841d5b58cfacdfcb5) — Goutham Krishna: fix(network): respect the selected tab when opening popup (#656)
- [486675652260](https://github.com/ilyamiro/serpantinum/commit/486675652260c9ea86056f23303b3092657fc3af) — ilyamiro: feat(bar): wave style for the volume and microphone modules
- [34dff0ffad42](https://github.com/ilyamiro/serpantinum/commit/34dff0ffad425eeef6fb5289ba8c8e26173cd68d) — ilyamiro: feat(media): add mini bar style with accent pill, album art and playback time
- [f24267b60052](https://github.com/ilyamiro/serpantinum/commit/f24267b60052690926173c6ee879568f0569f294) — ilyamiro: feat(bar): wellbeing screen time module with pill, text, circle and wave styles
- [f6bfee59ba48](https://github.com/ilyamiro/serpantinum/commit/f6bfee59ba483aa66a7a6bc8d3650028fb3dcbb9) — ilyamiro: feat(bar): ring thickness setting for the wellbeing module
- [c3b15af7a9ef](https://github.com/ilyamiro/serpantinum/commit/c3b15af7a9ef1d528a32fdc8e045891a4293352b) — ilyamiro: feat(bar): custom accent colors with a reusable color picker supporting hex, RGB and HSL
- [d677af94639b](https://github.com/ilyamiro/serpantinum/commit/d677af94639baebf778a7c1d88bfe271d6f257bc) — ilyamiro: perf(wallpaper): load cached thumbnails in grid and gallery cards and sharpen the selected gallery card
- [39664d3a6e97](https://github.com/ilyamiro/serpantinum/commit/39664d3a6e974c60466c3d4b39320ea105cc8d0f) — ilyamiro: fix(wallpaper): focus the first item when the current wallpaper is not in the wallpaper folder
- [f300b79bd44e](https://github.com/ilyamiro/serpantinum/commit/f300b79bd44e6f58ff4ac008c74778e48d12b75f) — ilyamiro: feat(update): add update engine foundation with object store and versioned trees
- [fd9197b36316](https://github.com/ilyamiro/serpantinum/commit/fd9197b363167566c5daed8bcb1828e9d3ee05ed) — ilyamiro: feat(release): build and attach an update manifest to each release
- [5fbbecea65c0](https://github.com/ilyamiro/serpantinum/commit/5fbbecea65c03a3db8fab6a2abb471cae6b3575f) — ilyamiro: feat(update): stage releases in the background with per-file downloads and tier detection
- [ac33d38efcd4](https://github.com/ilyamiro/serpantinum/commit/ac33d38efcd40a442fb45a50e7286ece2fc71d98) — ilyamiro: feat(update): activate updates at shell start with migrations, rollback and telemetry
- [b7194b564a24](https://github.com/ilyamiro/serpantinum/commit/b7194b564a242ee7f13ce7fba9e536c496b1f076) — ilyamiro: feat(install): deploy into versioned trees shared with the self-updater
- [ca16ba7495ea](https://github.com/ilyamiro/serpantinum/commit/ca16ba7495ea01e999a7ef6bc88e633a4bfad502) — ilyamiro: feat(cli): add serpantinum update with check, status and rollback
- [3966073b826c](https://github.com/ilyamiro/serpantinum/commit/3966073b826c030d8eaf0329cf1632113be3e5ad) — ilyamiro: feat(updater): show background update progress and restart to update in the shell
- [e21dd9133ad3](https://github.com/ilyamiro/serpantinum/commit/e21dd9133ad3d4feb5a9a4ccb030e8492d49f54f) — ilyamiro: docs: describe automatic updates and serpantinum update
- [f9832361b48b](https://github.com/ilyamiro/serpantinum/commit/f9832361b48b0d3b87e36da7bb05fe62b54cf3c3) — ilyamiro: fix(update): detect external install kind from running tree before user base
- [370dec0c0402](https://github.com/ilyamiro/serpantinum/commit/370dec0c040210de3662579a7a8b8a3eef09f9d9) — ilyamiro: fix(update): preserve rollback versions in check output and notification
- [6811a4e8e518](https://github.com/ilyamiro/serpantinum/commit/6811a4e8e518e6f169962075a11d64770f22a022) — ilyamiro: fix(install): remove plain-file daemons on uninstall and report failed command links
- [3aca33b1be3a](https://github.com/ilyamiro/serpantinum/commit/3aca33b1be3aa4fa09dd68e552e5be23ad49e79b) — ilyamiro: fix(update): skip the crash rollback when the session is ending
- [5dd591f1f109](https://github.com/ilyamiro/serpantinum/commit/5dd591f1f109e6387e02517ac856c5deec95f136) — ilyamiro: fix(updater): repair command links, find a terminal for password prompts and shorten the download label
- [17205a690ca7](https://github.com/ilyamiro/serpantinum/commit/17205a690ca755541793ec5bfc43abeef27d5299) — ilyamiro: ci: attach the update manifest to each release
- [74f0a01c8ea3](https://github.com/ilyamiro/serpantinum/commit/74f0a01c8ea3855f46683442eb07ee541182b51d) — ilyamiro: docs: describe command link repair, terminal fallback and logout handling
- [9b0bea29a673](https://github.com/ilyamiro/serpantinum/commit/9b0bea29a673c8e367aa0b052a76075a440ee54c) — ilyamiro: fix(updater): close settings when repair opens the terminal
- [9dafd49158fa](https://github.com/ilyamiro/serpantinum/commit/9dafd49158fa301cedbae40d58b4ebba91d83f60) — ilyamiro: fix(presets): render liquid glass correctly in captured widget previews
- [811f4da460d3](https://github.com/ilyamiro/serpantinum/commit/811f4da460d3c9738827070f9bcf8ead0d798cfe) — ilyamiro: docs(telemetry): describe the update report and its method field
- [039227833f3b](https://github.com/ilyamiro/serpantinum/commit/039227833f3b1197b5929486e2a9c0f5d655ca3d) — ilyamiro: feat(presets): growth-aware trending score and a fresh picks sidebar for new presets with traction
- [5f669090484c](https://github.com/ilyamiro/serpantinum/commit/5f669090484c2732f3cee8480ec8e1422d0d39fb) — ilyamiro: feat(presets): suggest newer and smaller growing presets outside the trending page
- [c36e58b74606](https://github.com/ilyamiro/serpantinum/commit/c36e58b7460696c59dccbad878b92a9619717b7e) — ilyamiro: style(presets): wider gallery with five columns and full names and stats in suggestions
- [e44809eb75e6](https://github.com/ilyamiro/serpantinum/commit/e44809eb75e6a3b07d877280c442e39c6c3a87b6) — ilyamiro: style(presets): keep the suggestions panel pinned beside the whole page and show 8 entries
- [5649794a1fe9](https://github.com/ilyamiro/serpantinum/commit/5649794a1fe9143a03a5bcd30f38a1ed4b639852) — ilyamiro: fix(presets): put the suggestions panel back beside the preset rows and keep it in view while scrolling
- [2482396b12e5](https://github.com/ilyamiro/serpantinum/commit/2482396b12e5cb180762619d47d813dce8676f9f) — ilyamiro: fix(presets): let the suggestions panel scroll with the preset list
- [d694e2b0d8f4](https://github.com/ilyamiro/serpantinum/commit/d694e2b0d8f49df26a0c8720bd72fe99c9d7091a) — ilyamiro: style(presets): show 10 suggestions
- [95b5f805b036](https://github.com/ilyamiro/serpantinum/commit/95b5f805b0360bf1c79bb8a3733b61266c1f9af8) — ilyamiro: feat(presets): allow up to 10 images in shared presets and refuse sharing presets with more
- [fe972efd3844](https://github.com/ilyamiro/serpantinum/commit/fe972efd384432cb50333ff12896c9aa452afc70) — ilyamiro: feat(presets): rank suggestions by a steeply decaying recent activity score
- [0463e82c5c64](https://github.com/ilyamiro/serpantinum/commit/0463e82c5c6407d7ca47ca321ab37ef9e2b44435) — ilyamiro: feat(widgets): uptime and calendar widgets and a cover variant for the music widget
- [13bbb0d3fa57](https://github.com/ilyamiro/serpantinum/commit/13bbb0d3fa575ea28a6bd85fbb688647ae42c177) — ilyamiro: feat(widgets): duplicate button in the widget redactor
- [999cedd99709](https://github.com/ilyamiro/serpantinum/commit/999cedd99709fd5f78a1d9549d5bca27eddb1bf8) — ilyamiro: feat(widgets): show visualizer toggle for the full and cover music widgets
- [29c7c01f283a](https://github.com/ilyamiro/serpantinum/commit/29c7c01f283a7383df9682011ad2911553386798) — ilyamiro: feat(widgets): month variant for the calendar widget, restyled date header and week number
- [4795a40b26ce](https://github.com/ilyamiro/serpantinum/commit/4795a40b26cee7186565d63733c6641cac706753) — ilyamiro: fix(i18n): add missing launcher layout, Gentoo and wallpaper pack translations
- [d0b676a31fa5](https://github.com/ilyamiro/serpantinum/commit/d0b676a31fa56df1a23af243859731bee0fbfed8) — ilyamiro: fix(update): restart into the active tree after rollback from the CLI
- [d38524202ea7](https://github.com/ilyamiro/serpantinum/commit/d38524202ea7d2dded3f1d37300b60d7a1b5d83c) — ilyamiro: fix(update): report up to date when the latest release has no manifest
- [ae8ebb2dcca7](https://github.com/ilyamiro/serpantinum/commit/ae8ebb2dcca75a52c1ddf28e002f72e4bccb8926) — ilyamiro: fix(config): turn do not disturb off by default
- [e4141c8707e0](https://github.com/ilyamiro/serpantinum/commit/e4141c8707e00920bf4fa32c620924cf98da79d0) — ilyamiro: fix(whatsnew): skip the popup after rolling back to an older release
- [2d6d6fd22c06](https://github.com/ilyamiro/serpantinum/commit/2d6d6fd22c061903972d18f4f44f0f2ef041bd81) — ilyamiro: feat(updater): leave updates to serpantinum update when automatic updates are off and restyle the rollback banner
- [2b5bc7877f51](https://github.com/ilyamiro/serpantinum/commit/2b5bc7877f5125b62e483c28eb68eb0a7c3c2e04) — Illia Miroshnichenko: Merge pull request #662 from ilyamiro/feat/self-update
- [4fcf722721cc](https://github.com/ilyamiro/serpantinum/commit/4fcf722721cc5d7240f518fa531c5bbb77c5df72) — ilyamiro: feat(whatsnew): add 2.7.0 release notes
- [2a1613165bc0](https://github.com/ilyamiro/serpantinum/commit/2a1613165bc09193a363442b43a0f94990af6246) — ilyamiro: chore: release 2.7.0
- ... and 298 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
