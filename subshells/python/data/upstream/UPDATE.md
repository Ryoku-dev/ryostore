## Upstream update: python

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): [b7a5dbccc7ac → d458d5eeb170](https://github.com/ilyamiro/serpantinum/compare/b7a5dbccc7ac7a46183e669310bd9b82f13116f7...d458d5eeb170a6ed1d4669719fdb27a7cd47acb9)

**0 things Ryoku does not ship, 12 decisions, 178 places to merge by hand in 84 files, 5 problems to fix.** 9 port files touched, 0 overlaps settled by the bot.

### Needs something Ryoku does not ship

Nothing new: no QML module, program, Python package or service this port did not already use.

### What changes for people

- Plus 3 fixes, such as: stop two settings writes at once from corrupting settings.json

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
- [ ] `qml/bar/BarModule.qml`: line 29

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

`qml/bar/faces/wifi/WifiFace.qml`

Line 34:

```diff
     property var wifiDevice: null
+    property var connectedNetwork: null
+    property bool _updateQueued: false
+
+    function scheduleUpdate() {
+        if (root._updateQueued) return;
+        root._updateQueued = true;
+        Qt.callLater(root._flushUpdate);
+    }
+
+    function _flushUpdate() {
+        root._updateQueued = false;
+        root.updateNetworkData();
+    }
 
         if (!isWifiEnabled) {
+            if (root.connectedNetwork !== null) root.connectedNetwork = null;
             wifiSsid = "";
         }
+        if (root.connectedNetwork !== connectedNet) root.connectedNetwork = connectedNet;
 
             ignoreUnknownSignals: true
-            function onWifiEnabledChanged() { root.updateNetworkData(); }
+            function onWifiEnabledChanged() { root.scheduleUpdate(); }
             function onDevicesChanged() {
                 root.findDevices();
-                root.updateNetworkData();
+                root.scheduleUpdate();
             }
                 root.findDevices();
-                root.updateNetworkData();
+                root.scheduleUpdate();
             }
                 root.findDevices();
-                root.updateNetworkData();
+                root.scheduleUpdate();
             }
                 root.findDevices();
-                root.updateNetworkData();
+                root.scheduleUpdate();
...
```

`qml/calendar/CalendarPopup.qml`

```diff
-    Rectangle {
-        anchors.fill: parent
-        radius: window.panelRadius
-        topLeftRadius: window.cornerTopLeft
-        topRightRadius: window.cornerTopRight
-        bottomLeftRadius: window.cornerBottomLeft
-        bottomRightRadius: window.cornerBottomRight
-        color: window.backgroundColor
-        clip: true
-
-        Blob {
-            fx: 0.75; fy: 0.3; sizeFactor: 0.5; strength: 0.012
-            rangeX: window.s(260); rangeY: window.s(150); period: 30000
-            color: window.heroHex
-        }
+    Component {
+        id: bodyComp
```

```diff
-        }
-
-        GridLayout {
-            anchors.fill: parent
-            anchors.margins: window.vertical ? window.s(20) : window.s(28)
-            columns: window.vertical ? 1 : 3
-            rowSpacing: window.s(16)
-            columnSpacing: window.s(24)
-
-            Rectangle {
-                id: calendarRect
-                Layout.row: window.vertical ? 2 : 0
-                Layout.column: 0
-                Layout.fillWidth: window.vertical
-                Layout.preferredWidth: window.s(270)
-                Layout.preferredHeight: window.vertical ? window.s(290) : window.s(330)
-                Layout.alignment: Qt.AlignVCenter
-                color: calendarGlass.active ? "transparent" : (Festive.decorations ? Qt.alpha(Qt.tint(ThemeBackend.surface0, Qt.rgba(Festive.green.r, Festive.green.g, Festive.green.b, 0.16)), 0.28) :
-                radius: window.calendarCardRadius
-
-                opacity: window.introCalendar
-                transform: Translate { x: -window.s(40) * (1.0 - window.introCalendar) }
```

```diff
-                    Item {
-                        id: hourClip
-                        readonly property real edgeRoom: window.s(14)
-                        anchors.fill: parent
-                        anchors.topMargin: -edgeRoom
-                        anchors.bottomMargin: -edgeRoom
-                        anchors.leftMargin: -edgeRoom * Math.max(0, Math.min(1, 1 - window.stripPos))
-                        anchors.rightMargin: -edgeRoom * Math.max(0, Math.min(1, window.stripPos - (window.stripSlots.length - window.hourCount) + 1))
-                        clip: true
-
-                    Row {
-                        id: hourRow
-                        y: Math.round((hourStrip.height - height) / 2) - hourClip.y
-                        x: hourStrip.pad - window.stripPos * hourStrip.pillStep - hourClip.x
-                        spacing: window.s(6)
-
-                        Repeater {
-                            model: window.stripSlots
-
-                            delegate: Item {
-                                id: hourPill
-                                readonly property bool isHighlighted: index === window.liveHourIndex
-
-                                property real hoverScale: hrMa.containsMouse && !isHighlighted ? 1.04 : 1.0
-                                Behavior on hoverScale { NumberAnimation { duration: 150 } }
-
-                                anchors.verticalCenter: parent.verticalCenter
-                                width: window.s(46)
-                                height: window.s(78)
-                                z: isHighlighted ? 1 : 0
-                                readonly property real arc: Math.max(-1.3, Math.min(1.3,
-                                    (x + width / 2 - (window.stripPos * hourStrip.pillStep + (hourStrip.width / 2 - hourStrip.pad))) / (hourStrip.width / 2)))
-                                readonly property real emphasis: Math.max(0, 1 - Math.abs(index - window.liveHourIndex) / 5)
-                                scale: (isHighlighted ? 1.08 + 0.12 * window.focusStrength : 1.0 - (1.0 - (0.84 + 0.14 * emphasis)) * window.focusStrength) * hoverScale
-                                opacity: isHighlighted ? 1.0 : 0.85 - (0.85 - (0.35 + 0.5 * emphasis)) * window.focusStrength
-                                rotation: -arc * 9 + window.stripSpin
-                                transform: Translate { y: (0.5 - hourPill.arc * hourPill.arc) * window.s(14) }
-
-                                Rectangle {
-                                    anchors.fill: parent
...
```

```diff
                             Rectangle {
-                                id: dayCell
-                                Layout.fillWidth: true
-                                Layout.fillHeight: true
-                                Layout.preferredWidth: 1
+                                id: dayHighlight
+                                readonly property Item currentItem: dayRepeater.count > 0 ? dayRepeater.itemAt(Math.min(window.targetWeatherView, dayRepeater.count - 1)) : null
+                                property real targetLeft: currentItem ? currentItem.x : 0
+                                property real targetRight: currentItem ? currentItem.x + currentItem.width : 0
+                                property real actualLeft: targetLeft
+                                property real actualRight: targetRight
+                                property int prevIdx: window.targetWeatherView
+                                property int curIdx: window.targetWeatherView
+
+                                onCurIdxChanged: {
+                                    if (curIdx > prevIdx) { dayRightAnim.duration = 200; dayLeftAnim.duration = 350; }
+                                    else if (curIdx < prevIdx) { dayLeftAnim.duration = 200; dayRightAnim.duration = 350; }
+                                    prevIdx = curIdx;
+                                }
```

```diff
-                            ClickButton {
-                                Layout.fillWidth: true
-                                Layout.preferredWidth: 1
-                                Layout.preferredHeight: window.s(40)
-                                cornerRadius: window.s(9)
-                                horizontalPadding: window.s(8)
+                                ClickButton {
+                                    Layout.fillWidth: true
+                                    Layout.preferredWidth: 1
+                                    Layout.preferredHeight: window.s(40)
+                                    cornerRadius: window.s(9)
+                                    horizontalPadding: window.s(8)
 
-                                buttonIcon: index === 0 ? "" : index === 1 ? "" : index === 2 ? "" : ""
-                                buttonText: window.offline ? "--" : window.targetDayData ? (
-                                    index === 0 ? window.targetDayData.wind + (Weather.unit === "imperial" ? "mph" : "m/s") :
-                                    index === 1 ? window.targetDayData.humidity + "%" :
-                                    index === 2 ? window.targetDayData.pop + "%" :
-                                    window.targetDayData.feels_like + "°"
-                                ) : ""
-                                subText: index === 0 ? I18n.t("calendar.weather.wind") : index === 1 ? I18n.t("calendar.weather.humid") : index === 2 ? I18n.t("calendar.weather.rain") : I18n.t("calen
+                                    buttonIcon: index === 0 ? "" : index === 1 ? "" : index === 2 ? "" : ""
+                                    buttonText: window.offline ? "--" : window.targetDayData ? (
+                                        index === 0 ? window.targetDayData.wind + " " + (Weather.unit === "imperial" ? I18n.t("widgets.weather.mph", "mph") : I18n.t("widgets.weather.kmh", "km/h")) :
+                                        index === 1 ? window.targetDayData.humidity + "%" :
+                                        index === 2 ? window.targetDayData.pop + "%" :
+                                        window.targetDayData.feels_like + "°"
+                                    ) : ""
+                                    subText: index === 0 ? I18n.t("calendar.weather.wind") : index === 1 ? I18n.t("calendar.weather.humid") : index === 2 ? I18n.t("calendar.weather.rain") : I18n.t("c
 
-                                iconFontSize: window.s(14)
-                                textFontSize: window.s(11.5)
+                                    iconFontSize: window.s(14)
+                                    textFontSize: window.s(11.5)
```

`qml/dock/PythonDock.qml`

Line 35:

```diff
     Connections {
-        target: (typeof Config !== "undefined") ? Config : null
-        function onSettingsLoaded() { dockRoot.configRevision++; }
+        target: Config
         function onDataReadyChanged() { dockRoot.configRevision++; }
```

Line 40:

```diff
         let dummy = configRevision;
-        if (typeof Config !== "undefined" && Config.dataReady === false) return false;
-        if (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.dock && Config.rawSettings.dock.enabled !== undefined) {
+        if (Config.dataReady === false) return false;
+        if (Config.rawSettings && Config.rawSettings.dock && Config.rawSettings.dock.enabled !== undefined) {
             return Boolean(Config.rawSettings.dock.enabled);
```

Line 858:

```diff
                     Scope {
-                        DockExclusionWindow {
-                            modelData: dockScope.modelData
-                            dockWindow: dockPanel
+                        LazyLoader {
+                            active: dockPanel.dockExclusive
+
+                            DockExclusionWindow {
+                                modelData: dockScope.modelData
+                                dockWindow: dockPanel
+                            }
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

- Upstream changed the source of Ryoku adapter qml/scripts/config.sh: src/scripts/config.sh (Ryoku adapter (protected in schema 1).)
- Derive on upstream head failed: src/quickshell/widgets/WidgetRegistry.qml: types.visualizer: unrecognised key &#x27;defaultWidthRatio&#x27;
- 2 keybinding ledger finding(s) still need a decision; see data/KEYBINDINGS.md

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 5 upstream commits</summary>

- [e2a83ae4a5e0](https://github.com/ilyamiro/serpantinum/commit/e2a83ae4a5e01582f086f15726f49dd09a171c6a) — ilyamiro: chore(aur): bundle Ski 0.7.15
- [4f824a8d9789](https://github.com/ilyamiro/serpantinum/commit/4f824a8d9789a200c6bbdd625f7e93602d9eca29) — ilyamiro: chore(install): require Ski 0.7.15
- [4aa9aa53fbd1](https://github.com/ilyamiro/serpantinum/commit/4aa9aa53fbd1a30230fa7f0b9f21ba12173f1be6) — ilyamiro: fix(bar): scroll the workspaces module instead of overlapping when the bar runs out of space (#744)
- [5b4bdfeb059f](https://github.com/ilyamiro/serpantinum/commit/5b4bdfeb059fea06702773f17fc9dd594b555f07) — ilyamiro: fix(bar): never scroll away the configured number of workspaces (#744)
- [d458d5eeb170](https://github.com/ilyamiro/serpantinum/commit/d458d5eeb170a6ed1d4669719fdb27a7cd47acb9) — ilyamiro: fix(settings): stop two settings writes at once from corrupting settings.json

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
