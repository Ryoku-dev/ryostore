# Keybindings

Ryoku owns the global defaults. This package never installs an upstream compositor keymap.
Ported commands are available actions; custom chords must be added through Ryoku Settings > Windows > Keyboard shortcuts.
Unported definitions below are audit findings, not working shortcut claims.

| Chord | Command | Disposition | Reason |
| --- | --- | --- | --- |
| SUPER+W | ryogami wallpaper ui | platform | Ryoku owns this global shortcut; the package must not replace its handler. |
| SUPER+V | ryoku-shell clipboard | platform | Ryoku owns this global shortcut; the package must not replace its handler. |
| SUPER+ESCAPE | ryoku-shell quicksettings | platform | Ryoku owns this global shortcut; the package must not replace its handler. |
| SUPER+COMMA | ryoku-shell hub open | platform | Ryoku owns this global shortcut; the package must not replace its handler. |
| SUPER+PERIOD | ryoku-shell subshell-settings | platform | Ryoku owns this global shortcut; the package must not replace its handler. |
| dynamic / unnamed | not ported | excluded | The upstream shortcut template has no action of its own. Named instances use the Ryoku surface bus. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#nexus | ported | The caelestia shortcut adapter listens for caelestia#nexus on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#showall | ported | The caelestia shortcut adapter listens for caelestia#showall on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#dashboard | ported | The caelestia shortcut adapter listens for caelestia#dashboard on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#session | ported | The caelestia shortcut adapter listens for caelestia#session on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#launcher | ported | The caelestia shortcut adapter listens for caelestia#launcher on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | not ported | excluded | The adapted launcher toggles on the surface request. Its separate upstream release-interruption handler has no matching key-up event. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#sidebar | ported | The caelestia shortcut adapter listens for caelestia#sidebar on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#utilities | ported | The caelestia shortcut adapter listens for caelestia#utilities on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#screenshot | ported | The caelestia shortcut adapter listens for caelestia#screenshot on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#screenshotFreeze | ported | The caelestia shortcut adapter listens for caelestia#screenshotFreeze on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#screenshotClip | ported | The caelestia shortcut adapter listens for caelestia#screenshotClip on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#screenshotFreezeClip | ported | The caelestia shortcut adapter listens for caelestia#screenshotFreezeClip on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#lock | ported | The caelestia shortcut adapter listens for caelestia#lock on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | not ported | excluded | Ryoku owns authentication. The shell keeps the lock action and omits the upstream unlock shortcut. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#brightnessUp | ported | The caelestia shortcut adapter listens for caelestia#brightnessUp on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#brightnessDown | ported | The caelestia shortcut adapter listens for caelestia#brightnessDown on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| EVAL HL.BIND( | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | The upstream device refresh is compositor-specific. Device discovery stays with the Ryoku window manager provider. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#clearNotifs | ported | The caelestia shortcut adapter listens for caelestia#clearNotifs on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#toggleDnd | ported | The caelestia shortcut adapter listens for caelestia#toggleDnd on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#mediaToggle | ported | The caelestia shortcut adapter listens for caelestia#mediaToggle on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#mediaPrev | ported | The caelestia shortcut adapter listens for caelestia#mediaPrev on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#mediaNext | ported | The caelestia shortcut adapter listens for caelestia#mediaNext on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#mediaStop | ported | The caelestia shortcut adapter listens for caelestia#mediaStop on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#nexus | ported | Upstream global shortcut caelestia:nexus, reached on Ryoku&#x27;s surface bus route caelestia#nexus while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#showall | ported | Upstream global shortcut caelestia:showall, reached on Ryoku&#x27;s surface bus route caelestia#showall while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#dashboard | ported | Upstream global shortcut caelestia:dashboard, reached on Ryoku&#x27;s surface bus route caelestia#dashboard while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#session | ported | Upstream global shortcut caelestia:session, reached on Ryoku&#x27;s surface bus route caelestia#session while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#launcher | ported | Upstream global shortcut caelestia:launcher, reached on Ryoku&#x27;s surface bus route caelestia#launcher while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#sidebar | ported | Upstream global shortcut caelestia:sidebar, reached on Ryoku&#x27;s surface bus route caelestia#sidebar while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#utilities | ported | Upstream global shortcut caelestia:utilities, reached on Ryoku&#x27;s surface bus route caelestia#utilities while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#lock | ported | Upstream global shortcut caelestia:lock, reached on Ryoku&#x27;s surface bus route caelestia#lock while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#screenshot | ported | Upstream global shortcut caelestia:screenshot, reached on Ryoku&#x27;s surface bus route caelestia#screenshot while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#screenshotFreeze | ported | Upstream global shortcut caelestia:screenshotFreeze, reached on Ryoku&#x27;s surface bus route caelestia#screenshotFreeze while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#screenshotClip | ported | Upstream global shortcut caelestia:screenshotClip, reached on Ryoku&#x27;s surface bus route caelestia#screenshotClip while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#screenshotFreezeClip | ported | Upstream global shortcut caelestia:screenshotFreezeClip, reached on Ryoku&#x27;s surface bus route caelestia#screenshotFreezeClip while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call picker | ported | Upstream IPC target &#x27;picker&#x27; (open, openFreeze, openClip, openFreezeClip), live while the Caelestia frame runs. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call drawers | ported | Upstream IPC target &#x27;drawers&#x27; (toggle, list, isOpen), live while the Caelestia frame runs. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call nexus | ported | Upstream IPC target &#x27;nexus&#x27; (open), live while the Caelestia frame runs. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call toaster | ported | Upstream IPC target &#x27;toaster&#x27; (info, success, warn, error), live while the Caelestia frame runs. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call idleInhibitor | ported | Upstream IPC target &#x27;idleInhibitor&#x27; (isEnabled, toggle, enable, disable), live while the Caelestia frame runs. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call gameMode | ported | Upstream IPC target &#x27;gameMode&#x27; (isEnabled, toggle, enable, disable), live while the Caelestia frame runs. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#brightnessUp | ported | Caelestia brightness-up shortcut, bound through Ryoku&#x27;s surface route while the frame is active. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#brightnessDown | ported | Caelestia brightness-down shortcut, bound through Ryoku&#x27;s surface route while the frame is active. |
| dynamic / unnamed | qs -c shell ipc call brightness | ported | Caelestia brightness IPC provides get, getFor, set and setFor while the service is active. |
| dynamic / unnamed | not ported | excluded | The local drawers handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local nexus handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local toaster handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local picker handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The upstream lock IPC service is not a standalone keyboard action in this port. |
| dynamic / unnamed | not ported | excluded | The local brightness handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The upstream hypr IPC service is not a standalone keyboard action in this port. |
| dynamic / unnamed | not ported | excluded | The local notifs handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | not ported | excluded | The local mpris handler is reviewed separately. The original upstream shell is not launched alongside it. |
| dynamic / unnamed | qs -c shell ipc call audio cycleOutput | ported | The loaded component exposes audio.cycleOutput() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#clearNotifs | ported | The caelestia shortcut adapter listens for caelestia#clearNotifs on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#toggleDnd | ported | The caelestia shortcut adapter listens for caelestia#toggleDnd on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call notifs toggleDnd | ported | The loaded component exposes notifs.toggleDnd() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#mediaToggle | ported | The caelestia shortcut adapter listens for caelestia#mediaToggle on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#mediaPrev | ported | The caelestia shortcut adapter listens for caelestia#mediaPrev on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#mediaNext | ported | The caelestia shortcut adapter listens for caelestia#mediaNext on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#mediaStop | ported | The caelestia shortcut adapter listens for caelestia#mediaStop on the Ryoku surface bus while its component is loaded. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call mpris playPause | ported | The loaded component exposes mpris.playPause() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | wallpaper IPC. Wallpaper changes require an image path and are routed through Ryoku’s wallpaper picker. |

## Upstream definitions

### components/filedialog/FolderContents.qml


### components/misc/CustomShortcut.qml

- L4 `GlobalShortcut {`; keys: dynamic (e7cfa805c9a71020)

### components/widgets/ExtraIndicator.qml


### components/widgets/WavyTopRect.qml


### daemons/Shortcuts.qml

- L17 `CustomShortcut {`; keys: dynamic (952e75aa420956e7)
- L25 `CustomShortcut {`; keys: dynamic (8b81db3f2c12ce24)
- L38 `CustomShortcut {`; keys: dynamic (e3eb052e2c628b54)
- L51 `CustomShortcut {`; keys: dynamic (bcfbaafae64ceb84)
- L64 `CustomShortcut {`; keys: dynamic (83d046ef71158f61)
- L79 `CustomShortcut {`; keys: dynamic (21762d7dfa6d562b)
- L87 `CustomShortcut {`; keys: dynamic (d98b8ae15c2aa2d3)
- L100 `CustomShortcut {`; keys: dynamic (a12ee8c53dda66ea)
- L112 `IpcHandler {`; keys: dynamic (78a21b24b8670cd3)
- L139 `IpcHandler {`; keys: dynamic (9e476f3a0c998fe7)
- L147 `IpcHandler {`; keys: dynamic (f0c9428f31005b1b)

### modules/areapicker/AreaPicker.qml

- L50 `IpcHandler {`; keys: dynamic (8a8bc9f3e47b1bb6)
- L83 `CustomShortcut {`; keys: dynamic (90299792b1023a56)
- L96 `CustomShortcut {`; keys: dynamic (9e47afee6fef3d27)
- L109 `CustomShortcut {`; keys: dynamic (476b7824a36542e0)
- L122 `CustomShortcut {`; keys: dynamic (2174ae6d7e057098)

### modules/bar/Bar.qml


### modules/bar/popouts/kblayout/KbLayoutModel.qml


### modules/dashboard/media/BackgroundShapes.qml


### modules/lock/Lock.qml

- L44 `CustomShortcut {`; keys: dynamic (e7620c90540139f0)
- L52 `CustomShortcut {`; keys: dynamic (1343cedd0cc8f990)
- L59 `IpcHandler {`; keys: dynamic (e3cb8eb533c337dd)

### modules/nexus/pages/panels/UtilitiesPanel.qml


### modules/notifications/Content.qml


### modules/utilities/toasts/Toasts.qml


### services/Brightness.qml

- L97 `CustomShortcut {`; keys: dynamic (d7c93bae8a83034e)
- L105 `CustomShortcut {`; keys: dynamic (380aa232071e5117)
- L112 `IpcHandler {`; keys: dynamic (06f64b9a525db150)

### services/Hypr.qml

- L114 `extras.batchMessage([&#x27;eval hl.bind(&quot;Caps_Lock&quot;, hl.dsp.global(&quot;caelestia:refreshDevices&quot;), { locked = true, non_consuming = true, ignore_mods = true, release = true })&#x27;, &#x27;eval hl.bind(&quot;Num_Lock&quot;, hl.dsp.global(&quot;caelestia:refreshDevices&quot;), { locked = true, non_consuming = true, ignore_mods = true, release = true })&#x27;, &#x27;eval hl.bind(&quot;code:66&quot;, hl.dsp.global(&quot;caelestia:refreshDevices&quot;), { locked = true, non_consuming = true, ignore_mods = true, release = true })&#x27;]);`; keys: EVAL HL.BIND( (fbac0e281c2750a5)
- L195 `IpcHandler {`; keys: dynamic (7200b3be98ebb2eb)
- L212 `CustomShortcut {`; keys: dynamic (a18f95fff326e164)

### services/Nmcli.qml


### services/NotifData.qml


### services/Notifs.qml

- L131 `CustomShortcut {`; keys: dynamic (49cfe5aa3aa29081)
- L142 `CustomShortcut {`; keys: dynamic (3eaf8797c6df005d)
- L151 `IpcHandler {`; keys: dynamic (6c475d3df1a44eb8)

### services/Players.qml

- L95 `CustomShortcut {`; keys: dynamic (50ad4e86d27099e2)
- L107 `CustomShortcut {`; keys: dynamic (5823bc86d4d61013)
- L119 `CustomShortcut {`; keys: dynamic (7481108691cf025b)
- L131 `CustomShortcut {`; keys: dynamic (77bf328ddb66febb)
- L138 `IpcHandler {`; keys: dynamic (98589e1fa85cbc55)

### services/VPN.qml


### services/Weather.qml


### qml/daemons/Shortcuts.qml

- L36 `CustomShortcut {`; keys: dynamic (2c74c46552ecf7ee)
- L42 `CustomShortcut {`; keys: dynamic (1ec113e702bc6933)
- L54 `CustomShortcut {`; keys: dynamic (8ad62dc52444f938)
- L60 `CustomShortcut {`; keys: dynamic (af3867135c3f573e)
- L66 `CustomShortcut {`; keys: dynamic (026ad66359f00a09)
- L72 `CustomShortcut {`; keys: dynamic (cb6f1a0183fe2eb7)
- L81 `CustomShortcut {`; keys: dynamic (8ef0baf5d21e9c1e)
- L88 `CustomShortcut {`; keys: dynamic (ad1998453c2427d4)
- L101 `CustomShortcut {`; keys: dynamic (8eeeb75ff8b0bc93)
- L107 `CustomShortcut {`; keys: dynamic (cce9317fa554cf44)
- L113 `CustomShortcut {`; keys: dynamic (69c61d29120a9977)
- L119 `CustomShortcut {`; keys: dynamic (a77a3588be294dc8)
- L125 `IpcHandler {`; keys: dynamic (2c2669d879cdd343)
- L145 `IpcHandler {`; keys: dynamic (c8354d7b5785e3c0)
- L168 `IpcHandler {`; keys: dynamic (6f7c9b5c92d39cf9)
- L176 `IpcHandler {`; keys: dynamic (62f8039b85d0dd26)
- L196 `IpcHandler {`; keys: dynamic (9f072b73b22c350a)

### qml/daemons/GameMode.qml

- L34 `IpcHandler {`; keys: dynamic (557a3439d2cfad83)

### qml/services/Brightness.qml

- L85 `CustomShortcut {`; keys: dynamic (0555cc76f759aab5)
- L93 `CustomShortcut {`; keys: dynamic (c0633ee2ace7217f)
- L100 `IpcHandler {`; keys: dynamic (b8befd8f8b9134c7)

### qml/services/Audio.qml

- L187 `IpcHandler {`; keys: dynamic (db791976016cc1b9)

### qml/services/Notifs.qml

- L131 `CustomShortcut {`; keys: dynamic (ae20e742ba11ad9a)
- L142 `CustomShortcut {`; keys: dynamic (c95b98ecf1aa6716)
- L151 `IpcHandler {`; keys: dynamic (f1962c6a8b550669)

### qml/services/Players.qml

- L95 `CustomShortcut {`; keys: dynamic (72bc87988188462e)
- L107 `CustomShortcut {`; keys: dynamic (12f80fd56ca06569)
- L119 `CustomShortcut {`; keys: dynamic (0d73b9dec8548549)
- L131 `CustomShortcut {`; keys: dynamic (ba1db196a7b71ceb)
- L138 `IpcHandler {`; keys: dynamic (5c52aff47f041d03)

### qml/services/Wallpapers.qml

- L66 `IpcHandler {`; keys: dynamic (e368746f91a014d6)
