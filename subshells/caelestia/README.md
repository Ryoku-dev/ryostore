# Caelestia

Based on Caelestia shell by the caelestia-dots contributors (https://github.com/caelestia-dots/shell).

A faithful plain-QML port of the [Caelestia shell](https://github.com/caelestia-dots/shell) for Ryoku. It carries the upstream framed bar, popouts, dashboard, launcher, utilities drawer and toasts, Nexus settings, session menu, sidebar, notifications, OSD, lock screen, desktop clock and visualiser from revision `b51fdb35ca7a14ac5a49e0d94fc5de2d79756aed`.

Caelestia keeps its Material 3 layout and motion while Ryoku supplies compositor-neutral workspace and window state on Hyprland, niri and Wayfire. Ryoku also remains the owner of wallpaper, capture, lock, palette and session actions.

The previous catalogue paused downloads with the reason "Delisted due to issues and bugs." Downloads are open again for Hyperion testers after a version-matched measurement in the Hyperion lab on 2026-12-01.

## Parts on their own

Applying the complete subshell applies the `caelestia-default` preset. Besides the Scene it selects three parts that are also offered on their own:

- `caelestia-launcher` (Caelestia Launcher): upstream's launcher drawer on Ryoku's launcher route. With the whole Caelestia desktop it slides out of the frame, as upstream's launcher shortcut does. Chosen beside another desktop it slides out of the bottom edge of the screen in a window of its own, built when it opens and released after it closes. Its `>scheme` lists the Caelestia presets that are installed.
- `caelestia-recording` (Caelestia Recorder Card): upstream's screen recorder card from the utilities drawer, standing in the bottom-right corner while a capture runs, with the REC pill, the recording time, pause and stop.
- `caelestia-lock` (Caelestia Lock Screen): upstream's lock screen inside Ryoku's lock process: the blurred backdrop, clock, profile picture and morphing password field, weather and forecast, the fetch card, media, resources and the notification dock. Ryoku keeps the session lock, PAM and fingerprint; the password goes through the `lock` object Ryoku hands the surface. The dock reads the notification history the frame keeps.

The `caelestia-widgets` desktop widget set (Caelestia Clock, Caelestia Visualiser) carries upstream's background-layer clock and visualiser. Add them from Ryoku's Edit desktop list; Ryoku places and enables them, and their look keys (`background.desktopClock.*`, `background.visualiser.*`) stay in Caelestia's settings.

Every other panel (OSD, notifications, session menu, sidebar) is a drawer of one frame window: it needs the frame's per-screen `ScreenState` and is drawn against the frame's shared background. The port's notification service also runs its own notification server instead of reading Ryoku's. These have to be repaired before a part can run outside the frame. `data/upstream/integration.json` maps the upstream module folders to their kinds, so the upstream bot lists them as component candidates.

## Open surfaces

The normal Ryoku surface bus controls the port:

```text
qs ipc call shell openSurface '' launcher
qs ipc call shell openSurface '' settings
qs ipc call shell openSurface '' dashboard
qs ipc call shell openSurface '' session
qs ipc call shell openSurface '' sidebar
```

`launcher` is Ryoku's launcher route: it opens the selected launcher, which `caelestia-default` sets to `caelestia-launcher`. `settings` opens Ryoku's Settings (Super+,). The remaining routes open their upstream Caelestia surfaces. Two routes reach the frame directly, whichever launcher is selected:

```text
qs ipc call shell openSurface '' 'launcher#caelestia'
qs ipc call shell openSurface '' 'settings#caelestia'
```

The first toggles the frame's launcher drawer, the second toggles Nexus.

Upstream's global shortcuts are routes of the same bus, `caelestia#<name>`: `dashboard`, `session`, `launcher`, `sidebar`, `utilities`, `showall`, `nexus`, `lock`, `screenshot`, `screenshotFreeze`, `screenshotClip`, `screenshotFreezeClip`, `clearNotifs`, `toggleDnd`, `brightnessUp`, `brightnessDown`, `mediaToggle`, `mediaPrev`, `mediaNext` and `mediaStop`. Bind a chord to one in Ryoku Settings > Keyboard shortcuts with the command `qs ipc call shell openSurface active 'caelestia#dashboard'`. Upstream's IPC targets answer while the frame runs: `drawers`, `nexus`, `toaster`, `gameMode`, `idleInhibitor`, `picker`, `wallpaper`, `mpris`, `audio`, `brightness` and `notifs`.

## Settings

Super+. (`ryoku-shell subshell-settings`) toggles Nexus, Caelestia's settings app: `[shell] settingsWindow` opens it where the bar's popouts open it, detached in the middle of the screen on its Appearance page, and Nexus's own button moves it into a window of its own. It comes with the full desktop, the item's only part that carries the frame.

Nexus edits the generated upstream config model. Changes persist under:

```text
~/.config/ryoku/caelestia/shell.json
```

Defaults are generated from the pinned plugin headers. Removing a stored key restores its upstream default.

## Ryoku handoffs

- Wallpaper controls call `ryogami wallpaper`. The utilities' wallpaper playing switch holds or releases Ryogami's playback pause, and Nexus's "Display wallpaper" row opens Ryogami's settings: Ryogami always draws the wallpaper.
- Nexus's Colours page lists the Caelestia schemes and M3 variants (as the launcher's `>scheme` and `>variant` do) and opens Ryoku's Style page for the colour source. Its Updates page shows Ryoku's update state and opens Ryoku Settings > Updates; its Plugins page opens Ryoku's add-ons and subshell parts.
- Weather comes from Ryoku's daemon; Nexus's weather location row opens Ryoku Settings > Time & language.
- Game mode is Ryoku's game mode (`Flags.gameMode`); the frame keeps upstream's game mode, charger, battery level and keyboard layout toasts.
- The area picker's shortcuts and `picker` IPC open Ryoshot (`ryoku-shell screenshot`).
- Idle timeouts, DPMS and lock-before-sleep are Ryoku's idle daemon (Ryoku Settings > Power).
- Capture calls `ryoku-shell screenshot`; the recorder card reads and drives Ryoku's Recorder (`ryoku-shell record`).
- Lock and session controls use Ryoku's session services.
- Keep Awake uses the shared `Flags.keepAwake` state.
- Workspace and window actions use the neutral `Wm` facade.
- Colours follow Ryoku's active `Theme` palette. The launcher's `>scheme` lists the item's `caelestia-<scheme>` presets and applies one with `ryoku-shell shells apply caelestia <preset>`.

See `PROVENANCE.txt` for excluded desktop-owner directories and deliberate native-plugin degradations.
## Protected upstream maintenance

The original source revision described above is historical. Current tracking is
recorded in [data/upstream/integration.json](data/upstream/integration.json).
The [shortcut audit and announcements](data/KEYBINDINGS.md) distinguish working
ports from unported legacy definitions. Daily update PRs preserve local adapters
and contributor history; see the [maintenance guide](../../docs/upstream-maintenance.md).

Automatic updates remain disabled until this shell is repaired and accepted.
The maintenance metadata version does not indicate a runtime repair.
