## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [9bc01e7ce6f1 → ef1aa4b3645d](https://github.com/basecamp/omarchy/compare/9bc01e7ce6f1b1f30fde9605acc64a86fe11b08b...ef1aa4b3645df75e92495aab53cd36d6dfdc2004)

**14 things Ryoku does not ship, 120 decisions, 86 places to merge by hand in 42 files.** 402 port files touched, 25 overlaps settled by the bot.

58 new files, most of them in `qml/plugins/panels` (13), `qml/plugins/bar` (7), `qml/plugins/services` (6), `qml/nomarchy/Ui` (4), `qml/plugins/voice` (4), `qml/plugins/agents` (3). Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] service `omamox.service`, used by qml/plugins/panels/vm/Service.qml
- [ ] programs `omamox`, `omamox-app`, used by qml/plugins/panels/vm/Service.qml
- [ ] program `omarchy-agent-desktop`, used by qml/plugins/agents/Panel.qml
- [ ] program `omarchy-audio-airpods`, used by qml/plugins/panels/audio/Panel.qml
- [ ] program `omarchy-network-suggest-timezone`, used by qml/plugins/panels/clock/BarWidget.qml
- [ ] program `omarchy-rollcall`, used by qml/plugins/panels/network/Panel.qml
- [ ] program `omarchy-security-passwordless-login`, used by qml/plugins/bar/indicators/PasswordlessLogin.qml
- [ ] programs `omarchy-sleep-disabled`, `omarchy-toggle-enabled`, used by qml/plugins/bar/widgets/MenuBar.qml
- [ ] program `omarchy-tailscale-bridge`, used by qml/plugins/panels/tailscale/Service.qml
- [ ] program `omarchy-theme-bg-boot-intro`, used by qml/plugins/image-picker/ImagePicker.qml
- [ ] program `omarchy-version`, used by qml/plugins/bar/widgets/ScreenTitle.qml
- [ ] program `omarchy-voice`, used by qml/plugins/voice/Voice.qml, qml/plugins/voice/effects/HaloEffect.qml, qml/plugins/voice/effects/RibbonsEffect.qml

### What changes for people

- Follow the app&#x27;s dialog when another app opens over it (#25588)
- Install the Qualcomm Wi-Fi card package on machines an earlier migration skipped (#25666)
- Update translations (#25637)
- Update translations (#25635)
- Let Omi hear English with the speech model that comes with Omarchy (#25630)
- Rename Omavoice to Omi, and show what it says and does as it happens (#24742)
- Update translations (#25623)
- Keep dictated text out of the clipboard history (#25622)
- Update translations (#25620)
- Make Omi a voice for the default agent, with the router on top (#25616)
- Update translations (#25619)
- Galaxy Book4 Edge 14: enable eDP PSR2 (msm.psr_enabled=1) (#25615)
- Let a theme&#x27;s widgets take the color that stands out from the wallpaper (#25613)
- Update translations (#25614)
- Give Omi an English voice that starts almost at once (#25606)
- ... and 1034 more. The full list is in `data/upstream/report.json`.

### Decide

**The upstream licence or notice changed**

- [ ] `themes/omac-os-9/fonts/LICENSE`, `themes/omadore-64/fonts/LICENSE`, `themes/omiga-workbench/fonts/LICENSE`: upstream licence/notice changed

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/nomarchy/Commons/Color.qml` lacks controlFill
- [ ] `qml/nomarchy/Commons/Style.qml` lacks cornerRoundingPower, themeFontUrl

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `bin/omarchy`: upstream changed the source of Ryoku adapter bin/omarchy since 9bc01e7ce6f1: 178 lines added, 73 lines removed
- [ ] `bin/omarchy-agent`: upstream changed the source of Ryoku adapter bin/omarchy-agent since 9bc01e7ce6f1: 91 lines added, 4 lines removed
- [ ] `bin/omarchy-agent-account-add`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-add since 9bc01e7ce6f1: 159 lines added, 163 lines removed
- [ ] `bin/omarchy-agent-account-exec`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-exec since 9bc01e7ce6f1: 6 lines added, 6 lines removed
- [ ] `bin/omarchy-agent-account-list`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-list since 9bc01e7ce6f1: 5 lines added, 5 lines removed
- [ ] `bin/omarchy-agent-account-remove`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-remove since 9bc01e7ce6f1: 10 lines added, 36 lines removed
- [ ] `bin/omarchy-agent-account-rename`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-rename since 9bc01e7ce6f1: 6 lines added, 6 lines removed
- [ ] `bin/omarchy-agent-account-state`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-state since 9bc01e7ce6f1: 5 lines added, 1343 lines removed
- [ ] `bin/omarchy-agent-account-use`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-use since 9bc01e7ce6f1: 19 lines added, 7 lines removed
- [ ] `bin/omarchy-agent-instructions`: upstream changed the source of Ryoku adapter bin/omarchy-agent-instructions since 9bc01e7ce6f1: 24 lines added, 6 lines removed
- [ ] `bin/omarchy-agent-launcher`: upstream changed the source of Ryoku adapter bin/omarchy-agent-launcher since 9bc01e7ce6f1: 4 lines added, 1 line removed
- [ ] `bin/omarchy-agent-make`: upstream changed the source of Ryoku adapter bin/omarchy-agent-make since 9bc01e7ce6f1: 0 lines added, 49 lines removed
- [ ] `bin/omarchy-agent-usage-claude`: upstream changed the source of Ryoku adapter bin/omarchy-agent-usage-claude since 9bc01e7ce6f1: 3 lines added, 819 lines removed
- [ ] `bin/omarchy-agent-usage-codex`: upstream changed the source of Ryoku adapter bin/omarchy-agent-usage-codex since 9bc01e7ce6f1: 3 lines added, 887 lines removed
- [ ] `bin/omarchy-agent-usage-update`: upstream changed the source of Ryoku adapter bin/omarchy-agent-usage-update since 9bc01e7ce6f1: 1 line added, 99 lines removed
- [ ] `bin/omarchy-audio-output-volume`: upstream changed the source of Ryoku adapter bin/omarchy-audio-output-volume since 9bc01e7ce6f1: 49 lines added, 21 lines removed
- [ ] `bin/omarchy-bar`: upstream changed the source of Ryoku adapter bin/omarchy-bar since 9bc01e7ce6f1: 4 lines added, 10 lines removed
- [ ] `bin/omarchy-battery-low`: upstream changed the source of Ryoku adapter bin/omarchy-battery-low since 9bc01e7ce6f1: 1 line added, 1 line removed
- [ ] `bin/omarchy-battery-status`: upstream changed the source of Ryoku adapter bin/omarchy-battery-status since 9bc01e7ce6f1: 115 lines added, 23 lines removed
- [ ] `bin/omarchy-brightness-display`: upstream changed the source of Ryoku adapter bin/omarchy-brightness-display since 9bc01e7ce6f1: 94 lines added, 38 lines removed
- [ ] `bin/omarchy-camera`: upstream changed the source of Ryoku adapter bin/omarchy-camera since 9bc01e7ce6f1: 78 lines added, 17 lines removed
- [ ] `bin/omarchy-camera-tuning`: upstream changed the source of Ryoku adapter bin/omarchy-camera-tuning since 9bc01e7ce6f1: 17 lines added, 3 lines removed
- [ ] `bin/omarchy-capture-screenrecording`: upstream changed the source of Ryoku adapter bin/omarchy-capture-screenrecording since 9bc01e7ce6f1: 43 lines added, 13 lines removed
- [ ] `bin/omarchy-clipboard-paste-text`: upstream changed the source of Ryoku adapter bin/omarchy-clipboard-paste-text since 9bc01e7ce6f1: 35 lines added, 1 line removed
- [ ] `bin/omarchy-default-agent`: upstream changed the source of Ryoku adapter bin/omarchy-default-agent since 9bc01e7ce6f1: 22 lines added, 6 lines removed
- [ ] `bin/omarchy-default-browser`: upstream changed the source of Ryoku adapter bin/omarchy-default-browser since 9bc01e7ce6f1: 1 line added, 1 line removed
- [ ] `bin/omarchy-default-editor`: upstream changed the source of Ryoku adapter bin/omarchy-default-editor since 9bc01e7ce6f1: 7 lines added, 7 lines removed
- [ ] `bin/omarchy-default-terminal`: upstream changed the source of Ryoku adapter bin/omarchy-default-terminal since 9bc01e7ce6f1: 1 line added, 1 line removed
- [ ] `bin/omarchy-disk-speedtest`: upstream changed the source of Ryoku adapter bin/omarchy-disk-speedtest since 9bc01e7ce6f1: 6 lines added, 1 line removed
- [ ] `bin/omarchy-dock`: upstream changed the source of Ryoku adapter bin/omarchy-dock since 9bc01e7ce6f1: 83 lines added, 60 lines removed
- [ ] `bin/omarchy-font-set`: upstream changed the source of Ryoku adapter bin/omarchy-font-set since 9bc01e7ce6f1: 10 lines added, 0 lines removed
- [ ] `bin/omarchy-hw-fingerprint`: upstream changed the source of Ryoku adapter bin/omarchy-hw-fingerprint since 9bc01e7ce6f1: 7 lines added, 1 line removed
- [ ] `bin/omarchy-hyprland-window-minimize`: upstream changed the source of Ryoku adapter bin/omarchy-hyprland-window-minimize since 9bc01e7ce6f1: 18 lines added, 6 lines removed
- [ ] `bin/omarchy-hyprland-workspace-layout-current`: upstream changed the source of Ryoku adapter bin/omarchy-hyprland-workspace-layout-current since 9bc01e7ce6f1: 5 lines added, 0 lines removed
- [ ] `bin/omarchy-hyprland-workspace-layout-toggle`: upstream changed the source of Ryoku adapter bin/omarchy-hyprland-workspace-layout-toggle since 9bc01e7ce6f1: 6 lines added, 2 lines removed
- [ ] `bin/omarchy-install-ai-cli`: upstream changed the source of Ryoku adapter bin/omarchy-install-ai-cli since 9bc01e7ce6f1: 14 lines added, 10 lines removed
- [ ] `bin/omarchy-launch-browser`: upstream changed the source of Ryoku adapter bin/omarchy-launch-browser since 9bc01e7ce6f1: 2 lines added, 2 lines removed
- [ ] `bin/omarchy-launch-editor`: upstream changed the source of Ryoku adapter bin/omarchy-launch-editor since 9bc01e7ce6f1: 2 lines added, 2 lines removed
- [ ] `bin/omarchy-launch-floating-terminal-with-presentation`: upstream changed the source of Ryoku adapter bin/omarchy-launch-floating-terminal-with-presentation since 9bc01e7ce6f1: 2 lines added, 6 lines removed
- [ ] `bin/omarchy-launch-or-focus`: upstream changed the source of Ryoku adapter bin/omarchy-launch-or-focus since 9bc01e7ce6f1: 1 line added, 1 line removed
- ... and 65 more. The full list is in `data/upstream/report.json`.

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/plugins/bar/widgets/SystemUpdate.qml`

**Not allowed by the store's checks**

- [ ] `qml/nomarchy/Commons/MinimizedWindows.qml`, `qml/plugins/bar/widgets/MenuBar.qml`, `qml/plugins/bar/widgets/OpenWindows.qml`, `qml/plugins/dictation/Dictation.qml`: calls hyprland directly (import Quickshell.Hyprland)
- [ ] `qml/nomarchy/Commons/PulseAudio.qml`: onExited restarts it through Timer reconnect with no condition but its exit status
- [ ] `qml/plugins/notifications/Toast.qml`: relative import &#x27;../../Commons/BorderGeometry.js&#x27; points at nothing in the item, so this file cannot load
- [ ] `qml/plugins/voice/effects/HaloEffect.qml`, `qml/plugins/voice/effects/RibbonsEffect.qml`: QML module &#x27;nomarchy.plugins.voice.effects&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/plugins/services/remote-session/Service.qml`: calls hyprland directly (hyprctl)

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve nomarchy <file>`; it takes the paths of the decisions too.

- [ ] `data/default/input-methods/indicator.py`: line 50
- [ ] `qml/nomarchy/Commons/Util.qml`: line 139, 142, 153
- [ ] `qml/nomarchy/Ui/BorderSurface.qml`: line 7
- [ ] `qml/nomarchy/Ui/HeroButton.qml`: line 8
- [ ] `qml/nomarchy/Ui/OverlayWindow.qml`: line 61
- [ ] `qml/nomarchy/Ui/PopupCard.qml`: line 21
- [ ] `qml/plugins/README.md`: line 1
- [ ] `qml/plugins/agents/Panel.qml`: line 1025, 1038, 1303, 1310, 1322, 3756
- [ ] `qml/plugins/agents/README.md`: line 6, 19, 97
- [ ] `qml/plugins/bar/indicators/PasswordlessLogin.qml`: line 31, 43, 53
- [ ] `qml/plugins/bar/indicators/PasswordlessSudo.qml`: line 31, 50
- [ ] `qml/plugins/bar/widgets/ActiveWindow.qml`: line 15, 108
- [ ] `qml/plugins/bar/widgets/Indicators.manifest.json`: line 45
- [ ] `qml/plugins/bar/widgets/Indicators.qml`: line 9
- [ ] `qml/plugins/bar/widgets/KeyboardLayout.qml`: line 35
- [ ] `qml/plugins/bar/widgets/Tray.qml`: line 686, 808
- [ ] `qml/plugins/bar/widgets/Workspaces.qml`: line 70, 98
- [ ] `qml/plugins/clipboard/Clipboard.qml`: line 203, 225, 558
- [ ] `qml/plugins/dock/Dock.qml`: line 272, 287, 372
- [ ] `qml/plugins/dock/DockMovePreview.qml`: line 49
- [ ] `qml/plugins/dock/DockWindow.qml`: line 29, 61, 267, 420, 468
- [ ] `qml/plugins/emojis/Emojis.qml`: line 249, 296
- [ ] `qml/plugins/image-picker/ImagePicker.qml`: line 16, 417, 787
- [ ] `qml/plugins/menu/BarWidget.qml`: line 43
- [ ] `qml/plugins/menu/Menu.qml`: line 382, 1617, 1747
- [ ] `qml/plugins/notifications/Service.qml`: line 1103, 1109
- [ ] `qml/plugins/panels/bluetooth/Panel.qml`: line 863
- [ ] `qml/plugins/panels/clock/Panel.qml`: line 587, 675
- [ ] `qml/plugins/panels/dropbox/Service.qml`: line 148
- [ ] `qml/plugins/panels/elsewhen/CityRow.qml`: line 14
- [ ] `qml/plugins/panels/elsewhen/Globe.qml`: line 670
- [ ] `qml/plugins/panels/fingerprint/Panel.qml`: line 79, 84
- [ ] `qml/plugins/panels/network/Model.js`: line 428
- [ ] `qml/plugins/panels/network/Panel.qml`: line 546, 629, 1147
- [ ] `qml/plugins/panels/power/Panel.qml`: 3 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/plugins/panels/tailscale/Panel.qml`: line 731
- [ ] `qml/plugins/panels/tailscale/Service.qml`: line 586
- [ ] `qml/plugins/panels/weather/Panel.qml`: line 75, 816
- [ ] `qml/plugins/panels/wifiqr/Panel.qml`: line 290
- [ ] `qml/plugins/services/battery/Service.qml`: line 36
- [ ] `qml/covers/ShutdownCover.qml`: line 7, 17, 21, 112, 143, 145
- [ ] `qml/covers/StartupCover.qml`: line 19, 32, 60, 110

<details>
<summary>What upstream changed at each place</summary>

`data/default/input-methods/indicator.py`

Line 50:

```diff
   following = index if index is not None else (keyboard.get("active_layout_index", 0) + step) % len(layout.split(","))
-  return [["hyprctl", "switchxkblayout", item["name"], str(following)]
+  return [["hyprctl", "switchxkblayout", "--", item["name"], str(following)]
           for item in keyboards if item.get("layout") == layout and item.get("name")]
```

`qml/nomarchy/Commons/Util.qml`

Line 139:

```diff
+  function childEnvPrefix() {
+    var prefix = [
+      "env",
+      "-u", "MALLOC_CONF",
+      "-u", "QT_NO_XDG_DESKTOP_PORTAL",
+      "-u", "OMARCHY_CHILD_QT_QPA_PLATFORMTHEME",
+      "-u", "OMARCHY_STARTUP_BACKGROUND",
+      "-u", "OMARCHY_STARTUP_COVER_IMAGE"
+    ]
+    var savedTheme = Quickshell.env("OMARCHY_CHILD_QT_QPA_PLATFORMTHEME")
+    if (savedTheme && savedTheme.length > 0) prefix.push("QT_QPA_PLATFORMTHEME=" + savedTheme)
+    else prefix.push("-u", "QT_QPA_PLATFORMTHEME")
+    return prefix
+  }
+
```

Line 142:

```diff
-    Quickshell.execDetached(["env", "-u", "MALLOC_CONF", "bash", "-lc", command])
+    Quickshell.execDetached(childEnvPrefix().concat(["bash", "-lc", command]))
```

Line 153:

```diff
-    Quickshell.execDetached(["env", "-u", "MALLOC_CONF", "bash", "-lc", 'exec "$@"', "bash"].concat(argv))
+    Quickshell.execDetached(childEnvPrefix().concat(["bash", "-lc", 'exec "$@"', "bash"]).concat(argv))
+  }
+
+  // A notification from the shell's own code, handed to the notification
+  // service in-process: "low", "normal" (the default) or "critical". The
+  // command stands in only when that service isn't running here.
+  function notify(summary, body, urgency) {
+    var level = urgency || "normal"
+    if (IpcRegistry.call("notifications", "notify", [summary, body || "", level]).ran) return
+    execArgv(["omarchy-notification-send", "-u", level, summary].concat(body ? [body] : []))
```

`qml/nomarchy/Ui/BorderSurface.qml`

Line 7:

```diff
-// Rectangle-compatible surface with Omarchy border specs. Uses native
-// Rectangle.border for cheap flat/uniform borders and BorderOverlay for
-// gradients or per-side widths.
-Rectangle {
+// Item-based surface with Omarchy border specs. Its color/radius/border
+// subset is Rectangle-like, but it is not a Rectangle: plugins using
+// Rectangle-only properties (gradient, corner radii, border.pixelAligned,
+// antialiasing) must use a native Rectangle instead. Native flat/uniform
+// borders stay cheap; gradients and per-side widths use BorderOverlay.
+CornerRectangle {
```

`qml/nomarchy/Ui/HeroButton.qml`

Line 8:

```diff
-Rectangle {
+CornerRectangle {
```

`qml/nomarchy/Ui/OverlayWindow.qml`

Line 61:

```diff
-  readonly property bool scaleReady: !!targetMonitor
+  readonly property bool scaleMatches: !!targetMonitor
+    && Math.round(devicePixelRatio * 120) === Math.round(targetMonitor.scale * 120)
+  // Latch focus confirmation from an unconfirmed predicate so scaleReady never
+  // triggers a synchronous write to its own dependency (focusConfirmed).
+  readonly property bool strictFocusMatch: geometryReady && scaleMatches
+    && targetMonitor === Hyprland.focusedMonitor
+  readonly property bool scaleReady: scaleMatches
     && (focusConfirmed || targetMonitor === Hyprland.focusedMonitor)
-    && Math.round(devicePixelRatio * 120) === Math.round(targetMonitor.scale * 120)
```

`qml/nomarchy/Ui/PopupCard.qml`

Line 21:

```diff
+  // Hangs from where its anchor starts, as a menu does, rather than its middle.
+  property bool alignStart: false
   // "click" — uses HyprlandFocusGrab so clicking outside dismisses the popup.
```

`qml/plugins/README.md`

Line 1:

```diff
 | Tailscale     | `omarchy.tailscale`       | `bar-widget`            | `panels/tailscale/Panel.qml`          |
+| Virtual Omarchy | `omarchy.vm`            | `bar-widget`            | `panels/vm/Panel.qml`                 |
 | Agents   | `omarchy.agents`     | `bar-widget`            | `agents/Panel.qml`               |
 | Night light   | `omarchy.nightlight`      | `service`               | `services/nightlight/Service.qml`     |
+| System update | `omarchy.system-update`   | `service`, `bar-widget` | `services/system-update/Service.qml`, `services/system-update/BarWidget.qml` |
 | Remote session | `omarchy.remote-session` | `service`               | `services/remote-session/Service.qml` |
   tabs survive the bash argv handoff. This is what `omarchy-menu-images`
-  uses. Colors come from the central shell theme singleton; there is no
+  uses. The theme switcher sends the same arguments to `openForThemeDeletion`
+  to enable Delete for user-installed themes. Colors come from the central shell theme singleton; there is no
   per-call override surface.
 
-Full-screen fingerprint setup, summoned by `omarchy-setup-security-fingerprint`: a fingerprint on a darkened scrim whose ridges light up as the touches come in, over one status line. It opens and sig
+Full-screen fingerprint setup, summoned by `omarchy-security-fingerprint`: a fingerprint on a darkened scrim whose ridges light up as the touches come in, over one status line. It opens and signs off
+
+## Disk lock
+
+Full-screen setup for locking the encrypted disk to this computer's TPM, opened by `omarchy-security-tpm --interactive`: what it means, a field for the disk password, and one button. It runs `omarchy
 
 
-App dock shown on floating workspaces, and hidden on tiled ones and behind a fullscreen window. Floating is not a Hyprland layout, so the dock reads each workspace's mode through `omarchy-hyprland-wo
+App dock shown on floating workspaces, and hidden on tiled ones and behind a fullscreen window. Floating is not a Hyprland layout, so the dock reads each workspace's mode through `omarchy-hyprland-wo
 
```

`qml/plugins/agents/Panel.qml`

Line 1025:

```diff
-    if (addStage === "running") return
+    if (addProcess.running) return
```

Line 1038:

```diff
+    if (addProcess.running) return
```

Line 1303:

```diff
-      // ChatGPT also uses the Codex app id. The harness lives in a terminal
-      // with its own id (org.omarchy.codex), which must never claim this.
-      if (!win.parent && appId && (appId === id || appId === startupClass || (id === "chatgpt" && appId === "codex"))) {
+      if (!win.parent && appId && (appId === id || appId === startupClass)) {
         win.activate()
```

Line 1310:

```diff
-    Util.execArgv(["uwsm-app", "--", "gtk-launch", entry.id + ".desktop"])
+    Util.execArgv(["omarchy-launch-app", "--", "gtk-launch", entry.id + ".desktop"])
```

Line 1322:

```diff
-    if (kind) command.push(kind)
-    if (command[1] === "--agent" && line.account && !line.account.active)
-      command = ["bash", "-c", 'omarchy-agent-account-use "$1" "$2" >/dev/null && exec "${@:3}"',
-                 "run-line", line.providerId, String(line.account.id)].concat(command)
+    if (command[1] === "--agent" && line.account && !line.account.active && line.account.id)
+      command.push("--account", String(line.account.id))
+    if (kind) command.push("--new", kind)
+    else command.push("--cli")
     Util.execArgv(command)
```

Line 3756:

```diff
-  component StarterTile: Rectangle {
+  component StarterTile: CornerRectangle {
```

`qml/plugins/agents/README.md`

Line 6:

```diff
 - **Make icons** — the line in use also shows a sparkles icon beside its
-  terminal button, which opens into a theme, plugin, app, and game icon that
-  start that line's agent on the task through `omarchy agent make`, as the
+  terminal button, which opens into a theme and a game icon that
+  start that line's agent on the task through `omarchy studio`, as the
   starter tiles do with the default. They fold back when the line is left.
   meter that fills as the funded credit is spent, and the remaining credit.
-- **Terminal button** — at the end of a line, it opens the harness made for
-  that subscription, switching to an account first when it isn't the one in
-  use. Pay-as-you-go providers have none of their own, so theirs opens
-  OpenCode, where their key is saved, through `omarchy agent --provider`,
-  always on one of that provider's models: the one OpenCode last used there,
-  so a switch made in a session sticks, else the one the section's record has
-  used most, else the first OpenCode lists.
-- **Desktop app** — on the line in use, a monitor icon beside the terminal
-  button opens the subscription's desktop app when it's installed (Claude,
-  ChatGPT for Codex, Grok Bot, Antigravity, Cursor, Hermes, OpenCode),
-  focusing its window when one is already open. The app keeps its own
-  sign-in.
+- **Terminal and desktop app buttons** — at the end of a line, the panel shows
+  whichever launch mode that account used last, saved per account in
+  `~/.local/state/omarchy/agents/launch-modes.json` and defaulting to GUI on
+  new setups and newly added accounts; the other mode reveals beside it when
+  the line is hovered or focused. Interactive default-agent launches
+  (`Super + Shift + Ctrl + A`, bar right-click, dock `Agent`, sign-in ready
+  notifications, and Make tasks for themes, plugins, and apps) follow the
+  active account's preference, while the Quake console, `--inline`, and
+  terminal `omarchy agent prompt` launches stay in a terminal. The monitor
+  button opens each subscription's desktop app through
+  `omarchy agent desktop` (Claude, ChatGPT for Codex,
+  Antigravity, Grok Bot, Cursor, Hermes, OpenCode), passing Make prompts via
+  deep link (`claude://code/new`, `codex://threads/new`, `antigravity://open`,
+  `opencode://new-session`)
+  pre-filled in the composer. The terminal button opens the harness made for
+  that subscription, switching to an account first when it isn't the one in use
+  (pay-as-you-go providers open OpenCode through `omarchy agent --provider` on
+  the model last used there, else most used, else first listed). Claude,
+  ChatGPT, and Antigravity (outside China) and OpenCode (everywhere) install
+  passwordlessly alongside the CLI on first sign-in, and on demand if ever
+  missing when clicked, in the same notification as an install from the menu. A first sign-in also pins
...
```

Line 19:

```diff
 
-The panel names the section for the subscription, Gemini; Antigravity is the harness that codes on it. The record's id is `agy`, the name the default agent knows it by. When the `agy` CLI is installe
+The panel names the section for the subscription, Gemini; Antigravity is the harness that codes on it. The record's id is `agy`, the name the default agent knows it by. agy keeps one sign-in per mach
+
+Several Gemini accounts work as Claude's do, seated: the account in use has its sign-in where agy looks, and every other waits in its own home under `accounts/agy/<id>/`, laid out as a `HOME`. An add
 
```

Line 97:

```diff
 
-Synthetic reads `SYNTHETIC_API_KEY` first, then the key pi stores in `~/.pi/agent/auth.json` (honoring `PI_CODING_AGENT_DIR` and `$ENV_VAR` keys), then omp's `~/.omp/agent/auth.json`, then opencode's
+Synthetic reads `SYNTHETIC_API_KEY` first, then the key pi stores in `~/.pi/agent/auth.json` (honoring `PI_CODING_AGENT_DIR` and `$ENV_VAR` keys), then omp's `~/.omp/agent/auth.json`, then opencode's
 
```

`qml/plugins/bar/indicators/PasswordlessLogin.qml`

Line 31:

```diff
-  // No polling: omarchy-setup-security-passwordless-login refreshes
+  // No polling: omarchy-security-passwordless-login refreshes
   // omarchy.indicators on enable and disable.
```

Line 43:

```diff
-    command: ["omarchy-setup-security-passwordless-login", "--active"]
+    command: ["omarchy-security-passwordless-login", "--active"]
```

Line 53:

```diff
-    root.bar.run("omarchy-launch-floating-terminal-with-presentation omarchy-setup-security-passwordless-login --disable")
+    root.bar.run("omarchy-launch-floating-terminal-with-presentation omarchy-security-passwordless-login --disable")
```

The other places are in `data/upstream/conflicts.json`.

</details>


<details>
<summary>What upstream changed behind each adapter</summary>

`bin/omarchy` (9bc01e7ce6f1)

```diff
@@ -3,6 +3,13 @@
 set -o pipefail
 
 OMARCHY_BIN_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
+OMARCHY_SYSTEM_BIN_DIR="${OMARCHY_SYSTEM_BIN_DIR-/usr/bin}"
+OMARCHY_PACKAGED_BIN_DIR="${OMARCHY_PACKAGED_BIN_DIR:-/usr/share/omarchy/bin}"
+OMARCHY_BIN_DIRS=("$OMARCHY_BIN_DIR")
+if [[ -n $OMARCHY_SYSTEM_BIN_DIR && -d $OMARCHY_SYSTEM_BIN_DIR && ! $OMARCHY_SYSTEM_BIN_DIR -ef $OMARCHY_BIN_DIR ]] &&
+  OMARCHY_SYSTEM_BIN_DIR=$(cd -- "$OMARCHY_SYSTEM_BIN_DIR" 2>/dev/null && pwd); then
+  OMARCHY_BIN_DIRS+=("$OMARCHY_SYSTEM_BIN_DIR")
+fi
 METADATA_SCAN_LIMIT=80
 
 COMMAND_KEYS=()
@@ -27,24 +34,22 @@
 declare -A BINARY_TO_KEY
 declare -A GROUP_DESCRIPTIONS
 
-GROUP_DESCRIPTIONS[agent]="AI coding agents, their usage, and subscription accounts"
+GROUP_DESCRIPTIONS[agent]="AI coding agents, their accounts, usage, and desktop tools"
 GROUP_DESCRIPTIONS[ascii]="Text drawn as ASCII art"
 GROUP_DESCRIPTIONS[audio]="Audio input and output controls"
+GROUP_DESCRIPTIONS[authenticated]="Checks for the accounts this computer is signed in to"
 GROUP_DESCRIPTIONS[bar]="Omarchy shell bar layout and settings"
 GROUP_DESCRIPTIONS[battery]="Battery status helpers"
 GROUP_DESCRIPTIONS[bluetooth]="Bluetooth device controls"
 GROUP_DESCRIPTIONS[boot]="Boot loader, boot images and snapshot boot entries"
-GROUP_DESCRIPTIONS[branch]="Omarchy git branch management"
 GROUP_DESCRIPTIONS[branding]="About and screensaver branding"
 GROUP_DESCRIPTIONS[brightness]="Display and keyboard brightness"
 GROUP_DESCRIPTIONS[camera]="Webcam relay and image tuning"
 GROUP_DESCRIPTIONS[capture]="Screenshots and screen recording"
 GROUP_DESCRIPTIONS[channel]="Omarchy release channel management"
-GROUP_DESCRIPTIONS[clipboard]="Clipboard helpers"
 GROUP_DESCRIPTIONS[cmd]="Command and shortcut helpers"
-GROUP_DESCRIPTIONS[config]="System configuration helpers"
 GROUP_DESCRIPTIONS[crash]="Crash notification controls"
-GROUP_DESCRIPTIONS[finalize]="Finalize user setup"
+GROUP_DESCRIPTIONS[cursors]="Mouse cursor set management"
 GROUP_DESCRIPTIONS[default]="Default application selection"
...
```

`bin/omarchy-agent` (9bc01e7ce6f1)

```diff
@@ -1,21 +1,25 @@
 #!/bin/bash
 
-# omarchy:summary=Launch the default coding agent in a terminal
-# omarchy:args=[--inline] [--pick] [--local-model <recipe>] [--agent <id>] [--provider <fireworks|openrouter|deepseek|minimax|synthetic|zai>] [--session <id>|--continue] [--app-id=<app-id>]
+# omarchy:summary=Launch the default coding agent
+# omarchy:args=[--inline] [--pick] [--cli] [--local-model <recipe>] [--agent <id>] [--account <id>] [--provider <fireworks|openrouter|deepseek|minimax|synthetic|zai>] [--session <id>|--continue] [--d
 # omarchy:examples=omarchy agent | omarchy agent --inline | omarchy agent --agent codex | omarchy agent --provider fireworks
 
 inline=false
 pick=false
+force_cli=false
 check_only=false
 use_local=false
 local_model=""
 agent_override=""
+account_override=""
 provider=""
 session=""
 continue_last=false
 account_home_override=""
 account_home_overridden=false
 app_id="org.omarchy.agent"
+launch_dir=""
+launch_dir_arg_indices=()
 launch_args=("$@")
 
 # Flags only. A bare prompt would shadow the subcommands under this group, so
@@ -30,6 +34,10 @@
       pick=true
       shift
       ;;
+    --cli)
+      force_cli=true
+      shift
+      ;;
     --check)
       check_only=true
       shift
@@ -41,6 +49,10 @@
...
```

`bin/omarchy-agent-account-add` (9bc01e7ce6f1)

```diff
@@ -36,14 +36,17 @@
   shift
 done
 
-# Whether a provider's own home (~/.claude, ~/.codex, ~/.grok) is signed in.
-# For Claude that's whichever account sessions use, not always the primary.
+# Whether a provider's own home (~/.claude, ~/.codex, ~/.grok, or for agy the
+# keyring and ~/.gemini) is signed in. For Claude and agy that's whichever
+# account sessions use, not always the primary.
 primary_signed_in() {
-  omarchy-agent-account-state list "$1" | jq -e --arg home "$HOME/.$1" '.[0].accounts | any(.home == $home and .signedIn)' >/dev/null
+  local home="$HOME/.$1"
+  [[ $1 == "agy" ]] && home="$HOME"
+  omarchy-agent-account-state list "$1" | jq -e --arg home "$home" '.[0].accounts | any(.home == $home and .signedIn)' >/dev/null
 }
 
 if [[ $check == "true" ]]; then
-  for p in claude codex grok; do
+  for p in claude codex grok agy; do
     if primary_signed_in "$p"; then
       echo "$p additional"
     else
@@ -51,7 +54,7 @@
     fi
   done
   # The rest keep one sign-in each, which signing in again replaces.
-  printf '%s first\n' agy copilot cursor deepseek fireworks minimax muse opencode openrouter synthetic zai
+  printf '%s first\n' copilot cursor deepseek fireworks minimax muse opencode openrouter synthetic zai
   exit 0
 fi
 
@@ -59,10 +62,10 @@
 # `omarchy agent account add Work`.
 if [[ ! ${1:-} =~ ^(agy|gemini|claude|codex|copilot|cursor|cursor-agent|deepseek|fireworks|grok|minimax|muse|opencode|openrouter|synthetic|zai)$ ]]; then
   default=$(omarchy-default-agent)
-  [[ $default == "claude" || $default == "codex" || $default == "grok" ]] && set -- "$default" "$@"
-fi
-
-# Claude, Codex, and Grok can hold several accounts, each in a home of its
+  [[ $default == "claude" || $default == "codex" || $default == "grok" || $default == "agy" ]] && set -- "$default" "$@"
...
```

`bin/omarchy-agent-account-exec` (9bc01e7ce6f1)

```diff
@@ -29,17 +29,17 @@
   fi
 fi
 
-# The real CLI is whatever PATH finds past the dispatchers, the directory this
-# was started from. A dispatcher exists only while its CLI is installed, so one
-# left by a CLI removed outside Omarchy takes itself away and answers the way
-# a shell would.
-dispatchers="$HOME/.local/share/omarchy/agent-accounts/bin"
+# The real CLI is whatever PATH finds past the dispatchers, this home's or not:
+# another's would start this again without end. A dispatcher exists only while
+# its CLI is installed, so one left by a CLI removed outside Omarchy takes itself
+# away and answers the way a shell would.
+dispatchers="$HOME/.local/state/omarchy/agent-accounts/bin"
 cli_path=""
 IFS=: read -r -a dirs <<<"$PATH"
 for dir in "${dirs[@]}"; do
   [[ $dir == "$dispatchers" ]] || cli_path+="${cli_path:+:}$dir"
 done
-if ! agent_binary=$(PATH=$cli_path type -P "$provider"); then
+if ! read -r agent_binary < <(type -aP "$provider" | grep -vF /omarchy/agent-accounts/bin/); then
   rm -f "$dispatchers/$provider"
   echo "$provider: command not found" >&2
   exit 127
```

`bin/omarchy-agent-account-list` (9bc01e7ce6f1)

```diff
@@ -1,7 +1,7 @@
 #!/bin/bash
 
-# omarchy:summary=List Claude, Codex, and Grok subscription accounts and their limits
-# omarchy:args=[claude|codex|grok] [--json]
+# omarchy:summary=List Claude, Codex, Grok, and Gemini subscription accounts and their limits
+# omarchy:args=[claude|codex|grok|agy] [--json]
 # omarchy:examples=omarchy agent account list | omarchy agent account list claude --json
 
 set -uo pipefail
@@ -10,10 +10,10 @@
 json=false
 for arg in "$@"; do
   case "$arg" in
-  claude | codex | grok) provider="$arg" ;;
+  claude | codex | grok | agy) provider="$arg" ;;
   --json) json=true ;;
   *)
-    echo "Usage: omarchy-agent-account-list [claude|codex|grok] [--json]" >&2
+    echo "Usage: omarchy-agent-account-list [claude|codex|grok|agy] [--json]" >&2
     exit 1
     ;;
   esac
@@ -26,7 +26,7 @@
 # a single account the collectors keep its limits at the record's top level.
 accounts=$(jq -c --arg dir "$usage_dir" '
   map(. as $p | .accounts |= map(. + {limits: []}))' <<<"$accounts")
-for p in claude codex grok; do
+for p in claude codex grok agy; do
   record="$usage_dir/$p.json"
   [[ -f $record ]] || continue
   accounts=$(jq -c --arg p "$p" --slurpfile record "$record" '
```

`bin/omarchy-agent-account-remove` (9bc01e7ce6f1)

```diff
@@ -18,7 +18,7 @@
 done
 
 accounts_provider() {
-  [[ $1 == "claude" || $1 == "codex" || $1 == "grok" ]]
+  [[ $1 == "claude" || $1 == "codex" || $1 == "grok" || $1 == "agy" ]]
 }
 
 has_account() {
@@ -31,7 +31,7 @@
 default=$(omarchy-default-agent)
 if [[ $explicit == "false" ]] && {
   [[ ! ${1:-} =~ ^(agy|gemini|claude|codex|copilot|cursor|cursor-agent|deepseek|fireworks|grok|minimax|muse|opencode|openrouter|synthetic|zai)$ ]] ||
-    { (( $# == 1 )) && ! accounts_provider "$1" && accounts_provider "$default" && has_account "$default" "$1"; }
+    { (( $# == 1 )) && [[ $1 != "$default" ]] && { ! accounts_provider "$1" || [[ $1 == "agy" ]]; } && accounts_provider "$default" && has_account "$default" "$1"; }
 }; then
   accounts_provider "$default" && set -- "$default" "$@"
 fi
@@ -41,6 +41,12 @@
 gemini) provider="agy" ;;
 cursor-agent) provider="cursor" ;;
 esac
+
+# Gemini once kept a single sign-in, removed by naming only the agent: that
+# still forgets the account sessions use.
+if [[ $provider == "agy" && -z ${2:-} ]]; then
+  set -- agy "$(omarchy-agent-account-state registry agy | jq -r .active)"
+fi
 
 if [[ ! $provider =~ ^(agy|claude|codex|copilot|cursor|deepseek|fireworks|grok|minimax|muse|opencode|openrouter|synthetic|zai)$ ]] ||
   { accounts_provider "$provider" && [[ -z ${2:-} ]]; }; then
@@ -61,8 +67,7 @@
 }
 
 case $provider in
-claude | codex | grok) name=$2 ;;
-agy) name="Gemini" ;;
+claude | codex | grok | agy) name=$2 ;;
 deepseek) name="DeepSeek" ;;
 minimax) name="MiniMax" ;;
...
```

`bin/omarchy-agent-account-rename` (9bc01e7ce6f1)

```diff
@@ -1,20 +1,20 @@
 #!/bin/bash
 
-# omarchy:summary=Rename a Claude, Codex, or Grok subscription account
-# omarchy:args=[claude|codex|grok] <account> <name>
+# omarchy:summary=Rename a Claude, Codex, Grok, or Gemini subscription account
+# omarchy:args=[claude|codex|grok|agy] <account> <name>
 # omarchy:examples=omarchy agent account rename primary Hey | omarchy agent account rename codex side Side project
 
 set -uo pipefail
 
 # The provider can be left out when it's your default agent:
 # `omarchy agent account rename primary Hey`.
-if [[ ${1:-} != "claude" && ${1:-} != "codex" && ${1:-} != "grok" ]]; then
+if [[ ${1:-} != "claude" && ${1:-} != "codex" && ${1:-} != "grok" && ${1:-} != "agy" ]]; then
   default=$(omarchy-default-agent)
-  [[ $default == "claude" || $default == "codex" || $default == "grok" ]] && set -- "$default" "$@"
+  [[ $default == "claude" || $default == "codex" || $default == "grok" || $default == "agy" ]] && set -- "$default" "$@"
 fi
 
-if [[ ${1:-} != "claude" && ${1:-} != "codex" && ${1:-} != "grok" ]] || (( $# < 3 )); then
-  echo "Usage: omarchy-agent-account-rename [claude|codex|grok] <account> <name>" >&2
+if [[ ${1:-} != "claude" && ${1:-} != "codex" && ${1:-} != "grok" && ${1:-} != "agy" ]] || (( $# < 3 )); then
+  echo "Usage: omarchy-agent-account-rename [claude|codex|grok|agy] <account> <name>" >&2
   exit 1
 fi
 
```

The other adapter changes are in `data/upstream/report.json`.

</details>

### Warnings

- Derive on upstream head failed: default/hypr/looknfeel.lua: unrecognised Lua

<details>
<summary>25 overlaps settled by the bot</summary>

**both sides&#x27; import changes are in**

- qml/nomarchy/Ui/BorderSurface.qml:2
- qml/plugins/bar/widgets/ActiveWindow.qml:2
- qml/plugins/menu/BarWidget.qml:2
- qml/plugins/menu/Menu.qml:5
- qml/plugins/panels/fingerprint/Panel.qml:13
- qml/plugins/services/battery/Service.qml:29

**upstream edited lines Ryoku had removed; they stay out**

- qml/nomarchy/Ui/PopupCard.qml:84
- qml/plugins/services/battery/Service.qml:74
- qml/covers/ShutdownCover.qml:61
- qml/covers/ShutdownCover.qml:73

**both sides changed different words**

- qml/plugins/agents/Panel.qml:1087
- qml/plugins/agents/Panel.qml:1227
- qml/plugins/agents/Panel.qml:1437
- qml/plugins/bar/Bar.qml:2114
- qml/plugins/bar/README.md:173
- qml/plugins/clipboard/Clipboard.qml:299
- qml/plugins/dock/DockMovePreview.qml:50
- qml/plugins/panels/audio/Panel.qml:1089
- qml/plugins/panels/audio/Panel.qml:1199
- qml/plugins/panels/audio/Panel.qml:1373
- qml/plugins/panels/bluetooth/Panel.qml:945
- qml/plugins/panels/bluetooth/Panel.qml:1019
- qml/plugins/panels/monitor/Panel.qml:66
- qml/plugins/panels/network/Panel.qml:2330

**Ryoku had only changed the spacing**

- qml/plugins/bar/Bar.qml:2304


</details>

<details>
<summary>58 new files</summary>

- qml/nomarchy/Commons/Shadow.qml
- qml/nomarchy/Commons/ShadowGeometry.js
- qml/nomarchy/Ui/BarChip.qml
- qml/nomarchy/Ui/CornerRectangle.qml
- qml/nomarchy/Ui/PlacedWidgets.qml
- qml/nomarchy/Ui/SurfaceShadow.qml
- qml/plugins/agents/assets/meta-light.svg
- qml/plugins/agents/assets/meta.svg
- qml/plugins/agents/assets/mistral.svg
- qml/plugins/bar/indicators/Dictation.qml
- qml/plugins/bar/indicators/RemoteSession.qml
- qml/plugins/bar/widgets/MenuBar.manifest.json
- qml/plugins/bar/widgets/ScreenTitle.manifest.json
- qml/plugins/bar/widgets/ScreenTitle.qml
- qml/plugins/bar/widgets/WindowList.manifest.json
- qml/plugins/bar/widgets/WindowList.qml
- qml/plugins/desktop-icons/DesktopIcons.qml
- qml/plugins/desktop-icons/manifest.json
- qml/plugins/desktop-widgets/DesktopWidgets.qml
- qml/plugins/desktop-widgets/manifest.json
- qml/plugins/dictation/effect.frag
- qml/plugins/dictation/effect.frag.qsb
- qml/plugins/dictation/manifest.json
- qml/plugins/image-picker/more-themes.webp
- qml/plugins/panels/disklock/Bond.qml
- qml/plugins/panels/disklock/Panel.qml
- qml/plugins/panels/disklock/manifest.json
- qml/plugins/panels/recoverykey/Panel.qml
- qml/plugins/panels/recoverykey/manifest.json
- qml/plugins/panels/vm/Model.js
- qml/plugins/panels/vm/OmamoxIcon.qml
- qml/plugins/panels/vm/Panel.qml
- qml/plugins/panels/vm/Service.qml
- qml/plugins/panels/vm/manifest.json
- qml/plugins/services/system-update/BarWidget.qml
- qml/plugins/services/system-update/Service.qml
- qml/plugins/services/system-update/manifest.json
- qml/plugins/theme-browser/ThemeBrowser.qml
- qml/plugins/theme-browser/ThemeBrowserModel.js
- qml/plugins/theme-browser/manifest.json
- qml/plugins/voice/Voice.qml
- qml/plugins/voice/VoiceModel.js
- qml/plugins/voice/effects/Mist.qml
- qml/plugins/voice/manifest.json
- data/themes/afterglow/preview.png
- data/themes/omac-os-9/preview.png
- data/themes/omac-os-x/preview.png
- data/themes/omadore-64/preview.png
- data/themes/omarchy-95/preview.png
- data/themes/omiga-workbench/preview.png
- qml/plugins/dock/manifest.json
- qml/plugins/local-models/manifest.json
- qml/plugins/panels/camera/manifest.json
- qml/plugins/panels/fingerprint/manifest.json
- qml/plugins/panels/mv7plus/manifest.json
- qml/plugins/services/remote-session/RemoteSessionModel.js
- qml/plugins/services/remote-session/manifest.json
- qml/plugins/services/remote-session/probe.sh

</details>

<details>
<summary>Files with changed shortcut definitions</summary>

- default/hypr/bindings/clipboard.lua: 5 added or changed, 0 removed or changed
- default/hypr/bindings/dictation.lua: 1 added or changed, 0 removed or changed
- default/hypr/bindings/media.lua: 33 added or changed, 0 removed or changed
- default/hypr/bindings/tiling.lua: 79 added or changed, 0 removed or changed
- default/hypr/bindings/utilities.lua: 67 added or changed, 0 removed or changed
- shell/services/PluginRegistry.qml: 0 added or changed, 9 removed or changed
- test/shell.d/shell-shortcuts-test.sh: 14 added or changed, 0 removed or changed

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 1191 upstream commits</summary>

- [f7d6bb0ca45a](https://github.com/basecamp/omarchy/commit/f7d6bb0ca45aeb47ceeaa536a16bc72fa58613fc) — sanjyay: Keep notification image effects alive during reloads
- [da326ec0b4f9](https://github.com/basecamp/omarchy/commit/da326ec0b4f979cacb72616604f93fc2f5910c7a) — sanjyay: Always resize the notification test image
- [683050018b45](https://github.com/basecamp/omarchy/commit/683050018b45a19b1a2a73cd1267e31ffcfef669) — sanjyay: Isolate notification reload test from desktop rounding
- [84bb7a82051b](https://github.com/basecamp/omarchy/commit/84bb7a82051b8c6849b4a5ede85348c450a8302d) — sanjyay: Give duplicate Kimchi test messages the same timestamp
- [ef1c2cd9efad](https://github.com/basecamp/omarchy/commit/ef1c2cd9efad7248614e6c7a33fb11dc26238cd6) — z8: Stop a screen recording whose output folder is gone
- [b3530f7b3850](https://github.com/basecamp/omarchy/commit/b3530f7b3850477a8adb45460a1ea52be5629809) — Omarchybot: Merge quattro into the notification image fix
- [1ab63cd096a2](https://github.com/basecamp/omarchy/commit/1ab63cd096a2f2274f2bed9e9579370f210664f6) — Yuri Trukhin: Bring each monitor&#x27;s workspaces back on Hyprland 0.57
- [263b01d615ce](https://github.com/basecamp/omarchy/commit/263b01d615cec814d8e6da523cde3d32f657635e) — Scott Jones: Keep EDID color to Apple displays on Apple Silicon
- [85425688da28](https://github.com/basecamp/omarchy/commit/85425688da280d9134d52fae144aea859694e5b8) — Scott Jones: Recheck Apple port rules on hotplug and keep a global cm
- [c98497f78768](https://github.com/basecamp/omarchy/commit/c98497f78768469169bf0e02ac834cb46298cb8c) — Scott Jones: Give description rules EDID color and keep merged rules intact
- [644be5d99088](https://github.com/basecamp/omarchy/commit/644be5d99088b3c23b7ac6f455419483b3573437) — Scott Jones: Keep one display&#x27;s cm off a broader description rule
- [931a4be0b0e3](https://github.com/basecamp/omarchy/commit/931a4be0b0e315f32200799a59eb1096939ea1bb) — Scott Jones: Test the description-rule recheck on hotplug
- [e74d5af5819b](https://github.com/basecamp/omarchy/commit/e74d5af5819bd6c6749499f1aedf1ed3ece14dea) — Scott Jones: Name Hyprland&#x27;s default sRGB instead of a PC
- [c42f5a83b4e7](https://github.com/basecamp/omarchy/commit/c42f5a83b4e76f5231b5628ecbea7b14a6921463) — Omarchybot: Cover saved-PID recording stops after the output directory disappears
- [319332736e1c](https://github.com/basecamp/omarchy/commit/319332736e1c4c1507fd37f49570ec8ed2c9da41) — Andreas Adi: Lift a video-to-video switch&#x27;s cover once OWE shows the new video
- [18641b6e6ecc](https://github.com/basecamp/omarchy/commit/18641b6e6ecc56f85d9e9f36f4cab0e63ea0c33d) — Anandakrishnan CV: Give a session&#x27;s own outputs a block, and hand it back at the next start
- [ecd4804dcdf6](https://github.com/basecamp/omarchy/commit/ecd4804dcdf68fb5bebda4a167ead43d232f9094) — Omarchybot: Clear temporary workspace marks when a physical monitor is recognised
- [6f8c649b13b4](https://github.com/basecamp/omarchy/commit/6f8c649b13b4bc739d144b611840c1e6e99109da) — Mikhail Turov: Fix OverlayWindow scaleReady binding loop
- [52032c820a84](https://github.com/basecamp/omarchy/commit/52032c820a84c59f9a2aec57d551f21394f26eed) — sanjyay: Merge branch &#x27;quattro&#x27; of https://github.com/omacom/omarchy into HEAD
- [aa116846a4f6](https://github.com/basecamp/omarchy/commit/aa116846a4f6de4c662989bc1a88e91eb53dfc0e) — Scott Jones: Keep a rule for every monitor a fallback for the panel
- [3989b9894114](https://github.com/basecamp/omarchy/commit/3989b9894114b1a9685c7d4ca08836b07308d0b0) — Scott Jones: Give the Studio XDR EDID color too
- [840caacc4f22](https://github.com/basecamp/omarchy/commit/840caacc4f22f06651584e14dc0745dec878cc46) — Scott Jones: Keep EDID color from signalling a wide gamut
- [fad5e8629f07](https://github.com/basecamp/omarchy/commit/fad5e8629f07e8ecd1d30562adaaa12da9134cc3) — Scott Jones: Read a spaced desc: rule as Hyprland does
- [7d04ac682094](https://github.com/basecamp/omarchy/commit/7d04ac6820944cf8b54fb3ba5281952988047710) — Scott Jones: Keep user desc: rules off the copies&#x27; names
- [80d88d53c86a](https://github.com/basecamp/omarchy/commit/80d88d53c86af26582562923fc387c9be05fe257) — Emir Beganović: Insert Secure Boot kernel switches before -- (#21252)
- [c663ef47a39c](https://github.com/basecamp/omarchy/commit/c663ef47a39c1cfab841ae44f09cbdede913bbba) — Scott Jones: Cite how the panel gets its copy at startup
- [fee8d50faca6](https://github.com/basecamp/omarchy/commit/fee8d50faca6a896e2f52b0ccc25eeff502abb6d) — Scott Jones: Cite Hyprland&#x27;s auto default and unescape test comments
- [76f4d033440e](https://github.com/basecamp/omarchy/commit/76f4d033440e1649cff1f537a11fc1b6a495f7cf) — Scott Jones: Pin a description rule that matches mixed monitors
- [f0dc841c9926](https://github.com/basecamp/omarchy/commit/f0dc841c9926b495d07fe6abfa725425179f903f) — Emir Beganović: Keep trial entry in BootOrder and finalize on stale BootCurrent (#21261)
- [3563cc9e028f](https://github.com/basecamp/omarchy/commit/3563cc9e028fa088c5b4e2b8931abb2ac52429ca) — Marcelo Alcantara: Enable Apple Silicon GPU support in btop (#21186)
- [d6497e8f1dc4](https://github.com/basecamp/omarchy/commit/d6497e8f1dc4cfefe5936dc11dd6d138c5592fc6) — Omarchybot: Dual boot Windows on systemd-boot with Omarchy&#x27;s images on an XBOOTLDR partition (#21250)
- [35a994f32124](https://github.com/basecamp/omarchy/commit/35a994f32124d84be5633a7d731f96bc94daebfb) — Yinan Zhou: Fix boot-sync signing with ukify 262 (#21084)
- [8210b67b7f0d](https://github.com/basecamp/omarchy/commit/8210b67b7f0d59d8944e60382fe652d77dcd9061) — Omarchybot: Make the dock glassy by default, set like the bar&#x27;s background (#21224)
- [952b9dd31159](https://github.com/basecamp/omarchy/commit/952b9dd3115968358154d1a0ed71a9eb24c6c8e2) — David Heinemeier Hansson: Tag Proton games launched outside Steam, and keep every game from idling (#21283)
- [be7119ce1966](https://github.com/basecamp/omarchy/commit/be7119ce19664c8fbd5dee17afb709d0c775c479) — Omarchybot: Update translations (#21297)
- [765a40cc43b6](https://github.com/basecamp/omarchy/commit/765a40cc43b69d7ce83683554e7511097a32d6e3) — Omarchybot: Give a KEYMAP-only console its XKB layout while the splash&#x27;s hooks wait on a .pacnew (#21290)
- [b918a78db076](https://github.com/basecamp/omarchy/commit/b918a78db0764ee1d215d66a609f8bc3df49517e) — David Heinemeier Hansson: Quit Steam before removing it (#21309)
- [b1170260ce80](https://github.com/basecamp/omarchy/commit/b1170260ce80826fc8287bd02dd5d77a404a82d3) — Omarchybot: Call the Cursor editor Grok Build, with Grok&#x27;s mark (#21307)
- [e6079f6725af](https://github.com/basecamp/omarchy/commit/e6079f6725aff883ffec14d965e3b0b9c6da476c) — Omarchybot: Update translations (#21317)
- [a900c1f706e4](https://github.com/basecamp/omarchy/commit/a900c1f706e4b87bc901044e5e15c02fd521e720) — David Heinemeier Hansson: Make agent notifications consistent: ready again, title and description, agent logos (#21128)
- [5742de23cc30](https://github.com/basecamp/omarchy/commit/5742de23cc307c79b37f25e5b6b5134882035ba3) — David Heinemeier Hansson: Add Auto Dock: a glassy shelf only once the workspace has a window (#21145)
- [b6127f6c0914](https://github.com/basecamp/omarchy/commit/b6127f6c0914cd48a83ccea000af2d5e72c39332) — Emir Beganović: Fix T2 repo migration for providers and included files (#21281)
- [70a06cf45b6b](https://github.com/basecamp/omarchy/commit/70a06cf45b6b4d53529478ea4b0d7a40aaeb8ebb) — Emir Beganović: Quiet T2 Mac fan curve under bursty loads (#21316)
- [639b13a5c1b6](https://github.com/basecamp/omarchy/commit/639b13a5c1b6359f8f79316d705ed2de5ec7aed3) — Omarchybot: Update translations (#21318)
- [b06379149f71](https://github.com/basecamp/omarchy/commit/b06379149f71ddf04210418c4128732a5d282b4a) — Emir Beganović: Keep agent dispatchers out of the package tree (#21109)
- [10fd49cba371](https://github.com/basecamp/omarchy/commit/10fd49cba37102cd8daf991ccd5ad0e17fa20dc6) — Emir Beganović: Skip NVIDIA DRM devices in omarchy-splash-hold (#21280)
- [10fcf81879d6](https://github.com/basecamp/omarchy/commit/10fcf81879d6a640bc28c5fbad7100c3f0a7e2d5) — Jaša Šonc: Retry mounting a freshly unlocked drive until UDisks2 allows it (#21151)
- [ead317fb5461](https://github.com/basecamp/omarchy/commit/ead317fb5461efe10f349606b6c7ed85fc0181d5) — Omarchybot: Update translations (#21319)
- [4ec0b8c8dc51](https://github.com/basecamp/omarchy/commit/4ec0b8c8dc510fccbce3af9c4033d4dedfa225ba) — Emir Beganović: Wait for a connected native display before leaving firmware splash (#21279)
- [a072450ce493](https://github.com/basecamp/omarchy/commit/a072450ce49391bfbdcfd0a609c99dca1fd8e207) — Birk Skyum: Keep KillMode=process intact and wait for network in omarchy-agent-resume (#21296)
- ... and 1141 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
