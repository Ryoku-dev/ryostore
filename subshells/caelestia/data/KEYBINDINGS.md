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
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#launcherInterrupt | ported | Upstream global shortcut caelestia:launcherInterrupt, reached on Ryoku&#x27;s surface bus route caelestia#launcherInterrupt while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#sidebar | ported | Upstream global shortcut caelestia:sidebar, reached on Ryoku&#x27;s surface bus route caelestia#sidebar while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs ipc call shell openSurface active caelestia#utilities | ported | Upstream global shortcut caelestia:utilities, reached on Ryoku&#x27;s surface bus route caelestia#utilities while the Caelestia frame runs; no default chord. Add one in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call drawers list | ported | Upstream IPC target &#x27;drawers&#x27; (toggle, list, isOpen), live while the Caelestia frame runs. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call nexus open | ported | Upstream IPC target &#x27;nexus&#x27; (open), live while the Caelestia frame runs. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call toaster info Title Message info | ported | Upstream IPC target &#x27;toaster&#x27; (info, success, warn, error), live while the Caelestia frame runs: it shows one toast. |
| dynamic / unnamed | not ported | excluded | wallpaper IPC. Wallpaper changes require an image path and are routed through Ryoku’s wallpaper picker. |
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
| dynamic / unnamed | qs -c shell ipc call gameMode | ported | Upstream IPC target &#x27;gameMode&#x27; over Ryoku&#x27;s Flags.gameMode, live while the Caelestia frame runs. No chord. |
| dynamic / unnamed | qs -c shell ipc call idleInhibitor | ported | Upstream IPC target &#x27;idleInhibitor&#x27; (isEnabled, toggle, enable, disable), served by qml/port/RyokuDaemon.qml over Ryoku&#x27;s keep awake, live while the Caelestia frame runs. No chord. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#lock | ported | Upstream global shortcut caelestia:lock, reached on Ryoku&#x27;s surface bus route caelestia#lock; runs Ryoku&#x27;s lock. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#screenshot | ported | Upstream global shortcuts caelestia:screenshot, screenshotFreeze, screenshotClip and screenshotFreezeClip, each on its surface bus route caelestia#&lt;name&gt;; they open Ryoku&#x27;s region capture. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call picker | ported | Upstream IPC target &#x27;picker&#x27;; opens Ryoku&#x27;s region capture, live while the Caelestia frame runs. No chord. |
| dynamic / unnamed | qs -c shell ipc call idleInhibitor | ported | Upstream IPC target &#x27;idleInhibitor&#x27; over Ryoku&#x27;s Flags.keepAwake, live while the Caelestia frame runs. No chord. |
| CAELESTIA:REFRESHDEVICES | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call hypr | ported | Upstream IPC target &#x27;hypr&#x27; (refreshDevices, cycleSpecialWorkspace, listSpecialWorkspaces), live while the Caelestia frame runs. No chord. |
| dynamic / unnamed | qs -c shell ipc call shell openSurface active caelestia#refreshDevices | ported | Upstream global shortcut caelestia:refreshDevices, reached on Ryoku&#x27;s surface bus route caelestia#refreshDevices. No global chord is installed. |
| dynamic / unnamed | qs -c shell ipc call audio | ported | Upstream IPC target &#x27;audio&#x27; (cycleOutput), live while the Caelestia frame runs. No chord. |
| dynamic / unnamed | qs -c shell ipc call wallpaper | ported | Upstream IPC target &#x27;wallpaper&#x27;, applied through Ryogami, live while the Caelestia frame runs. No chord. |
| dynamic / unnamed | not ported | excluded | Upstream&#x27;s wrapper over IpcHandler declares no target of its own; every named instance is listed where it is declared. |

## Upstream definitions

### components/filedialog/FolderContents.qml


### components/misc/CustomShortcut.qml

- L4 `GlobalShortcut {`; keys: dynamic (e7cfa805c9a71020)

### components/widgets/ExtraIndicator.qml


### components/widgets/WavyTopRect.qml


### daemons/GameMode.qml

- L48 `IpcHandler {`; keys: dynamic (0c42d7819d2fbaf2)

### daemons/IdleInhibit.qml

- L29 `IpcHandler {`; keys: dynamic (02ea13f75f8e6349)

### daemons/Shortcuts.qml

- L17 `CustomShortcut {`; keys: dynamic (952e75aa420956e7)
- L25 `CustomShortcut {`; keys: dynamic (8b81db3f2c12ce24)
- L38 `CustomShortcut {`; keys: dynamic (e3eb052e2c628b54)
- L51 `CustomShortcut {`; keys: dynamic (bcfbaafae64ceb84)
- L64 `CustomShortcut {`; keys: dynamic (83d046ef71158f61)
- L79 `CustomShortcut {`; keys: dynamic (21762d7dfa6d562b)
- L87 `CustomShortcut {`; keys: dynamic (d98b8ae15c2aa2d3)
- L102 `CustomShortcut {`; keys: dynamic (a12ee8c53dda66ea)
- L114 `IpcHandler {`; keys: dynamic (78a21b24b8670cd3)
- L141 `IpcHandler {`; keys: dynamic (9e476f3a0c998fe7)
- L149 `IpcHandler {`; keys: dynamic (f0c9428f31005b1b)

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

- L65 `CustomShortcut {`; keys: dynamic (e7620c90540139f0)
- L73 `CustomShortcut {`; keys: dynamic (1343cedd0cc8f990)
- L80 `IpcHandler {`; keys: dynamic (e3cb8eb533c337dd)

### modules/nexus/pages/panels/UtilitiesPanel.qml


### modules/notifications/Content.qml


### modules/utilities/toasts/Toasts.qml


### qml/daemons/GameMode.qml

- L47 `InternalIpc.Handler {`; keys: dynamic (54579d36c9f47d41)

### qml/daemons/Shortcuts.qml

- L18 `CustomShortcut {`; keys: dynamic (2c74c46552ecf7ee)
- L26 `CustomShortcut {`; keys: dynamic (1ec113e702bc6933)
- L39 `CustomShortcut {`; keys: dynamic (8ad62dc52444f938)
- L52 `CustomShortcut {`; keys: dynamic (af3867135c3f573e)
- L65 `CustomShortcut {`; keys: dynamic (026ad66359f00a09)
- L80 `CustomShortcut {`; keys: dynamic (cb6f1a0183fe2eb7)
- L88 `CustomShortcut {`; keys: dynamic (8ef0baf5d21e9c1e)
- L103 `CustomShortcut {`; keys: dynamic (ad1998453c2427d4)
- L115 `InternalIpc.Handler {`; keys: dynamic (308bee6958dc2560)
- L142 `InternalIpc.Handler {`; keys: dynamic (72df4fce1a54180c)
- L150 `InternalIpc.Handler {`; keys: dynamic (69eb9c5d02cbf111)
- L170 `InternalIpc.Handler {`; keys: dynamic (8cf2bb18c53ce6dd)

### qml/port/RyokuDaemon.qml

- L56 `CustomShortcut {`; keys: dynamic (c149a3cfac015678)
- L71 `CustomShortcut {`; keys: dynamic (be3061ecaf35afd5)
- L79 `IpcHandler {`; keys: dynamic (786c94638df8de31)
- L99 `IpcHandler {`; keys: dynamic (7608e18e97313160)

### qml/services/Audio.qml

- L185 `InternalIpc.Handler {`; keys: dynamic (d47762d6d5b9a24d)

### qml/services/Brightness.qml

- L85 `CustomShortcut {`; keys: dynamic (0555cc76f759aab5)
- L93 `CustomShortcut {`; keys: dynamic (c0633ee2ace7217f)
- L100 `InternalIpc.Handler {`; keys: dynamic (1eb2c0cd6067eb31)

### qml/services/Hypr.qml

- L136 `extras.batchMessage(keys.map(key =&gt; &#x27;eval hl.bind(${luaString(key)}, hl.dsp.global(&quot;caelestia:refreshDevices&quot;), ${flags})&#x27;));`; keys: CAELESTIA:REFRESHDEVICES (1f043c034d0f3fc3)
- L206 `InternalIpc.Handler {`; keys: dynamic (257082294895c488)
- L223 `CustomShortcut {`; keys: dynamic (990c0d23bdd2fc39)

### qml/services/Notifs.qml

- L68 `CustomShortcut {`; keys: dynamic (ae20e742ba11ad9a)
- L76 `CustomShortcut {`; keys: dynamic (c95b98ecf1aa6716)
- L85 `InternalIpc.Handler {`; keys: dynamic (c4961fc0e23cc461)

### qml/services/Players.qml

- L94 `CustomShortcut {`; keys: dynamic (72bc87988188462e)
- L106 `CustomShortcut {`; keys: dynamic (12f80fd56ca06569)
- L118 `CustomShortcut {`; keys: dynamic (0d73b9dec8548549)
- L130 `CustomShortcut {`; keys: dynamic (ba1db196a7b71ceb)
- L137 `InternalIpc.Handler {`; keys: dynamic (e047328d064fbce8)

### services/Audio.qml

- L186 `IpcHandler {`; keys: dynamic (d2d5d8774dfa11b3)

### services/Brightness.qml

- L97 `CustomShortcut {`; keys: dynamic (d7c93bae8a83034e)
- L105 `CustomShortcut {`; keys: dynamic (380aa232071e5117)
- L112 `IpcHandler {`; keys: dynamic (06f64b9a525db150)

### services/Hypr.qml

- L133 `extras.batchMessage([&#x27;eval hl.bind(&quot;Caps_Lock&quot;, hl.dsp.global(&quot;caelestia:refreshDevices&quot;), { locked = true, non_consuming = true, ignore_mods = true, release = true })&#x27;, &#x27;eval hl.bind(&quot;Num_Lock&quot;, hl.dsp.global(&quot;caelestia:refreshDevices&quot;), { locked = true, non_consuming = true, ignore_mods = true, release = true })&#x27;, &#x27;eval hl.bind(&quot;code:66&quot;, hl.dsp.global(&quot;caelestia:refreshDevices&quot;), { locked = true, non_consuming = true, ignore_mods = true, release = true })&#x27;]);`; keys: EVAL HL.BIND( (fbac0e281c2750a5)
- L202 `IpcHandler {`; keys: dynamic (7200b3be98ebb2eb)
- L219 `CustomShortcut {`; keys: dynamic (a18f95fff326e164)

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


### services/Wallpapers.qml

- L69 `IpcHandler {`; keys: dynamic (537e12e557078b20)

### services/Weather.qml


### qml/services/InternalIpc.qml

- L45 `component Handler: IpcHandler {`; keys: dynamic (fac1f84d550996c2)
