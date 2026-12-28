## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [670fc1ab39b4 → 26ff9e7d0cbc](https://github.com/basecamp/omarchy/compare/670fc1ab39b4b154a2bcdaece454ced909f670c4...26ff9e7d0cbc7108170fa62ffe2b78c5b4405a8a)

**2 things Ryoku does not ship, 111 decisions, 80 places to merge by hand in 40 files.** 8 port files touched, 0 overlaps settled by the bot.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] programs `omarchy-sleep-disabled`, `omarchy-toggle-enabled`, used by qml/plugins/bar/widgets/MenuBar.qml

### What changes for people

- Update translations (#25324)

### Decide

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/nomarchy/Commons/Color.qml` lacks controlFill
- [ ] `qml/nomarchy/Commons/Style.qml` lacks cornerRoundingPower

**Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve**

- [ ] `bin/omarchy`: upstream changed the source of Ryoku adapter bin/omarchy since 9bc01e7ce6f1: 177 lines added, 73 lines removed
- [ ] `bin/omarchy-agent`: upstream changed the source of Ryoku adapter bin/omarchy-agent since 9bc01e7ce6f1: 91 lines added, 4 lines removed
- [ ] `bin/omarchy-agent-account-add`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-add since 9bc01e7ce6f1: 159 lines added, 163 lines removed
- [ ] `bin/omarchy-agent-account-exec`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-exec since 9bc01e7ce6f1: 6 lines added, 6 lines removed
- [ ] `bin/omarchy-agent-account-list`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-list since 9bc01e7ce6f1: 5 lines added, 5 lines removed
- [ ] `bin/omarchy-agent-account-remove`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-remove since 9bc01e7ce6f1: 10 lines added, 36 lines removed
- [ ] `bin/omarchy-agent-account-rename`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-rename since 9bc01e7ce6f1: 6 lines added, 6 lines removed
- [ ] `bin/omarchy-agent-account-state`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-state since 9bc01e7ce6f1: 543 lines added, 68 lines removed
- [ ] `bin/omarchy-agent-account-use`: upstream changed the source of Ryoku adapter bin/omarchy-agent-account-use since 9bc01e7ce6f1: 19 lines added, 7 lines removed
- [ ] `bin/omarchy-agent-instructions`: upstream changed the source of Ryoku adapter bin/omarchy-agent-instructions since 9bc01e7ce6f1: 24 lines added, 6 lines removed
- [ ] `bin/omarchy-agent-launcher`: upstream changed the source of Ryoku adapter bin/omarchy-agent-launcher since 9bc01e7ce6f1: 4 lines added, 1 line removed
- [ ] `bin/omarchy-agent-make`: upstream changed the source of Ryoku adapter bin/omarchy-agent-make since 9bc01e7ce6f1: 0 lines added, 49 lines removed
- [ ] `bin/omarchy-agent-usage-update`: upstream changed the source of Ryoku adapter bin/omarchy-agent-usage-update since 9bc01e7ce6f1: 1 line added, 1 line removed
- [ ] `bin/omarchy-audio-output-volume`: upstream changed the source of Ryoku adapter bin/omarchy-audio-output-volume since 9bc01e7ce6f1: 49 lines added, 21 lines removed
- [ ] `bin/omarchy-bar`: upstream changed the source of Ryoku adapter bin/omarchy-bar since 9bc01e7ce6f1: 4 lines added, 10 lines removed
- [ ] `bin/omarchy-battery-low`: upstream changed the source of Ryoku adapter bin/omarchy-battery-low since 9bc01e7ce6f1: 1 line added, 1 line removed
- [ ] `bin/omarchy-battery-status`: upstream changed the source of Ryoku adapter bin/omarchy-battery-status since 9bc01e7ce6f1: 115 lines added, 23 lines removed
- [ ] `bin/omarchy-brightness-display`: upstream changed the source of Ryoku adapter bin/omarchy-brightness-display since 9bc01e7ce6f1: 94 lines added, 38 lines removed
- [ ] `bin/omarchy-camera`: upstream changed the source of Ryoku adapter bin/omarchy-camera since 9bc01e7ce6f1: 78 lines added, 17 lines removed
- [ ] `bin/omarchy-camera-tuning`: upstream changed the source of Ryoku adapter bin/omarchy-camera-tuning since 9bc01e7ce6f1: 17 lines added, 3 lines removed
- [ ] `bin/omarchy-capture-screenrecording`: upstream changed the source of Ryoku adapter bin/omarchy-capture-screenrecording since 9bc01e7ce6f1: 43 lines added, 13 lines removed
- [ ] `bin/omarchy-clipboard-paste-text`: upstream changed the source of Ryoku adapter bin/omarchy-clipboard-paste-text since 9bc01e7ce6f1: 32 lines added, 1 line removed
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
- [ ] `bin/omarchy-launch-terminal`: upstream changed the source of Ryoku adapter bin/omarchy-launch-terminal since 9bc01e7ce6f1: 5 lines added, 2 lines removed
- [ ] `bin/omarchy-launch-webapp`: upstream changed the source of Ryoku adapter bin/omarchy-launch-webapp since 9bc01e7ce6f1: 2 lines added, 2 lines removed
- ... and 60 more. The full list is in `data/upstream/report.json`.

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/plugins/bar/widgets/SystemUpdate.qml`

**Not allowed by the store's checks**

- [ ] `qml/nomarchy/Commons/MinimizedWindows.qml`, `qml/plugins/bar/widgets/MenuBar.qml`, `qml/plugins/bar/widgets/OpenWindows.qml`, `qml/plugins/dictation/Dictation.qml`: calls hyprland directly (import Quickshell.Hyprland)
- [ ] `qml/nomarchy/Commons/PulseAudio.qml`: onExited restarts it through Timer reconnect with no condition but its exit status
- [ ] `qml/plugins/voice/effects/HaloEffect.qml`, `qml/plugins/voice/effects/RibbonsEffect.qml`: QML module &#x27;nomarchy.plugins.voice.effects&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/plugins/services/remote-session/Service.qml`: calls hyprland directly (hyprctl)

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve nomarchy <file>`; it takes the paths of the decisions too.

- [ ] `data/default/input-methods/indicator.py`: line 50
- [ ] `qml/nomarchy/Commons/Util.qml`: line 98, 101, 112
- [ ] `qml/nomarchy/Ui/BorderSurface.qml`: line 7
- [ ] `qml/nomarchy/Ui/HeroButton.qml`: line 8
- [ ] `qml/nomarchy/Ui/OverlayWindow.qml`: line 61
- [ ] `qml/nomarchy/Ui/PopupCard.qml`: line 21
- [ ] `qml/plugins/README.md`: line 1
- [ ] `qml/plugins/agents/Panel.qml`: line 1025, 1038, 1303, 1310, 1322, 3756
- [ ] `qml/plugins/agents/README.md`: line 6, 19
- [ ] `qml/plugins/bar/indicators/PasswordlessLogin.qml`: line 31, 43, 53
- [ ] `qml/plugins/bar/indicators/PasswordlessSudo.qml`: line 31, 50
- [ ] `qml/plugins/bar/widgets/Indicators.manifest.json`: line 45
- [ ] `qml/plugins/bar/widgets/Indicators.qml`: line 9
- [ ] `qml/plugins/bar/widgets/KeyboardLayout.qml`: line 35
- [ ] `qml/plugins/bar/widgets/Tray.qml`: line 686, 808
- [ ] `qml/plugins/bar/widgets/Workspaces.qml`: line 69
- [ ] `qml/plugins/clipboard/Clipboard.qml`: line 203, 225, 558
- [ ] `qml/plugins/dock/Dock.qml`: line 272, 287, 372
- [ ] `qml/plugins/dock/DockMovePreview.qml`: line 49
- [ ] `qml/plugins/dock/DockWindow.qml`: line 29, 61, 267, 420, 468
- [ ] `qml/plugins/emojis/Emojis.qml`: line 249, 296
- [ ] `qml/plugins/image-picker/ImagePicker.qml`: line 16, 400, 770
- [ ] `qml/plugins/menu/BarWidget.qml`: line 39
- [ ] `qml/plugins/menu/Menu.qml`: line 377, 1581, 1711
- [ ] `qml/plugins/notifications/Service.qml`: line 1100, 1106
- [ ] `qml/plugins/panels/bluetooth/Panel.qml`: line 863
- [ ] `qml/plugins/panels/clock/Panel.qml`: line 587, 675
- [ ] `qml/plugins/panels/dropbox/Service.qml`: line 148
- [ ] `qml/plugins/panels/elsewhen/CityRow.qml`: line 14
- [ ] `qml/plugins/panels/elsewhen/Globe.qml`: line 670
- [ ] `qml/plugins/panels/fingerprint/Panel.qml`: line 79, 84
- [ ] `qml/plugins/panels/network/Panel.qml`: line 504, 587
- [ ] `qml/plugins/panels/power/Panel.qml`: 3 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/plugins/panels/tailscale/Panel.qml`: line 731
- [ ] `qml/plugins/panels/tailscale/Service.qml`: line 586
- [ ] `qml/plugins/panels/weather/Panel.qml`: line 75, 816
- [ ] `qml/plugins/panels/wifiqr/Panel.qml`: line 290
- [ ] `qml/plugins/services/battery/Service.qml`: line 36
- [ ] `qml/covers/ShutdownCover.qml`: line 7, 17, 21, 112, 143, 146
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

Line 98:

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

Line 101:

```diff
-    Quickshell.execDetached(["env", "-u", "MALLOC_CONF", "bash", "-lc", command])
+    Quickshell.execDetached(childEnvPrefix().concat(["bash", "-lc", command]))
```

Line 112:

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

`qml/plugins/bar/indicators/PasswordlessSudo.qml`

Line 31:

```diff
   // No polling: each probe is a hardened script plus sudo calls that can log.
-  // omarchy-sudo-passwordless refreshes omarchy.indicators on enable, disable
-  // and expiry instead.
+  // omarchy-sudo-passwordless refreshes omarchy.indicators on enable and
+  // disable instead.
```

Line 50:

```diff
       if ((exitCode !== 0 || exitStatus !== 0) && root.bar)
-        Util.execArgv(["omarchy-notification-send", I18n.t("bar.passwordlessSudoDisableFailed"), I18n.t("bar.passwordlessSudoDisableFailedBody")])
+        Util.notify(I18n.t("bar.passwordlessSudoDisableFailed"), I18n.t("bar.passwordlessSudoDisableFailedBody"))
       if (root.indicatorHost) root.indicatorHost.refresh()
```

`qml/plugins/bar/widgets/Indicators.manifest.json`

Line 45:

```diff
+            "value": "Dictation",
+            "label": "Dictation",
+            "description": "Shows while dictation is listening"
+          },
+          {
             "value": "RemoteSession",
```

`qml/plugins/bar/widgets/Indicators.qml`

Line 9:

```diff
-  readonly property var defaultIndicatorEntries: [ "PasswordlessSudo", "PasswordlessLogin", "ScreenRecording", "RemoteSession", "Reminder", "NightLight", "Dnd", "StayAwake" ]
+  readonly property var defaultIndicatorEntries: [ "PasswordlessSudo", "PasswordlessLogin", "ScreenRecording", "Dictation", "RemoteSession", "Reminder", "NightLight", "Dnd", "StayAwake" ]
```

`qml/plugins/bar/widgets/KeyboardLayout.qml`

Line 35:

```diff
     root.bar.run(root.syncNames.map(name =>
-      "hyprctl switchxkblayout " + Util.shellQuote(name) + " " + next).join("; "))
+      "hyprctl switchxkblayout -- " + Util.shellQuote(name) + " " + next).join("; "))
     refreshTimer.restart()
```

`qml/plugins/bar/widgets/Tray.qml`

Line 686:

```diff
-          Rectangle {
+          CornerRectangle {
```

Line 808:

```diff
-              Rectangle {
+              CornerRectangle {
```

`qml/plugins/bar/widgets/Workspaces.qml`

Line 69:

```diff
     var id = root.activeWorkspaceId()
-    if (id === -1) return
+    if (id < 1) return
     root.modeProcWorkspace = id
```

`qml/plugins/clipboard/Clipboard.qml`

Line 203:

```diff
 
+  function sendSelected(row) {
+    if (!row || row.entryType === "file" || sendProc.running) return
+    var entry = root.history[row.historyIndex]
+    if (!entry) return
+    var command = [root.omarchyPath + "/bin/omarchy-clipboard-send"]
+    if (row.entryType === "image") {
+      command.push("image", row.mime, row.path)
+    } else {
+      command.push("text")
+      sendProc.payload = entry.text
+      sendProc.stdinEnabled = true
+    }
+    root.close()
+    sendProc.command = command
+    sendProc.running = true
+  }
+
   function openSelected(row) {
     root.opened = false
-    Quickshell.execDetached([root.omarchyPath + "/bin/omarchy-clipboard-open", "--history-index", String(row.historyIndex)])
+    Util.execArgv([root.omarchyPath + "/bin/omarchy-clipboard-open", "--history-index", String(row.historyIndex)])
```

Line 225:

```diff
 
+  Process {
+    id: sendProc
+    property string payload: ""
+    onStarted: {
+      if (stdinEnabled) {
+        write(payload)
+        payload = ""
+        stdinEnabled = false
+      }
+    }
+  }
+
   // Re-offers the dropped selection via persist.sh after the source app exits,
```

Line 558:

```diff
                 }
+
+                PreviewAction {
+                  id: sendAction
+                  visible: previewPane.activeRow !== null && previewPane.activeRow.entryType !== "file"
+                  enabled: !sendProc.running
+                  iconText: "󰒊"
+                  text: Commons.I18n.t("clipboard.send")
+                  onClicked: root.sendSelected(previewPane.activeRow)
+                }
```

`qml/plugins/dock/Dock.qml`

Line 272:

```diff
 
-  // A window the dock brings forward lands on top of the others, focused; a
-  // minimized one first comes back to the workspace in front of the user.
+  // A minimized window first comes back to the workspace in front of the user.
```

Line 287:

```diff
     Hyprland.dispatch("hl.dsp.focus({ " + target + " })")
-    Hyprland.dispatch("hl.dsp.window.alter_zorder({ mode = \"top\", " + target + " })")
+    // Raising a tiled window also changes the order cycle_next walks.
+    Hyprland.dispatch(`function()
+      local window = hl.get_window("address:${address}")
+      if window and window.floating then
+        hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = window }))
+      end
+    end`)
```

Line 372:

```diff
     syncItemModel()
+    Util.execDetached("omarchy-dock sync-glass")
   }
```

`qml/plugins/dock/DockMovePreview.qml`

Line 49:

```diff
     readonly property real keepBottom: preview.reserved[3] || 0
+    // As many slots as the dock has, as large as they fit along this edge.
+    readonly property int slots: preview.dock ? preview.dock.itemModel.count + 1 : 1
+    readonly property real room: (preview.vertical ? preview.height - keepTop - keepBottom : preview.width - keepLeft - keepRight) - gap * 2
+    readonly property int thickness: DockModel.slotSize(preview.dock ? preview.dock.moveSlotSize : 0, room, slots)
```

`qml/plugins/dock/DockWindow.qml`

Line 29:

```diff
+  property string surfaceEdge: position
+  readonly property bool surfaceVertical: surfaceEdge === "left" || surfaceEdge === "right"
   readonly property var monitor: Hyprland.monitorFor(screen)
```

Line 61:

```diff
-  readonly property bool backdrop: !!dock && dock.backdrop
-  readonly property bool present: !!dock && dock.visibility !== "off" && (floating || !!workspace)
+  // An auto dock is glassy once its workspace has a window, and clear on
+  // the wallpaper of an empty one.
+  readonly property bool glassy: !!dock && (dock.background === "glassy" || (dock.background === "auto" && occupied))
+  // Off, it still comes out for minimized windows nothing else brings back.
+  readonly property bool present: !!dock && (dock.visibility !== "off" || MinimizedWindows.needDock) && (floating || !!workspace)
   readonly property bool shown: present && fullscreenMode < 2
```

Line 267:

```diff
-  Component.onCompleted: if (dock) dock.readMode(workspaceId)
+  Component.onCompleted: {
+    if (window.visible) window.surfaceEdge = window.position
+    if (dock) dock.readMode(workspaceId)
+  }
```

Line 420:

```diff
   HyprlandFocusGrab {
-    active: window.menuOpen
+    active: window.menuOpen && window.visible
     windows: [window]
-    onCleared: window.closeMenu()
+    onCleared: if (!window.reanchoring) window.closeMenu()
```

Line 468:

```diff
-  // The dock's icons stand bare on whatever is under them, unless the
-  // backdrop is on: a see-through shelf of the theme's background, which
-  // Hyprland blurs behind (the dock-glassy toggle, as for a glassy bar). The
-  // dock does not put one there by what it is over: any choice it made was
-  // wrong on some window.
+  // A glassy dock stands its icons on a see-through shelf of the theme's
+  // background, which Hyprland blurs behind (the dock-glassy toggle, as for a
+  // glassy bar); a clear one leaves them bare on whatever is under them. An
+  // auto dock goes by its workspace having a window and not by what the
+  // dock is over: any choice made by that was wrong on some window.
```

`qml/plugins/emojis/Emojis.qml`

Line 249:

```diff
-        Rectangle {
+        CornerRectangle {
```

Line 296:

```diff
-            delegate: Rectangle {
+            delegate: CornerRectangle {
```

`qml/plugins/image-picker/ImagePicker.qml`

Line 16:

```diff
   property string omarchyPath: Quickshell.env("OMARCHY_PATH")
+  property var shell: null
   property string stateHome: Quickshell.env("HOME") + "/.local/state"
```

Line 400:

```diff
     onTriggered: {
-      if (root.opened && root.themeMode && !introPrepare.running) {
+      if (root.opened && root.themeMode && !introPrepare.running && !ImagePickerModel.isMore(root.currentPath())) {
         introPrepare.theme = root.nameForPath(root.currentPath())
```

Line 770:

```diff
     var filter = args.filterable === true || args.filterable === "true"
-    openSelector(dirs, rows, sel, selFile, doneF, labels, filter)
+    var themes = args.themeDelete === true || args.themeDelete === "true"
+    openSelector(dirs, themes ? withMoreThemes(rows) : rows, sel, selFile, doneF, labels, filter)
+    if (themes) {
+      themeDeleteMode = true
+      refreshExtraThemes()
+      refreshStockThemes()
+    }
```

`qml/plugins/menu/BarWidget.qml`

Line 39:

```diff
-    onPressed: function(button) {
-      if (!root.bar) return
-      if (button === Qt.RightButton) root.bar.run("xdg-terminal-exec")
-      else if (!root.bar.shell || typeof root.bar.shell.toggle !== "function" || !root.bar.shell.toggle("omarchy.menu", JSON.stringify({ menu: "root" })))
-        root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
-    }
+    onPressed: function(button) { root.press(button) }
+  }
+
+  WidgetButton {
+    id: word
+    anchors.left: button.right
+    anchors.leftMargin: -Style.space(4)
+    height: parent.height
+    bar: root.bar
+    text: root.label
+    fixedWidth: Math.ceil(labelWidth + Style.space(10))
+    onPressed: function(button) { root.press(button) }
```

`qml/plugins/menu/Menu.qml`

Line 377:

```diff
+    },
+    // Terminal Effects is the screensaver Omarchy draws itself; the rest are
+    // named after their folders, as themes are.
+    "screensavers": {
+      script: "current=$(omarchy-screensaver-current); omarchy-screensaver-list | while read -r s; do printf '%s\\t%s\\t%s\\n' \"$s\" \"$s\" \"$current\"; done",
+      icon: "\udb84\udd04",
+      volatile: true,
+      labelFor: function(value) {
+        if (value === "terminal-effects") return Commons.I18n.t("menu.screensaverTerminalEffects")
+        return value.split("-").map(function(word) { return word.charAt(0).toUpperCase() + word.slice(1) }).join(" ")
+      },
+      actionFor: function(value) { return "omarchy-screensaver-set " + Util.shellQuote(value) }
     },
```

Line 1581:

```diff
-        Rectangle {
+        CornerRectangle {
```

Line 1711:

```diff
-              Rectangle {
+              CornerRectangle {
```

`qml/plugins/notifications/Service.qml`

Line 1100:

```diff
         var row = at >= 0 ? toasts.get(at) : {}
-        raiseFor = { pid: Number(row.senderPid || 0), source: String(row.source || ""), app: String(row.app || "") }
+        raiseFor = {
+          pid: Number(row.senderPid || 0),
+          source: String(row.source || ""),
+          app: String(row.app || ""),
+          desktopEntry: desktopEntry
+        }
         raiseUntil = Date.now() + 3000
```

Line 1106:

```diff
     var pid = raiseFor.pid
-    var own = windowsForSource(raiseFor.source).concat(windowsForSource(raiseFor.app))
-    if (pid) own = own.concat(openWindows().filter(function(w) { return w.pid === pid }))
+    var own = pid ? openWindows().filter(function(w) { return w.pid === pid }) : []
+    if (!own.length) {
+      own = windowsForSource(raiseFor.source).concat(windowsForSource(raiseFor.app))
+      if (raiseFor.desktopEntry)
+        own = own.concat(openWindows().filter(function(w) { return w.wmClass === raiseFor.desktopEntry }))
+    }
     for (var i = 0; i < own.length; i++) {
```

`qml/plugins/panels/bluetooth/Panel.qml`

Line 863:

```diff
-                height: visible ? implicitHeight : 0
                 foreground: root.bar.foreground
```

`qml/plugins/panels/clock/Panel.qml`

Line 587:

```diff
-                Rectangle {
+                CornerRectangle {
```

Line 675:

```diff
-                    Rectangle {
+                    CornerRectangle {
```

`qml/plugins/panels/dropbox/Service.qml`

Line 148:

```diff
     // Files opens a file's folder with the file selected.
-    Quickshell.execDetached(["uwsm-app", "--", "folio", String(file.path)])
+    Util.execArgv(["omarchy-launch-app", "--", "folio", String(file.path)])
```

`qml/plugins/panels/elsewhen/CityRow.qml`

Line 14:

```diff
-Rectangle {
+CornerRectangle {
```

`qml/plugins/panels/elsewhen/Globe.qml`

Line 670:

```diff
-  Rectangle {
+  CornerRectangle {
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

`bin/omarchy-agent-account-state` (9bc01e7ce6f1)

```diff
@@ -1,6 +1,6 @@
 #!/usr/bin/python3
-# omarchy:summary=Read and change the registry of Claude, Codex, and Grok subscription accounts
-# omarchy:args=<registry|home|homes|list|refresh|begin|register|relogin|recover|use|rename|remove|threshold|link|alert> [provider] [args...]
+# omarchy:summary=Read and change the registry of Claude, Codex, Grok, and Gemini subscription accounts
+# omarchy:args=<registry|home|homes|desktop|list|refresh|begin|register|relogin|recover|use|rename|remove|threshold|link|alert> [provider] [args...]
 # omarchy:hidden=true
 """The account registry behind `omarchy agent account`.
 
@@ -19,6 +19,12 @@
 Claude sessions all start in ~/.claude, which holds the login of the seated
 account; every other Claude login waits in its own home. Switching moves the
 chosen login into ~/.claude, and running sessions follow on their next message.
+
+Gemini (agy) has one sign-in per machine, in the keyring and
+~/.gemini/antigravity-cli, and no way to start it elsewhere, so every account
+but the seated one waits in a home of its own laid out as a HOME, and switching
+moves the chosen sign-in into place. A running agy reads its sign-in only when
+it starts, so it keeps the account it started on until it's restarted.
 """
 
 from __future__ import annotations
@@ -64,18 +70,40 @@
     "shared_files": ["config.toml", "AGENTS.md", "settings.json", "lsp.json", "pager.toml", "sandbox.toml", "trusted_folders.toml", "statusline.sh", "worktrees.db"],
     "carried_keys": [],
   },
+  # agy has no home of its own to point elsewhere: an added account signs in
+  # and is probed with HOME set to its home and the keyring out of reach,
+  # where agy keeps its sign-in in a file instead.
+  "agy": {
+    "name": "Gemini",
+    "home_env": "HOME",
+    "shared_dirs": [],
+    "shared_files": [],
+    "carried_keys": [],
+  },
 }
 
 DEFAULT_THRESHOLD = 95
 # Ids an account can't take because something else already answers to them:
...
```

`bin/omarchy-agent-account-use` (9bc01e7ce6f1)

```diff
@@ -1,24 +1,25 @@
 #!/bin/bash
 
-# omarchy:summary=Choose which Claude, Codex, or Grok account sessions use
-# omarchy:args=[claude|codex|grok] [account|next]
+# omarchy:summary=Choose which Claude, Codex, Grok, or Gemini account sessions use
+# omarchy:args=[claude|codex|grok|agy] [account|next]
 # omarchy:examples=omarchy agent account use work | omarchy agent account use main | omarchy agent account use codex next
 
 set -uo pipefail
 
 # The provider can be left out when it's your default agent:
 # `omarchy agent account use work`.
-if [[ ${1:-} != "claude" && ${1:-} != "codex" && ${1:-} != "grok" ]]; then
+if [[ ${1:-} != "claude" && ${1:-} != "codex" && ${1:-} != "grok" && ${1:-} != "agy" ]]; then
   default=$(omarchy-default-agent)
-  [[ $default == "claude" || $default == "codex" || $default == "grok" ]] && set -- "$default" "$@"
+  [[ $default == "claude" || $default == "codex" || $default == "grok" || $default == "agy" ]] && set -- "$default" "$@"
 fi
 
 case "${1:-}" in
 claude) name="Claude" ;;
 codex) name="Codex" ;;
 grok) name="Grok" ;;
+agy) name="Gemini" ;;
 *)
-  echo "Usage: omarchy-agent-account-use [claude|codex|grok] [account|next]" >&2
+  echo "Usage: omarchy-agent-account-use [claude|codex|grok|agy] [account|next]" >&2
   exit 1
   ;;
 esac
@@ -39,11 +40,22 @@
 
 if [[ $(jq -r .previous.id <<<"$result") == "$(jq -r .active.id <<<"$result")" && $moved != "true" ]]; then
   echo "New $name sessions already use $active."
+elif [[ $1 == "agy" ]]; then
+  # A running agy read its sign-in when it started and stays on that account,
+  # which may be one switched away from earlier, so none is named.
+  if [[ $(jq -r '.staying // false' <<<"$result") == "true" ]]; then
+    echo "New $name sessions now use $active. $(omarchy-i18n agents.runningKeepTheirs)"
...
```

`bin/omarchy-agent-instructions` (9bc01e7ce6f1)

```diff
@@ -88,16 +88,34 @@
   echo "Linked $target"
 }
 
+targets=()
+if (($#)); then
+  failed=0
+  for harness in "$@"; do
+    case "$harness" in
+    omp | kimi | dsh | devin | muse | openclaw | hermes | cursor-agent | ori | local) ;;
+    crush | amp) targets+=("${links[config]}") ;;
+    *)
+      if [[ -n $harness && $harness != "config" && -n ${links[$harness]:-} ]]; then
+        targets+=("${links[$harness]}")
+      else
+        echo "Unknown harness: $harness" >&2
+        failed=1
+      fi
+      ;;
+    esac
+  done
+  if ((failed)); then
+    exit 1
+  fi
+fi
+
 mkdir -p "$(dirname "$canonical")"
 blank && printf '%s\n' "$header" >"$canonical"
 
 if (($#)); then
-  for harness in "$@"; do
-    case "$harness" in
-    omp | kimi | dsh) ;;
-    crush | amp) link "${links[config]}" ;;
-    *) [[ -n ${links[$harness]:-} ]] && link "${links[$harness]}" ;;
-    esac
+  for target in "${targets[@]}"; do
+    link "$target"
   done
 else
...
```

`bin/omarchy-agent-launcher` (9bc01e7ce6f1)

```diff
@@ -8,11 +8,14 @@
 # starts that harness in a terminal of its own, whatever the default agent is.
 # Each one ships in default/applications with its icon in the icon sets.
 # Hermes and OpenClaw are apps that bring launchers of their own, which one for
-# the terminal would only shadow, so they have none here.
+# the terminal would only shadow, so they have none here. Nor does a harness
+# whose desktop app is installed: that app is its launcher.
 
 agent=${1:?Usage: omarchy-agent-launcher <agent>}
 entry="omarchy-agent-$agent.desktop"
 applications="$HOME/.local/share/applications"
+
+omarchy-agent-app-id "$agent" >/dev/null && exit 0
 
 if [[ $agent =~ ^[a-z0-9-]+$ && -f $OMARCHY_PATH/default/applications/$entry ]]; then
   # A launcher that couldn't be written fails, so the migration adding one
```

`bin/omarchy-agent-make` (9bc01e7ce6f1)

```diff
@@ -1,50 +0,0 @@
-#!/bin/bash
-
-# omarchy:summary=Have an agent make a new theme, plugin, app, or game
-# omarchy:args=[--agent <id> | --provider <id> | --local-model <model>] <theme|plugin|app|game>
-# omarchy:examples=omarchy agent make theme | omarchy agent make --agent claude app | omarchy agent make --local-model qwen3.8-27b-gufo game
-
-# A few ways into making Omarchy your own, shared by the agents panel's starter
-# tiles and the make icons on each of its lines. The task goes to the default agent, or to the agent, provider, or
-# local model named first.
-
-target=()
-case "${1:-}" in
---agent | --provider | --local-model)
-  target=("$1" "${2:?$1 needs a value}")
-  shift 2
-  ;;
-esac
-
-case "${1:-}" in
-theme) prompt="Make me a new Omarchy theme. Ask me what look or inspiration I have in mind, then build it following the omarchy-make-theme skill and switch to it." ;;
-plugin) prompt="Make me a new Omarchy shell plugin. Ask me what I'd like it to do, then build it following the omarchy-make-plugin skill and enable it." ;;
-app) prompt="Make me a new app for my Omarchy desktop. Ask me what it should do, then build it following the omarchy-make-app skill and install it so it shows up in the app launcher." ;;
-game)
-  # Launch straight into Game Vibes Studio's New Game deck for agents Studio
-  # streams directly, with the requested agent and model pre-selected.
-  studio_args=()
-  if (( ${#target[@]} == 0 )); then
-    studio_args=(--new)
-  elif [[ ${target[0]} == "--local-model" ]]; then
-    studio_args=(--new --agent local --model "${target[1]}")
-  elif [[ ${target[0]} == "--agent" ]]; then
-    case "${target[1]}" in
-    agy | claude | codex | opencode | pi | local)
-      studio_args=(--new --agent "${target[1]}")
-      ;;
-    esac
-  fi
-  if (( ${#studio_args[@]} > 0 )); then
-    exec omarchy-games-vibes-launch "${studio_args[@]}"
...
```

`bin/omarchy-agent-usage-update` (9bc01e7ce6f1)

```diff
@@ -96,7 +96,7 @@
 done
 
 # Fresh limits are when an account near a limit gets announced.
-for agent in claude codex grok; do
+for agent in claude codex grok agy; do
   if wanted "$agent" && [[ -f $accounts_dir/$agent.json ]]; then
     "$OMARCHY_PATH/bin/omarchy-agent-account-state" alert "$agent"
   fi
```

`bin/omarchy-audio-output-volume` (9bc01e7ce6f1)

```diff
@@ -6,8 +6,8 @@
 
 action="${1:-}"
 
-if [[ -z $action ]]; then
-  echo "Usage: omarchy-audio-output-volume <raise|lower|mute-toggle|+N|-N>"
+if (( $# != 1 )) || [[ -z $action ]]; then
+  echo "Usage: omarchy-audio-output-volume <raise|lower|mute-toggle|+N|-N>" >&2
   exit 1
 fi
 
@@ -20,14 +20,26 @@
   exit 1
 fi
 
-# pactl reports the same percentage scale wpctl does (both are the raw volume
-# over PA_VOLUME_NORM), so the OSD reads identically either way.
 # pactl translates its labels and yes/no; parse them in the C locale.
-volume_percent() {
-  local line
+read_volume() {
+  local line channel raw
+  local -a channels
   line=$(LC_ALL=C pactl get-sink-volume "$sink" 2>/dev/null) || return
   line=${line%%$'\n'*}
-  [[ $line =~ ([0-9]+)% ]] && printf '%s\n' "${BASH_REMATCH[1]}"
+  IFS=, read -r -a channels <<<"${line#Volume:}"
+
+  channel_volumes=()
+  peak=-1
+  for channel in "${channels[@]}"; do
+    [[ $channel =~ ^[[:space:]]*[^:]+:[[:space:]]+([0-9]+)[[:space:]]+/[[:space:]]+([0-9]+)% ]] || return 1
+    raw=${BASH_REMATCH[1]}
+    channel_volumes+=("$raw")
+    if ((raw > peak)); then
+      peak=$raw
+      percent=${BASH_REMATCH[2]}
+    fi
+  done
+  ((peak >= 0))
...
```

`bin/omarchy-bar` (9bc01e7ce6f1)

```diff
@@ -173,7 +173,6 @@
   else
     commit "$NORMALIZE | .bar.id = \$plugin" --arg plugin "$plugin"
   fi
-  echo "Using $plugin as the active bar"
 }
 
 cmd_defaults() {
@@ -193,7 +192,7 @@
 
   # This remains one file mutation so it also works during the headless
   # Quattro upgrade and cannot race the shell's in-memory config.
-  commit "$NORMALIZE
+  commit_defaults bar "$NORMALIZE
     | .bar = \$defaults[0].bar
     | def entry_id: if type == \"object\" then (.id // \"\" | tostring) else tostring end;
       def anchor_for(\$section): { left: \"omarchy.workspaces\", centerEnd: \"omarchy.weather\", right: \"omarchy.tray\" }[\$section];
@@ -211,12 +210,11 @@
     --slurpfile defaults "$DEFAULTS_FILE" \
     --argjson widgets "$optional_widgets"
   sync_glass || fail "could not change the blur behind the bar"
-  echo "Restored the default Omarchy bar"
 }
 
 cmd_position() {
   if (( $# == 0 )); then
-    jq -r '.bar.position // "top"' "$(source_file)"
+    jq -r '.bar.position // "top"' <(shown_config)
     return
   fi
 
@@ -224,14 +222,13 @@
   (( $# == 1 )) || fail "position takes a single value"
   [[ $position =~ ^(top|bottom|left|right)$ ]] || fail "position must be top, bottom, left, or right"
   commit "$NORMALIZE | .bar.position = \$position" --arg position "$position"
-  echo "Bar position set to $position"
 }
 
 # The bar background is opaque, glassy, or none. A shell.json from before it
 # had one says transparent instead, which is none when true and opaque when
...
```

`bin/omarchy-battery-low` (9bc01e7ce6f1)

```diff
@@ -13,5 +13,5 @@
 
 level=$1
 
-omarchy-notification-send -g 󱐋 -u normal "$(omarchy-i18n battery.lowTitle)" "$(omarchy-i18n battery.lowBody "$level")" -i battery-caution -t 30000
+omarchy-notification-send -g 󱐋 "$(omarchy-i18n battery.lowTitle)" "$(omarchy-i18n battery.lowBody "$level")" -i battery-caution
 omarchy-hook battery-low "$level"
```

`bin/omarchy-battery-status` (9bc01e7ce6f1)

```diff
@@ -6,7 +6,9 @@
 shell_output=false
 power_supply_path="${OMARCHY_POWER_SUPPLY_PATH:-/sys/class/power_supply}"
 sleep_run_dir="${OMARCHY_SLEEP_RUN_DIR:-/run/omarchy}"
+sleep_state_dir="${OMARCHY_SLEEP_STATE_DIR:-/var/lib/omarchy}"
 battery_state_dir="${OMARCHY_BATTERY_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/omarchy/battery}"
+surface_battery_dir="${OMARCHY_SURFACE_BATTERY_DIR:-/run/surface-pro-11-battery}"
 
 case "${1:-}" in
   "")
@@ -154,14 +156,29 @@
 
 ac_online=false
 for supply in "$power_supply_path"/*; do
-  [[ -r $supply/type ]] || continue
-  [[ $(<"$supply/type") == "Mains" ]] || continue
-  [[ -r $supply/online ]] || continue
-
-  if [[ $(<"$supply/online") == "1" ]]; then
-    ac_online=true
-    break
-  fi
+  [[ -r $supply/type && -r $supply/online ]] || continue
+  supply_type=$(<"$supply/type")
+  supply_online=$(<"$supply/online")
+  case "$supply_type" in
+    Mains)
+      if [[ $supply_online == "1" ]]; then
+        ac_online=true
+        break
+      fi
+      ;;
+    USB | USB_*)
+      if [[ ( $supply_online == "1" || $supply_online == "2" ) && $state != "discharging" ]] && [[ ! -r $supply/scope || $(<"$supply/scope") != "Device" ]]; then
+        ac_online=true
+        break
+      fi
+      ;;
+    Wireless)
+      if [[ $supply_online == "1" && $state != "discharging" ]] && [[ ! -r $supply/scope || $(<"$supply/scope") != "Device" ]]; then
...
```

The other adapter changes are in `data/upstream/report.json`.

</details>

### Warnings

- Derive on upstream head failed: default/hypr/looknfeel.lua: unrecognised Lua

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 1 upstream commit</summary>

- [26ff9e7d0cbc](https://github.com/basecamp/omarchy/commit/26ff9e7d0cbc7108170fa62ffe2b78c5b4405a8a) — Omarchybot: Update translations (#25324)

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
