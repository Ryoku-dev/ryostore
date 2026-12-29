## Upstream update: tansu

- [Blapples/SekaiPop](https://github.com/Blapples/SekaiPop): [5234432ba51d → eb0b04b73c57](https://github.com/Blapples/SekaiPop/compare/5234432ba51d054a8505fe3516b316bdecf2494e...eb0b04b73c57ebe7717b941855e791ef2413421c)

**2 things Ryoku does not ship, 10 decisions, 5 places to merge by hand in 1 file.** 32 port files touched, 0 overlaps settled by the bot.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] program `gcalcli`, used by qml/services/GoogleCalendarService.qml
- [ ] program `hyprmon`, used by qml/services/HyprmonService.qml

### What changes for people

- Battery popup: connected Bluetooth devices and their levels (#192)
- Calendar: Google Calendar events, read-only, through gcalcli (#191)
- Weather: air quality, with an off switch (#190)
- Calendar card: a disc size, reached from Edit Desktop, Settings and ipc (#189)
- Settings: a change made while the shell starts no longer resets every other option
- Themes: keep several named custom palettes (issue #164)
- Plugins: an install shows its progress when git isn&#x27;t in English
- Keybinds: the List view scrolls by the shell&#x27;s wheel step, like every other list
- Displays (hyprmon): changelog lines for the hyprmon handler (#167), its follow-ups and the tray submenus (#179); DISPLAYS.md and DEVLOG
- Displays: workspaces coming back to a screen are moved in one ordered hyprctl batch, and Keep writes no monitors.lua while hyprmon is the handler but missing
- Displays (hyprmon): the monitor files follow the display handler however it changes, and the card says when hyprmon is missing
- Displays (hyprmon): re-running install.sh keeps hyprmon.lua and its line in hyprland.lua, and makes no monitors.lua beside them
- Displays (hyprmon): profiles named in hyprmon&#x27;s own app work, hyprmon in ~/go/bin is found, and a new profile goes last
- Shell font: pick the font the shell itself uses (issue #162)
- Keep ancestor tray menus open during submenu navigation
- ... and 37 more. The full list is in `data/upstream/report.json`.

### Decide

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/services/ThemeService.qml` lacks customIdFor, customList, customName, deleteCustom, isCustom, nextCustomName, renameCustom

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `qml/modules/tansu/settings/SettingsPageDesktop.qml`: upstream changed the source of Ryoku adapter qml/modules/tansu/settings/SettingsPageDesktop.qml since 5234432ba51d: 89 lines added, 5 lines removed
- [ ] `qml/modules/tansu/settings/SettingsPageGeneral.qml`: upstream changed the source of Ryoku adapter qml/modules/tansu/settings/SettingsPageGeneral.qml since 5234432ba51d: 72 lines added, 0 lines removed
- [ ] `qml/scripts/state/google-agenda-state.sh`: upstream changed the source of Ryoku adapter qml/scripts/state/google-agenda-state.sh since the first look: 67 lines added, 0 lines removed
- [ ] `qml/services/DesktopPresetService.qml`: upstream changed the source of Ryoku adapter qml/services/DesktopPresetService.qml since 5234432ba51d: 44 lines added, 9 lines removed
- [ ] `qml/services/QuickSource.qml`: upstream changed the source of Ryoku adapter qml/services/QuickSource.qml since 5234432ba51d: 19 lines added, 8 lines removed
- [ ] `qml/services/SettingsService.qml`: upstream changed the source of Ryoku adapter qml/services/SettingsService.qml since 5234432ba51d: 92 lines added, 25 lines removed
- [ ] `qml/services/WeatherSource.qml`: upstream changed the source of Ryoku adapter qml/services/WeatherSource.qml since 5234432ba51d: 165 lines added, 3 lines removed

**Not allowed by the store's checks**

- [ ] `qml/services/GoogleCalendarService.qml`: relative import &#x27;../modules/sekai/bar/CalendarMath.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/services/HyprmonService.qml`: relative import &#x27;../modules/common/functions/DisplayMath.js&#x27; points at nothing in the item, so this file cannot load

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve tansu <file>`; it takes the paths of the decisions too.

- [ ] `qml/modules/tansu/bar/TrayPopups.qml`: line 168, 197, 448, 664, 671

<details>
<summary>What upstream changed at each place</summary>

`qml/modules/tansu/bar/TrayPopups.qml`

Line 168:

```diff
-    readonly property int entryCount: opener.children ? opener.children.values.length : 0
+    readonly property int entryCount: activeMenuOpener.children ? activeMenuOpener.children.values.length : 0
```

Line 197:

```diff
-    readonly property var menuHandle: menuStack.length > 0
-        ? menuStack[menuStack.length - 1]
-        : (menuItem ? menuItem.menu : null)
+    readonly property var activeMenuOpener: menuStack.length > 0
+        ? menuStack[menuStack.length - 1] : opener
```

Line 448:

```diff
-    // The app's own menu entries. Only reads while there's a menu open.
+    // Keep the root handle open for the entire menu session. Replacing it
+    // with a child entry would release the D-Bus tree owning that entry.
     QsMenuOpener {
         id: opener
-        menu: root.menuHandle
+        menu: root.menuItem ? root.menuItem.menu : null
     }
 
+    Component {
+        id: submenuComponent
+
+        QsMenuOpener {}
+    }
+
+    function openSubmenu(entry) {
+        if (!entry || !entry.hasChildren)
+            return
+        const child = submenuComponent.createObject(root, { menu: entry })
+        if (child)
+            menuStack = menuStack.concat([child])
+    }
+
+    function backSubmenu() {
+        if (menuStack.length === 0)
+            return
+        const child = menuStack[menuStack.length - 1]
+        menuStack = menuStack.slice(0, -1)
+        // destroy() is deferred; release the handle before its parent.
+        child.menu = null
+        child.destroy()
+    }
+
+    function clearSubmenus() {
+        const previous = menuStack
+        menuStack = []
+        for (let i = previous.length - 1; i >= 0; --i) {
+            previous[i].menu = null
+            previous[i].destroy()
+        }
...
```

Line 664:

```diff
-                entries: opener.children
+                entries: root.activeMenuOpener.children
```

Line 671:

```diff
-                onBackRequested: root.menuStack = root.menuStack.slice(0, -1)
-                onSubmenuRequested: entry => root.menuStack = root.menuStack.concat([entry])
+                onBackRequested: root.backSubmenu()
+                onSubmenuRequested: entry => root.openSubmenu(entry)
```


</details>


<details>
<summary>What upstream changed behind each adapter</summary>

`qml/modules/tansu/settings/SettingsPageDesktop.qml` (5234432ba51d)

```diff
@@ -1,6 +1,7 @@
 import QtQuick
 import qs.services
 import qs.modules.common
+import "../../common/functions/ShellFont.js" as SF
 
 // Desktop: the wallpaper and how it changes, the widgets on the desktop,
 // the dock, and the effects that touch the whole screen.
@@ -305,11 +306,13 @@
 
         SettingChoice {
             label: "Calendar card size"
-            sublabel: "2 x 2 is the same size as the clock, user and weather cards"
-            current: CalendarCardService.size
+            sublabel: "2 x 2 is the same size as the clock, user and weather cards; the disc is just today's date"
+            // `face`, not `size`: a disc is saved as size "2x2", and the picker must not read as 2 x 2 then.
+            current: CalendarCardService.face
             options: [
                 { id: "full", label: "Full", icon: "open_in_full" },
-                { id: "2x2", label: "2 x 2", icon: "close_fullscreen" }
+                { id: "2x2", label: "2 x 2", icon: "close_fullscreen" },
+                { id: "disc", label: "Disc", icon: "radio_button_unchecked" }
             ]
             onPicked: id => CalendarCardService.setSize(id)
         }
@@ -1209,9 +1212,90 @@
         }
     }
 
-    // What was typed in the App fonts fields, for the matches under them.
+    // What was typed in the Shell font and App fonts fields, for the matches under them.
+    property string shellFontQuery: ""
     property string uiFontQuery: ""
     property string monoFontQuery: ""
+
+    // The shell's own texts (ShellFont.js, docs/SHELL-FONT.md): the same type-to-search
+    // picking as App fonts below, from the same list of installed fonts. "" is the
+    // shell's own font; one that isn't installed falls back to it.
+    SectionCard {
+        id: shellFontCard
...
```

`qml/modules/tansu/settings/SettingsPageGeneral.qml` (5234432ba51d)

```diff
@@ -2,12 +2,16 @@
 import Quickshell
 import qs.services
 import qs.modules.common
+import "../../common/functions/AqiMath.js" as AM
 
 // General: how the shell behaves, apart from how it looks. Time and units,
 // what the Quick Panel and notifications do, the launcher, the lockscreen,
 // and the shell itself.
 SettingsPage {
     id: page
+
+    // The optional air quality place typed below (see AqiMath.js: both fields, or none).
+    readonly property var aqiOverride: AM.override(SettingsService.get("aqi.latitude"), SettingsService.get("aqi.longitude"))
 
     SectionCard {
         title: "Time & alerts"
@@ -90,6 +94,42 @@
             onCleared: SettingsService.set("weather.location", "")
         }
 
+        SettingToggle {
+            icon: "air"
+            label: "Air quality"
+            detail: "The popup's Air quality tab and the card's air key, from Open-Meteo. Off: not fetched at all"
+            checked: SettingsService.flag("weather.air")
+            onToggled: SettingsService.toggle("weather.air")
+        }
+
+        SettingText {
+            visible: SettingsService.flag("weather.air")
+            label: "Air quality latitude"
+            sublabel: page.aqiOverride.latTyped && !page.aqiOverride.latOk
+                ? "Not a number from -90 to 90, so the weather's place is used"
+                : (page.aqiOverride.invalid
+                   ? "Needs the longitude too, so the weather's place is used"
+                   : "Optional. Empty = the weather's place. Degrees, north is positive")
+            value: SettingsService.get("aqi.latitude")
+            placeholder: "from the weather's place"
+            onSubmitted: text => SettingsService.set("aqi.latitude", text.trim())
...
```

`qml/scripts/state/google-agenda-state.sh` ()

```diff
@@ -0,0 +1,67 @@
+#!/bin/sh
+
+# Helper for GoogleCalendarService.qml: runs gcalcli and keeps a copy of what it
+# answered, so the calendar still has its Google entries after a restart (or
+# while offline) without asking Google again.
+#
+#   google-agenda-state.sh fetch <gcalcli> [args...]   run <gcalcli> [args...]
+#   google-agenda-state.sh load                        print the kept copy (or nothing)
+#   google-agenda-state.sh clear                       delete the kept copy (switched off)
+#
+# `fetch` prints what the service reads:
+#   - on success the kept copy: a "# synced YYYY-MM-DD HH:MM" line, then gcalcli's tsv
+#   - __GCAL_MISSING__ if <gcalcli> is not installed (nothing is run)
+#   - gcalcli's own message, then __GCAL_FAILED__, if it failed (the kept copy stays)
+#   - __GCAL_TIMEOUT__ if gcalcli gave no answer within $GCAL_TIMEOUT seconds (default 60):
+#     gcalcli's HTTP layer otherwise waits about a minute per try on a dead network
+#
+# The copy lives in ${XDG_STATE_HOME:-~/.local/state}/sekaipop/google-agenda.tsv, its own
+# file (not in calendarcard.json, which holds the card's own entries), written to a temp
+# file and moved into place so a crash mid-save cannot leave half a file. The answer is never
+# passed as an argument, so a big calendar has no size limit. It is a cache: delete it freely.
+# It holds the titles of private events, so it is readable by its owner only (umask 077),
+# and `clear` removes it when Google Calendar is switched off.
+
+umask 077
+mode="$1"
+dir="${XDG_STATE_HOME:-$HOME/.local/state}/sekaipop"
+file="$dir/google-agenda.tsv"
+
+case "$mode" in
+    fetch)
+        shift
+        command -v "$1" >/dev/null 2>&1 || { echo "__GCAL_MISSING__"; exit 0; }
+        err=$(mktemp 2>/dev/null) || err=/dev/null
+        limit="${GCAL_TIMEOUT:-60}"
+        if command -v timeout >/dev/null 2>&1; then
+            set -- timeout "$limit" "$@"
+        fi
+        out=$("$@" 2>"$err")
...
```

`qml/services/DesktopPresetService.qml` (5234432ba51d)

```diff
@@ -5,6 +5,7 @@
 import qs.modules.common
 import "../modules/common/functions/PresetParts.js" as PP
 import "../modules/common/functions/Framing.js" as FR
+import "../modules/common/functions/CustomPalettes.js" as CP
 
 // Desktop presets: save the whole look of the desktop under a name, wear it
 // again with one click. They live on the PRESETS tab of Edit Desktop's shelf
@@ -26,7 +27,14 @@
 // What a preset holds:
 //   settings    the Settings Panel's switches and numbers (SettingsService)
 //               except the ones listed in `keepExact` / `keepPrefix` below
-//   theme       the colour group and Light / Dark / Darker
+//   theme       the colour group and Light / Dark / Darker, and (`palettes`) the colours
+//               and names of the custom palettes it wears, on the main theme or a monitor
+//               (issue #164; docs/CUSTOM-PALETTES.md). Wearing the preset makes them exist
+//               again (ThemeService.adoptPalettes): the palette here with the same colours,
+//               else the preset's own id if it is free, else a new palette. So a preset
+//               keeps its colours after a palette is renamed, recoloured or deleted, and on
+//               another machine, as it keeps its pictures. A preset from before has no
+//               `palettes` and wears "custom" as before (the palette that id is here)
 //   bar         style, edge, and the left / centre / right arrangement
 //   widgets     every desktop widget listed in PresetWidgets.qml (clock, user card, weather, to-do,
 //               visualizer, calendar card, palette card, sticky notes, image frames): on or off,
@@ -88,7 +96,8 @@
 //                            Pomodoro times, the screenshot picker, the
 //                            wallpaper video / thumbnail engine, app and system
 //                            colour sync, Wallhaven's sort and filters in the
-//                            Wallpapers picker (the Quick Panel phone's own style and
+//                            Wallpapers picker, the display handler and its
+//                            "Switch by itself" (the Quick Panel phone's own style and
 //                            settings are NOT here: they are the `phone` part below)
 //   each widget's `skip`     (PresetWidgets.qml) the visualizer's audio engine and
 //                            performance switches, the clock's 24-hour format, the
@@ -141,7 +150,13 @@
         "battery.alerts",      // and whether the low-battery warnings are on
         "weather.fahrenheit",
         "weather.location",
+        "weather.air",         // whether the air quality is fetched at all
+        "aqi.latitude",        // the air quality place override is the person's, like the weather's place
...
```

`qml/services/QuickSource.qml` (5234432ba51d)

```diff
@@ -1387,8 +1387,13 @@
         }
     }
 
-    property var bluetoothDevices: []      // [{address, name, connected, battery}]
+    property var bluetoothDevices: []      // [{address, name, connected, battery, icon}]
     property bool bluetoothScanning: false
+    // The battery popup's Devices list (BatteryPopup.qml) reads bluetoothDevices
+    // too, so the bar and the Quick Panel never show two different levels for one
+    // device. Each open popup counts itself in here while it is open, which keeps
+    // the list fresh (bluetoothLiveRefresh) whether or not the phone is up.
+    property int bluetoothBatteryWatchers: 0
     property bool bluetoothManualScanning: false
     property bool bluetoothDialogOpen: false
     property string bluetoothConnectingAddress: ""
@@ -1400,7 +1405,9 @@
     // `bluetoothctl info` round trip. The one exception is a connected
     // device: it gets a single `bluetoothctl info` for its battery level
     // (BlueZ's "Battery Percentage"; empty when the device doesn't report
-    // one). Each line is `mac|connected|battery|name`. No discovery here — pairing a new
+    // one) and its BlueZ icon name ("input-gaming", "audio-headset"...), read
+    // from that same call. Each line is `mac|connected|battery|icon|name`, the
+    // name last because it may hold a `|`. No discovery here — pairing a new
     // device needs bluetoothctl's own agent for the PIN/confirm prompt,
     // which doesn't fit this dialog; "Refresh" just re-runs this.
     readonly property string bluetoothListScript: [
@@ -1413,10 +1420,13 @@
         "  conn=0",
         "  printf '%s\\n' \"$c\" | grep -q \"$mac\" && conn=1",
         "  batt=",
+        "  icon=",
         "  if [ \"$conn\" = 1 ]; then",
-        "    batt=$(timeout 2 bluetoothctl info \"$mac\" </dev/null 2>/dev/null | sed -n 's/.*Battery Percentage:.*(\\([0-9]*\\)).*/\\1/p' | head -n1)",
+        "    info=$(timeout 2 bluetoothctl info \"$mac\" </dev/null 2>/dev/null)",
+        "    batt=$(printf '%s\\n' \"$info\" | sed -n 's/.*Battery Percentage:.*(\\([0-9]*\\)).*/\\1/p' | head -n1)",
+        "    icon=$(printf '%s\\n' \"$info\" | sed -n 's/^[[:space:]]*Icon: *\\([A-Za-z0-9_-]*\\).*/\\1/p' | head -n1)",
         "  fi",
-        "  printf '%s|%s|%s|%s\\n' \"$mac\" \"$conn\" \"$batt\" \"$name\"",
+        "  printf '%s|%s|%s|%s|%s\\n' \"$mac\" \"$conn\" \"$batt\" \"$icon\" \"$name\"",
         "done"
...
```

`qml/services/SettingsService.qml` (5234432ba51d)

```diff
@@ -157,8 +157,19 @@
         // ===== Weather =====
         "weather.location": "",         // "" = a guess from your IP; else a city name ("Paris", "Springfield, Illinois") or lat,lon
         "weather.view": "days",         // the popup's second row: days | hourly
+        "weather.air": true,            // fetch the air quality with the weather (the popup's tab, the card's air key); off = no request
+        // Air quality (fetched with the weather by WeatherSource.qml) is read for the place the weather found. These two are an
+        // OPTIONAL override, as text so a text field can hold it: plain degrees, latitude -90..90 (north +)
+        // and longitude -180..180 (east +; New York is -74.01). Both or none; "" = the weather's place.
+        "aqi.latitude": "",
+        "aqi.longitude": "",
         // Stars stuck on days in the calendar popup: "2026-10-09:2,..." (date : attribute colour 1-5).
         "calendar.marks": "",
+        // Google Calendar (services/GoogleCalendarService.qml, through gcalcli; docs/GOOGLE-CALENDAR.md).
+        // Off until switched on: nothing runs and nothing is shown while it is off.
+        "google.enabled": false,
+        "google.calendars": "",         // calendar names, separated by commas; "" = all of them
+        "google.gcalcliPath": "",       // "" = `gcalcli` from the PATH; else the full path to it
         // ===== Desktop =====
         // Desktop Focus Mode (services/FocusService.qml): the desktop widgets go away while
         // applications are on the workspace, and what they were doing pauses.
@@ -274,6 +285,9 @@
         "appearance.iconTheme": "",
         "appearance.cursorTheme": "",
         "appearance.cursorSize": 24,
+        // The font of the shell's own texts (ShellFont.js, Settings > Desktop > Shell font).
+        // "" = the shell's own, Google Sans Flex; a font that isn't installed falls back to it.
+        "appearance.shellFont": "",
         // The font GTK / Qt / KDE apps use (AppFontService.qml), picked in Settings > Desktop >
         // App fonts and put back at start. "" / 0: not picked here, the system's stays.
         "appFonts.ui": "",
@@ -284,17 +298,32 @@
         "hooks.wallpaper": "",
         "hooks.lockWallpaper": "",
         "hooks.theme": "",
-        "hooks.lock": ""
+        "hooks.lock": "",
+        // ===== Displays (Settings > Hyprland > Displays) =====
+        // Who keeps the monitor setup: "sekaipop" (the card writes ~/.config/hypr/monitors.lua)
+        // or "hyprmon" (profiles kept by hyprmon, written to hyprmon.lua; HyprmonService.qml).
+        "display.handler": "sekaipop",
...
```

`qml/services/WeatherSource.qml` (5234432ba51d)

```diff
@@ -3,6 +3,7 @@
 import QtQuick
 import qs.services
 import "../modules/common/functions/OpenMeteo.js" as OM
+import "../modules/common/functions/AqiMath.js" as AM
 
 // The system side of the bar's weather pill and its dropdown
 // (WeatherPopup.qml) and of the desktop weather card -- with MediaSource.qml,
@@ -47,6 +48,16 @@
 // shared state across monitors) -- but weather barely moves minute to
 // minute, so this refreshes far less often than those do. Opening the
 // popup asks for a fresh reading when the last one is a few minutes old.
+//
+// Air quality is part of the same reading: the place that is found once is used for both,
+// and one refresh, one timer and one `loading` ask Open-Meteo for the forecast and for the
+// air together (two requests, as they are two APIs). The air is kept apart in `air`
+// (air.aqi, air.level, air.pollutants, ...), so a failed air request never spoils the
+// weather, and the other way round. The popup's Air quality tab (AqiPanel.qml) reads
+// `air`. Settings -> General -> Weather has optional latitude / longitude fields that read
+// the air for another place, and a switch that turns the air off: then no air request is made
+// and the tab and the card's air key are hidden. The plain logic is
+// modules/common/functions/AqiMath.js.
 Scope {
     id: root
 
@@ -111,10 +122,124 @@
     // True while a request is in flight; failed is true when the last try
     // didn't produce anything usable (the previous readings stay on show, unless
     // the place itself was the problem).
-    readonly property bool loading: geocode.running || ipLookup.running || fetch.running
+    readonly property bool loading: geocode.running || ipLookup.running || fetch.running || airFetch.running
     property bool failed: false
     property string problemText: ""
     property double lastFetchMs: 0
+
+    // ===== air quality, fetched with the weather =====
+    // Settings -> General -> Weather -> Air quality. Off: no air request at all.
+    readonly property bool airEnabled: SettingsService.flag("weather.air")
+
+    // The place the air is read for: the optional override in Settings (both fields, or
...
```


</details>

<details>
<summary>6 new files</summary>

- qml/modules/common/functions/AqiMath.js
- qml/modules/common/functions/CustomPalettes.js
- qml/modules/common/functions/HyprmonMath.js
- qml/modules/common/functions/ShellFont.js
- qml/modules/tansu/bar/AqiPanel.qml
- qml/modules/tansu/bar/BtDevices.js

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 74 upstream commits</summary>

- [d82164a9de2b](https://github.com/Blapples/SekaiPop/commit/d82164a9de2bdfa8ff059b1c5f0821a73bddd4b3) — Ostrogoth: displays: HyprmonMath.js, pure helpers for a hyprmon display handler (matching, choosing, saving profiles) + tests
- [4aec3dd75ad7](https://github.com/Blapples/SekaiPop/commit/4aec3dd75ad78b9c98759761dadb9c0cdcf8acb6) — Ostrogoth: displays: scripts/hyprland/hyprmon.sh, hyprmon profiles (list, save, rename, delete, order, apply) + test
- [225d0b1e08da](https://github.com/Blapples/SekaiPop/commit/225d0b1e08da7e8cc55ce07780b93b8a238f6d22) — Ostrogoth: displays.sh apply: optional 7th field (transform, vrr, bitdepth, cm, sdr levels, mirror), each checked + tests
- [f82ae125814c](https://github.com/Blapples/SekaiPop/commit/f82ae125814cc63cea9f9c4e5e8eb11a67bd7880) — Ostrogoth: displays: HyprmonService (profiles, auto-switch on hotplug, no-screen guard), DisplayService hyprmon mode (extras, mirror, save to profile), settings keys + tests
- [1d787b7ca733](https://github.com/Blapples/SekaiPop/commit/1d787b7ca7333acf18d66eb8dd9f323867f41f12) — Ostrogoth: Settings &gt; Hyprland &gt; Displays: Display handler (SekaiPop \| hyprmon), hyprmon profiles (apply, order, rename, delete, save as, auto-switch, keep target), per-screen mirror / rotation / VRR / colour depth / colour mode / SDR levels
- [453d21133a11](https://github.com/Blapples/SekaiPop/commit/453d21133a11fa8f3971e8ea4e7892a0ae34eb7d) — Ostrogoth: Displays card: one screen at a time (Screen tabs, or click it in the layout; the picked one is outlined)
- [1e7c9b99a04b](https://github.com/Blapples/SekaiPop/commit/1e7c9b99a04bdc0778924784654d993694d3ab4c) — Ostrogoth: Displays card: the picked profile and Keep&#x27;s target follow the profile that is on after a switch
- [5f1fc6bd043f](https://github.com/Blapples/SekaiPop/commit/5f1fc6bd043f2266a7eedd25c76af3bb49f4dbc0) — Ostrogoth: hyprmon auto-switch: only when the screens plugged in change (turning one off/on is not a plug), never during the Apply countdown
- [1dc6d86de90b](https://github.com/Blapples/SekaiPop/commit/1dc6d86de90bb7c6f1044967988732661de141cb) — Ostrogoth: hyprmon: the card&#x27;s &quot;on now&quot; falls back to the profile applied last when hyprmon finds no exact match (an off screen&#x27;s position)
- [0e68ff56f793](https://github.com/Blapples/SekaiPop/commit/0e68ff56f7936318008d18437616baf1e8f754eb) — Ostrogoth: displays (hyprmon): Apply and Go back send every setting, defaults included (Hyprland keeps an earlier transform / mirror / vrr / colour until given again, so Go back did not undo a rotation)
- [4fb88a78f95b](https://github.com/Blapples/SekaiPop/commit/4fb88a78f95b089ebe83fa627acc53dde76a673d) — Ostrogoth: Displays: workspaces of a screen that is turned off or mirrors are moved back to it when it is its own screen again (Hyprland does not)
- [a5eee72f233c](https://github.com/Blapples/SekaiPop/commit/a5eee72f233cccba81bb07caaa93ab52309600bd) — Ostrogoth: Displays: the main screen stays where it is when another one mirrors or goes off (normalizing moved it, and the rules going out one by one made Hyprland warn about overlapping screens)
- [b0e703ed7854](https://github.com/Blapples/SekaiPop/commit/b0e703ed78547d0093ab73a62a62078ae251eece) — Ostrogoth: Phone: when its screen goes away (unplugged, off, mirroring), it moves to the focused screen, so Settings and their countdown are seen and SUPER+I opens instead of closing an unseen phone
- [7ef3ceb7805c](https://github.com/Blapples/SekaiPop/commit/7ef3ceb7805c8df5aac1d43390c603ec35099913) — Ostrogoth: Phone: rebuild the window on the new screen (Qt had already moved it, so a screen change alone left it without a surface)
- [158ec0a23ede](https://github.com/Blapples/SekaiPop/commit/158ec0a23ede1768bc67d3860e9a8c42d25f16c4) — Ostrogoth: Phone: the click-away grab is let go while the window is rebuilt on a new screen, and the release that causes is not taken as a click away
- [ae3ec39b75bc](https://github.com/Blapples/SekaiPop/commit/ae3ec39b75bc87c734168d9bdca42f362cf57eb4) — Ostrogoth: hyprmon.sh apply: pass hyprmon&#x27;s failure on (it exited 0 whatever hyprmon did, so a failed apply was reported and remembered as applied)
- [daf15cf48851](https://github.com/Blapples/SekaiPop/commit/daf15cf48851742d72a113dd399a7403b95cca9a) — Ostrogoth: hyprmon.sh: use hyprmon&#x27;s own default folder, ~/.config/hyprmon (it ignores XDG_CONFIG_HOME; with it set, the card and hyprmon read different folders)
- [d113d3f1d743](https://github.com/Blapples/SekaiPop/commit/d113d3f1d743a4f5a8a82c7f4ddd4c82efa99a32) — Ostrogoth: shell.qml: start HyprmonService with the shell (it only existed once Settings &gt; Hyprland was opened, so no switching on plug / unplug and no no-screen check until then)
- [a8343a143eb8](https://github.com/Blapples/SekaiPop/commit/a8343a143eb81d3fd5e5eff83c973090466ec559) — Ostrogoth: displays.sh apply: check every spec before the first is sent (a bad one after a good one left the good screen changed) + test
- [ed32751aa9aa](https://github.com/Blapples/SekaiPop/commit/ed32751aa9aaeb46bd5063455adbe83dde9bd9ff) — Ostrogoth: Displays (hyprmon): Go back keeps VRR &quot;fullscreen only&quot; (the snapshot read Hyprland&#x27;s on / off and sent 1); one vrrPolicy() for the draft and the snapshot + test
- [dfd86a119632](https://github.com/Blapples/SekaiPop/commit/dfd86a119632767a45aa66347ef47460e4ee806b) — Ostrogoth: hyprmon auto-switch: a plug during the Apply countdown is kept and chosen when it ends; &quot;never no screen&quot; still runs meanwhile; a guard-only read no longer marks the screens as handled (HyprmonMath.topologyStep + tests)
- [c9f065e4127c](https://github.com/Blapples/SekaiPop/commit/c9f065e4127c0fa3874529b256b6a49f91cee0cc) — Ostrogoth: hyprmon auto-switch: monitor events in the quiet time after an apply are checked once it ends instead of dropped (a real unplug could be lost)
- [06ecb8b2c172](https://github.com/Blapples/SekaiPop/commit/06ecb8b2c1721443bad9ccdf7384308d0ba46293) — Ostrogoth: Display handler: switching sets the other tool&#x27;s monitor rules aside (hyprmon.lua / monitors.lua), so a reload loads only the chosen one&#x27;s; SekaiPop with no monitors.lua saves the screens as they are (display-handler.sh + test); displays.sh takes HYPR_DIR
- [467e81eb1dfd](https://github.com/Blapples/SekaiPop/commit/467e81eb1dfd1809baaa36bee9e313ec98cd8077) — Ostrogoth: hyprmon.sh list: keep the ordered names in a variable instead of a PID-named file in /tmp (predictable, and &#x27;&gt;&#x27; follows a symlink planted there)
- [48109ba69a34](https://github.com/Blapples/SekaiPop/commit/48109ba69a34d95c4dd72c9f6b8a78741227c718) — Ostrogoth: HyprmonService.saveProfile: the profile goes through a mktemp file (0600, fresh name) removed by a trap, not a guessable /tmp path written with &#x27;&gt;&#x27;
- [0199180feec6](https://github.com/Blapples/SekaiPop/commit/0199180feec641fb8e47356ebfb88345c729e345) — Ostrogoth: HyprmonService.apply: run the no-screen check after a failed apply too (an undock with the panel off and a failing hyprmon left no screen on)
- [0c0c35d12fa2](https://github.com/Blapples/SekaiPop/commit/0c0c35d12fa2cb97627b91dc3d9c014b35ffc097) — Ostrogoth: Displays: a mirroring screen is never the main one (picker, setMain, the read-time and turn-off fallbacks): it has no place in the layout, so Placed did nothing
- [c40a1342b54b](https://github.com/Blapples/SekaiPop/commit/c40a1342b54b4bb6552650546aad11c096016c30) — Ostrogoth: Displays (hyprmon): Keep follows a rename of its target profile, forgets a deleted one, and never makes a profile that is no longer there
- [86490694f182](https://github.com/Blapples/SekaiPop/commit/86490694f182d2a1d8893059713aa7b77e20f5a4) — Ostrogoth: HyprmonService: commands wait their turn in a queue instead of being refused while one runs (a Keep or an automatic switch during a rename was lost) + queue test
- [4d3b4ebc9a29](https://github.com/Blapples/SekaiPop/commit/4d3b4ebc9a29d24c7abe3930f6aa5a32c74974da) — Ostrogoth: Displays: a screen read started before an Apply no longer moves back the workspaces that Apply just noted (reads remember the Apply they started in) + test
- [e1575c1b0170](https://github.com/Blapples/SekaiPop/commit/e1575c1b0170708b5ab45595a13019db1753dda6) — Ostrogoth: hyprmon.sh apply: rename a mirror&#x27;s source to the connector its screen is on now (hyprmon matches screens by hardware id but sends the saved name), via a private copy of the profile + tests
- [977022c942d8](https://github.com/Blapples/SekaiPop/commit/977022c942d8afb700d58930e0699ae7d63256fd) — Ostrogoth: Displays (hyprmon): Save screens as empties its field once the save is taken (Enter, then the focus change, submitted twice: saved and applied the profile twice)
- [ded25e1e1f5a](https://github.com/Blapples/SekaiPop/commit/ded25e1e1f5af6ab2df732391a9d1b2aa2882a3a) — Ostrogoth: HyprmonService: hyprmon commands still waiting when the handler is switched to SekaiPop are dropped (a save&#x27;s apply could run after the switch and bring hyprmon&#x27;s rules back) + queue test
- [75444e2b30d5](https://github.com/Blapples/SekaiPop/commit/75444e2b30d573bfdccd818e901d0f996d35eb94) — Ostrogoth: HyprmonService: a waiting save / apply follows a rename of its profile and is dropped on its delete (a Keep queued during a rename saved under the old name) + queue test
- [ca3b72fe7bdb](https://github.com/Blapples/SekaiPop/commit/ca3b72fe7bdb92f38196208079f95ef50e4c8ba6) — Ostrogoth: HyprmonService: a command&#x27;s completion handler that throws no longer stalls the queue (every later command waited for ever) + test
- [92aecfc3b511](https://github.com/Blapples/SekaiPop/commit/92aecfc3b511bec933324696d0a8f7d11bca8fcc) — Ostrogoth: Displays (hyprmon): after a delete the picked profile moves to the one on now, or the first in the order, instead of none
- [e33f5dda185e](https://github.com/Blapples/SekaiPop/commit/e33f5dda185e3796b123552d611ac0118db9487e) — Ostrogoth: Display handler: say &quot;Switching to … once the current change is done&quot; when the switch has to wait for a running command
- [1d52c744d46d](https://github.com/Blapples/SekaiPop/commit/1d52c744d46dc995dcd3359ee279bd20ddbc6438) — pipikatze: Keep ancestor tray menus open during submenu navigation
- [1b7cece362c6](https://github.com/Blapples/SekaiPop/commit/1b7cece362c6b394a61ccfc9ad11797c7b44000e) — pipikatze: Test tray submenu navigation and ancestor handle lifetime
- [c59dc58ad122](https://github.com/Blapples/SekaiPop/commit/c59dc58ad122ed9fcd5f806d7ea8a5d26a0cb85d) — Masshiro: Merge pull request #179 from pipikatze/fix/tray-submenu-lifecycle
- [452d38954081](https://github.com/Blapples/SekaiPop/commit/452d389540813e1b30d5eb668dd14d5d14816d02) — Masshiro: Merge pull request #167 from Raekh/display-handler
- [6266536adbfd](https://github.com/Blapples/SekaiPop/commit/6266536adbfdcd31d2d315f9b7aa37596f4b526f) — masshirodev: Shell font: pick the font the shell itself uses (issue #162)
- [e1e937d41551](https://github.com/Blapples/SekaiPop/commit/e1e937d415511d7477d76208f74ee481687fec7e) — Masshiro: Merge pull request #180 from masshirodev/feature/shell-font
- [25a6d84863d2](https://github.com/Blapples/SekaiPop/commit/25a6d84863d27bbb133e32e930480c6da70a729f) — masshirodev: Displays (hyprmon): profiles named in hyprmon&#x27;s own app work, hyprmon in ~/go/bin is found, and a new profile goes last
- [2b32aa247e41](https://github.com/Blapples/SekaiPop/commit/2b32aa247e4133a045e616028fcae296f67886a1) — masshirodev: Displays (hyprmon): re-running install.sh keeps hyprmon.lua and its line in hyprland.lua, and makes no monitors.lua beside them
- [b058fc46d3ff](https://github.com/Blapples/SekaiPop/commit/b058fc46d3ff05c0106f93b74f65980a19739242) — masshirodev: Displays (hyprmon): the monitor files follow the display handler however it changes, and the card says when hyprmon is missing
- [f0f22c8fcb6b](https://github.com/Blapples/SekaiPop/commit/f0f22c8fcb6b2a5bfb51c12199adc5809e843748) — masshirodev: Displays: workspaces coming back to a screen are moved in one ordered hyprctl batch, and Keep writes no monitors.lua while hyprmon is the handler but missing
- [7b6fc906ae21](https://github.com/Blapples/SekaiPop/commit/7b6fc906ae21b689f7cd2042140d4882e10e5e37) — masshirodev: Displays (hyprmon): changelog lines for the hyprmon handler (#167), its follow-ups and the tray submenus (#179); DISPLAYS.md and DEVLOG
- [d4de2f3ea5c9](https://github.com/Blapples/SekaiPop/commit/d4de2f3ea5c9765fd48eeb9aaf6b8a2e343284ab) — Masshiro: Merge pull request #181 from masshirodev/fix/hyprmon-followups
- [cbb705b70732](https://github.com/Blapples/SekaiPop/commit/cbb705b7073210510880453f4df8e99de1683239) — masshirodev: Tests: one runner for the whole suite (sekaipop/tests/run-all.sh), and docs/TESTS.md
- [a3ad81d1b275](https://github.com/Blapples/SekaiPop/commit/a3ad81d1b275a751b0d7651a1d2aa07d4f716bd6) — masshirodev: Tests: the analyzer test writes only into a folder of its own, and leaves the checkout alone
- [3261dd62f3b6](https://github.com/Blapples/SekaiPop/commit/3261dd62f3b6e119731222b2a93c4eff7e13466c) — masshirodev: Tests: the capsule dots are coloured by workspace number (d9a7d0c)
- [18f195a17739](https://github.com/Blapples/SekaiPop/commit/18f195a1773953abc494fca64850f95d4b56eb4e) — masshirodev: Tests: the dock takes the keyboard for the timer card too; the Files stack is still one (5734799)
- [231935e0d641](https://github.com/Blapples/SekaiPop/commit/231935e0d641eb0a7e5f5d3b09232f9629716914) — masshirodev: Tests: the lockscreen&#x27;s sleep also stops the fingerprint reader (5757f32)
- [2d6b30642f5f](https://github.com/Blapples/SekaiPop/commit/2d6b30642f5f55a1fa380e8fb7dfab728e210c6c) — masshirodev: Tests: wallpaper changes run the shell hooks (646d24f)
- [9675251485f0](https://github.com/Blapples/SekaiPop/commit/9675251485f07de0bf52e3ac1f13dfdb43658674) — masshirodev: Tests: the lyrics source test follows the widget&#x27;s later, deliberate changes
- [9e55e129f23f](https://github.com/Blapples/SekaiPop/commit/9e55e129f23f7f8daed41d66aab04281e594503d) — masshirodev: Tests: the power-press test reads only the lower button&#x27;s own stack
- [dbfd9c1c3cc0](https://github.com/Blapples/SekaiPop/commit/dbfd9c1c3cc0cda711fa85c9df42ecbd5f0c856e) — masshirodev: Tests: a centred popup keeps its bleed on every side
- [d77907356468](https://github.com/Blapples/SekaiPop/commit/d77907356468c40aa1c3a2f76f181672565da55f) — masshirodev: Tests: a FINAL Item name is free in a Scope (KeybindsPanel&#x27;s layer)
- [405b48a5fba4](https://github.com/Blapples/SekaiPop/commit/405b48a5fba45bb676e32f283d39d68827139081) — masshirodev: Tests: the hourly labels follow the clock&#x27;s 12 / 24-hour setting (42a3f49)
- [31e39d5b7b06](https://github.com/Blapples/SekaiPop/commit/31e39d5b7b06100a62aec64390cd9db55b3f9f46) — masshirodev: Keybinds: the List view scrolls by the shell&#x27;s wheel step, like every other list
- [ed27649f754e](https://github.com/Blapples/SekaiPop/commit/ed27649f754ea22a488c647a10024a1157a457bf) — masshirodev: Tests: the wheel test reads mt. as Theme., and lists the two areas with a wheel of their own
- [b38414ee908a](https://github.com/Blapples/SekaiPop/commit/b38414ee908a705606d7aad754f503dc9c08cf09) — masshirodev: Plugins: an install shows its progress when git isn&#x27;t in English
- [7ac33acf1bf5](https://github.com/Blapples/SekaiPop/commit/7ac33acf1bf57041eddb948c858f2a26729ddc4f) — masshirodev: Docs: DEVLOG for the red tests: each failure, its cause and its fix
- [adb83bba6d11](https://github.com/Blapples/SekaiPop/commit/adb83bba6d11daf9b2f53f87679633f76d1984b9) — Masshiro: Merge pull request #182 from masshirodev/fix/red-tests
- [b8a9e181c378](https://github.com/Blapples/SekaiPop/commit/b8a9e181c378ed341c05bb71cd856a8757b53067) — masshirodev: Themes: keep several named custom palettes (issue #164)
- [6714ecfd0c7f](https://github.com/Blapples/SekaiPop/commit/6714ecfd0c7fc11728f4859be1ce463f9a47edb5) — masshirodev: Tests: the Palette tool&#x27;s saved-palettes row is a sideways row with its own wheel handler, like favourites (issue #164)
- [8e91281657d2](https://github.com/Blapples/SekaiPop/commit/8e91281657d224d82870edba8c7db171487d30d7) — Masshiro: Merge pull request #183 from masshirodev/feature/custom-palettes
- [fdee25df4897](https://github.com/Blapples/SekaiPop/commit/fdee25df48976d5db533773fb0cd1887728db2ff) — masshirodev: Settings: a change made while the shell starts no longer resets every other option
- [da9f4f598d9b](https://github.com/Blapples/SekaiPop/commit/da9f4f598d9b28cd3156513c1828feb65e48f1a3) — Masshiro: Merge pull request #184 from masshirodev/fix/settings-lost-on-startup
- [73a4e7a8def0](https://github.com/Blapples/SekaiPop/commit/73a4e7a8def0304c344baef38b684ba03b227645) — Masshiro: Calendar card: a disc size, reached from Edit Desktop, Settings and ipc (#189)
- [b96f58b69470](https://github.com/Blapples/SekaiPop/commit/b96f58b694704789362869b8ae5a613d8f4e9e26) — Masshiro: Weather: air quality, with an off switch (#190)
- [043d0c4a38fb](https://github.com/Blapples/SekaiPop/commit/043d0c4a38fbf84f0966caba66e68fbf509f4a09) — Masshiro: Calendar: Google Calendar events, read-only, through gcalcli (#191)
- [eb0b04b73c57](https://github.com/Blapples/SekaiPop/commit/eb0b04b73c57ebe7717b941855e791ef2413421c) — Masshiro: Battery popup: connected Bluetooth devices and their levels (#192)

</details>

Local port contributors: carlos, neur0map.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
