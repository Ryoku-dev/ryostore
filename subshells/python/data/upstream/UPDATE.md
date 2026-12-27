## Upstream update: python

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): [492ed93fbf57 → c5e2b4c05171](https://github.com/ilyamiro/serpantinum/compare/492ed93fbf57f8d4d0cf8a30ff07c51e97010511...c5e2b4c05171f909e86d7d4e14956f14977487b6)

**4 things Ryoku does not ship, 17 decisions, 205 places to merge by hand in 100 files, 5 problems to fix.** 426 port files touched, 34 overlaps settled by the bot.

95 new files, most of them in `qml/sdk` (20), `qml/widgets/faces` (17), `qml/plugins/facades` (13), `qml/plugins` (11), `qml/bar/faces` (8), `qml/guide/plugins` (8). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] programs `audio_ctl`, `serpantinum-audio`, used by qml/media/equalizer.sh
- [ ] program `serpantinum`, used by qml/plugins/facades/ThemeControlApi.qml
- [ ] program `serpantinum-core`, used by qml/notifications/NotificationManager.qml, qml/singletons/audio/Lyrics.qml

### What changes for people

- add a NEW label to the plugins banner and move the FAQ line below it
- widen the plugins banner and make it thinner
- make the plugins banner compact and move it back to the top
- move the plugins banner below the desktop previews
- turn the plugins announcement into a banner with Bongo Cat
- announce plugins on the main page
- show the comment count on plugin cards
- add comments to plugin pages
- open the plugin marketplace from a button on the welcome tab
- make the community plugins card on the welcome tab stand out more
- point to community plugins from the welcome tab
- count marketplace plugin installs and show them on the website
- ... and 88 more. The full list is in `data/upstream/report.json`.
- Plus 189 fixes, such as: keep the backdrop behind the daily limit popup

### Decide

**The upstream licence or notice changed**

- [ ] `website/static/img/bongo-cat/LICENSE`: upstream licence/notice changed

**New shortcut and IPC names: record a command or a reason in `data/keybindings.json`**

- [ ] IPC target updater in src/quickshell/singletons/system/Updater.qml
- [ ] IPC target plugins in qml/plugins/PluginIpc.qml
- [ ] IPC target timer in qml/singletons/system/FocusTimer.qml

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/singletons/environment/Location.qml` lacks countryName, region, timezone
- [ ] `qml/singletons/environment/Weather.qml` lacks currentCode, currentIsDay
- [ ] `qml/singletons/info/SysData.qml` lacks formatGb
- [ ] `qml/singletons/system/Brightness.qml` lacks available, isBacklight
- [ ] `qml/singletons/system/Caching.qml` lacks coreBinary, fileUrl, pluginCacheRoot, pluginDataRoot, pluginPlaces, pluginRegistryCache, pluginRunRoot, pluginWidgetPlaces, pluginsDir, pluginsLock, pluginsNixLock, pluginsStaging, qsDir, serpantinumDir
- [ ] `qml/singletons/system/Config.qml` lacks flushWrite, isWriting
- [ ] `qml/singletons/system/Updater.qml` lacks errorCode, errorMessage, formatReason, kind, openLog, openTerminalUpdate, progress, reasons, restartToUpdate, retry, state, terminalMissing
- [ ] `qml/singletons/theme/ThemeBackend.qml` lacks accentColor, isAccentValue

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/singletons/audio/LyricsMatch.js`

**Not allowed by the store's checks**

- [ ] `qml/assets/languages/en.json`, `qml/assets/themes/Nightfox.json`, `qml/widgets/WidgetRegistry.qml`: Ryoku&#x27;s themes and widgets can no longer be read from it: src/quickshell/widgets/WidgetRegistry.qml: &#x27;types&#x27; is not an object or array literal
- [ ] `qml/reusables/display/GlassFill.qml`: repeating 450 ms Timer whose running (!rt.ready &amp;&amp; rt.resolveAttempts &lt; 24) is not bound to visibility or activity

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve python <file>`; it takes the paths of the decisions too.

- [ ] `qml/assets/languages/ar.json`: line 2175
- [ ] `qml/assets/languages/az.json`: line 1709
- [ ] `qml/assets/languages/bg.json`: line 1709
- [ ] `qml/assets/languages/de.json`: line 627, 1708
- [ ] `qml/assets/languages/es.json`: line 627, 1708
- [ ] `qml/assets/languages/fa.json`: line 1709
- [ ] `qml/assets/languages/fr.json`: line 627, 1707
- [ ] `qml/assets/languages/hi.json`: line 1709
- [ ] `qml/assets/languages/hr.json`: line 1709
- [ ] `qml/assets/languages/hy.json`: line 1709
- [ ] `qml/assets/languages/id.json`: line 1709
- [ ] `qml/assets/languages/it.json`: line 627, 1707
- [ ] `qml/assets/languages/ja.json`: line 3162
- [ ] `qml/assets/languages/ko.json`: line 1709
- [ ] `qml/assets/languages/nl.json`: line 627, 1707
- [ ] `qml/assets/languages/pl.json`: line 2080, 3160
- [ ] `qml/assets/languages/pt.json`: line 627, 1707
- [ ] `qml/assets/languages/ru.json`: line 627, 1708
- [ ] `qml/assets/languages/sr.json`: line 1709
- [ ] `qml/assets/languages/tr.json`: line 1709
- [ ] `qml/assets/languages/ua.json`: line 627, 1708
- [ ] `qml/assets/languages/vi.json`: line 1709
- [ ] `qml/assets/languages/zh.json`: line 1709
- [ ] `qml/assets/languages/zh_tw.json`: line 1709
- [ ] `qml/bar/Bar.qml`: line 188, 364
- [ ] `qml/bar/BarModule.qml`: line 29
- [ ] `qml/bar/BarModuleRegistry.qml`: line 386, 710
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
- [ ] `qml/guide/GuidePopup.qml`: line 841, 847, 1260
- [ ] `qml/guide/OnScreenDisplayTab.qml`: 5 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/guide/WelcomeTab.qml`: line 83
- [ ] `qml/guide/bar/general/BarGeneralState.qml`: line 238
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
- [ ] `qml/guide/wellbeing/WellbeingLimitOverlay.qml`: line 123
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
- [ ] `qml/quickactions/actions/DrawAction.qml`: line 1107, 1261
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
- [ ] `qml/singletons/widgetcontrols/ShellRouter.qml`: line 59, 273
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

`qml/assets/languages/ar.json`

Line 2175:

```diff
+    },
+    "plugins": {
+      "install": {
+        "button": "تثبيت",
+        "cancel": "إلغاء",
+        "permissions": "تطلب هذه الإضافة الوصول إلى",
+        "no_permissions": "لا تطلب هذه الإضافة أي أذونات",
+        "failed": "تعذّرت قراءة الإضافة",
+        "installing": "جارٍ تثبيت الإضافة...",
+        "updating": "جارٍ تحديث الإضافة..."
+      },
+      "installed": {
+        "title": "الإضافات المثبّتة",
+        "count": "المثبّت: {count}",
+        "empty": "لا توجد إضافات مثبّتة بعد",
+        "empty_marketplace": "ابحث عن إضافات في المتجر",
+        "browse": "تصفّح الإضافات",
+        "filter": "تصفية الإضافات المثبّتة",
+        "no_results": "لا توجد إضافات تطابق بحثك"
+      },
+      "update": {
+        "check": "التحقق من التحديثات",
+        "none": "جميع الإضافات محدّثة",
+        "available": "تحديثات متاحة: {count}",
+        "button": "تحديث",
+        "all": "تحديث الكل",
+        "new_permissions": "بعض التحديثات تطلب أذونات جديدة",
+        "others": "تحديث البقية"
+      },
+      "source": {
+        "bundled": "مضمّنة",
+        "nix": "Nix"
+      },
+      "problems_count": "المشكلات: {count}",
+      "safe": {
+        "title": "تعطيل جميع الإضافات",
+        "desc": "عدم تحميل أي إضافة، مفيد عندما لا يعمل الصدف بشكل صحيح",
+        "env_notice": "الوضع الآمن مفعّل عبر SERPANTINUM_NO_PLUGINS=1",
+        "paused_notice": "جميع الإضافات متوقفة مؤقتًا",
+        "reenable": "إعادة التفعيل"
...
```

`qml/assets/languages/az.json`

Line 1709:

```diff
+    },
+    "plugins": {
+      "install": {
+        "button": "Quraşdır",
+        "cancel": "Ləğv et",
+        "permissions": "Bu plagin bunlara giriş istəyir",
+        "no_permissions": "Bu plagin icazə istəmir",
+        "failed": "Plagini oxumaq mümkün olmadı",
+        "installing": "Plagin quraşdırılır...",
+        "updating": "Plagin yenilənir..."
+      },
+      "installed": {
+        "title": "Quraşdırılmış plaginlər",
+        "count": "{count} quraşdırılıb",
+        "empty": "Hələ plagin quraşdırılmayıb",
+        "empty_marketplace": "Mağazada plaginlər tapın",
+        "browse": "Plaginlərə bax",
+        "filter": "Quraşdırılmış plaginləri süz",
+        "no_results": "Axtarışa uyğun plagin yoxdur"
+      },
+      "update": {
+        "check": "Yenilikləri yoxla",
+        "none": "Bütün plaginlər aktualdır",
+        "available": "{count} yenilik mövcuddur",
+        "button": "Yenilə",
+        "all": "Hamısını yenilə",
+        "new_permissions": "Bəzi yeniliklər yeni icazələr istəyir",
+        "others": "Qalanlarını yenilə"
+      },
+      "source": {
+        "bundled": "Daxili",
+        "nix": "Nix"
+      },
+      "problems_count": "{count} problem",
+      "safe": {
+        "title": "Bütün plaginləri söndür",
+        "desc": "Heç bir plagini yükləmir, qabıq düzgün işləmədikdə faydalıdır",
+        "env_notice": "Təhlükəsiz rejim SERPANTINUM_NO_PLUGINS=1 ilə aktivdir",
+        "paused_notice": "Bütün plaginlər dayandırılıb",
+        "reenable": "Yenidən aktiv et"
...
```

`qml/assets/languages/bg.json`

Line 1709:

```diff
+    },
+    "plugins": {
+      "install": {
+        "button": "Инсталирай",
+        "cancel": "Отказ",
+        "permissions": "Тази добавка иска достъп до",
+        "no_permissions": "Тази добавка не иска разрешения",
+        "failed": "Добавката не можа да бъде прочетена",
+        "installing": "Инсталиране на плъгина...",
+        "updating": "Обновяване на добавката..."
+      },
+      "installed": {
+        "title": "Инсталирани добавки",
+        "count": "Инсталирани: {count}",
+        "empty": "Още няма инсталирани добавки",
+        "empty_marketplace": "Намерете добавки в пазара",
+        "browse": "Разглеждане на плъгини",
+        "filter": "Филтриране на инсталираните плъгини",
+        "no_results": "Няма добавки, отговарящи на търсенето"
+      },
+      "update": {
+        "check": "Проверка за актуализации",
+        "none": "Всички добавки са актуални",
+        "available": "Налични актуализации: {count}",
+        "button": "Актуализирай",
+        "all": "Обнови всички",
+        "new_permissions": "Някои актуализации искат нови разрешения",
+        "others": "Обновяване на останалите"
+      },
+      "source": {
+        "bundled": "Вградена",
+        "nix": "Nix"
+      },
+      "problems_count": "Проблеми: {count}",
+      "safe": {
+        "title": "Изключване на всички добавки",
+        "desc": "Не зарежда добавки, полезно когато обвивката не работи правилно",
+        "env_notice": "Безопасният режим е активен чрез SERPANTINUM_NO_PLUGINS=1",
+        "paused_notice": "Всички плъгини са поставени на пауза",
+        "reenable": "Включи отново"
...
```

`qml/assets/languages/de.json`

Line 627:

```diff
-        "usage": "Systemauslastung"
+        "usage": "Systemauslastung",
+        "microphone": "Mikrofon",
+        "dock": "Dock",
+        "privacy": "Datenschutzanzeige"
```

Line 1708:

```diff
+    },
+    "plugins": {
+      "install": {
+        "button": "Installieren",
+        "cancel": "Abbrechen",
+        "permissions": "Dieses Plugin fragt Zugriff an auf",
+        "no_permissions": "Dieses Plugin benötigt keine Berechtigungen",
+        "failed": "Das Plugin konnte nicht gelesen werden",
+        "installing": "Plugin wird installiert...",
+        "updating": "Plugin wird aktualisiert..."
+      },
+      "installed": {
+        "title": "Installierte Plugins",
+        "count": "{count} installiert",
+        "empty": "Noch keine Plugins installiert",
+        "empty_marketplace": "Plugins findest du im Marktplatz",
+        "browse": "Plugins durchsuchen",
+        "filter": "Installierte Plugins filtern",
+        "no_results": "Keine Plugins entsprechen deiner Suche"
+      },
+      "update": {
+        "check": "Nach Updates suchen",
+        "none": "Alle Plugins sind aktuell",
+        "available": "Verfügbare Updates: {count}",
+        "button": "Aktualisieren",
+        "all": "Alle aktualisieren",
+        "new_permissions": "Einige Updates verlangen neue Berechtigungen",
+        "others": "Die anderen aktualisieren"
+      },
+      "source": {
+        "bundled": "Mitgeliefert",
+        "nix": "Nix"
+      },
+      "problems_count": "Probleme: {count}",
+      "safe": {
+        "title": "Alle Plugins deaktivieren",
+        "desc": "Keine Plugins laden, nützlich wenn sich die Shell seltsam verhält",
+        "env_notice": "Abgesicherter Modus ist über SERPANTINUM_NO_PLUGINS=1 aktiv",
+        "paused_notice": "Alle Plugins sind pausiert",
+        "reenable": "Wieder aktivieren"
...
```

`qml/assets/languages/es.json`

Line 627:

```diff
-        "usage": "Uso del sistema"
+        "usage": "Uso del sistema",
+        "microphone": "Micrófono",
+        "dock": "Dock",
+        "privacy": "Indicador de privacidad"
```

Line 1708:

```diff
+    },
+    "plugins": {
+      "install": {
+        "button": "Instalar",
+        "cancel": "Cancelar",
+        "permissions": "Este plugin solicita acceso a",
+        "no_permissions": "Este plugin no solicita permisos",
+        "failed": "No se pudo leer el plugin",
+        "installing": "Instalando plugin...",
+        "updating": "Actualizando el plugin..."
+      },
+      "installed": {
+        "title": "Plugins instalados",
+        "count": "{count} instalados",
+        "empty": "Aún no hay plugins instalados",
+        "empty_marketplace": "Encuentra plugins en el mercado",
+        "browse": "Explorar plugins",
+        "filter": "Filtrar plugins instalados",
+        "no_results": "Ningún plugin coincide con tu búsqueda"
+      },
+      "update": {
+        "check": "Buscar actualizaciones",
+        "none": "Todos los plugins están actualizados",
+        "available": "Actualizaciones disponibles: {count}",
+        "button": "Actualizar",
+        "all": "Actualizar todo",
+        "new_permissions": "Algunas actualizaciones piden permisos nuevos",
+        "others": "Actualizar los demás"
+      },
+      "source": {
+        "bundled": "Incluido",
+        "nix": "Nix"
+      },
+      "problems_count": "Problemas: {count}",
+      "safe": {
+        "title": "Desactivar todos los plugins",
+        "desc": "No cargar ningún plugin, útil cuando el shell falla",
+        "env_notice": "El modo seguro está activo mediante SERPANTINUM_NO_PLUGINS=1",
+        "paused_notice": "Todos los plugins están pausados",
+        "reenable": "Reactivar"
...
```

`qml/assets/languages/fa.json`

Line 1709:

```diff
+    },
+    "plugins": {
+      "install": {
+        "button": "نصب",
+        "cancel": "لغو",
+        "permissions": "این افزونه دسترسی به این موارد را می‌خواهد",
+        "no_permissions": "این افزونه هیچ مجوزی نمی‌خواهد",
+        "failed": "خواندن افزونه ممکن نبود",
+        "installing": "در حال نصب افزونه...",
+        "updating": "در حال به‌روزرسانی افزونه..."
+      },
+      "installed": {
+        "title": "افزونه‌های نصب‌شده",
+        "count": "{count} نصب‌شده",
+        "empty": "هنوز افزونه‌ای نصب نشده است",
+        "empty_marketplace": "افزونه‌ها را در بازارچه پیدا کنید",
+        "browse": "مرور افزونه‌ها",
+        "filter": "فیلتر افزونه‌های نصب‌شده",
+        "no_results": "هیچ افزونه‌ای با جستجوی شما مطابقت ندارد"
+      },
+      "update": {
+        "check": "بررسی به‌روزرسانی‌ها",
+        "none": "همه افزونه‌ها به‌روز هستند",
+        "available": "{count} به‌روزرسانی در دسترس است",
+        "button": "به‌روزرسانی",
+        "all": "به‌روزرسانی همه",
+        "new_permissions": "برخی به‌روزرسانی‌ها مجوزهای جدید می‌خواهند",
+        "others": "به‌روزرسانی بقیه"
+      },
+      "source": {
+        "bundled": "همراه برنامه",
+        "nix": "Nix"
+      },
+      "problems_count": "{count} مشکل",
+      "safe": {
+        "title": "غیرفعال کردن همه افزونه‌ها",
+        "desc": "هیچ افزونه‌ای بارگذاری نمی‌شود؛ زمانی که پوسته درست کار نمی‌کند مفید است",
+        "env_notice": "حالت امن از طریق SERPANTINUM_NO_PLUGINS=1 فعال است",
+        "paused_notice": "همه افزونه‌ها متوقف شده‌اند",
+        "reenable": "فعال‌سازی دوباره"
...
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
- Upstream changed the source of Ryoku adapter qml/guide/plugins/qmldir: src/quickshell/guide/plugins/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/plugins/qmldir: src/quickshell/plugins/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/qmldir: src/quickshell/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/reusables/qmldir: src/quickshell/reusables/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/sdk/qmldir: src/quickshell/sdk/qmldir (Ryoku adapter (protected in schema 1).)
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
- ... and 23 more. The full list is in `data/upstream/report.json`.

<details>
<summary>34 overlaps settled by the bot</summary>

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
- qml/guide/GuidePopup.qml:807
- qml/media/MusicAudioView.qml:211
- qml/media/MusicAudioView.qml:287
- qml/media/MusicCover.qml:143
- qml/media/MusicEqView.qml:252
- qml/media/MusicPlayerState.qml:195
- qml/notifications/styles/MaterialDecor.qml:107
- qml/notifications/types/Screenshot.qml:29
- qml/quickactions/actions/DrawAction.qml:807
- qml/reusables/display/WallpaperBlur.qml:114
- qml/reusables/display/WallpaperBlur.qml:124
- qml/reusables/inputs/Dropdown.qml:402
- qml/reusables/inputs/Dropdown.qml:725
- qml/reusables/inputs/Input.qml:268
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
- qml/reusables/inputs/Input.qml:350

**both sides&#x27; import changes are in**

- qml/notifications/NotificationManager.qml:6


</details>

<details>
<summary>95 new files</summary>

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
- qml/guide/bar/modules/BarPluginCard.qml
- qml/guide/bar/modules/BarWellbeingCard.qml
- qml/guide/plugins/PluginDetails.qml
- qml/guide/plugins/PluginIconBox.qml
- qml/guide/plugins/PluginInstallPopup.qml
- qml/guide/plugins/PluginPermissionRow.qml
- qml/guide/plugins/PluginPreview.qml
- qml/guide/plugins/PluginSettingsForm.qml
- qml/guide/plugins/PluginTile.qml
- qml/guide/plugins/PluginsTab.qml
- qml/notifications/types/Bluetooth.qml
- qml/plugins/Permissions.js
- qml/plugins/PluginContext.qml
- qml/plugins/PluginInstaller.qml
- qml/plugins/PluginIpc.qml
- qml/plugins/PluginManager.qml
- qml/plugins/PluginPlaces.js
- qml/plugins/PluginUtil.js
- qml/plugins/PluginWindows.qml
- qml/plugins/discover.sh
- qml/plugins/facades/AudioApi.qml
- qml/plugins/facades/ClipboardApi.qml
- qml/plugins/facades/CompositorApi.qml
- qml/plugins/facades/LocationApi.qml
- qml/plugins/facades/MediaApi.qml
- qml/plugins/facades/NetworkApi.qml
- qml/plugins/facades/NotificationsApi.qml
- qml/plugins/facades/PowerApi.qml
- qml/plugins/facades/ShellSettingsApi.qml
- qml/plugins/facades/SystemApi.qml
- qml/plugins/facades/ThemeControlApi.qml
- qml/plugins/facades/WallpaperApi.qml
- qml/plugins/facades/WeatherApi.qml
- qml/plugins/watch.py
- qml/plugins/widget_places.sh
- qml/popouts/PrivacyPopout.qml
- qml/reusables/display/WallpaperLayerProvider.qml
- qml/reusables/inputs/AccentSelector.qml
- qml/reusables/inputs/ColorPicker.qml
- qml/reusables/inputs/ColorPickerPopup.qml
- qml/sdk/BarFace.qml
- qml/sdk/Ipc.qml
- qml/sdk/LauncherProvider.qml
- qml/sdk/PluginButton.qml
- qml/sdk/PluginCard.qml
- qml/sdk/PluginDropdown.qml
- ... and 35 more. The full list is in `data/upstream/report.json`.

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- src/quickshell/plugins/PluginIpc.qml: 1 added or changed, 0 removed or changed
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
<summary>Contributor credit: 436 upstream commits</summary>

- [81934ae6ec67](https://github.com/ilyamiro/serpantinum/commit/81934ae6ec676bf9f490ddd12fb3bd9485858e0e) — ilyamiro: feat(plugins): add plugin runtime with discovery, permissions, IPC and windows
- [f3cb54d449b3](https://github.com/ilyamiro/serpantinum/commit/f3cb54d449b3929b5b5dfe102eaee90786f6644c) — ilyamiro: feat(plugins): add qs.sdk plugin API, template plugin and built-in registry
- [15e9f405ebcb](https://github.com/ilyamiro/serpantinum/commit/15e9f405ebcb59832963f68a4d49ac1973d1b66b) — ilyamiro: feat(plugins): add Plugins settings tab with registry browser and plugin CLI
- [6c59fe490971](https://github.com/ilyamiro/serpantinum/commit/6c59fe4909717e10b00bfd537ab67cb09a6f0f56) — ilyamiro: feat(plugins): add popups, launcher providers, quick action tabs, menu items, live reload and Nix plugins
- [53744aea1206](https://github.com/ilyamiro/serpantinum/commit/53744aea1206b04ff1c897ba8342811703fe1366) — ilyamiro: docs(plugins): add plugin docs, home-manager plugins option and git dependency
- [7e594dd01ec8](https://github.com/ilyamiro/serpantinum/commit/7e594dd01ec85512e9697959ae2c2e3a34a4d068) — ilyamiro: style(plugins): redesign Plugins settings UI and align SDK controls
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
- ... and 386 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
