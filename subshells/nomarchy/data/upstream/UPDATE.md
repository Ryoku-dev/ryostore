## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [9bc01e7ce6f1 → e39bb09e73a1](https://github.com/basecamp/omarchy/compare/9bc01e7ce6f1b1f30fde9605acc64a86fe11b08b...e39bb09e73a1b7a2eb7e9a7bcd5bd59112f3c10e)

**9 things Ryoku does not ship, 9 decisions, 69 places to merge by hand in 36 files.** 358 port files touched, 18 overlaps settled by the bot.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] program `omarchy-agent-desktop`, used by qml/plugins/agents/Panel.qml
- [ ] program `omarchy-audio-airpods`, used by qml/plugins/panels/audio/Panel.qml
- [ ] program `omarchy-network-suggest-timezone`, used by qml/plugins/panels/clock/BarWidget.qml
- [ ] program `omarchy-security-passwordless-login`, used by qml/plugins/bar/indicators/PasswordlessLogin.qml
- [ ] programs `omarchy-sleep-disabled`, `omarchy-toggle-enabled`, used by qml/plugins/bar/widgets/MenuBar.qml
- [ ] program `omarchy-tailscale-bridge`, used by qml/plugins/panels/tailscale/Service.qml
- [ ] program `omarchy-version`, used by qml/plugins/bar/widgets/ScreenTitle.qml
- [ ] program `omarchy-voice`, used by qml/plugins/voice/Voice.qml, qml/plugins/voice/effects/HaloEffect.qml, qml/plugins/voice/effects/RibbonsEffect.qml

### What changes for people

- Update translations (#25010)
- Let a theme bring its own icons, screensaver and fonts (#24990)
- Update translations (#25005)
- Make and edit full themes in Theme Studio (#24991)
- Move theme engine core from shell to Go (#24936)
- Simplify background validation, factory-reset arg check, and App Grid elision (#24997)
- Print usage for --help and -h on omarchy-windows-vm subcommands (#24995)
- Print help for -h and --help when running update commands directly (#24996)
- Handle --help/-h in omarchy-notification-dismiss (#24963)
- Print usage when compress or decompress gets no file (#24978)
- Update translations (#24993)
- Keep test shells from answering for the user&#x27;s password (#24987)
- Finish a sign-up by the code or link it emails (#24730)
- Update translations (#24992)
- Add theme startup sounds (#9058)
- ... and 908 more. The full list is in `data/upstream/report.json`.

### Decide

**Ryoku's own files lack something the merged files now use**

- [ ] `qml/nomarchy/Commons/Style.qml` lacks cornerRoundingPower

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/plugins/bar/widgets/SystemUpdate.qml`

**Not allowed by the store's checks**

- [ ] `qml/nomarchy/Commons/MinimizedWindows.qml`, `qml/plugins/bar/widgets/MenuBar.qml`, `qml/plugins/bar/widgets/OpenWindows.qml`: calls hyprland directly (import Quickshell.Hyprland)
- [ ] `qml/nomarchy/Commons/PulseAudio.qml`: onExited restarts it through Timer reconnect with no condition but its exit status
- [ ] `qml/plugins/voice/effects/HaloEffect.qml`, `qml/plugins/voice/effects/RibbonsEffect.qml`: QML module &#x27;nomarchy.plugins.voice.effects&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/plugins/services/remote-session/Service.qml`: calls hyprland directly (hyprctl)

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve nomarchy <file>`; it takes the paths of the decisions too.

- [ ] `data/default/input-methods/indicator.py`: line 50
- [ ] `qml/nomarchy/Commons/Util.qml`: line 98, 101, 112
- [ ] `qml/nomarchy/Ui/BorderSurface.qml`: line 5
- [ ] `qml/nomarchy/Ui/HeroButton.qml`: line 8
- [ ] `qml/nomarchy/Ui/OverlayWindow.qml`: line 61
- [ ] `qml/nomarchy/Ui/PopupCard.qml`: line 21
- [ ] `qml/plugins/README.md`: line 1
- [ ] `qml/plugins/agents/Panel.qml`: line 1025, 1038, 1303, 1310, 1322, 3756
- [ ] `qml/plugins/agents/README.md`: line 6, 19
- [ ] `qml/plugins/bar/indicators/PasswordlessLogin.qml`: line 33, 45, 55
- [ ] `qml/plugins/bar/indicators/PasswordlessSudo.qml`: line 33, 52
- [ ] `qml/plugins/bar/widgets/KeyboardLayout.qml`: line 35
- [ ] `qml/plugins/bar/widgets/Tray.qml`: line 686, 808
- [ ] `qml/plugins/bar/widgets/Workspaces.qml`: line 69
- [ ] `qml/plugins/clipboard/Clipboard.qml`: line 203, 225, 557
- [ ] `qml/plugins/dock/Dock.qml`: line 273, 288, 373
- [ ] `qml/plugins/dock/DockWindow.qml`: line 29, 61, 259, 412, 460
- [ ] `qml/plugins/emojis/Emojis.qml`: line 248, 295
- [ ] `qml/plugins/image-picker/ImagePicker.qml`: line 739
- [ ] `qml/plugins/menu/BarWidget.qml`: line 39
- [ ] `qml/plugins/menu/Menu.qml`: line 377, 1580, 1710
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
- [ ] `qml/covers/StartupCover.qml`: line 19, 32, 60, 111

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

Line 5:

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

Line 33:

```diff
-  // No polling: omarchy-setup-security-passwordless-login refreshes
+  // No polling: omarchy-security-passwordless-login refreshes
   // omarchy.indicators on enable and disable.
```

Line 45:

```diff
-    command: ["omarchy-setup-security-passwordless-login", "--active"]
+    command: ["omarchy-security-passwordless-login", "--active"]
```

Line 55:

```diff
-    root.bar.run("omarchy-launch-floating-terminal-with-presentation omarchy-setup-security-passwordless-login --disable")
+    root.bar.run("omarchy-launch-floating-terminal-with-presentation omarchy-security-passwordless-login --disable")
```

`qml/plugins/bar/indicators/PasswordlessSudo.qml`

Line 33:

```diff
   // No polling: each probe is a hardened script plus sudo calls that can log.
-  // omarchy-sudo-passwordless refreshes omarchy.indicators on enable, disable
-  // and expiry instead.
+  // omarchy-sudo-passwordless refreshes omarchy.indicators on enable and
+  // disable instead.
```

Line 52:

```diff
       if ((exitCode !== 0 || exitStatus !== 0) && root.bar)
-        Util.execArgv(["omarchy-notification-send", I18n.t("bar.passwordlessSudoDisableFailed"), I18n.t("bar.passwordlessSudoDisableFailedBody")])
+        Util.notify(I18n.t("bar.passwordlessSudoDisableFailed"), I18n.t("bar.passwordlessSudoDisableFailedBody"))
       if (root.indicatorHost) root.indicatorHost.refresh()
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

Line 557:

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

Line 273:

```diff
 
-  // A window the dock brings forward lands on top of the others, focused; a
-  // minimized one first comes back to the workspace in front of the user.
+  // A minimized window first comes back to the workspace in front of the user.
```

Line 288:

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

Line 373:

```diff
     syncItemModel()
+    Util.execDetached("omarchy-dock sync-glass")
   }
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

Line 259:

```diff
-  Component.onCompleted: if (dock) dock.readMode(workspaceId)
+  Component.onCompleted: {
+    if (window.visible) window.surfaceEdge = window.position
+    if (dock) dock.readMode(workspaceId)
+  }
```

Line 412:

```diff
   HyprlandFocusGrab {
-    active: window.menuOpen
+    active: window.menuOpen && window.visible
     windows: [window]
-    onCleared: window.closeMenu()
+    onCleared: if (!window.reanchoring) window.closeMenu()
```

Line 460:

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

Line 248:

```diff
-        Rectangle {
+        CornerRectangle {
```

Line 295:

```diff
-            delegate: Rectangle {
+            delegate: CornerRectangle {
```

`qml/plugins/image-picker/ImagePicker.qml`

Line 739:

```diff
     openSelector(dirs, rows, sel, selFile, doneF, labels, filter)
+    if (args.themeDelete === true || args.themeDelete === "true") {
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

Line 1580:

```diff
-        Rectangle {
+        CornerRectangle {
```

Line 1710:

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

`qml/plugins/panels/fingerprint/Panel.qml`

Line 79:

```diff
-        Quickshell.execDetached(["omarchy-launch-floating-terminal-with-presentation",
-          "omarchy-setup-security-fingerprint --terminal"])
+        Util.execArgv(["omarchy-launch-floating-terminal-with-presentation",
+          "omarchy-security-fingerprint --terminal"])
```

Line 84:

```diff
-        Quickshell.execDetached(["setsid", "uwsm-app", "--", "xdg-terminal-exec", "--app-id=org.omarchy.terminal",
+        Util.execArgv(["setsid", "omarchy-launch-app", "--", "xdg-terminal-exec", "--app-id=org.omarchy.terminal",
           "--title=Omarchy", "-e", "less", "+G", logPath])
```

`qml/plugins/panels/network/Panel.qml`

Line 504:

```diff
     Full: NetworkConnectivity.Full, None: NetworkConnectivity.None
-  }, connectivityChecksEnabled, limitedSettled)
+  }, connectivityChecksEnabled, limitedSettled, portalIface)
```

Line 587:

```diff
     // sign-in completes.
-    Quickshell.execDetached(["omarchy-network-captive-portal", Model.captivePortalUrl])
+    Util.execArgv(["omarchy-network-captive-portal", Model.captivePortalUrl])
```

The other places are in `data/upstream/conflicts.json`.

</details>

### Warnings

- Upstream changed the source of Ryoku adapter bin/omarchy: bin/omarchy (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent: bin/omarchy-agent (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-add: bin/omarchy-agent-account-add (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-exec: bin/omarchy-agent-account-exec (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-list: bin/omarchy-agent-account-list (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-remove: bin/omarchy-agent-account-remove (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-rename: bin/omarchy-agent-account-rename (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-state: bin/omarchy-agent-account-state (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-use: bin/omarchy-agent-account-use (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-instructions: bin/omarchy-agent-instructions (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-launcher: bin/omarchy-agent-launcher (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-make: bin/omarchy-agent-make (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-usage-update: bin/omarchy-agent-usage-update (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-audio-output-volume: bin/omarchy-audio-output-volume (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-bar: bin/omarchy-bar (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-battery-low: bin/omarchy-battery-low (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-battery-status: bin/omarchy-battery-status (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-brightness-display: bin/omarchy-brightness-display (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-camera: bin/omarchy-camera (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-camera-tuning: bin/omarchy-camera-tuning (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-capture-screenrecording: bin/omarchy-capture-screenrecording (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-default-agent: bin/omarchy-default-agent (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-default-browser: bin/omarchy-default-browser (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-default-editor: bin/omarchy-default-editor (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-default-terminal: bin/omarchy-default-terminal (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-disk-speedtest: bin/omarchy-disk-speedtest (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-dock: bin/omarchy-dock (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-font-set: bin/omarchy-font-set (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-hyprland-window-minimize: bin/omarchy-hyprland-window-minimize (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-hyprland-workspace-layout-current: bin/omarchy-hyprland-workspace-layout-current (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-hyprland-workspace-layout-toggle: bin/omarchy-hyprland-workspace-layout-toggle (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-install-ai-cli: bin/omarchy-install-ai-cli (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-browser: bin/omarchy-launch-browser (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-editor: bin/omarchy-launch-editor (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-floating-terminal-with-presentation: bin/omarchy-launch-floating-terminal-with-presentation (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-or-focus: bin/omarchy-launch-or-focus (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-terminal: bin/omarchy-launch-terminal (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-webapp: bin/omarchy-launch-webapp (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-menu-images: bin/omarchy-menu-images (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-menu-keybindings: bin/omarchy-menu-keybindings (Ryoku adapter (protected in schema 1).)
- ... and 57 more. The full list is in `data/upstream/report.json`.

<details>
<summary>18 overlaps settled by the bot</summary>

**upstream edited lines Ryoku had removed; they stay out**

- qml/nomarchy/Ui/PopupCard.qml:84
- qml/plugins/services/battery/Service.qml:74

**both sides changed different words**

- qml/plugins/agents/Panel.qml:1087
- qml/plugins/agents/Panel.qml:1227
- qml/plugins/agents/Panel.qml:1437
- qml/plugins/bar/Bar.qml:2114
- qml/plugins/bar/README.md:172
- qml/plugins/clipboard/Clipboard.qml:298
- qml/plugins/panels/audio/Panel.qml:1089
- qml/plugins/panels/audio/Panel.qml:1199
- qml/plugins/panels/audio/Panel.qml:1373
- qml/plugins/panels/bluetooth/Panel.qml:945
- qml/plugins/panels/bluetooth/Panel.qml:1019
- qml/plugins/panels/monitor/Panel.qml:66

**both sides&#x27; import changes are in**

- qml/plugins/menu/BarWidget.qml:2
- qml/plugins/menu/Menu.qml:5
- qml/plugins/panels/fingerprint/Panel.qml:13
- qml/plugins/services/battery/Service.qml:29


</details>

<details>
<summary>37 new files</summary>

- qml/nomarchy/Commons/Shadow.qml
- qml/nomarchy/Commons/ShadowGeometry.js
- qml/nomarchy/Ui/BarChip.qml
- qml/nomarchy/Ui/CornerRectangle.qml
- qml/nomarchy/Ui/SurfaceShadow.qml
- qml/plugins/agents/assets/meta-light.svg
- qml/plugins/agents/assets/meta.svg
- qml/plugins/agents/assets/mistral.svg
- qml/plugins/bar/widgets/MenuBar.manifest.json
- qml/plugins/bar/widgets/ScreenTitle.manifest.json
- qml/plugins/bar/widgets/ScreenTitle.qml
- qml/plugins/bar/widgets/WindowList.manifest.json
- qml/plugins/bar/widgets/WindowList.qml
- qml/plugins/desktop-icons/DesktopIcons.qml
- qml/plugins/desktop-icons/manifest.json
- qml/plugins/panels/disklock/Bond.qml
- qml/plugins/panels/disklock/Panel.qml
- qml/plugins/panels/disklock/manifest.json
- qml/plugins/panels/recoverykey/Panel.qml
- qml/plugins/panels/recoverykey/manifest.json
- qml/plugins/services/system-update/BarWidget.qml
- qml/plugins/services/system-update/Service.qml
- qml/plugins/services/system-update/manifest.json
- qml/plugins/voice/Voice.qml
- qml/plugins/voice/VoiceModel.js
- qml/plugins/voice/effects/Mist.qml
- qml/plugins/voice/manifest.json
- data/themes/afterglow/preview.png
- qml/plugins/bar/indicators/RemoteSession.qml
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
<summary>Contributor credit: 1064 upstream commits</summary>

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
- [0985624a956d](https://github.com/basecamp/omarchy/commit/0985624a956de9330661d7371f0bbbe4c2af7d13) — Birk Skyum: Keep terminals alive when a child process hits the OOM cap (#21315)
- [9cbb9068269b](https://github.com/basecamp/omarchy/commit/9cbb9068269bf3c5db79b8a6e34c9db561e7d0b8) — Birk Skyum: Give the HP OmniBook Ultra 14 working speakers and microphones (#21328)
- [2ac6b0f9450d](https://github.com/basecamp/omarchy/commit/2ac6b0f9450d79c765b2213f57c137db0b36e15d) — Omarchybot: Update translations (#21331)
- [4d0085be3422](https://github.com/basecamp/omarchy/commit/4d0085be342243ad8c67a902b73c50ffe05d8b87) — Birk Skyum: Defer app-graphical.slice MemorySwapMax cap from #21315 (#21332)
- [dbc2c902f532](https://github.com/basecamp/omarchy/commit/dbc2c902f5322caf933469c38120215b421b55da) — Alexander Holbreich: Recover device trees a snapshot restore left behind (#20861)
- [874548a37e5b](https://github.com/basecamp/omarchy/commit/874548a37e5b0da0846db7f80f3f3011a6f9bcd4) — Jake Potrebic: Wait for the next track&#x27;s title before showing the media skip OSD (#19556)
- [73d9734780be](https://github.com/basecamp/omarchy/commit/73d9734780be44073226235e3848efcc54638dbc) — Vishal Agrawal: Keep Antigravity usage refreshes from opening sign-in tabs (#21313)
- [149315c3e686](https://github.com/basecamp/omarchy/commit/149315c3e686334de462043a89abeed0f358df21) — Omarchybot: Add --local-model, --provider, and --every-login to omarchy agent resume (#21372)
- [2847263b515d](https://github.com/basecamp/omarchy/commit/2847263b515d2a1871aaf200c247ff21d4bca3dd) — David Heinemeier Hansson: Add Tiny: lean Hyprland session and Ctrl+Reboot menu variant (#20674)
- [f21ee8558720](https://github.com/basecamp/omarchy/commit/f21ee8558720871b39fb51070cb3afe66bb9c426) — Omarchybot: Update translations (#21379)
- [7783a2466660](https://github.com/basecamp/omarchy/commit/7783a2466660e66fc3a107d81631f292d20c7bf5) — Birk Skyum: Fix multi-kernel ESP exhaustion and duplicate hook rebuilds during systemd-boot sync and switch finalize (#21377)
- [157f6a4a9d4e](https://github.com/basecamp/omarchy/commit/157f6a4a9d4e17eef69de6b55392183aca96e63d) — Birk Skyum: Keep 95-omarchy-boot-trial.hook on disk until pacman -U finishes (#21383)
- [38a148313902](https://github.com/basecamp/omarchy/commit/38a1483139022390eaee2b95cb60a3f79de81b80) — David Heinemeier Hansson: Add omarchy system stats memory for real memory and model headroom (#21385)
- [44b06cf9dd64](https://github.com/basecamp/omarchy/commit/44b06cf9dd6484fb60754124602d3844038c8234) — David Heinemeier Hansson: Start the document portal only where Flatpak or Snap is installed (#21387)
- [6bf049bc9171](https://github.com/basecamp/omarchy/commit/6bf049bc9171a6746b2cb1a98d0c2d002a407904) — David Heinemeier Hansson: Count per-CPU free pagesets as free in omarchy system stats memory (#21388)
- [d75c48196a64](https://github.com/basecamp/omarchy/commit/d75c48196a648e1de1197a6b60ee765cbafcf03d) — David Heinemeier Hansson: Keep dictation and the crash watcher off in Tiny (#21386)
- [322523c11279](https://github.com/basecamp/omarchy/commit/322523c11279ed36451049859d56d5b9c048b9ad) — Emir Beganović: Keep weather units accurate when wttr.in is unavailable (#21397)
- [87788b5d532b](https://github.com/basecamp/omarchy/commit/87788b5d532b6aa42ea76d9f5a95264f03e6198b) — Omarchybot: Update translations (#21398)
- [625fb3828922](https://github.com/basecamp/omarchy/commit/625fb38289229b5f797e5fd95d96be9258fe8f90) — Birk Skyum: Select V4L2 video decoder in Chromium on Snapdragon laptops (#21353)
- [12955d194b66](https://github.com/basecamp/omarchy/commit/12955d194b6634b047d2e776c6a0ed6cf231d158) — Birk Skyum: Enable s2idle deep sleep and USB power management on HP OmniBook Ultra 14 (#21408)
- [a454c84ce6b8](https://github.com/basecamp/omarchy/commit/a454c84ce6b8f7e960ca76503888d6d504927631) — David Heinemeier Hansson: Stub omarchy-theme-set-splash in platform-setup-test (#21450)
- [de46768fbcee](https://github.com/basecamp/omarchy/commit/de46768fbcee21d3dbe97088f15242f126a3fa15) — Emir Beganović: Harden Greptile review config (#21453)
- [dcdb27440dd9](https://github.com/basecamp/omarchy/commit/dcdb27440dd9f86917729a4b453e7144debc59df) — Omarchybot: Migrate existing IPU7 installs to the signed kernel modules (#21357)
- [951a765f644d](https://github.com/basecamp/omarchy/commit/951a765f644d298b4eaa294eb4750b68764980c5) — David Heinemeier Hansson: Add o alias for omarchy (#21462)
- [9a1ed02c9aaf](https://github.com/basecamp/omarchy/commit/9a1ed02c9aaf65b25e0e7ec268739600458f187f) — Emir Beganović: Lock GitHub Actions dependencies with actions.lock (#21465)
- [48de021e50e3](https://github.com/basecamp/omarchy/commit/48de021e50e36855fabacb17d66a84b39dc955ca) — Emir Beganović: Wait for WirePlumber to persist speaker tuning as default sink (#21392)
- [861c2cf1cafc](https://github.com/basecamp/omarchy/commit/861c2cf1cafc901d18f5b2bc5358736ec913a17f) — Emir Beganović: Add Dependabot config for GitHub Actions with 7-day cooldown (#21467)
- [b4619be0d866](https://github.com/basecamp/omarchy/commit/b4619be0d86675e76629b26179d8c00794e67f9b) — Emir Beganović: Add CODEOWNERS for workflow and CI paths (#21468)
- [66392e2e34ef](https://github.com/basecamp/omarchy/commit/66392e2e34ef25010491709b512ed9faa649aa7b) — Emir Beganović: Ship omarchy-boot-secure by default on x86_64 (#21472)
- [b1641276aee9](https://github.com/basecamp/omarchy/commit/b1641276aee9a277741a852c0f401af96169ffa7) — Omarchybot: Install xpadneo prebuilt and signed on linux-omarchy (#21448)
- [1bdef8e0501a](https://github.com/basecamp/omarchy/commit/1bdef8e0501a8cb6d6fa93167b3f76be61bc33fe) — David Heinemeier Hansson: Enable intel-lpmd on Arrow Lake-H Intel laptops (#21457)
- [eeffd6df51eb](https://github.com/basecamp/omarchy/commit/eeffd6df51ebec6fe95c72c7f876ed7eb63de039) — Emir Beganović: Stub _package_dir_modes_repair in passwordless grant lifecycle test (#21484)
- [676214259f99](https://github.com/basecamp/omarchy/commit/676214259f999387261897e981833b2a465c2065) — Emir Beganović: Keep Intel i915 on DRM in kmscon (#21460)
- [28d0d073d1ec](https://github.com/basecamp/omarchy/commit/28d0d073d1ec12e2c3080222c3677108de0ad225) — Emir Beganović: Discover packaged commands in dev-linked omarchy CLI (#21478)
- [e169d6e77e38](https://github.com/basecamp/omarchy/commit/e169d6e77e38089b9b770f92148b5904e9fa2381) — David Heinemeier Hansson: Stream thinking, activity, and network models in Game Vibes Studio (#21489)
- [cdded80de520](https://github.com/basecamp/omarchy/commit/cdded80de5203a62793cb7dfa08aaa6c2b65805a) — Chris: Keep wired Xbox controllers working with xpadneo (#8489)
- [4c13dc3e0709](https://github.com/basecamp/omarchy/commit/4c13dc3e0709dde5eaf3244b34441f8b3e774d76) — Tim auf der Landwehr: Don&#x27;t add controller users to the input group (#12895)
- [76efc8148cc0](https://github.com/basecamp/omarchy/commit/76efc8148cc015824c7d150c23542407cee8c4af) — David Heinemeier Hansson: Enable battery-only Wi-Fi power save for verified low-latency radios (#21495)
- [dfe16c262730](https://github.com/basecamp/omarchy/commit/dfe16c262730173e07173e5a20068534e35476b7) — Omarchybot: Ask pacman whether the kernel is pinned before moving xpadneo off DKMS (#21486)
- [6d8561992659](https://github.com/basecamp/omarchy/commit/6d856199265924f9a44b2e4c711ea56d46bba2e5) — Torgny Bjers: Enable Bluetooth privacy so BLE Xbox controllers keep their pairing (#21258)
- [6c4485ae1634](https://github.com/basecamp/omarchy/commit/6c4485ae1634cdf1e4f956a2a81f99df38c10454) — Omarchybot: Make Bluetooth Xbox controllers work out of the box on linux-omarchy (#21477)
- [13c9bbf45ead](https://github.com/basecamp/omarchy/commit/13c9bbf45ead91a1659575a8f8f1549231eca785) — David Heinemeier Hansson: Run zoxide add and herdr tab rename asynchronously on cd (#21510)
- [15a2294c645f](https://github.com/basecamp/omarchy/commit/15a2294c645f4726d03354e2a4add8f4f7c5915a) — David Heinemeier Hansson: Tab-complete theme, font, and icon names (#21511)
- [b05efe0395d8](https://github.com/basecamp/omarchy/commit/b05efe0395d8f60e8c335b8519b3fa3918736f99) — David Heinemeier Hansson: Show a tiny status bar in Tiny (#21517)
- [48daa9bd84ce](https://github.com/basecamp/omarchy/commit/48daa9bd84cea85b19757a349646e5d87fa7fa04) — Jaša Šonc: Recognize the boot splash&#x27;s processes beside a cgroup v1 hierarchy (#20609)
- [7e4aeb1df27c](https://github.com/basecamp/omarchy/commit/7e4aeb1df27c5c55c142d50f37548b6339f398d4) — David Heinemeier Hansson: Don&#x27;t start the shell when restarting it in Tiny (#21526)
- [85c690eb623e](https://github.com/basecamp/omarchy/commit/85c690eb623ecea8c8402e57b60a8879015c81a6) — David Heinemeier Hansson: Show Tiny&#x27;s background in the theme&#x27;s colors (#21521)
- [b230c1667128](https://github.com/basecamp/omarchy/commit/b230c1667128774c4ead8db4f90b0d5e04d5e627) — David Heinemeier Hansson: Add omarchy bluetooth start and stop (#21522)
- [2d89c7b355ac](https://github.com/basecamp/omarchy/commit/2d89c7b355accd7819f9ad292b903cf76c420dc8) — David Heinemeier Hansson: Park audio on sockets and stop Bluetooth and shell units in Tiny (#21523)
- [cb2febca749b](https://github.com/basecamp/omarchy/commit/cb2febca749b1d5d73f1186b7c44c18696c69893) — Oscar Madera: fix(chromium): exclude runtime singleton directories from tmpfiles cleanup (#20811)
- ... and 964 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
