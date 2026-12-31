## Upstream update: python

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): [1fc3d8456e88 → 18100ca85260](https://github.com/ilyamiro/serpantinum/compare/1fc3d8456e888e6c2cb1bf02647c4e6905cfabec...18100ca85260ba05542913b69337b18537668107)

**0 things Ryoku does not ship, 0 decisions, 24 places to merge by hand in 24 files.** 34 port files touched, 3 overlaps settled by the bot.

### Needs something Ryoku does not ship

Nothing new: no QML module, Quickshell configuration, program, Python package or service this port did not already use.

### What changes for people

- add replies to preset and plugin comments
- let plugins change the icons of the shell right away
- remember the selected plugin and open the plugins page faster
- stretch the selection between sidebar rows and fill it with the accent colour in the settings
- show disabled plugins in grey with a label and move the filter and disable switch into the header
- put the filter and update buttons in one header, widen the plugin column and always keep a plugin selected
- list plugins in their own column with their settings on the right
- show new plugins among trending ones and suggest smaller ones
- Plus 4 fixes, such as: load WebP images by adding the Qt image formats package

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve python <file>`; it takes the paths of the decisions too.

- [ ] `qml/assets/languages/ar.json`: line 2200
- [ ] `qml/assets/languages/az.json`: line 1734
- [ ] `qml/assets/languages/bg.json`: line 1734
- [ ] `qml/assets/languages/de.json`: line 1733
- [ ] `qml/assets/languages/es.json`: line 1733
- [ ] `qml/assets/languages/fa.json`: line 1734
- [ ] `qml/assets/languages/fr.json`: line 1732
- [ ] `qml/assets/languages/hi.json`: line 1734
- [ ] `qml/assets/languages/hr.json`: line 1734
- [ ] `qml/assets/languages/hy.json`: line 1734
- [ ] `qml/assets/languages/id.json`: line 1734
- [ ] `qml/assets/languages/it.json`: line 1732
- [ ] `qml/assets/languages/ja.json`: line 3194
- [ ] `qml/assets/languages/ko.json`: line 1734
- [ ] `qml/assets/languages/nl.json`: line 1732
- [ ] `qml/assets/languages/pl.json`: line 3192
- [ ] `qml/assets/languages/pt.json`: line 1732
- [ ] `qml/assets/languages/ru.json`: line 1733
- [ ] `qml/assets/languages/sr.json`: line 1734
- [ ] `qml/assets/languages/tr.json`: line 1734
- [ ] `qml/assets/languages/ua.json`: line 1733
- [ ] `qml/assets/languages/vi.json`: line 1734
- [ ] `qml/assets/languages/zh.json`: line 1734
- [ ] `qml/assets/languages/zh_tw.json`: line 1734

<details>
<summary>What upstream changed at each place</summary>

`qml/assets/languages/ar.json`

Line 2200:

```diff
         "unchecked": "غير مفحوصة",
-        "revoked": "مسحوبة"
+        "revoked": "مسحوبة",
+        "disabled": "معطّلة"
       },
```

`qml/assets/languages/az.json`

Line 1734:

```diff
         "unchecked": "Yoxlanılmayıb",
-        "revoked": "Geri çağırılıb"
+        "revoked": "Geri çağırılıb",
+        "disabled": "Söndürülüb"
       },
```

`qml/assets/languages/bg.json`

Line 1734:

```diff
         "unchecked": "Непроверена",
-        "revoked": "Отнета"
+        "revoked": "Отнета",
+        "disabled": "Изключена"
       },
```

`qml/assets/languages/de.json`

Line 1733:

```diff
         "unchecked": "Ungeprüft",
-        "revoked": "Widerrufen"
+        "revoked": "Widerrufen",
+        "disabled": "Deaktiviert"
       },
```

`qml/assets/languages/es.json`

Line 1733:

```diff
         "unchecked": "Sin revisar",
-        "revoked": "Revocado"
+        "revoked": "Revocado",
+        "disabled": "Desactivado"
       },
```

`qml/assets/languages/fa.json`

Line 1734:

```diff
         "unchecked": "بررسی‌نشده",
-        "revoked": "لغوشده"
+        "revoked": "لغوشده",
+        "disabled": "غیرفعال"
       },
```

`qml/assets/languages/fr.json`

Line 1732:

```diff
         "unchecked": "Non vérifié",
-        "revoked": "Révoqué"
+        "revoked": "Révoqué",
+        "disabled": "Désactivé"
       },
```

`qml/assets/languages/hi.json`

Line 1734:

```diff
         "unchecked": "बिना जाँचा",
-        "revoked": "वापस लिया गया"
+        "revoked": "वापस लिया गया",
+        "disabled": "अक्षम"
       },
```

`qml/assets/languages/hr.json`

Line 1734:

```diff
         "unchecked": "Neprovjeren",
-        "revoked": "Opozvan"
+        "revoked": "Opozvan",
+        "disabled": "Onemogućen"
       },
```

`qml/assets/languages/hy.json`

Line 1734:

```diff
         "unchecked": "Չստուգված",
-        "revoked": "Հետ կանչված"
+        "revoked": "Հետ կանչված",
+        "disabled": "Անջատված"
       },
```

`qml/assets/languages/id.json`

Line 1734:

```diff
         "unchecked": "Belum diperiksa",
-        "revoked": "Dicabut"
+        "revoked": "Dicabut",
+        "disabled": "Nonaktif"
       },
```

`qml/assets/languages/it.json`

Line 1732:

```diff
         "unchecked": "Non controllato",
-        "revoked": "Revocato"
+        "revoked": "Revocato",
+        "disabled": "Disabilitato"
       },
```

`qml/assets/languages/ja.json`

Line 3194:

```diff
         "unchecked": "未確認",
-        "revoked": "取り消し済み"
+        "revoked": "取り消し済み",
+        "disabled": "無効"
       },
```

`qml/assets/languages/ko.json`

Line 1734:

```diff
         "unchecked": "미확인",
-        "revoked": "철회됨"
+        "revoked": "철회됨",
+        "disabled": "사용 안 함"
       },
```

`qml/assets/languages/nl.json`

Line 1732:

```diff
         "unchecked": "Niet gecontroleerd",
-        "revoked": "Ingetrokken"
+        "revoked": "Ingetrokken",
+        "disabled": "Uitgeschakeld"
       },
```

`qml/assets/languages/pl.json`

Line 3192:

```diff
         "unchecked": "Niesprawdzona",
-        "revoked": "Wycofana"
+        "revoked": "Wycofana",
+        "disabled": "Wyłączona"
       },
```

`qml/assets/languages/pt.json`

Line 1732:

```diff
         "unchecked": "Não verificado",
-        "revoked": "Revogado"
+        "revoked": "Revogado",
+        "disabled": "Desativado"
       },
```

`qml/assets/languages/ru.json`

Line 1733:

```diff
         "unchecked": "Не проверен",
-        "revoked": "Отозван"
+        "revoked": "Отозван",
+        "disabled": "Отключён"
       },
```

`qml/assets/languages/sr.json`

Line 1734:

```diff
         "unchecked": "Непроверен",
-        "revoked": "Опозван"
+        "revoked": "Опозван",
+        "disabled": "Онемогућен"
       },
```

`qml/assets/languages/tr.json`

Line 1734:

```diff
         "unchecked": "Denetlenmedi",
-        "revoked": "Geri çekildi"
+        "revoked": "Geri çekildi",
+        "disabled": "Devre dışı"
       },
```

`qml/assets/languages/ua.json`

Line 1733:

```diff
         "unchecked": "Не перевірено",
-        "revoked": "Відкликано"
+        "revoked": "Відкликано",
+        "disabled": "Вимкнено"
       },
```

`qml/assets/languages/vi.json`

Line 1734:

```diff
         "unchecked": "Chưa kiểm tra",
-        "revoked": "Đã thu hồi"
+        "revoked": "Đã thu hồi",
+        "disabled": "Đã tắt"
       },
```

`qml/assets/languages/zh.json`

Line 1734:

```diff
         "unchecked": "未审核",
-        "revoked": "已撤销"
+        "revoked": "已撤销",
+        "disabled": "已禁用"
       },
```

`qml/assets/languages/zh_tw.json`

Line 1734:

```diff
         "unchecked": "未審核",
-        "revoked": "已撤銷"
+        "revoked": "已撤銷",
+        "disabled": "已停用"
       },
```


</details>

### Warnings

- Derive on upstream head: src/quickshell/sdk: folder is neither a mapped component nor ignored

<details>
<summary>3 overlaps settled by the bot</summary>

**both sides changed different words**

- qml/popouts/TrayBase.qml:62

**the qmldir has upstream&#x27;s new lines**

- qml/qmldir
- qml/reusables/qmldir


</details>

<details>
<summary>2 new files</summary>

- qml/reusables/behavior/StretchSpring.qml
- qml/singletons/system/IconTheme.qml

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- src/quickshell/reusables/inputs/FilePicker.qml: 1 added or changed, 1 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 17 upstream commits</summary>

- [3b0dd41c9b29](https://github.com/ilyamiro/serpantinum/commit/3b0dd41c9b2964dd57e5679ac0677fef02f90644) — ilyamiro: feat(website): show new plugins among trending ones and suggest smaller ones
- [205ea3bafbb5](https://github.com/ilyamiro/serpantinum/commit/205ea3bafbb55a77d05c1021a23fc890ebb363d1) — ilyamiro: fix: make Shift+Tab work in the file picker, screenshot overlay and color picker
- [62983a19b527](https://github.com/ilyamiro/serpantinum/commit/62983a19b527e4584d30f785b7236571cda0b3f8) — ilyamiro: fix(plugins): open popups under the plugin&#x27;s bar module when opened from the launcher, menu or command line
- [71c8ddecb787](https://github.com/ilyamiro/serpantinum/commit/71c8ddecb78786f86b9fab514fabe3741ff322c5) — ilyamiro: feat(plugins): list plugins in their own column with their settings on the right
- [e7a7794d4b3e](https://github.com/ilyamiro/serpantinum/commit/e7a7794d4b3ec4115e169f550d7604ca54b26049) — ilyamiro: feat(plugins): put the filter and update buttons in one header, widen the plugin column and always keep a plugin selected
- [6165ad101452](https://github.com/ilyamiro/serpantinum/commit/6165ad1014521de50705128edcef651b735e4072) — ilyamiro: feat(plugins): show disabled plugins in grey with a label and move the filter and disable switch into the header
- [6459af8db740](https://github.com/ilyamiro/serpantinum/commit/6459af8db740d7372f6b685cfe979f78d76d304e) — ilyamiro: feat: stretch the selection between sidebar rows and fill it with the accent colour in the settings
- [ee0afe2a19a5](https://github.com/ilyamiro/serpantinum/commit/ee0afe2a19a5c374e1ee6d40730b7457126b2ea0) — ilyamiro: feat(plugins): remember the selected plugin and open the plugins page faster
- [9d846198e137](https://github.com/ilyamiro/serpantinum/commit/9d846198e137be0b175fb2a7647edb6cb6fb103c) — ilyamiro: feat(plugins): let plugins change the icons of the shell right away
- [33947e946c80](https://github.com/ilyamiro/serpantinum/commit/33947e946c809d008034ef73ca51d03851a6897d) — ilyamiro: docs: tell plugin authors to stop their programs when the permission is taken away
- [9f423578ad91](https://github.com/ilyamiro/serpantinum/commit/9f423578ad91a6f8d3b16dc7fee433a2c5348eb8) — ilyamiro: docs: allow plugins of one author to share a preview style
- [9b5856ec8298](https://github.com/ilyamiro/serpantinum/commit/9b5856ec82985d623043b6fdba40c130bb4202e8) — ilyamiro: chore(aur): bundle Ski 0.8.0
- [17b6a29f5bab](https://github.com/ilyamiro/serpantinum/commit/17b6a29f5bab87d31bce352e8f2457b320c0c3e4) — ilyamiro: chore(install): require Ski 0.8.0
- [522d6d015d01](https://github.com/ilyamiro/serpantinum/commit/522d6d015d01d651890bdbc060dcffc84c21799a) — ilyamiro: docs: warn plugin authors about blur inside a card and previews in another language
- [8ea94f1e9f57](https://github.com/ilyamiro/serpantinum/commit/8ea94f1e9f5742ba53a1014043ef038d8e88e2ca) — ilyamiro: feat(website): add replies to preset and plugin comments
- [ea6b5fcc8fc5](https://github.com/ilyamiro/serpantinum/commit/ea6b5fcc8fc50a7caf0060e9594c59c022866186) — ilyamiro: fix(popouts): prevent a crash when a screen is unplugged with the desktop menu open
- [18100ca85260](https://github.com/ilyamiro/serpantinum/commit/18100ca85260ba05542913b69337b18537668107) — ilyamiro: fix: load WebP images by adding the Qt image formats package

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
