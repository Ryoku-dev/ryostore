## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [fea278329ffa → 726ccd65e188](https://github.com/basecamp/omarchy/compare/fea278329ffaf72ca67fe2d3f967f874de1effc7...726ccd65e188ecbc0845140cbde45b73e40929bf)

**2 things Ryoku does not ship, 5 decisions, 56 places to merge by hand in 25 files.** 140 port files touched, 9 overlaps settled by the bot.

### Needs something Ryoku does not ship

Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.

- [ ] program `omarchy-agent-desktop`, used by qml/plugins/agents/Panel.qml
- [ ] program `omarchy-audio-airpods`, used by qml/plugins/panels/audio/Panel.qml

### What changes for people

- Update translations (#24825)
- Name a muted output when the microphone is still live (#23884)
- Keep volume above 100% when raising it (#24140)
- Fall back to volumeSinkName when defaultAudioSink is null (#24263)
- Update translations (#24816)
- Cancel Omarchy desktop Polkit requests when locking (#19052)
- Keep the region picker&#x27;s take markers out of /tmp (#14590)
- Fix notifications placements binding loop (#20926)
- Mirror lock screen on LockView instead of WlSessionLockSurface.contentItem (#20634)
- Replace deprecated Qt.atob calls with a pure-JS base64 decoder (#24762)
- Exclude covered windows from the screen-recording picker (#12512)
- Raise Glassy popup blur alpha cutoff to avoid Chromium shadow halos (#22189)
- Reanchor Bar and Dock layer-shell surfaces across orientation flips (#23968)
- Restore returning workspaces into empty persistent workspaces (#24200)
- Match translated picture-in-picture window titles (#23932)
- ... and 82 more. The full list is in `data/upstream/report.json`.

### Decide

**Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own**

- [ ] `qml/plugins/bar/widgets/SystemUpdate.qml`

**Not allowed by the store's checks**

- [ ] `qml/nomarchy/Commons/PulseAudio.qml`: onExited restarts it through Timer reconnect with no condition but its exit status
- [ ] `qml/plugins/voice/effects/HaloEffect.qml`, `qml/plugins/voice/effects/RibbonsEffect.qml`: QML module &#x27;nomarchy.plugins.voice.effects&#x27; is not on a fresh Ryoku and not a folder under one of [shell] modules
- [ ] `qml/plugins/services/remote-session/Service.qml`: calls hyprland directly (hyprctl)

### Merge by hand

Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.
When a file is right, run `python3 tools/upstream.py resolve nomarchy <file>`; it takes the paths of the decisions too.

- [ ] `data/default/input-methods/indicator.py`: line 50
- [ ] `qml/nomarchy/Commons/Util.qml`: line 98, 101, 112
- [ ] `qml/plugins/README.md`: line 1
- [ ] `qml/plugins/agents/Panel.qml`: line 1025, 1038, 1268, 1276, 1289, 1302, 1309, 1321
- [ ] `qml/plugins/agents/README.md`: line 6, 19
- [ ] `qml/plugins/bar/indicators/PasswordlessLogin.qml`: line 33, 45, 55
- [ ] `qml/plugins/bar/indicators/PasswordlessSudo.qml`: line 33, 52
- [ ] `qml/plugins/bar/widgets/KeyboardLayout.qml`: line 35
- [ ] `qml/plugins/clipboard/Clipboard.qml`: line 203, 225, 554
- [ ] `qml/plugins/dock/Dock.qml`: line 40, 275, 290, 379, 386
- [ ] `qml/plugins/dock/DockWindow.qml`: line 29, 61, 259, 412, 460
- [ ] `qml/plugins/image-picker/ImagePicker.qml`: line 739
- [ ] `qml/plugins/menu/Menu.qml`: line 376
- [ ] `qml/plugins/panels/bluetooth/Panel.qml`: line 863
- [ ] `qml/plugins/panels/dropbox/Service.qml`: line 148
- [ ] `qml/plugins/panels/fingerprint/Panel.qml`: line 79, 84
- [ ] `qml/plugins/panels/network/Panel.qml`: line 504, 587
- [ ] `qml/plugins/panels/power/Panel.qml`: 3 overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it
- [ ] `qml/plugins/panels/tailscale/Panel.qml`: line 731
- [ ] `qml/plugins/panels/tailscale/Service.qml`: line 586
- [ ] `qml/plugins/panels/weather/Panel.qml`: line 75
- [ ] `qml/plugins/services/battery/Service.qml`: line 36
- [ ] `qml/covers/StartupCover.qml`: line 19, 32, 60, 111
- [ ] `qml/nomarchy/Ui/OverlayWindow.qml`: line 61
- [ ] `qml/plugins/notifications/Service.qml`: line 1050, 1056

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

Line 1268:

```diff
-    var id = provider && desktopApps[provider.providerId]
-    if (typeof id !== "string" || !DesktopEntries.applications.values.length) return null
-    return DesktopEntries.byId(id)
+    var spec = provider && desktopApps[provider.providerId]
+    if (!spec) return null
+    var entry = DesktopEntries.applications.values.length ? DesktopEntries.byId(spec.id) : null
+    if (entry) return { entry: entry, name: entry.name }
+    if (spec.installable && !isChinaRegion) return { entry: null, name: spec.name, installable: true }
+    return null
+  }
+
+  function prefersGui(provider) {
+    return usage.launchModeFor(provider) === "gui" && !!desktopFor(provider)
```

Line 1276:

```diff
-  // Focuses the app's window when it's open, else launches it.
+  // Focuses the account's desktop window when open, launches it for that
+  // account, or installs it on first use. Claude and Codex leave the active
+  // account alone; the others have one sign-in, so they switch to it.
+  // Harness-backed apps delegate to omarchy-agent-desktop so multi-account
+  // profiles, CODEX_HOME, and Antigravity keyring seating stay in one place.
```

Line 1289:

```diff
+    var harness = harnessFor(provider)
+    if (harness !== "") {
+      var command = ["omarchy-agent-desktop", harness]
+      if (provider.account && provider.account.id) command.push("--account", String(provider.account.id))
+      Util.execArgv(command)
+      return
+    }
+    if (!app.entry) return
+    var entry = app.entry
```

Line 1302:

```diff
-      // ChatGPT also uses the Codex app id. The harness lives in a terminal
-      // with its own id (org.omarchy.codex), which must never claim this.
-      if (!win.parent && appId && (appId === id || appId === startupClass || (id === "chatgpt" && appId === "codex"))) {
+      if (!win.parent && appId && (appId === id || appId === startupClass)) {
         win.activate()
```

Line 1309:

```diff
-    Util.execArgv(["uwsm-app", "--", "gtk-launch", entry.id + ".desktop"])
+    Util.execArgv(["omarchy-launch-app", "--", "gtk-launch", entry.id + ".desktop"])
```

Line 1321:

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
+  deep link (`claude://code/new`, `codex://threads/new`, `antigravity://open`)
+  pre-filled in the composer. The terminal button opens the harness made for
+  that subscription, switching to an account first when it isn't the one in use
+  (pay-as-you-go providers open OpenCode through `omarchy agent --provider` on
+  the model last used there, else most used, else first listed). Claude,
+  ChatGPT, and Antigravity install passwordlessly alongside the CLI on first
+  sign-in (outside China), and on demand if ever missing when clicked, in the
+  same notification as an install from the menu. A first sign-in also pins
+  the subscription's desktop app to the dock when it's installed. The panel closes while any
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

Line 554:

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

Line 40:

```diff
-  readonly property bool backdrop: dockConfig.backdrop === true
+  // Auto unless set to glassy or none, or turned on or off as the
+  // backdrop it used to be.
+  readonly property string background: dockConfig.background || (dockConfig.backdrop === false ? "none" : dockConfig.backdrop === true ? "glassy" : "auto")
+  // Keep Hyprland's blur and titlebar buttons in sync with shell.json.
+  readonly property string hyprlandDockStyle: visibility === "off" ? "off" : (background === "none" ? "clear" : "blurred")
+  onHyprlandDockStyleChanged: Util.execDetached("omarchy-dock sync-glass")
```

Line 275:

```diff
 
-  // A window the dock brings forward lands on top of the others, focused; a
-  // minimized one first comes back to the workspace in front of the user.
+  // A minimized window first comes back to the workspace in front of the user.
```

Line 290:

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

Line 379:

```diff
     syncItemModel()
+    Util.execDetached("omarchy-dock sync-glass")
   }
```

Line 386:

```diff
-    function apps(): void { appGrid.toggle() }
+    function apps(): void { appGrid.opened ? appGrid.close() : root.openApps() }
+    // Opens the grid with a search already typed in.
+    function searchApps(query: string): void { root.openApps(query) }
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
+  // An auto dock is glassy once its workspace has a window, and clear on
+  // the wallpaper of an empty one.
+  readonly property bool glassy: !!dock && (dock.background === "glassy" || (dock.background === "auto" && occupied))
   readonly property bool present: !!dock && dock.visibility !== "off" && (floating || !!workspace)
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

`qml/plugins/menu/Menu.qml`

Line 376:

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

`qml/plugins/panels/bluetooth/Panel.qml`

Line 863:

```diff
-                height: visible ? implicitHeight : 0
                 foreground: root.bar.foreground
```

`qml/plugins/panels/dropbox/Service.qml`

Line 148:

```diff
     // Files opens a file's folder with the file selected.
-    Quickshell.execDetached(["uwsm-app", "--", "folio", String(file.path)])
+    Util.execArgv(["omarchy-launch-app", "--", "folio", String(file.path)])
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

`qml/plugins/panels/power/Panel.qml`

```diff
-            Column {
-              width: (parent.width - parent.spacing) / 2
-              spacing: Style.spacing.labelGap
-              InfoPair {
-                label: root.chargeThresholdActive ? Commons.I18n.t("power.chargeLimit") : (root.discharging ? Commons.I18n.t("power.timeLeft") : Commons.I18n.t("power.timeToFull"))
-                value: root.chargeThresholdActive ? (root.reading(root.batteryInfo.threshold) || "-") : (root.batteryFlowIdle ? "-" : (root.batteryInfo.time || "—"))
-              }
-              InfoPair {
-                label: root.chargeThresholdActive ? Commons.I18n.t("power.batteryState") : (root.discharging ? Commons.I18n.t("power.discharging") : Commons.I18n.t("power.charging"))
-                value: root.chargeThresholdActive ? Commons.I18n.t("power.holding") : (root.batteryFull ? "-" : root.reading(root.batteryInfo.rate))
-              }
-              Item {
-                visible: root.sleepShort !== ""
-                width: parent.width
-                implicitHeight: sleepPair.implicitHeight
-
-                InfoPair {
-                  id: sleepPair
-                  label: Commons.I18n.t("power.lastSleep")
-                  value: root.sleepShort
-                  valueColor: root.sleepLowS0ix ? Commons.Color.warning : root.bar.foreground
-                }
-
-                MouseArea {
-                  id: sleepMouse
-                  anchors.fill: parent
-                  hoverEnabled: true
-                }
-
-                PanelToolTip {
-                  visible: root.sleepTooltip !== "" && sleepMouse.containsMouse
-                  text: root.sleepTooltip
-                  fontFamily: root.bar.fontFamily
-                }
-              }
+          Column {
+            width: (parent.width - parent.spacing) / 2
+            spacing: Style.spacing.labelGap
+            InfoPair { label: Commons.I18n.t("power.batterySize"); value: root.reading(root.batteryInfo.size) }
+            InfoPair {
...
```

```diff
-          Row {
-            visible: root.sleepLowS0ix
-            width: parent.width
-            spacing: Style.space(6)
-
-            Text {
-              id: s0ixWarnIcon
-              text: "󰀦"
-              textFormat: Text.PlainText
-              color: Commons.Color.warning
-              font.family: root.bar.fontFamily
-              font.pixelSize: Style.font.caption
-              anchors.verticalCenter: parent.verticalCenter
+          Column {
+            width: (parent.width - parent.spacing) / 2
+            spacing: Style.spacing.labelGap
+            InfoPair {
+              label: root.chargeThresholdActive ? Commons.I18n.t("power.chargeLimit") : (root.discharging ? Commons.I18n.t("power.timeLeft") : Commons.I18n.t("power.timeToFull"))
+              value: root.chargeThresholdActive ? (root.reading(root.batteryInfo.threshold) || "-") : (root.batteryFlowIdle ? "-" : (root.batteryInfo.time || "—"))
```

```diff
-
-            Text {
-              text: Commons.I18n.t("power.shallowSleep").arg(root.reading(root.batteryInfo.sleep_s0ix))
-              textFormat: Text.PlainText
-              color: Commons.Color.warning
-              font.family: root.bar.fontFamily
-              font.pixelSize: Style.font.caption
-              elide: Text.ElideRight
-              width: parent.width - s0ixWarnIcon.implicitWidth - parent.spacing
-              anchors.verticalCenter: parent.verticalCenter
+            InfoPair {
+              label: root.chargeThresholdActive ? Commons.I18n.t("power.batteryState") : (root.discharging ? Commons.I18n.t("power.discharging") : Commons.I18n.t("power.charging"))
+              value: root.chargeThresholdActive ? Commons.I18n.t("power.holding") : (root.batteryFull ? "-" : root.reading(root.batteryInfo.rate))
```

The other places are in `data/upstream/conflicts.json`.

</details>

### Warnings

- Upstream changed the source of Ryoku adapter bin/omarchy-agent: bin/omarchy-agent (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-add: bin/omarchy-agent-account-add (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-state: bin/omarchy-agent-account-state (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-launcher: bin/omarchy-agent-launcher (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-audio-output-volume: bin/omarchy-audio-output-volume (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-capture-screenrecording: bin/omarchy-capture-screenrecording (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-disk-speedtest: bin/omarchy-disk-speedtest (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-dock: bin/omarchy-dock (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-remove-launcher-entry: bin/omarchy-remove-launcher-entry (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter data/default/omarchy/omarchy-menu.jsonc: default/omarchy/omarchy-menu.jsonc (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/services/AppLibrary.qml: shell/services/AppLibrary.qml (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/services/AuthServiceStore.js: shell/services/AuthServiceStore.js (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/Host.qml: shell/shell.qml (Ryoku adapter (protected in schema 1).)
- Derive on upstream head failed: default/hypr/looknfeel.lua: unrecognised Lua

<details>
<summary>9 overlaps settled by the bot</summary>

**upstream edited lines Ryoku had removed; they stay out**

- qml/nomarchy/Ui/PopupCard.qml:83

**both sides changed different words**

- qml/plugins/agents/Panel.qml:1087
- qml/plugins/agents/Panel.qml:1227
- qml/plugins/agents/Panel.qml:1436
- qml/plugins/bar/Bar.qml:2113
- qml/plugins/dock/Dock.qml:311
- qml/plugins/panels/audio/Panel.qml:1089
- qml/plugins/panels/audio/Panel.qml:1373

**upstream now has the lines Ryoku had added**

- qml/plugins/dock/Dock.qml:302


</details>

<details>
<summary>1 new file</summary>

- qml/plugins/agents/assets/mistral.svg

</details>

### Before accepting

- [ ] Load each part alone and together, then unload everything.
- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.
- [ ] Measure the new version.
- [ ] Owner review; downloads stay paused until then.

The steps are in `docs/upstream-maintenance.md`.

<details>
<summary>Contributor credit: 146 upstream commits</summary>

- [f7d6bb0ca45a](https://github.com/basecamp/omarchy/commit/f7d6bb0ca45aeb47ceeaa536a16bc72fa58613fc) — sanjyay: Keep notification image effects alive during reloads
- [da326ec0b4f9](https://github.com/basecamp/omarchy/commit/da326ec0b4f979cacb72616604f93fc2f5910c7a) — sanjyay: Always resize the notification test image
- [683050018b45](https://github.com/basecamp/omarchy/commit/683050018b45a19b1a2a73cd1267e31ffcfef669) — sanjyay: Isolate notification reload test from desktop rounding
- [84bb7a82051b](https://github.com/basecamp/omarchy/commit/84bb7a82051b8c6849b4a5ede85348c450a8302d) — sanjyay: Give duplicate Kimchi test messages the same timestamp
- [ef1c2cd9efad](https://github.com/basecamp/omarchy/commit/ef1c2cd9efad7248614e6c7a33fb11dc26238cd6) — z8: Stop a screen recording whose output folder is gone
- [b3530f7b3850](https://github.com/basecamp/omarchy/commit/b3530f7b3850477a8adb45460a1ea52be5629809) — Omarchybot: Merge quattro into the notification image fix
- [1ab63cd096a2](https://github.com/basecamp/omarchy/commit/1ab63cd096a2f2274f2bed9e9579370f210664f6) — Yuri Trukhin: Bring each monitor&#x27;s workspaces back on Hyprland 0.57
- [c42f5a83b4e7](https://github.com/basecamp/omarchy/commit/c42f5a83b4e76f5231b5628ecbea7b14a6921463) — Omarchybot: Cover saved-PID recording stops after the output directory disappears
- [319332736e1c](https://github.com/basecamp/omarchy/commit/319332736e1c4c1507fd37f49570ec8ed2c9da41) — Andreas Adi: Lift a video-to-video switch&#x27;s cover once OWE shows the new video
- [18641b6e6ecc](https://github.com/basecamp/omarchy/commit/18641b6e6ecc56f85d9e9f36f4cab0e63ea0c33d) — Anandakrishnan CV: Give a session&#x27;s own outputs a block, and hand it back at the next start
- [ecd4804dcdf6](https://github.com/basecamp/omarchy/commit/ecd4804dcdf68fb5bebda4a167ead43d232f9094) — Omarchybot: Clear temporary workspace marks when a physical monitor is recognised
- [6f8c649b13b4](https://github.com/basecamp/omarchy/commit/6f8c649b13b4bc739d144b611840c1e6e99109da) — Mikhail Turov: Fix OverlayWindow scaleReady binding loop
- [52032c820a84](https://github.com/basecamp/omarchy/commit/52032c820a84c59f9a2aec57d551f21394f26eed) — sanjyay: Merge branch &#x27;quattro&#x27; of https://github.com/omacom/omarchy into HEAD
- [210c9f4a1986](https://github.com/basecamp/omarchy/commit/210c9f4a198648e6a54b546b3cc1f298e22460ae) — Omarchybot: Keep UHD selectable alongside DCI 4K in the Display panel
- [3beebc2d52bb](https://github.com/basecamp/omarchy/commit/3beebc2d52bb54255b43cb7d84d64a4051d78686) — Omarchybot: Make OverlayWindow readiness tests deterministic
- [cc8835fd1e59](https://github.com/basecamp/omarchy/commit/cc8835fd1e592c943648f17c3ff7efc8d166aa47) — Omarchybot: Restore saved monitor settings after leaving Mirror
- [a3dc8c770c44](https://github.com/basecamp/omarchy/commit/a3dc8c770c44ce3260099898cc959c909b9be384) — Omarchybot: Hide titlebar minimize when the dock is off
- [f2c3225b65c8](https://github.com/basecamp/omarchy/commit/f2c3225b65c8371d24c52517f4c65794b9adbecd) — Omarchybot: Read dock state without starting a Hyprland child
- [6660ce4f74e2](https://github.com/basecamp/omarchy/commit/6660ce4f74e2c1047db3e0a0800a8f60b436e721) — Omarchybot: Prepare dock state before Hyprland loads titlebars
- [42dea1a9bee3](https://github.com/basecamp/omarchy/commit/42dea1a9bee3d12e2f6016cffcfae5182b966b4f) — Omarchybot: Keep dock sync from waiting on the login path
- [8b2c40392c79](https://github.com/basecamp/omarchy/commit/8b2c40392c7903b5430d3eae4a14364671f3ad4d) — z8: Merge quattro into #17318
- [835cd50e521a](https://github.com/basecamp/omarchy/commit/835cd50e521aaeece545dc9bb345c9e6148d334d) — drsh4dow: Fix 15-minute CPU spike from repeated opencode scans
- [806b54852ad9](https://github.com/basecamp/omarchy/commit/806b54852ad96fcfeb64f409ec801faac058f899) — drsh4dow: Rebuild opencode cache on file replacement and omit unreadable payloads
- [fb436ae5d034](https://github.com/basecamp/omarchy/commit/fb436ae5d034617357855a52118ef171d80e2302) — drsh4dow: Reread opencode.db whole on forced scans
- [984702958b36](https://github.com/basecamp/omarchy/commit/984702958b36e38e55c8435f6cf6cc73962c20b1) — Omarchybot: Keep OpenCode scans on one refresh after five minutes
- [5444d73ae97d](https://github.com/basecamp/omarchy/commit/5444d73ae97d888ed2c35dd98b3786886b386c15) — Omarchybot: Keep scan_opencode&#x27;s two-argument interface
- [508130fcf724](https://github.com/basecamp/omarchy/commit/508130fcf724b98a52600d952b87dfdfa73412d0) — drsh4dow: Copy opencode message tables without time_updated whole on sync
- [9fd2ee791280](https://github.com/basecamp/omarchy/commit/9fd2ee7912805b6c4e73a554c00d9f0d253720eb) — Omarchybot: Keep valid OpenCode tokens when a cached number overflows
- [625ca6122218](https://github.com/basecamp/omarchy/commit/625ca61222187195eafdede6e687e390b226177f) — Omarchybot: Merge quattro into the video handoff fix
- [6960d8e8781d](https://github.com/basecamp/omarchy/commit/6960d8e8781dcabbfd62f373ec0fe253917997ba) — Omarchybot: Wait for the wallpaper handoff in its regression test
- [9458c020e660](https://github.com/basecamp/omarchy/commit/9458c020e66017d47fa35eb14210412c30c5044f) — Taksh: Skip window refocus when lid close leaves no active monitor
- [8ba88f23c205](https://github.com/basecamp/omarchy/commit/8ba88f23c2055e4631ddac6426bf867e5cd6f3d3) — Marcello Costagliola: Don&#x27;t run a full wake for every key on the lock
- [f5c7d395a7a3](https://github.com/basecamp/omarchy/commit/f5c7d395a7a3415923a2e9308df005ab1372682f) — Yuri Trukhin: Merge remote-tracking branch &#x27;origin/quattro&#x27; into pr-17549-20261222
- [8259386872aa](https://github.com/basecamp/omarchy/commit/8259386872aa0a409c34b0451722f4f6fd40e86a) — Taksh: Track pending monitor removals per connector in monitor-workspaces
- [65f94e7c0fd0](https://github.com/basecamp/omarchy/commit/65f94e7c0fd0d8dc1a2b0c894603d08fa9452984) — Taksh: Ignore stale deferred monitor removal timers
- [65db70a0d1c4](https://github.com/basecamp/omarchy/commit/65db70a0d1c44237ac91ea7e219391919d7d73ed) — Taksh: Cancel pending monitor removal when a display arrives on the same connector
- [d50bbb216bcc](https://github.com/basecamp/omarchy/commit/d50bbb216bccf86127705eb4ee228c09d0fbed3d) — Taksh: Test replacing an external display on the same connector
- [965d1ba5678a](https://github.com/basecamp/omarchy/commit/965d1ba5678af64ebc4ca473587d45c180eec70b) — Taksh: Test replacing an external display on a different connector
- [24d3a801c453](https://github.com/basecamp/omarchy/commit/24d3a801c453738fd7dee0514e170a0e32f01e4c) — Vincent Koc: fix(monitors): keep mirroring when Hyprland cannot report outputs
- [36dd24b9b623](https://github.com/basecamp/omarchy/commit/36dd24b9b6235c33b74edaad78e5705467553bd2) — Omarchybot: Prove stale workspace removal callbacks do not reconcile
- [70eab5ef5c57](https://github.com/basecamp/omarchy/commit/70eab5ef5c578af96bf9db4c6b0a0777584914a9) — Chris AtLee: Lock the session even when no screen is connected
- [a4c78be62b7c](https://github.com/basecamp/omarchy/commit/a4c78be62b7c7b1bde84ac54359a66ccf4c8d5a1) — Omarchybot: Keep the laptop window in view when closing a mirrored panel
- [7603b11dea52](https://github.com/basecamp/omarchy/commit/7603b11dea52c10f495652700c309bcceed1c965) — Omarchybot: Drop the lock timer that polled for a screen
- [3151a414903e](https://github.com/basecamp/omarchy/commit/3151a414903eb3ed5e98520965c42a7055e8615a) — Rico Christensen: Keep a screen on its own workspaces with the laptop lid closed
- [25f1cbf0e926](https://github.com/basecamp/omarchy/commit/25f1cbf0e926f33f414e5b88e2117f667af2d97a) — Omarchybot: Keep a workspace moved to a full monitor on that monitor
- [3676af9b0fd4](https://github.com/basecamp/omarchy/commit/3676af9b0fd40ff4f49155e4afad52a74c2a4892) — Omarchybot: Retry a pending lock after another plugin releases the session
- [6c79b0d6a34a](https://github.com/basecamp/omarchy/commit/6c79b0d6a34a46dee0086cc932113b0d95cb6cd9) — Andrés Villagrán: Collapse idle notification overlay to 1x1 to avoid empty Glassy blur
- [1f626a8a193c](https://github.com/basecamp/omarchy/commit/1f626a8a193cd27cc57ca8b5d04e85ed0895565d) — z8: Merge remote-tracking branch &#x27;origin/quattro&#x27; into HEAD
- [e7ed59e2103f](https://github.com/basecamp/omarchy/commit/e7ed59e2103f91625cb939b661734ec216bc6207) — tntmarket: Prefer the notification sender&#x27;s PID when matching urgent windows
- [49161bd3bf3c](https://github.com/basecamp/omarchy/commit/49161bd3bf3c1a411e23f542cb350afac2a2460b) — tntmarket: Match urgent windows by the notification&#x27;s desktop entry
- [207778c9dd0c](https://github.com/basecamp/omarchy/commit/207778c9dd0ca0e0d01eea6bb8970ff525d656a0) — David Heinemeier Hansson: Rename the agents panel&#x27;s &quot;Make something cool&quot; header to &quot;Vibe Studios&quot; (#24651)
- [fc75a661afe7](https://github.com/basecamp/omarchy/commit/fc75a661afe79ca3815c5cfbd7589654d0b2951b) — Omarchybot: Update translations (#24672)
- [12ac45b9efe7](https://github.com/basecamp/omarchy/commit/12ac45b9efe715bf5ee4486480670fce8daeac31) — David Heinemeier Hansson: Open a requested account&#x27;s desktop app without switching to it (#24671)
- [6e71181d714d](https://github.com/basecamp/omarchy/commit/6e71181d714da977bca2c6437dc3baed378293ab) — Omarchybot: Update translations (#24678)
- [953f67e3129e](https://github.com/basecamp/omarchy/commit/953f67e3129ed3a94fcd8f484b2da1fc3b4a426e) — Spencer Bull: Ignore GPU cap rounding in omarchy system stats memory (#24673)
- [e6581bf487c4](https://github.com/basecamp/omarchy/commit/e6581bf487c43a63af6790688e4c56970cb7d267) — Spencer Bull: Count free carved-out VRAM in omarchy system stats memory (#24674)
- [4c7ded43ab81](https://github.com/basecamp/omarchy/commit/4c7ded43ab819e25f49ff75378b959c848994971) — Omarchybot: Update translations (#24679)
- [bab54499665b](https://github.com/basecamp/omarchy/commit/bab54499665b4fdc1c899ff8f858f0aab0c30852) — David Heinemeier Hansson: Add AirPods listening modes and battery to the audio panel (#24676)
- [c7eaf921d669](https://github.com/basecamp/omarchy/commit/c7eaf921d669a45e4ccf5a43fe403bbe60932290) — David Heinemeier Hansson: Uninstall from the menu without a terminal (#24654)
- [038a6bcb95c0](https://github.com/basecamp/omarchy/commit/038a6bcb95c012aca09d65a6322e665b6f7858f5) — Omarchybot: Update translations (#24690)
- [d034ad8d5f96](https://github.com/basecamp/omarchy/commit/d034ad8d5f96200f46c6263074ca4d26bb069a47) — David Heinemeier Hansson: Move the Google web apps to Install &gt; Service &gt; Google, and add Gmail, Meet and more (#24648)
- [49f6fd508873](https://github.com/basecamp/omarchy/commit/49f6fd508873c73a3defe0fd64d30a67e3be0980) — Omarchybot: Update translations (#24692)
- [11b5baaa0e7d](https://github.com/basecamp/omarchy/commit/11b5baaa0e7d58523ccead591bb1bbb604e161eb) — Omarchybot: Update translations (#24695)
- [ec6f603f45ae](https://github.com/basecamp/omarchy/commit/ec6f603f45ae8ca474ea60793d7e6739ccb05ea2) — David Heinemeier Hansson: Show Mistral&#x27;s mark for Mistral local models (#24691)
- [28a6604f0537](https://github.com/basecamp/omarchy/commit/28a6604f0537141304416775c67f97e2240bd0c8) — David Heinemeier Hansson: Move desktop app launching into omarchy agent desktop (#24694)
- [38b1e229e992](https://github.com/basecamp/omarchy/commit/38b1e229e9926b2893698c2cb09beeeae35923ec) — Omarchybot: Update translations (#24706)
- [1e117a474c49](https://github.com/basecamp/omarchy/commit/1e117a474c49d1ecce94403198de820eba7e982a) — David Heinemeier Hansson: Pin a new AI subscription&#x27;s desktop app to the dock, without a terminal launcher beside it (#24659)
- [912667d9c5d8](https://github.com/basecamp/omarchy/commit/912667d9c5d864047731e66bf7bf22513bc11e1e) — Omarchybot: Update translations (#24709)
- [e0aac9e9d34b](https://github.com/basecamp/omarchy/commit/e0aac9e9d34bf3fc6a9fac95932cd5c387094051) — David Heinemeier Hansson: Shorten the message when no local model fits
- [e5708d8b7fb6](https://github.com/basecamp/omarchy/commit/e5708d8b7fb652d7efea29c77281455449a99b9e) — Omarchybot: Update translations (#24710)
- [cbaa0693a664](https://github.com/basecamp/omarchy/commit/cbaa0693a664644b7c0ed985f01b76da4a114d6a) — David Heinemeier Hansson: Bring the manual&#x27;s local model picks up to date
- [03ffe599db5d](https://github.com/basecamp/omarchy/commit/03ffe599db5d2b83f27c283f97240e0a79ea64e1) — David Heinemeier Hansson: Say how much memory a local model is short in the agents panel
- [f0f2c5af1f80](https://github.com/basecamp/omarchy/commit/f0f2c5af1f80d106491323cfc145a22da37d419b) — David Heinemeier Hansson: Say when Omavoice downloads its local brain
- [396babc74e4f](https://github.com/basecamp/omarchy/commit/396babc74e4fffca33e8bfe9a284a00e1cd6155e) — David Heinemeier Hansson: Merge pull request #24712 from omacom/local-ai-memory-reason
- [5d2ad207b04e](https://github.com/basecamp/omarchy/commit/5d2ad207b04e4071849110f91e034ad17ad80be4) — David Heinemeier Hansson: Merge pull request #24713 from omacom/voice-brain-download
- [e2ae52b9b751](https://github.com/basecamp/omarchy/commit/e2ae52b9b75166714d9751de92f4b7a9de2de3ad) — David Heinemeier Hansson: Merge pull request #24714 from omacom/local-ai-manual
- [d75fca2a27d1](https://github.com/basecamp/omarchy/commit/d75fca2a27d12b5bd9e68b25f54a908ea7a7a9d5) — Emir Beganović: Merge pull request #22643 from avillagran/fix/notifications-idle-blur-size
- [f6524dcc8cbb](https://github.com/basecamp/omarchy/commit/f6524dcc8cbb509556d204d7f162df0d03959c0f) — Omarchybot: Update translations (#24725)
- [61fbe38093f3](https://github.com/basecamp/omarchy/commit/61fbe38093f396fe7e689f690cd80a93d92fe162) — David Heinemeier Hansson: Cover Claude&#x27;s notifications, which send no PID and a name unlike its class
- [b3c771c0d542](https://github.com/basecamp/omarchy/commit/b3c771c0d5425897c7880ce7329b6474cf7e3ea5) — David Heinemeier Hansson: Merge pull request #24618 from tntmarket/fix/notification-urgent-desktop-entry
- [e28472524fed](https://github.com/basecamp/omarchy/commit/e28472524fedd3f957e4e42671c7e3d239246c69) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/notification-image-scale
- [12bb2f7773fc](https://github.com/basecamp/omarchy/commit/12bb2f7773fc06976ecd3c6a7c9de01a839cbd8d) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/issue-22044
- [f4a50af510f3](https://github.com/basecamp/omarchy/commit/f4a50af510f3602aa84f5bf89608a649e06092e2) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/stop-recording-without-output-dir
- [82b281507eed](https://github.com/basecamp/omarchy/commit/82b281507eed38ca904d2a939ac074445ae3b4c8) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/overlay-scale-ready-loop
- [84a9446c2731](https://github.com/basecamp/omarchy/commit/84a9446c2731a416ed981780a4adf679caff6657) — Emir Beganović: Merge branch &#x27;quattro&#x27; into perf/lock-wake-per-key
- [d66e67d1406e](https://github.com/basecamp/omarchy/commit/d66e67d1406e6c00129089f5a5c0862925a494df) — Emir Beganović: Merge branch &#x27;quattro&#x27; into lock-without-outputs
- [bc83d7382dc6](https://github.com/basecamp/omarchy/commit/bc83d7382dc6f958fbb72160fd65948ebfa5f0bc) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix-monitor-set-workspace-057
- [9a0213c8800f](https://github.com/basecamp/omarchy/commit/9a0213c8800feb3450768bf1bed535616235bfba) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/18269-workspace-monitor-swap
- [9ec29dc741cc](https://github.com/basecamp/omarchy/commit/9ec29dc741cc1030fa8c6a2077c984e4311a80b8) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/opencode-usage-sqlite-index
- [cee67cde0c7d](https://github.com/basecamp/omarchy/commit/cee67cde0c7d8832672a7929373d9bf874b8d01a) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix-video-to-video-cover
- [3d252e81d1ce](https://github.com/basecamp/omarchy/commit/3d252e81d1ce35b97e37c2fb28b72fe5cd3b2e05) — Omarchybot: Keep saved glass settings from turning blur back on in Tiny
- [eb98635e82c4](https://github.com/basecamp/omarchy/commit/eb98635e82c4719f65221bc80ef5a4e5ee6fb705) — Omarchybot: Keep overlay geometry checks in the non-compositor suite
- [8cacf4fdd89a](https://github.com/basecamp/omarchy/commit/8cacf4fdd89a82174f027469f7619b25a7ab85b7) — Omarchybot: Keep valid OpenCode counts beside non-finite token values
- [303f822d0640](https://github.com/basecamp/omarchy/commit/303f822d064049f56ad3a853e720796f8d825156) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/issue-21816
- [6f71beb565ff](https://github.com/basecamp/omarchy/commit/6f71beb565ff97b930e6a932afc9ca5e5bbb9dda) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/issue-21919-monitor-settings
- [4ca5da7f4b0c](https://github.com/basecamp/omarchy/commit/4ca5da7f4b0cb677fffc830ae0e60c5076e1efb5) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/23751-skip-focus-without-monitor
- [4350f86a8217](https://github.com/basecamp/omarchy/commit/4350f86a821769d8a4d84613433942623b059bb4) — Emir Beganović: Merge branch &#x27;quattro&#x27; into settle-off-closed-lid
- [f2ae16271981](https://github.com/basecamp/omarchy/commit/f2ae162719816f62c278111e1fed584046e8537b) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/mirror-recovery-unknown
- [90cc78940e90](https://github.com/basecamp/omarchy/commit/90cc78940e90b9185255691d1cd72337de15f1f3) — Emir Beganović: Merge branch &#x27;quattro&#x27; into fix/headless-output-workspace-blocks
- [8a645ebfca8c](https://github.com/basecamp/omarchy/commit/8a645ebfca8c4406a650e5ebfea1829e7d410174) — Omarchybot: Document the video handoff and exercise it in the background intro tests
- ... and 46 more. The full list is in `data/upstream/report.json`.

</details>

Local port contributors: carlos.
Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.
