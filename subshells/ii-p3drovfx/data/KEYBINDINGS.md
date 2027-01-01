# Keybindings

Ryoku owns the global defaults. This package never installs an upstream compositor keymap.
Ported commands are available actions; custom chords must be added through Ryoku Settings > Windows > Keyboard shortcuts.
Unported definitions below are audit findings, not working shortcut claims.

| Chord | Command | Disposition | Reason |
| --- | --- | --- | --- |
| SUPER+W | ryogami wallpaper ui | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+V | ryoku-shell clipboard | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+ESCAPE | ryoku-shell quicksettings | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+COMMA | ryoku-shell hub open | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+PERIOD | ryoku-shell subshell-settings | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| dynamic / unnamed | not ported | excluded | pickColor IPC. Every method requires caller-supplied arguments. |
| dynamic / unnamed | not ported | excluded | launchVideoEditor IPC. Every method requires caller-supplied arguments. |
| dynamic / unnamed | qs -c shell ipc call videoEditorRender toggle | ported | The loaded component exposes videoEditorRender.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call videoEditor toggle | ported | The loaded component exposes videoEditor.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:videoEditorToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call recordingToolbar toggle | ported | The loaded component exposes recordingToolbar.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:recordingToolbarToggle | ported | Registered as Quickshell global shortcut while an ii part is loaded. No part loads upstream&#x27;s recording toolbar, so it opens Ryoku&#x27;s capture card (Super+S, &#x27;ryoku-shell screenshot&#x27;) instead. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | settings IPC. Super+Comma opens Ryoku Settings. Super+Period opens the selected shell settings page. |
| dynamic / unnamed | qs -c shell ipc call welcome open | ported | The loaded component exposes welcome.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | cheatsheet IPC. Ryoku routes its shortcuts panel to the selected component with Super+K. |
| dynamic / unnamed | qs -c shell ipc call ii-p3drovfx-osd toggle | ported | The loaded component exposes ii-p3drovfx-osd.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:settingsToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | ii-p3drovfx-phone IPC. Phone mirroring and keyboard commands require a connected and selected phone. |
| dynamic / unnamed | not ported | excluded | searchPanel IPC. Every method requires caller-supplied arguments. |
| dynamic / unnamed | qs -c shell ipc call sidebarRight toggle | ported | The loaded component exposes sidebarRight.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:appDrawerToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:recentsToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call appDrawer toggle | ported | The loaded component exposes appDrawer.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | tabletApp IPC. Opening the tablet view depends on the target app selected in the drawer. |
| dynamic / unnamed | qs -c shell ipc call recents toggle | ported | The loaded component exposes recents.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft toggle | ported | The loaded component exposes sidebarLeft.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:sidebarRightToggle | ported | Super+Escape reaches ii&#x27;s dashboard through Ryoku&#x27;s quick-settings route when the ii sidebar is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:sidebarRightOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:sidebarRightClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:sidebarLeftToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:sidebarLeftOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:sidebarLeftClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:workspaceNumber | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call editMode toggle | ported | IPC target &#x27;editMode&#x27; (toggle, open, close), live while an ii part is loaded; the full desktop mounts Edit Mode&#x27;s chrome while the mode is on. Ryoku installs no bind for it; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:editModeToggle | ported | Upstream binds Super+Shift+E to it. Registered as Quickshell global shortcut while an ii part is loaded; the full desktop mounts Edit Mode&#x27;s chrome while the mode is on. Ryoku installs no compositor bind (Super+Shift+E is unused by Ryoku; Super+Shift+D stays Ryoku&#x27;s Stage Editor); add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call mediaMode toggle | ported | The loaded component exposes mediaMode.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+BIND = SUPER SHIFT, T, EXEC, KITTY\NBINDL = , PRINT, EXEC, GRIM\NSUPER+Q: KILLACTIVE\NCTRL+DELETE → EXIT\NHL.BIND(\ | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | lock IPC. Ryoku owns the lock screen and its authentication lifecycle. |
| dynamic / unnamed | hyprctl dispatch global quickshell:lock | ported | Super+L stays Ryoku&#x27;s lock; ii&#x27;s lock screen draws inside it when selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:lockFingerStop | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:lockFocus | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call ii-p3drovfx-desktopIcons toggleHidden | ported | The loaded component exposes ii-p3drovfx-desktopIcons.toggleHidden() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:barToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:barToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:barOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:barClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| / | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+N | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+R | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+V | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+L | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+U | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+O | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+C | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+1 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+2 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+3 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+4 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+5 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+6 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+7 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+8 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+9 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+ALT+1 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+ALT+2 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+ALT+3 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+ALT+4 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+ALT+5 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+ALT+6 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+ALT+7 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+ALT+8 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+ALT+9 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| / | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+N | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | hyprctl dispatch global quickshell:colorPickerLaunch | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call colorPickerLaunch trigger | ported | The loaded component exposes colorPickerLaunch.trigger() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:displayModesToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call displayModes toggle | ported | The loaded component exposes displayModes.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call dynamicIsland toggleDashboard | ported | The loaded component exposes dynamicIsland.toggleDashboard() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:easyEffectsToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:easyEffectsNextPreset | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:easyEffectsPreviousPreset | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:easyEffectsBypassToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | easyeffects IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | qs -c shell ipc call mediaControls toggle | ported | The loaded component exposes mediaControls.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:mediaControlsToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:mediaControlsOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:mediaControlsClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:modesToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:modesOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:modesClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call oledSaver toggle | ported | The loaded component exposes oledSaver.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:oledSaverToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:osdCapsLock | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:osdNumLock | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call osdVolume toggle | ported | The loaded component exposes osdVolume.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:osdVolumeTrigger | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:osdVolumeHide | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call osdVolume toggle | ported | The loaded component exposes osdVolume.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:osdVolumeTrigger | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:osdVolumeHide | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call overlay toggle | ported | The loaded component exposes overlay.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:overlayToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call perfMonitor toggle | ported | The loaded component exposes perfMonitor.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:perfMonitorToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call search toggle | ported | The loaded component exposes search.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:searchToggle | ported | Super+Space reaches ii&#x27;s search through Ryoku&#x27;s launcher route when the ii search component is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:overviewWorkspacesClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:overviewWorkspacesToggle | ported | Super+Tab reaches ii&#x27;s Overview through Ryoku&#x27;s overview route when the ii overview component is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:searchOnlyToggle | ported | Super+Space reaches ii&#x27;s search through Ryoku&#x27;s launcher route when the ii search component is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:searchToggleRelease | ported | Super+Space reaches ii&#x27;s search through Ryoku&#x27;s launcher route when the ii search component is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:searchToggleReleaseInterrupt | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:overviewClipboardToggle | ported | Super+V reaches ii&#x27;s clipboard through Ryoku&#x27;s clipboard route when the ii clipboard component is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:overviewEmojiToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:overviewMaterialSymbolsToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:overviewTranslatorToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:overviewCommandsOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:overviewAiToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+I | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+E | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+V | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+L | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+1 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+2 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+3 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+4 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+5 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+6 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+7 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+8 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+9 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+0 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+1 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+2 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+3 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+4 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+5 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call session toggle | ported | The loaded component exposes session.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:sessionToggle | ported | &#x27;ryoku-shell power&#x27; reaches ii&#x27;s session screen when the ii power menu component is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:sessionOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:sessionClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+D | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+O | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+P | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+D | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+O | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+P | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | hyprctl dispatch global quickshell:sidebarLeftToggleDetach | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:usageToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:usageOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:usageClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call usage toggle | ported | The loaded component exposes usage.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | The loaded component exposes bar.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:barToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:barOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:barClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | wallpaperSelector IPC. Super+W opens the selected wallpaper provider through Ryoku. |
| dynamic / unnamed | hyprctl dispatch global quickshell:wallpaperSelectorToggle | ported | Super+W reaches ii&#x27;s wallpaper selector through Ryogami&#x27;s hand-off when the ii wallpaper picker is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:wallpaperSelectorRandom | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| ${NAME} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | hyprctl dispatch global quickshell:searchToggleRelease | ported | Super+Space reaches ii&#x27;s search through Ryoku&#x27;s launcher route when the ii search component is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:searchToggleReleaseInterrupt | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:overviewWorkspacesToggle | ported | Super+Tab reaches ii&#x27;s Overview through Ryoku&#x27;s overview route when the ii overview component is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:cheatsheetToggle | ported | Super+K reaches ii&#x27;s cheatsheet through Ryoku&#x27;s cheatsheet route when the ii cheatsheet component is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:usageToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:modesToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:notesToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | tabletSetup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | The loaded component exposes bar.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:barToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:barOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:barClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | ai IPC. These calls need a prompt or inspect the assistant state. |
| dynamic / unnamed | not ported | excluded | alarmService IPC. Alarm management acts on a particular alarm or wake event. |
| dynamic / unnamed | not ported | excluded | barPopup IPC. Popup selection requires a widget name. Named popup endpoints are inventoried separately. |
| dynamic / unnamed | not ported | excluded | barPopups IPC. Popup selection requires a widget name. Named popup endpoints are inventoried separately. |
| dynamic / unnamed | not ported | excluded | clockPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barClockPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | weatherPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barWeatherPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | batteryPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barBatteryPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | bluetoothPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barBluetoothPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | resourcesPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barResourcesPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | keyboardLayoutPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barKeyboardPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | activeWindowPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barActiveWindowPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | sportsPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barSportsPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | portWatcherPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barPortWatcherPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | passwordManager IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | privacyPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barPrivacyPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | aiPlanUsagePopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barAiPlanUsagePopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | mediaPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barMediaPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | trayPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barTrayPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | recordPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barRecordPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | dictationPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barDictationPopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | modePopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barModePopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | screenSharePopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barScreenSharePopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | shellUpdatePopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | barShellUpdatePopup IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | bedtime IPC. The schedule is edited in the clock. No global key changes an active bedtime routine. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call brightness increment | ported | The loaded component exposes brightness.increment() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:brightnessIncrease | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:brightnessDecrease | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | calendar IPC. The calendar handles app arguments or account synchronization in context. |
| dynamic / unnamed | not ported | excluded | cliphistService IPC. Clipboard synchronization follows clipboard changes. Super+V opens the selected provider. |
| dynamic / unnamed | hyprctl dispatch global quickshell:reopenClosedWindow | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call closedWindows reopen | ported | The loaded component exposes closedWindows.reopen() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:dictationToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:dictationStop | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | gmail IPC. OAuth callbacks require the result of an active sign-in flow. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | googleDriveBackup IPC. A backup affects remote data. Leave start and cancel with the backup UI. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | iconPack IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | iiLink IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | phoneShare IPC. It reports the route or sends files the caller names; no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | ii-p3drovfx-kdeconnect IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call keyboardBacklight cycle | ported | The loaded component exposes keyboardBacklight.cycle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | keypress IPC. Keystroke display is opt-in and changes what appears on a shared screen. |
| dynamic / unnamed | not ported | excluded | launcherSearch IPC. Every method requires caller-supplied arguments. |
| dynamic / unnamed | not ported | excluded | localMediaSelection IPC. Every method requires caller-supplied arguments. |
| dynamic / unnamed | not ported | excluded | localsend IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | modes IPC. Routine selection and activation depend on the user’s saved mode identifiers. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call mpris playPause | ported | The loaded component exposes mpris.playPause() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | penMode IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | ii-p3drovfx-phoneAlarm IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | ii-p3drovfx-phoneCall IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | phoneCamera IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | phoneContacts IPC. Contact queries require a paired phone and a user-selected search. |
| dynamic / unnamed | not ported | excluded | phoneGallery IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | phoneMic IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | phoneScreen IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | presetStore IPC. The preset list and rollback state are managed in Settings. |
| dynamic / unnamed | not ported | excluded | reminders IPC. Reminder actions require the selected reminder or a new reminder payload. |
| dynamic / unnamed | not ported | excluded | remindersSync IPC. Account synchronization is controlled from the reminders UI. |
| dynamic / unnamed | not ported | excluded | screenTime IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | shellUpdates IPC. Ryoku handles the update schedule and user confirmation. |
| dynamic / unnamed | qs -c shell ipc call songRec toggle | ported | The loaded component exposes songRec.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | sportsGoal IPC. Every method requires caller-supplied arguments. |
| ${COMBO} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | tabletButtons IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | teleprompter IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | hyprctl dispatch global quickshell:tilingDragMove | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:tilingDragResize | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Global shortcut with a computed name (registered per entry by upstream code); Ryoku installs no compositor bind for it. |
| dynamic / unnamed | hyprctl dispatch global quickshell:tilingLayoutCycle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:tilingLayoutCyclePrev | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | timerService IPC. Every method requires caller-supplied arguments. |
| dynamic / unnamed | not ported | excluded | touchGestures IPC. Gesture dispatch needs a configured origin and action. |
| dynamic / unnamed | not ported | excluded | Global shortcut with a computed name (registered per entry by upstream code); Ryoku installs no compositor bind for it. |
| dynamic / unnamed | not ported | excluded | upscayl IPC. A file selection is required for upscaling. |
| dynamic / unnamed | not ported | excluded | ii-p3drovfx-wallpapers IPC. Every method requires caller-supplied arguments. |
| dynamic / unnamed | not ported | excluded | Global shortcut with a computed name (registered per entry by upstream code); Ryoku installs no compositor bind for it. |
| ALT+${KEY} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ${ROOT.BINDTAG} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| KP_ENTER | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| DELETE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| BACKSPACE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| HOME | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| END | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| MOUSE_DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| MOUSE_UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+SHIFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+CODE: | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+SHIFT+CODE: | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CATCHALL | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CODE: | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SHIFT+CODE: | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CATCHALL | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ${ROOT.BINDTAG} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| MOUSE_DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| MOUSE_UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+${KEY} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+${K} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+SHIFT+${K} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+${K} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+SHIFT+${K} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| &gt; NUMBER(BIND.KEYCODE ?? 0) === 49 \|\| [&quot;GRAVE&quot;+&quot;TWOSUPERIOR&quot; | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | Global shortcut with a computed name (registered per entry by upstream code); Ryoku installs no compositor bind for it. |
| dynamic / unnamed | not ported | excluded | calendar IPC. The calendar handles app arguments or account synchronization in context. |
| dynamic / unnamed | not ported | excluded | clock IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | email IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | filemanager IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| CTRL+T | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+T | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+W | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+BACKTAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+PGDOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+PGUP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+1 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+2 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+3 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+4 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+5 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+6 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+7 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+8 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+9 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+L | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+HOME | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+H | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+B | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+I | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+COMMA | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| F3 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| F5 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| F6 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| F4 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+C | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+1 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+2 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+= | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+- | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+0 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+Z | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+R | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+D | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+S | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| DELETE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | files IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | gallery IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| / | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | gmail IPC. OAuth callbacks require the result of an active sign-in flow. |
| dynamic / unnamed | qs -c shell ipc call panelFamily pick | ported | The loaded component exposes panelFamily.pick() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | idleDim IPC. Screen dimming follows the idle lifecycle. Binding its callbacks could leave the display dimmed. |
| dynamic / unnamed | qs -c shell ipc call osk toggle | ported | The loaded component exposes osk.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call osk toggle | ported | The loaded component exposes osk.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call osk open | ported | The loaded component exposes osk.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call osk close | ported | The loaded component exposes osk.close() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call mediaMode toggle | ported | The loaded component exposes mediaMode.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+N | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+I | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+E | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+D | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call clock toggle | ported | The loaded component exposes clock.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call clock open | ported | The loaded component exposes clock.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call clock close | ported | The loaded component exposes clock.close() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call clock toggle | ported | The loaded component exposes clock.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call health toggle | ported | The loaded component exposes health.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call health open | ported | The loaded component exposes health.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call health toggle | ported | The loaded component exposes health.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call liveDraw toggle | ported | The loaded component exposes liveDraw.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call liveDraw spotlight | ported | The loaded component exposes liveDraw.spotlight() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call liveDraw zoom | ported | The loaded component exposes liveDraw.zoom() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call liveDraw toggle | ported | The loaded component exposes liveDraw.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| SUPER+SHIFT+R | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call notes toggle | ported | The loaded component exposes notes.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call notes open | ported | The loaded component exposes notes.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call notes close | ported | The loaded component exposes notes.close() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call notes toggle | ported | The loaded component exposes notes.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+N | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+Z | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call region screenshot | ported | The loaded component exposes region.screenshot() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region screenshot | ported | The loaded component exposes region.screenshot() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region search | ported | The loaded component exposes region.search() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region ocr | ported | The loaded component exposes region.ocr() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region record | ported | The loaded component exposes region.record() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region recordWithSound | ported | The loaded component exposes region.recordWithSound() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call screenTranslator translate | ported | The loaded component exposes screenTranslator.translate() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call screenTranslator translate | ported | The loaded component exposes screenTranslator.translate() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+D | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+O | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+P | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+D | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+O | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+P | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | searchSuggestionsProbe IPC. The probe inspects search suggestions for development and testing. |
| dynamic / unnamed | qs -c shell ipc call vitals toggle | ported | The loaded component exposes vitals.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call vitals open | ported | The loaded component exposes vitals.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call vitals toggle | ported | The loaded component exposes vitals.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call hubMode toggle | ported | The loaded component exposes hubMode.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call liveDraw toggle | ported | The loaded component exposes liveDraw.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft toggle | ported | The loaded component exposes sidebarLeft.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft toggle | ported | The loaded component exposes sidebarLeft.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call mediaControls toggle | ported | The loaded component exposes mediaControls.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call mediaControls toggle | ported | The loaded component exposes mediaControls.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call sidebarRight toggle | ported | The loaded component exposes sidebarRight.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call sidebarRight toggle | ported | The loaded component exposes sidebarRight.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call ii-p3drovfx-wosd trigger | ported | The loaded component exposes ii-p3drovfx-wosd.trigger() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call ii-p3drovfx-wosd trigger | ported | The loaded component exposes ii-p3drovfx-wosd.trigger() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region screenshot | ported | The loaded component exposes region.screenshot() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region screenshot | ported | The loaded component exposes region.screenshot() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region search | ported | The loaded component exposes region.search() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region ocr | ported | The loaded component exposes region.ocr() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region record | ported | The loaded component exposes region.record() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call region recordWithSound | ported | The loaded component exposes region.recordWithSound() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call session toggle | ported | The loaded component exposes session.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call session toggle | ported | The loaded component exposes session.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call session open | ported | The loaded component exposes session.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call session close | ported | The loaded component exposes session.close() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call search toggle | ported | The loaded component exposes search.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call search toggle | ported | The loaded component exposes search.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | searchToggleRelease relies on key-release state. A single command cannot reproduce a press and release sequence. |
| dynamic / unnamed | not ported | excluded | searchToggleReleaseInterrupt relies on key-release state. A single command cannot reproduce a press and release sequence. |
| dynamic / unnamed | not ported | excluded | overviewClipboardToggle selects a query prefix inside the Waffle start menu. Its search IPC only exposes the menu lifecycle. Ryoku owns the clipboard key. |
| dynamic / unnamed | not ported | excluded | overviewEmojiToggle selects a query prefix inside the Waffle start menu. Its search IPC only exposes the menu lifecycle. Ryoku owns the clipboard key. |
| dynamic / unnamed | qs -c shell ipc call search toggle | ported | The loaded component exposes search.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call search workspacesToggle | ported | The loaded component exposes search.workspacesToggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call email open | ported | The loaded component exposes email.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:emailOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:calendarOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call clock toggle | ported | The loaded component exposes clock.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:clockOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:clockToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call gallery open | ported | The loaded component exposes gallery.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call filemanager open | ported | The loaded component exposes filemanager.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:clockClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:galleryOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:fileManagerOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call cameraApp open | ported | The loaded component exposes cameraApp.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:cameraOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call monitorApp open | ported | The loaded component exposes monitorApp.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:monitorAppOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:monitorAppToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call music open | ported | The loaded component exposes music.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:musicOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call programsApp open | ported | The loaded component exposes programsApp.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:programsAppOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:programsAppToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call video open | ported | The loaded component exposes video.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:videoOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call texteditor open | ported | The loaded component exposes texteditor.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:textEditorOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | soundPreview IPC. The item&#x27;s own apps call it with a payload; no keyboard action. |
| dynamic / unnamed | qs -c shell ipc call email open | ported | The loaded component exposes email.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:emailOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:calendarOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call clock open | ported | The loaded component exposes clock.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:clockOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:clockToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:clockClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call gallery open | ported | The loaded component exposes gallery.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:galleryOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call filemanager open | ported | The loaded component exposes filemanager.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:fileManagerOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ${HKBESCAPELUASTRING(COMBO)} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ${HKBESCAPELUASTRING(COMBO)} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ${HKBESCAPELUASTRING(COMBO)} | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| NO VALID KEYBINDS FOUND. USE LUA HL.BIND(...), HYPRLAND.CONF (BIND = ...), OR SUPER+KEY: DISPATCHER [ARG]. | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | hyprctl dispatch global quickshell:cheatsheetToggle | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:cheatsheetOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:cheatsheetClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | appSearch IPC: search diagnostics that need arguments or only report. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call hotspot stop | ported | The loaded component exposes hotspot.stop() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call iiLinkUsb rescan | ported | The loaded component exposes iiLinkUsb.rescan() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | fileTransfer IPC. Its method requires caller-supplied arguments. |
| dynamic / unnamed | not ported | excluded | spaceSession IPC. Every method requires caller-supplied arguments. |
| dynamic / unnamed | qs -c shell ipc call wellbeing takeBreak | ported | The loaded component exposes wellbeing.takeBreak() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | Rebuilds ii&#x27;s own Quickshell package; Ryoku ships and updates Quickshell, so the service is left out. |
| dynamic / unnamed | not ported | excluded | todo IPC. Every method takes a payload supplied by the caller. |
| dynamic / unnamed | not ported | excluded | widgetExtensionManager IPC. Every method requires caller-supplied arguments, and install is refused without the page&#x27;s confirmation. |
| dynamic / unnamed | not ported | excluded | calculator IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | iiCamera IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| SPACE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ENTER | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| P | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| V | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| T | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| B | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| G | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| M | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| C | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| = | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| - | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| 0 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+COMMA | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | monitor IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | music IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| F5 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| SPACE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+DOWN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+P | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| M | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+A | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| F11 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+B | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+M | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| L | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| S | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| R | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| Q | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | notes IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+N | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | programs IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | texteditor IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| CTRL+N | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+O | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+S | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+S | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+W | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+T | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+TAB | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+1 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+2 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+3 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+4 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+5 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+6 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+7 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+8 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+9 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+P | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+G | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+H | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+1 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+2 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+3 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+B | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+I | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+K | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+E | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+H | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+= | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+- | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+0 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+COMMA | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| F11 | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | video IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+O | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+SHIFT+O | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+L | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+COMMA | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+W | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | weather IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | unported | New in an upstream update: record its working command, or why it is left out. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |

## Upstream definitions

### qml/GlobalStates.qml

- L2069 `IpcHandler {`; keys: dynamic (7923a3dc7e26c33d)
- L2101 `IpcHandler {`; keys: dynamic (1db27704cadaf2be)
- L2121 `IpcHandler {`; keys: dynamic (e794a142b458681a)
- L2165 `IpcHandler {`; keys: dynamic (ecca019ba13942b9)
- L2192 `GlobalShortcut {`; keys: dynamic (0456140836f5e310)
- L2241 `IpcHandler {`; keys: dynamic (717acbf4d39586c4)
- L2278 `GlobalShortcut {`; keys: dynamic (3436c3e49ffb0eae)
- L2460 `IpcHandler {`; keys: dynamic (31bc45941f3bcd5f)
- L2538 `IpcHandler {`; keys: dynamic (4f8683ae2aad0449)
- L2554 `IpcHandler {`; keys: dynamic (afa67f9976c3ccfd)
- L2575 `IpcHandler {`; keys: dynamic (93d23af65ff0b9fb)
- L2610 `GlobalShortcut {`; keys: dynamic (f2fa7007b0127654)
- L3195 `IpcHandler {`; keys: dynamic (e522320e1d2f9fe1)
- L3767 `IpcHandler {`; keys: dynamic (e9a566fd75e0bcdf)
- L3909 `IpcHandler {`; keys: dynamic (94c253dd536b518a)
- L3928 `GlobalShortcut {`; keys: dynamic (721f759ea85b171d)
- L3934 `GlobalShortcut {`; keys: dynamic (49a8f57a223f1e2e)
- L3941 `IpcHandler {`; keys: dynamic (62ba6a06e6421471)
- L3959 `IpcHandler {`; keys: dynamic (1eef4be4c33f2853)
- L3972 `IpcHandler {`; keys: dynamic (a4fea2a0b504662e)
- L3989 `IpcHandler {`; keys: dynamic (240bfec6e7d3dbf0)
- L4003 `GlobalShortcut {`; keys: dynamic (b3c20b7e9a1746cf)
- L4010 `GlobalShortcut {`; keys: dynamic (882331028618ff96)
- L4017 `GlobalShortcut {`; keys: dynamic (1435f7a9ed413b75)
- L4026 `GlobalShortcut {`; keys: dynamic (9281a59032246182)
- L4033 `GlobalShortcut {`; keys: dynamic (7d90b7d20a9e1d0a)
- L4040 `GlobalShortcut {`; keys: dynamic (4171a591f1eb25ad)
- L4048 `GlobalShortcut {`; keys: dynamic (74014a9180fb7e9f)
- L4067 `IpcHandler {`; keys: dynamic (bde675e1099dae7e)
- L4083 `GlobalShortcut {`; keys: dynamic (c7741e770d642e93)
- L4090 `IpcHandler {`; keys: dynamic (0ec8e03fa9c1d32f)

### qml/modules/common/Appearance.qml

- L310 `+ &quot;groupbar = { [&#x27;col.active&#x27;] = &#x27;&quot; + hyprActive + &quot;&#x27; } }&quot;);`; keys: dynamic (4a9a037206030f32)
- L445 `+ &quot;\|\| hyprctl eval &#x27;hl.config({ decoration = { blur = { enabled = true } } })&#x27;&quot;]`; keys: dynamic (82a5b7757139640e)

### qml/modules/common/DevToolsRegistry.qml

- L1400 `sampleInput: &quot;bind = SUPER SHIFT, T, exec, kitty\nbindl = , Print, exec, grim\nSuper+Q: killactive\nCtrl+Alt+Delete → exit\nhl.bind(\&quot;SUPER + D\&quot;, hl.dsp.window.float({ action = \&quot;toggle\&quot; }))\nbind = SUPER, B, movefocsu, l&quot;,`; keys: ALT+BIND = SUPER SHIFT, T, EXEC, KITTY\NBINDL = , PRINT, EXEC, GRIM\NSUPER+Q: KILLACTIVE\NCTRL+DELETE → EXIT\NHL.BIND(\ (5b3f8227988377ed)

### qml/modules/common/draw/LiveDrawWindow.qml

- L816 `+ &#x27;M${cx - r} ${cy}A${r} ${r} 0 1 0 ${cx + r} ${cy}A${r} ${r} 0 1 0 ${cx - r} ${cy}Z&#x27;`; keys: dynamic (51aaeac87b586091)

### qml/modules/common/models/quickToggles/BluetoothToggle.qml

- L13 `+ (BluetoothStatus.activeDeviceCount &gt; 1 ? &#x27; +${BluetoothStatus.activeDeviceCount - 1}&#x27; : &quot;&quot;)`; keys: dynamic (7a2ae012d447e46c)

### qml/modules/common/panels/lock/LockScreen.qml

- L338 `IpcHandler {`; keys: dynamic (8821636c3df6889c)
- L356 `GlobalShortcut {`; keys: dynamic (4e61ed134d503429)
- L365 `GlobalShortcut {`; keys: dynamic (3dd676231c8660a8)
- L374 `GlobalShortcut {`; keys: dynamic (c1cd2cac6f86dcf2)

### qml/modules/common/quickToggles/AndroidQuickPanel.qml

- L84 `Shortcut {`; keys: dynamic (efe215e3fdd54099)
- L85 `sequence: &quot;Escape&quot;`; keys: ESCAPE (3a444c3cbcdfa500)

### qml/modules/common/quickToggles/classicStyle/BluetoothToggle.qml

- L27 `+ (BluetoothStatus.activeDeviceCount &gt; 1 ? &#x27; +${BluetoothStatus.activeDeviceCount - 1}&#x27; : &quot;&quot;)`; keys: dynamic (44ef54d7ac557500)

### qml/modules/ii/background/shortcuts/DesktopShortcutContextDialog.qml

- L110 `+ &#x27;cd -- &quot;$p&quot; 2&gt;/dev/null \|\| cd -- &quot;$(dirname -- &quot;$1&quot;)&quot; \|\| exit 1; exec ${terminal}${run}&#x27;,`; keys: dynamic (571f1e1030349785)

### qml/modules/ii/background/shortcuts/DesktopShortcuts.qml

- L1793 `IpcHandler {`; keys: dynamic (802a2988003dccb9)

### qml/modules/ii/bar/Bar.qml

- L51 `IpcHandler {`; keys: dynamic (c93e60b4b2891e03)
- L58 `GlobalShortcut {`; keys: dynamic (d913053f2a9043c8)
- L62 `GlobalShortcut {`; keys: dynamic (8f1eea877f14d97b)
- L66 `GlobalShortcut {`; keys: dynamic (49e00f6a6231227a)

### qml/modules/ii/cheatsheet/CheatsheetCustomKeybindsPage.qml

- L1209 `Shortcut {`; keys: dynamic (3d766311f22503f7)
- L1211 `sequence: &quot;/&quot;`; keys: / (499dbd3c4540c381)
- L1215 `Shortcut {`; keys: dynamic (fc4b5362451453b9)
- L1217 `sequence: &quot;Ctrl+N&quot;`; keys: CTRL+N (0556ae30477dd5cf)
- L1221 `Shortcut {`; keys: dynamic (59c79982450bf9b6)
- L1223 `sequence: &quot;Escape&quot;`; keys: ESCAPE (ebfed87a5df95cbf)

### qml/modules/ii/cheatsheet/CheatsheetDevTools.qml

- L375 `Shortcut { enabled: root.isTabActive; sequence: &quot;Ctrl+F&quot;; onActivated: root.focusFilter() }`; keys: CTRL+F (e917704b7393f13d)
- L376 `Shortcut { enabled: root.isTabActive; sequences: [&quot;Ctrl+Return&quot;, &quot;Ctrl+Enter&quot;]; onActivated: root.copyOutput() }`; keys: CTRL+RETURN / CTRL+ENTER (6416f4864ace3fa9)
- L377 `Shortcut { enabled: root.isTabActive; sequence: &quot;Ctrl+R&quot;; onActivated: root.execute(true) }`; keys: CTRL+R (d930a9e8c8595cc2)
- L378 `Shortcut { enabled: root.isTabActive; sequence: &quot;Ctrl+Shift+V&quot;; onActivated: root.pasteIntoInput() }`; keys: CTRL+SHIFT+V (2851f9c5ff38214d)
- L379 `Shortcut { enabled: root.isTabActive; sequence: &quot;Ctrl+L&quot;; onActivated: root.clearInput() }`; keys: CTRL+L (02e8671abfccceee)
- L380 `Shortcut { enabled: root.isTabActive; sequence: &quot;Ctrl+U&quot;; onActivated: root.useOutputAsInput() }`; keys: CTRL+U (03f71c0f7db913a8)
- L381 `Shortcut { enabled: root.isTabActive &amp;&amp; root.isImageTool; sequence: &quot;Ctrl+O&quot;; onActivated: root.photo?.pick() }`; keys: CTRL+O (caf598a9d8a10de3)
- L382 `Shortcut { enabled: root.isTabActive &amp;&amp; root.isImageTool; sequence: &quot;Ctrl+Shift+C&quot;; onActivated: root.photo?.copy() }`; keys: CTRL+SHIFT+C (b4b7537e6b9e5475)
- L383 `Shortcut { enabled: root.isTabActive; sequence: &quot;Alt+Up&quot;; onActivated: root.stepTool(-1) }`; keys: ALT+UP (5276d1d328a2a459)
- L384 `Shortcut { enabled: root.isTabActive; sequence: &quot;Alt+Down&quot;; onActivated: root.stepTool(1) }`; keys: ALT+DOWN (1726c8e658b8cf5c)
- L385 `Shortcut { enabled: root.isTabActive; sequence: &quot;Alt+Left&quot;; onActivated: root.stepCategory(-1) }`; keys: ALT+LEFT (87c94b16cbf4ab3f)
- L386 `Shortcut { enabled: root.isTabActive; sequence: &quot;Alt+Right&quot;; onActivated: root.stepCategory(1) }`; keys: ALT+RIGHT (447e229018d44303)

### qml/modules/ii/cheatsheet/CheatsheetKeyboardPage.qml

- L70 `Shortcut {`; keys: dynamic (97fa536f1856e67c)
- L71 `sequence: &quot;Left&quot;`; keys: LEFT (09ba96d8824e9bc9)
- L76 `Shortcut {`; keys: dynamic (3c72d4a76541fa52)
- L77 `sequence: &quot;Right&quot;`; keys: RIGHT (1d92e4716d2681fc)
- L87 `Shortcut {`; keys: dynamic (7f079c5bd926baeb)
- L88 `sequence: String(layerShortcut.index)`; keys: dynamic (aa095ac308e81889)

### qml/modules/ii/cheatsheet/CheatsheetWorkspaces.qml

- L591 `Shortcut {`; keys: dynamic (11f2395d46bcf8a6)
- L593 `sequences: [&quot;Ctrl+1&quot;, &quot;Ctrl+&amp;&quot;]`; keys: CTRL+1 / CTRL+&amp; (64b4701a78b7f06d)
- L596 `Shortcut {`; keys: dynamic (7322f7458c1b34a6)
- L598 `sequences: [&quot;Ctrl+2&quot;, &quot;Ctrl+é&quot;]`; keys: CTRL+2 / CTRL+É (4f9b72b4400f2527)
- L601 `Shortcut {`; keys: dynamic (e95de3a8183cfae0)
- L603 `sequences: [&quot;Ctrl+3&quot;, &quot;Ctrl+\&quot;&quot;]`; keys: CTRL+3 / CTRL+\ (284670aee3a4f42e)
- L606 `Shortcut {`; keys: dynamic (10ef29c967116c42)
- L608 `sequences: [&quot;Ctrl+4&quot;, &quot;Ctrl+&#x27;&quot;]`; keys: CTRL+4 / CTRL (4e23201635d6a6e4)
- L611 `Shortcut {`; keys: dynamic (a4e3333aaa80ec44)
- L613 `sequences: [&quot;Ctrl+5&quot;, &quot;Ctrl+(&quot;]`; keys: CTRL+5 / CTRL+( (0fe7c01d6a6f0f9c)
- L616 `Shortcut {`; keys: dynamic (2034ff74fa990c74)
- L618 `sequences: [&quot;Ctrl+6&quot;, &quot;Ctrl+-&quot;]`; keys: CTRL+6 / CTRL+- (fa1c731732fec579)
- L621 `Shortcut {`; keys: dynamic (59dc10c1cbf895d2)
- L623 `sequences: [&quot;Ctrl+7&quot;, &quot;Ctrl+è&quot;]`; keys: CTRL+7 / CTRL+È (40ae60cc527c2ba3)
- L626 `Shortcut {`; keys: dynamic (44066cc77a502f25)
- L628 `sequences: [&quot;Ctrl+8&quot;, &quot;Ctrl+_&quot;]`; keys: CTRL+8 / CTRL+_ (1d87df5720a4675c)
- L631 `Shortcut {`; keys: dynamic (365fbcb348155054)
- L633 `sequences: [&quot;Ctrl+9&quot;, &quot;Ctrl+ç&quot;]`; keys: CTRL+9 / CTRL+Ç (2b96d639d0a78ee8)
- L637 `Shortcut {`; keys: dynamic (9cfef9a8974f46ba)
- L639 `sequences: [&quot;Ctrl+Alt+1&quot;, &quot;Ctrl+Alt+&amp;&quot;]`; keys: CTRL+ALT+1 / CTRL+ALT+&amp; (3556699311f2903a)
- L642 `Shortcut {`; keys: dynamic (0959656edb921c4c)
- L644 `sequences: [&quot;Ctrl+Alt+2&quot;, &quot;Ctrl+Alt+é&quot;]`; keys: CTRL+ALT+2 / CTRL+ALT+É (993a02eb5e22d2c6)
- L647 `Shortcut {`; keys: dynamic (b78f94bc6a4ee8a7)
- L649 `sequences: [&quot;Ctrl+Alt+3&quot;, &quot;Ctrl+Alt+\&quot;&quot;]`; keys: CTRL+ALT+3 / CTRL+ALT+\ (3102747bab991684)
- L652 `Shortcut {`; keys: dynamic (52386fbd4af0b0ab)
- L654 `sequences: [&quot;Ctrl+Alt+4&quot;, &quot;Ctrl+Alt+&#x27;&quot;]`; keys: CTRL+ALT+4 / CTRL+ALT (708abd71619e5230)
- L657 `Shortcut {`; keys: dynamic (e71d1eefaac51648)
- L659 `sequences: [&quot;Ctrl+Alt+5&quot;, &quot;Ctrl+Alt+(&quot;]`; keys: CTRL+ALT+5 / CTRL+ALT+( (5bf20f5c266c4a71)
- L662 `Shortcut {`; keys: dynamic (71207a1282edc238)
- L664 `sequences: [&quot;Ctrl+Alt+6&quot;, &quot;Ctrl+Alt+-&quot;]`; keys: CTRL+ALT+6 / CTRL+ALT+- (0f082f9a187f7c1d)
- L667 `Shortcut {`; keys: dynamic (ee5bcc21d4d596eb)
- L669 `sequences: [&quot;Ctrl+Alt+7&quot;, &quot;Ctrl+Alt+è&quot;]`; keys: CTRL+ALT+7 / CTRL+ALT+È (e63dc4043478e4c1)
- L672 `Shortcut {`; keys: dynamic (3dadebb156dfdd06)
- L674 `sequences: [&quot;Ctrl+Alt+8&quot;, &quot;Ctrl+Alt+_&quot;]`; keys: CTRL+ALT+8 / CTRL+ALT+_ (1e7f2352bc047fb1)
- L677 `Shortcut {`; keys: dynamic (572f5aedbd98bca9)
- L679 `sequences: [&quot;Ctrl+Alt+9&quot;, &quot;Ctrl+Alt+ç&quot;]`; keys: CTRL+ALT+9 / CTRL+ALT+Ç (b422013ff0ff618a)
- L683 `Shortcut {`; keys: dynamic (bd024554ff79c6c7)
- L685 `sequence: &quot;/&quot;`; keys: / (7d7bc1694f3b59a9)
- L689 `Shortcut {`; keys: dynamic (4f467723242ec661)
- L691 `sequence: &quot;Ctrl+N&quot;`; keys: CTRL+N (f0e9d8c2399d176b)
- L699 `Shortcut {`; keys: dynamic (e51813ba45d32f3e)
- L701 `sequence: &quot;Escape&quot;`; keys: ESCAPE (ce5ccedbdeec652a)

### qml/modules/ii/cheatsheet/KeybindPageNavigation.qml

- L21 `Shortcut { sequence: &quot;Up&quot;; context: Qt.WindowShortcut; enabled: root.enabled &amp;&amp; root.visible; onActivated: root.step(-1) }`; keys: UP (a6ded6e416749011)
- L22 `Shortcut { sequence: &quot;Down&quot;; context: Qt.WindowShortcut; enabled: root.enabled &amp;&amp; root.visible; onActivated: root.step(1) }`; keys: DOWN (2fb021af73d49a44)
- L23 `Shortcut { sequence: &quot;Ctrl+Up&quot;; context: Qt.WindowShortcut; enabled: root.enabled &amp;&amp; root.visible; onActivated: root.step(-1, true) }`; keys: CTRL+UP (891f9df06af16d0c)
- L24 `Shortcut { sequence: &quot;Ctrl+Down&quot;; context: Qt.WindowShortcut; enabled: root.enabled &amp;&amp; root.visible; onActivated: root.step(1, true) }`; keys: CTRL+DOWN (5d079e25568bda20)

### qml/modules/ii/colorPickerPopup/ColorPickerPopup.qml

- L34 `GlobalShortcut {`; keys: dynamic (7adbaa2b95b87ab0)
- L45 `IpcHandler {`; keys: dynamic (131e65176ae3690f)

### qml/modules/ii/displayModesPopup/DisplayModesPopup.qml

- L30 `GlobalShortcut {`; keys: dynamic (5ffc3b70106e1334)
- L39 `IpcHandler {`; keys: dynamic (0502d89684dca613)

### qml/modules/ii/dynamicIsland/styles/notch/NotchIsland.qml

- L242 `IpcHandler {`; keys: dynamic (966d9b1526deb36a)

### qml/modules/ii/easyEffects/EasyEffectsApp.qml

- L81 `GlobalShortcut {`; keys: dynamic (2287bfd9a54ef8d3)
- L87 `GlobalShortcut {`; keys: dynamic (fbf670576402845b)
- L93 `GlobalShortcut {`; keys: dynamic (6a84dbaf6fd4b666)
- L99 `GlobalShortcut {`; keys: dynamic (3fd57be38533a860)
- L110 `IpcHandler {`; keys: dynamic (3e814bf09f1a89f8)

### qml/modules/ii/mediaControls/MediaControls.qml

- L384 `IpcHandler {`; keys: dynamic (bdc8428cd2542ed4)
- L403 `GlobalShortcut {`; keys: dynamic (19a07c6c386631b6)
- L411 `GlobalShortcut {`; keys: dynamic (0c61fe7710cfb86d)
- L419 `GlobalShortcut {`; keys: dynamic (06bd8792dd274f97)

### qml/modules/ii/modes/ModesApp.qml

- L72 `GlobalShortcut {`; keys: dynamic (8941b1c944262283)
- L78 `GlobalShortcut {`; keys: dynamic (9e22c197cee25209)
- L84 `GlobalShortcut {`; keys: dynamic (3bea0bda3f63531a)

### qml/modules/ii/oledSaver/OledSaver.qml

- L75 `IpcHandler {`; keys: dynamic (aace3349151d2339)
- L83 `GlobalShortcut {`; keys: dynamic (33f30f9986cd46f3)

### qml/modules/ii/onScreenDisplay/OnScreenDisplay.qml

- L278 `GlobalShortcut {`; keys: dynamic (8156fd83e8e1e10c)
- L284 `GlobalShortcut {`; keys: dynamic (5aee68e8ef10c2a3)
- L413 `IpcHandler {`; keys: dynamic (10a5309f98c22060)
- L439 `GlobalShortcut {`; keys: dynamic (3478e9391d1fea59)
- L445 `GlobalShortcut {`; keys: dynamic (de63b5d7075fb39a)

### qml/modules/ii/onScreenDisplay/minimalist/MinimalistOsd.qml

- L298 `IpcHandler {`; keys: dynamic (48fb201930d25cdc)
- L313 `GlobalShortcut {`; keys: dynamic (5af12d4de096d231)
- L321 `GlobalShortcut {`; keys: dynamic (31e1b6937a49107b)

### qml/modules/ii/overlay/Overlay.qml

- L16 `IpcHandler {`; keys: dynamic (c0ffb5ba5f432332)
- L24 `GlobalShortcut {`; keys: dynamic (af6446d68254c269)
- L34 `IpcHandler {`; keys: dynamic (5eed1a3ca8325ce4)
- L53 `GlobalShortcut {`; keys: dynamic (552faf1cca8fd51a)

### qml/modules/ii/overview/Overview.qml

- L600 `Shortcut {`; keys: dynamic (8cad236c17de6f8d)
- L602 `sequence: &quot;Escape&quot;`; keys: ESCAPE (72b62e5e49501668)
- L985 `IpcHandler {`; keys: dynamic (a217ac8c879e659f)
- L1039 `GlobalShortcut {`; keys: dynamic (5c6080319f4651ea)
- L1047 `GlobalShortcut {`; keys: dynamic (4681b487f9b49e57)
- L1055 `GlobalShortcut {`; keys: dynamic (c74a584dcbaf710d)
- L1063 `GlobalShortcut {`; keys: dynamic (eb6bb1c8c3d04347)
- L1071 `GlobalShortcut {`; keys: dynamic (08f89cd0277da7f0)
- L1108 `GlobalShortcut {`; keys: dynamic (a3ec59e909b02f0d)
- L1116 `GlobalShortcut {`; keys: dynamic (f6d1205ba8551dbb)
- L1126 `GlobalShortcut {`; keys: dynamic (ce30a990d0b9ebc1)
- L1136 `GlobalShortcut {`; keys: dynamic (988763654cddf2ae)
- L1146 `GlobalShortcut {`; keys: dynamic (d2db3cd07a4793f9)
- L1156 `GlobalShortcut {`; keys: dynamic (4d21ac555e633452)
- L1166 `GlobalShortcut {`; keys: dynamic (690bd9f5bf9c06f4)

### qml/modules/ii/overview/OverviewWindow.qml

- L272 `+ &#x27; &amp;&amp; notify-send -a Overview -i &#x27;${q(path)}&#x27; &#x27;${q(Translation.tr(&quot;Screenshot saved&quot;))}&#x27; &#x27;${q(root.appName)}&#x27;&#x27;]);`; keys: dynamic (f1ccf8024f0ebeef)

### qml/modules/ii/overview/ToolsPanel.qml

- L263 `Shortcut { sequence: &quot;Ctrl+I&quot;; onActivated: root.focusInput() }`; keys: CTRL+I (d125ab05bbc9ca55)
- L264 `Shortcut { sequence: &quot;Ctrl+E&quot;; onActivated: root.focusInput() }`; keys: CTRL+E (36987d04d999d991)
- L265 `Shortcut { sequence: &quot;Ctrl+V&quot;; onActivated: root.pasteFromClipboard() }`; keys: CTRL+V (a1da2b0dd7dc3986)
- L266 `Shortcut { sequence: &quot;Ctrl+L&quot;; onActivated: { root.inputText = &quot;&quot;; if (root.selectedTool) root.toolInputs[root.selectedTool.id] = &quot;&quot;; root.execute(false); } }`; keys: CTRL+L (18a484b2f724d2b2)
- L267 `Shortcut { sequence: &quot;Ctrl+1&quot;; onActivated: root.setCategoryByIndex(0) }`; keys: CTRL+1 (9561e1dbac1c4ce4)
- L268 `Shortcut { sequence: &quot;Ctrl+2&quot;; onActivated: root.setCategoryByIndex(1) }`; keys: CTRL+2 (26bd73a01e5796bf)
- L269 `Shortcut { sequence: &quot;Ctrl+3&quot;; onActivated: root.setCategoryByIndex(2) }`; keys: CTRL+3 (94ede3362e2dc7e3)
- L270 `Shortcut { sequence: &quot;Ctrl+4&quot;; onActivated: root.setCategoryByIndex(3) }`; keys: CTRL+4 (d483e779970b486d)
- L271 `Shortcut { sequence: &quot;Ctrl+5&quot;; onActivated: root.setCategoryByIndex(4) }`; keys: CTRL+5 (f85affdce6925df0)
- L272 `Shortcut { sequence: &quot;Ctrl+6&quot;; onActivated: root.setCategoryByIndex(5) }`; keys: CTRL+6 (dfbceb9c6c322716)
- L273 `Shortcut { sequence: &quot;Ctrl+7&quot;; onActivated: root.setCategoryByIndex(6) }`; keys: CTRL+7 (434f349e4733fc1c)
- L274 `Shortcut { sequence: &quot;Ctrl+8&quot;; onActivated: root.setCategoryByIndex(7) }`; keys: CTRL+8 (626f85570c736836)
- L275 `Shortcut { sequence: &quot;Ctrl+9&quot;; onActivated: root.setCategoryByIndex(8) }`; keys: CTRL+9 (e196d83cbf0c2e9f)
- L276 `Shortcut { sequence: &quot;Ctrl+0&quot;; onActivated: root.setCategoryByIndex(9) }`; keys: CTRL+0 (ebcb2980377009d2)
- L277 `Shortcut { sequence: &quot;Alt+1&quot;; onActivated: root.triggerOptionChoice(0) }`; keys: ALT+1 (e25b1589b9854078)
- L278 `Shortcut { sequence: &quot;Alt+2&quot;; onActivated: root.triggerOptionChoice(1) }`; keys: ALT+2 (7802a04d1c33c273)
- L279 `Shortcut { sequence: &quot;Alt+3&quot;; onActivated: root.triggerOptionChoice(2) }`; keys: ALT+3 (80c1592187af403a)
- L280 `Shortcut { sequence: &quot;Alt+4&quot;; onActivated: root.triggerOptionChoice(3) }`; keys: ALT+4 (5eca6d14a2ba9239)
- L281 `Shortcut { sequence: &quot;Alt+5&quot;; onActivated: root.triggerOptionChoice(4) }`; keys: ALT+5 (0e524d7719c60e82)

### qml/modules/ii/recordingToolbar/RecordingCountdownOverlay.qml

- L49 `Shortcut {`; keys: dynamic (c4801da9770e8a4b)
- L50 `sequence: &quot;Escape&quot;`; keys: ESCAPE (22160df15260b45d)

### qml/modules/ii/recordingToolbar/RecordingToolbar.qml

- L73 `Shortcut {`; keys: dynamic (9a4ad105a1fc0afd)
- L74 `sequence: &quot;Escape&quot;`; keys: ESCAPE (637f1fe65370d589)
- L85 `Shortcut {`; keys: dynamic (6033729e83a0c3dc)
- L86 `sequence: &quot;Return&quot;`; keys: RETURN (479fd10120b0495d)

### qml/modules/ii/sessionScreen/SessionScreen.qml

- L403 `IpcHandler {`; keys: dynamic (224adddbcfa0aa18)
- L419 `GlobalShortcut {`; keys: dynamic (23d4eac40c2df759)
- L428 `GlobalShortcut {`; keys: dynamic (82306bdb07c48471)
- L437 `GlobalShortcut {`; keys: dynamic (30bbf93bc7b954f8)

### qml/modules/ii/sidebarPolicies/SidebarPolicies.qml

- L292 `Shortcut {`; keys: dynamic (1d61da3c8e1578ea)
- L293 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (9bcadc3a7457f151)
- L297 `Shortcut {`; keys: dynamic (b7c378dbbc1b7efa)
- L298 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (76887334f3cc8289)
- L302 `Shortcut {`; keys: dynamic (a5a3c0912b9a3ca9)
- L303 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (4b582131cff7a81e)
- L310 `Shortcut {`; keys: dynamic (4eee68cf42f3525a)
- L311 `sequences: [&quot;Ctrl+Tab&quot;, &quot;Ctrl+PgDown&quot;]`; keys: CTRL+TAB / CTRL+PGDOWN (92b5a76122e31904)
- L315 `Shortcut {`; keys: dynamic (933323bcf3302818)
- L316 `sequences: [&quot;Ctrl+Shift+Tab&quot;, &quot;Ctrl+Backtab&quot;, &quot;Ctrl+PgUp&quot;]`; keys: CTRL+SHIFT+TAB / CTRL+BACKTAB / CTRL+PGUP (32272abc69d1bc54)
- L626 `Shortcut {`; keys: dynamic (b738bd996dbcad72)
- L627 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (a8e4af4e65da9429)
- L631 `Shortcut {`; keys: dynamic (ff79ee336e84ee5d)
- L632 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (e74a80cb5a028623)
- L636 `Shortcut {`; keys: dynamic (e766fdcce8943f59)
- L637 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (11be2e7844b25b33)
- L644 `Shortcut {`; keys: dynamic (12641abc8f25fe39)
- L645 `sequences: [&quot;Ctrl+Tab&quot;, &quot;Ctrl+PgDown&quot;]`; keys: CTRL+TAB / CTRL+PGDOWN (c75fd93dacd7cf4f)
- L649 `Shortcut {`; keys: dynamic (5ef0fb1b2d8b3228)
- L650 `sequences: [&quot;Ctrl+Shift+Tab&quot;, &quot;Ctrl+Backtab&quot;, &quot;Ctrl+PgUp&quot;]`; keys: CTRL+SHIFT+TAB / CTRL+BACKTAB / CTRL+PGUP (292ce467b841026d)
- L702 `GlobalShortcut {`; keys: dynamic (f296c102f277c52d)

### qml/modules/ii/usage/UsageApp.qml

- L87 `GlobalShortcut {`; keys: dynamic (6ada2ad3d25f1aeb)
- L93 `GlobalShortcut {`; keys: dynamic (67cb682dbf03d791)
- L99 `GlobalShortcut {`; keys: dynamic (02776bb9be9ee1e9)
- L105 `IpcHandler {`; keys: dynamic (f59ecac47596569f)

### qml/modules/ii/verticalBar/VerticalBar.qml

- L428 `IpcHandler {`; keys: dynamic (1f6b27cb0867f460)
- L444 `GlobalShortcut {`; keys: dynamic (b179176b7f07738d)
- L453 `GlobalShortcut {`; keys: dynamic (5e14ae0dd54ba592)
- L462 `GlobalShortcut {`; keys: dynamic (25c1263b417fbeca)

### qml/modules/ii/wallpaperSelector/WallpaperSelector.qml

- L35 `IpcHandler {`; keys: dynamic (901c66a9e424e290)
- L55 `GlobalShortcut {`; keys: dynamic (061156433e7a349c)
- L63 `GlobalShortcut {`; keys: dynamic (d5c34afee2db2ebc)

### qml/modules/settings/configs/hyprland/HyprKeyCapture.qml

- L126 `: &#x27;hl.define_submap(&quot;${name}&quot;, function() hl.bind(&quot;ESCAPE&quot;, function() &#x27;`; keys: ${NAME} (98ba2b372c6a35ac)
- L127 `+ &#x27;hl.dispatch(hl.dsp.submap(&quot;reset&quot;)) end, { non_consuming = true }) end) &#x27;;`; keys: dynamic (666a7f7909ff550e)
- L130 `+ &#x27;if hl.get_current_submap() == &quot;&quot; then hl.dispatch(hl.dsp.submap(&quot;${name}&quot;)) end&#x27;]);`; keys: dynamic (96155449a0d261a5)

### qml/modules/settings/configs/presets/PresetScreenshotsEditor.qml

- L164 `+ &#x27;exec grim ${onScreen}&#x27;${StringUtils.shellSingleQuoteEscape(target)}&#x27;&#x27;];`; keys: dynamic (fdc1fcd33346e53b)

### qml/modules/settings/configs/presets/PublishDialog.qml

- L90 `+ &#x27;exec grim ${onScreen}&#x27;${StringUtils.shellSingleQuoteEscape(target)}&#x27;&#x27;];`; keys: dynamic (da08dbe3ed7e2fdd)

### qml/modules/tablet/navigation/TabletSystemKeybinds.qml

- L18 `GlobalShortcut {`; keys: dynamic (a693ce378634dd3c)
- L41 `GlobalShortcut {`; keys: dynamic (497de990be5a081b)
- L47 `GlobalShortcut {`; keys: dynamic (74a9ab5d464f15df)
- L74 `GlobalShortcut {`; keys: dynamic (94f451de3d9429ea)
- L80 `GlobalShortcut {`; keys: dynamic (f58325432de263f1)
- L86 `GlobalShortcut {`; keys: dynamic (06a1e61125b90725)
- L92 `GlobalShortcut {`; keys: dynamic (a1dadcebabeb76e2)

### qml/modules/tablet/setup/TabletHelperSetup.qml

- L108 `IpcHandler {`; keys: dynamic (e63a21ff5b9c511d)

### qml/modules/waffle/bar/WaffleBar.qml

- L46 `IpcHandler {`; keys: dynamic (769e7c18f23f5ad0)
- L62 `GlobalShortcut {`; keys: dynamic (ee012cf2a4d4aa2d)
- L71 `GlobalShortcut {`; keys: dynamic (cb89856977badf81)
- L80 `GlobalShortcut {`; keys: dynamic (ae77d4e76d7f0102)

### qml/services/Ai.qml

- L2926 `IpcHandler {`; keys: dynamic (c92599c88b1c561d)

### qml/services/AlarmService.qml

- L716 `IpcHandler {`; keys: dynamic (cee41bc98df79270)

### qml/services/BarPopupService.qml

- L33 `IpcHandler {`; keys: dynamic (4cf892253df5194d)
- L46 `IpcHandler {`; keys: dynamic (ee2cd227e8c8f119)
- L60 `IpcHandler {`; keys: dynamic (522d6bd64b9b8e43)
- L70 `IpcHandler {`; keys: dynamic (500409da3729c800)
- L81 `IpcHandler {`; keys: dynamic (94c965989a4e4f99)
- L91 `IpcHandler {`; keys: dynamic (2a53d40af89298d9)
- L102 `IpcHandler {`; keys: dynamic (0ba9ba5113c4d72e)
- L112 `IpcHandler {`; keys: dynamic (8f7690daff27c24b)
- L123 `IpcHandler {`; keys: dynamic (9be2225aa082c8eb)
- L133 `IpcHandler {`; keys: dynamic (7ab725d32d11bdb1)
- L144 `IpcHandler {`; keys: dynamic (0f662cc2ce1e3f19)
- L154 `IpcHandler {`; keys: dynamic (96e0f74ea1ad7e9c)
- L165 `IpcHandler {`; keys: dynamic (d739d0f115b21599)
- L175 `IpcHandler {`; keys: dynamic (0f0cc5c860a46c07)
- L186 `IpcHandler {`; keys: dynamic (d3e5df88a27a169f)
- L196 `IpcHandler {`; keys: dynamic (74cb677d8180dafa)
- L207 `IpcHandler {`; keys: dynamic (009fab5b3fd2be1e)
- L217 `IpcHandler {`; keys: dynamic (2c1a052aa9f6193a)
- L228 `IpcHandler {`; keys: dynamic (fb357ad3415f6995)
- L238 `IpcHandler {`; keys: dynamic (17f7956d2d01359f)
- L251 `IpcHandler {`; keys: dynamic (c3b0d4e31180429e)
- L259 `IpcHandler {`; keys: dynamic (9a725faeca895c5e)
- L269 `IpcHandler {`; keys: dynamic (6613312e80af3c8a)
- L280 `IpcHandler {`; keys: dynamic (a0d7952a16ab9f98)
- L290 `IpcHandler {`; keys: dynamic (bbb4b874aad92ea2)
- L301 `IpcHandler {`; keys: dynamic (1e8877bbd530db1f)
- L311 `IpcHandler {`; keys: dynamic (7f059e6ecf91ab91)
- L322 `IpcHandler {`; keys: dynamic (87fb0f086d2cf666)
- L332 `IpcHandler {`; keys: dynamic (dc777f3b4bd8d476)
- L343 `IpcHandler {`; keys: dynamic (99f4180cf15d27c1)
- L353 `IpcHandler {`; keys: dynamic (a293c23590336496)
- L364 `IpcHandler {`; keys: dynamic (e22e58041e67f090)
- L374 `IpcHandler {`; keys: dynamic (b3c90e0bf2b2a22a)
- L385 `IpcHandler {`; keys: dynamic (7a013b7e83b6507d)
- L395 `IpcHandler {`; keys: dynamic (d580f44124ae446b)
- L406 `IpcHandler {`; keys: dynamic (d77f5f47e7b30778)
- L416 `IpcHandler {`; keys: dynamic (b72532d5e16c874d)
- L427 `IpcHandler {`; keys: dynamic (dacc54c4afc9d577)
- L437 `IpcHandler {`; keys: dynamic (d5615234a84b7bb3)

### qml/services/BedtimeService.qml

- L429 `IpcHandler {`; keys: dynamic (c4b83fcdf942006b)
- L452 `+ &#x27; \| until ${root.snoozedUntil &gt; 0 ? Qt.formatTime(new Date(root.snoozedUntil), &quot;HH:mm:ss&quot;) : &quot;-&quot;}&#x27;`; keys: dynamic (4ad4c1348e10fc5e)
- L453 `+ &#x27; \| shutdown ${root.shutdownAt &gt; 0 ? Math.ceil((root.shutdownAt - Date.now()) / 1000) + &quot; s&quot; : &quot;-&quot;}&#x27;;`; keys: dynamic (bd99dea7f94bf15f)
- L459 `+ &#x27; \| active ${root.active} \| tonight ${last ? Qt.formatTime(new Date(last.lastActive), &quot;HH:mm&quot;) + &quot; late &quot; + last.lateSeconds + &quot;s&quot; : &quot;-&quot;}&#x27;;`; keys: dynamic (0006d36f152862bf)

### qml/services/Brightness.qml

- L360 `IpcHandler {`; keys: dynamic (b8befd8f8b9134c7)
- L378 `GlobalShortcut {`; keys: dynamic (1bf53d061b888891)
- L384 `GlobalShortcut {`; keys: dynamic (c38f21609af5e34a)

### qml/services/CalendarService.qml

- L609 `IpcHandler {`; keys: dynamic (c6b6a887bdb6047c)

### qml/services/Cliphist.qml

- L498 `IpcHandler {`; keys: dynamic (b6c6140b89977d49)

### qml/services/ClosedWindows.qml

- L270 `GlobalShortcut {`; keys: dynamic (fb7867285eec0709)
- L276 `IpcHandler {`; keys: dynamic (375e7ddd1e7d48b8)

### qml/services/DictationService.qml

- L741 `GlobalShortcut {`; keys: dynamic (7263b8ebb505f843)
- L747 `GlobalShortcut {`; keys: dynamic (c02c4111e4ea30b3)

### qml/services/EasyEffects.qml

- L459 `+ &quot;v=$(easyeffects --version 2&gt;/dev/null \| grep -o &#x27;[0-9]\\+&#x27; \| head -1); echo \&quot;native ${v:-8}\&quot;; fi; &quot;`; keys: dynamic (57e1b164c3ff698f)
- L461 `+ &quot;v=$(flatpak info com.github.wwmm.easyeffects 2&gt;/dev/null \| awk &#x27;/Version:/{print $2}&#x27; \| cut -d. -f1); &quot;`; keys: dynamic (823f99fce8e24541)
- L462 `+ &quot;echo \&quot;flatpak ${v:-8}\&quot;; fi&quot;]`; keys: dynamic (42ffe92e00352380)
- L620 `+ &quot;printf &#x27;%s\\t&#x27; \&quot;$b\&quot;; tr -d &#x27;\\n\\r&#x27; &lt; \&quot;$f\&quot;; printf &#x27;\\n&#x27;; done&quot;, &quot;_&quot;, &#x27;${root.presetsDir}/${pipeline}&#x27;], (code, text) =&gt; {`; keys: dynamic (2bed242624460337)
- L644 `+ &quot;mv -f \&quot;$f.ii-tmp\&quot; \&quot;$f\&quot;&quot;, &quot;_&quot;, &#x27;${root.presetsDir}/${pipeline}&#x27;, name, text], code =&gt; {`; keys: dynamic (f6571e3f78c4d0b7)
- L711 `+ &quot;zenity --file-selection --file-filter=&#x27;EasyEffects presets \| *.json&#x27; 2&gt;/dev/null; else exit 3; fi&quot;], (code, text) =&gt; {`; keys: dynamic (51620bc6833b63d4)

### qml/services/EmailService.qml

- L376 `IpcHandler {`; keys: dynamic (fa6e4d11032e2569)

### qml/services/GameDetector.qml

- L291 `+ &#x27;treating ${root.focusedWindow?.[&quot;class&quot;] ?? root.focusedAddress} as a game&#x27;);`; keys: dynamic (49ac373c332268e1)
- L399 `+ &#x27;mangohud=${root.mangoHudGame \|\| &quot;-&quot;} gpuPolling=${root.gpuRequested} gpu=${root.gpuPercent}% &#x27;`; keys: dynamic (1be286bcf09dba02)
- L400 `+ &#x27;focusedFullscreen=${root.focusedFullscreen}&#x27;);`; keys: dynamic (ba01fb2cbaeed198)
- L407 `+ &#x27;${root.gpuHold.running ? &quot;counting&quot; : &quot;idle&quot;}&#x27;);`; keys: dynamic (50466943f72af301)

### qml/services/GoogleDriveService.qml

- L703 `IpcHandler {`; keys: dynamic (4dec4b57c11c6069)

### qml/services/HyprlandData.qml

- L539 `+ &#x27;{ [ -e &quot;$f&quot; ] \|\| : &gt; &quot;$f&quot;; } \|\| exit 1; &#x27;`; keys: dynamic (9737cbbb12e63f7e)

### qml/services/IiIconPack.qml

- L288 `IpcHandler {`; keys: dynamic (b976cf3216666aab)

### qml/services/IiLinkService.qml

- L6527 `IpcHandler {`; keys: dynamic (4e81a7f11a734849)
- L6767 `IpcHandler {`; keys: dynamic (d1bcc080add43b69)

### qml/services/KdeConnectService.qml

- L528 `IpcHandler {`; keys: dynamic (cdd7c60afda47000)
- L2447 `+ &quot;if [ -z \&quot;$PREV_IP\&quot; ] \|\| [ \&quot;$PREV_IP\&quot; = \&quot;null\&quot; ]; then PREV_VAL=&#x27;192.168.1.50:5555&#x27;; else PREV_VAL=\&quot;${PREV_IP}:${PREV_PORT}\&quot;; fi; &quot;`; keys: dynamic (9d7fafcbacff0c71)
- L2502 `+ &quot;/^=/ { if (want != \&quot;\&quot; &amp;&amp; $8 == want) { print $8\&quot;:\&quot;$9; found = 1; exit } &quot;`; keys: dynamic (5fac281fe8b197f6)
- L2504 `+ &quot;END { if (!found &amp;&amp; f != \&quot;\&quot;) print f }&#x27;&quot;`; keys: dynamic (c4991518f60c6b39)

### qml/services/KeyboardBacklight.qml

- L294 `IpcHandler {`; keys: dynamic (5e3e2c5eb68b86dd)

### qml/services/KeypressService.qml

- L332 `IpcHandler {`; keys: dynamic (553081dcea15a505)

### qml/services/LauncherSearch.qml

- L4208 `IpcHandler {`; keys: dynamic (20a565c6ad5b1968)

### qml/services/LocalMediaSelection.qml

- L171 `IpcHandler {`; keys: dynamic (7deb3fd2a316a652)

### qml/services/LocalSend.qml

- L626 `IpcHandler {`; keys: dynamic (c709f3565dc1f8c7)

### qml/services/Modes.qml

- L1463 `+ &#x27;triggers=${trig} [${sat}] actions=${r.actions.length}${suffix}&#x27;;`; keys: dynamic (92e3fef1bc50c8e9)
- L1480 `+ &#x27;actions=${m.actions.length}${suffix}&#x27;;`; keys: dynamic (4cb0987afc42afb4)
- L1490 `+ &#x27;ends=${ends}&#x27;);`; keys: dynamic (f619b2dd2278b2d2)
- L1508 `+ &#x27;at ${root.clockText(s.dueAt, &quot;hh:mm:ss&quot;)}&#x27;);`; keys: dynamic (37b55f47c9718e17)
- L1516 `IpcHandler {`; keys: dynamic (d7bf4fad5914805d)
- L1636 `+ (r.report?.summary ? &#x27;\n    ${r.report.summary}&#x27; : &quot;&quot;)`; keys: dynamic (7b206d27f2057d48)
- L1637 `+ ModeSchema.toArray(r.report?.details).map(d =&gt; &#x27;\n    ${d.label}: ${d.value}&#x27;).join(&quot;&quot;);`; keys: dynamic (74acaef7a7d97986)

### qml/services/MprisController.qml

- L748 `IpcHandler {`; keys: dynamic (e535052a40fbdf45)

### qml/services/PenMode.qml

- L278 `IpcHandler {`; keys: dynamic (214bdfdd26bfb78b)
- L301 `+ &#x27; penDevices=${OskAutoShow.penDeviceCount}&#x27;`; keys: dynamic (ea39da33347285ee)
- L302 `+ &#x27; daemon=${OskAutoShow.binaryExists ? &quot;built&quot; : &quot;missing&quot;}&#x27;`; keys: dynamic (7741d8ac7243573d)
- L303 `+ &#x27; cursor=${root.wantsPenCursor ? (root.penThemeName \|\| &quot;pending&quot;) : &quot;off&quot;}&#x27;`; keys: dynamic (5d9bd6226cbb5de6)
- L304 `+ &#x27; parentTheme=${root.parentTheme}&#x27;`; keys: dynamic (28d06bd9089ccafb)
- L305 `+ &#x27; buttons=[${root.buttonActions.join(&quot;, &quot;)}]&#x27;`; keys: dynamic (796958535105e309)
- L306 `+ &#x27; lastButton=${root.lastButtonSeen}&#x27;`; keys: dynamic (3c80f7b8952d64b5)
- L307 `+ (root.cursorError.length &gt; 0 ? &#x27; error=${root.cursorError}&#x27; : &quot;&quot;);`; keys: dynamic (27565b624ac4e8cc)

### qml/services/PhoneAlarmService.qml

- L86 `+ &quot;/Alarm\\{[0-9a-f]+ type / { pkg = $NF; sub(/\\}$/, \&quot;\&quot;, pkg); when = \&quot;\&quot;;&quot;`; keys: dynamic (7f32e152a3b941ce)
- L88 `+ &quot; /^ *Alarm clock:/ { print pkg, when } END { print \&quot;ok\&quot; }&#x27;&quot;`; keys: dynamic (b77a191f29d3f7af)
- L261 `IpcHandler {`; keys: dynamic (5d657890f84f829b)
- L274 `+ &#x27; \| pkg ${root.nextPkg \|\| &quot;-&quot;} \| raw ${rawStr}&#x27;`; keys: dynamic (9de3ba02e4cef88b)
- L275 `+ &#x27; \| source ${root.linkSource ? &quot;iiLink&quot; : &quot;adb&quot;} \| reachable ${root.reachable}&#x27;`; keys: dynamic (b2e3ae857a47b78d)
- L276 `+ &#x27; \| ringing ${root.ringing} \| mismatch ${root.mismatch} \| notifications ${KdeConnectService.notificationCount}&#x27;`; keys: dynamic (30cd8200a9086ea6)
- L277 `+ &#x27; \| newest ${Array.from(KdeConnectService.notifications ?? []).slice().sort((a, b) =&gt; (b.time \|\| 0) - (a.time \|\| 0))`; keys: dynamic (d3e18e93180a3a59)

### qml/services/PhoneCallService.qml

- L375 `IpcHandler {`; keys: dynamic (2c72e483a821d716)

### qml/services/PhoneCameraService.qml

- L546 `IpcHandler {`; keys: dynamic (09798e043aa7c25f)

### qml/services/PhoneContactsService.qml

- L248 `IpcHandler {`; keys: dynamic (bc540eb14aaf4ebf)

### qml/services/PhoneGalleryService.qml

- L927 `IpcHandler {`; keys: dynamic (b73890e5b71a9649)

### qml/services/PhoneMicService.qml

- L521 `IpcHandler {`; keys: dynamic (e09138477e8469c7)

### qml/services/PhoneMirrorService.qml

- L348 `+ &#x27;hl.dispatch(hl.dsp.window.resize({window=w,x=${rw},y=${rh},exact=true})) &#x27;`; keys: dynamic (23d15035a994759b)
- L349 `+ &#x27;hl.dispatch(hl.dsp.window.move({window=w,x=lx+${rx},y=ly+${ry},exact=true})) &#x27;`; keys: dynamic (0207b99a343eb466)
- L350 `+ &#x27;if not w.pinned then hl.dispatch(hl.dsp.window.pin({window=w})) end &#x27;`; keys: dynamic (7e7b000116ca1381)
- L351 `+ &#x27;hl.dispatch(hl.dsp.window.set_prop({window=w,rounding=${Math.max(0, root.cornerRadius)}})) &#x27;;`; keys: dynamic (179fb296a523a613)
- L381 `+ &#x27;if w.pinned then hl.dispatch(hl.dsp.window.pin({window=w})) end &#x27;`; keys: dynamic (d8520ffd489aee69)
- L382 `+ &#x27;hl.dispatch(hl.dsp.window.move({window=w,x=${root.parkCoordinate},y=${root.parkCoordinate},exact=true})) &#x27;;`; keys: dynamic (99d5b1007e640dfb)
- L415 `+ &#x27;hl.dispatch(hl.dsp.window.move({window=w,workspace=ws,follow=false})) end &#x27;;`; keys: dynamic (af94181bec8ae184)

### qml/services/PhoneScreenService.qml

- L237 `+ &#x27;pactl load-module module-null-sink sink_name=${root.audioSink} rate=48000 channels=2 sink_properties=device.description=Phone &gt;/dev/null \|\| exit 1; &#x27;`; keys: dynamic (7eaf3b32156cc754)
- L238 `+ &#x27;pactl set-default-sink ${root.audioSink}; for i in $(pactl list short sink-inputs \| cut -f1); do pactl move-sink-input &quot;$i&quot; ${root.audioSink}; done; echo &quot;$prev&quot;&#x27;]`; keys: dynamic (295f9686ba721ef7)
- L1346 `IpcHandler {`; keys: dynamic (06e268b2dd12b58d)

### qml/services/PresetStore.qml

- L1008 `IpcHandler {`; keys: dynamic (380ac143f6c6e92b)

### qml/services/RemindersService.qml

- L946 `IpcHandler {`; keys: dynamic (8f589de92721e331)

### qml/services/RemindersSync.qml

- L215 `IpcHandler {`; keys: dynamic (2977b0b32aab082b)

### qml/services/ScreenTimeLimits.qml

- L908 `IpcHandler {`; keys: dynamic (583c9c1beed01ab4)

### qml/services/ShellUpdates.qml

- L400 `IpcHandler {`; keys: dynamic (0ed8d3a981631152)

### qml/services/SongRec.qml

- L136 `IpcHandler {`; keys: dynamic (184974a23c8f7b86)

### qml/services/SportsService.qml

- L1763 `IpcHandler {`; keys: dynamic (d92dd178d776c2a5)

### qml/services/TabletButtons.qml

- L299 `lines.push(&#x27;hl.bind(&quot;${combo}&quot;, hl.dsp.event(&quot;iitablet,${kind},${slot}&quot;), &#x27;`; keys: ${COMBO} (72b7cae30c680fde)
- L300 `+ &#x27;{ description = &quot;Tablet: ${kind} button ${slot + 1}&quot; })&#x27;);`; keys: dynamic (5df6101cc3d536d3)
- L422 `IpcHandler {`; keys: dynamic (cdfde609441a9e82)
- L466 `+ &#x27; driver=${root._appliedSignature} otd=${root.otdRunning ? &quot;running&quot; : &quot;stopped&quot;}&#x27;`; keys: dynamic (470ad572ee93427a)
- L467 `+ &#x27; tablet=${root.tablet?.name ?? &quot;none&quot;} last=${root.lastPressKind}:${root.lastPressSlot}&#x27;`; keys: dynamic (afc815311aff931b)
- L468 `+ &#x27; scrollHelper=${scrollProc.running ? &quot;running&quot; : &quot;off&quot;}&#x27;`; keys: dynamic (978e66f6dbd8a8a8)
- L469 `+ (root.scrollError.length &gt; 0 ? &#x27; scrollError=${root.scrollError}&#x27; : &quot;&quot;)`; keys: dynamic (8500be6e41932a2e)
- L470 `+ (root.applyError.length &gt; 0 ? &#x27; error=${root.applyError}&#x27; : &quot;&quot;);`; keys: dynamic (6ed820e06824d9af)

### qml/services/Teleprompter.qml

- L389 `IpcHandler {`; keys: dynamic (02562a1b2b0f9aba)

### qml/services/ThemePreviewCache.qml

- L219 `+ &#x27;venv=&quot;\${ILLOGICAL_IMPULSE_VIRTUAL_ENV:-\${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/.venv}&quot;; &#x27;`; keys: dynamic (76cd522f06a0a8d9)
- L221 `+ &#x27;token=${PreviewLogic.shellQuote(token)}; tok=$(cat &quot;$token&quot; 2&gt;/dev/null \|\| echo 0); &#x27;`; keys: dynamic (bc8211ca90f546ed)
- L222 `+ &#x27;exec python3 ${PreviewLogic.shellQuote(script)} --path ${PreviewLogic.shellQuote(wallpaper)} &#x27;`; keys: dynamic (56023509c0695dee)
- L223 `+ &#x27;--mode ${mode} --termscheme ${PreviewLogic.shellQuote(termscheme)} --blend_bg_fg &#x27;`; keys: dynamic (bc1e6afe0459c34c)
- L224 `+ &#x27;--all-previews ${PreviewLogic.shellQuote(out)} &#x27;`; keys: dynamic (9f2bba54e3106f62)

### qml/services/TilingAssistant.qml

- L1045 `GlobalShortcut {`; keys: dynamic (c181c7b27b8ad19b)
- L1069 `GlobalShortcut {`; keys: dynamic (3fedfaff1dfad90e)
- L1096 `delegate: GlobalShortcut {`; keys: dynamic (3d0085a186d77db9)
- L1112 `GlobalShortcut {`; keys: dynamic (a14132b6ee4623ab)
- L1118 `GlobalShortcut {`; keys: dynamic (54c89f86d5c2e60a)

### qml/services/TimerService.qml

- L413 `+ &quot;try:\n data=json.load(open(path))\nexcept FileNotFoundError:\n data={&#x27;version&#x27;:1}\nexcept Exception:\n sys.exit(0)\n&quot;`; keys: dynamic (546d7840b5bdb5bc)
- L537 `IpcHandler {`; keys: dynamic (a78b94437e0632be)

### qml/services/TouchGestureService.qml

- L1155 `IpcHandler {`; keys: dynamic (248d68cb3aeb367b)

### qml/services/TypeToSearch.qml

- L288 `delegate: GlobalShortcut {`; keys: dynamic (cb963862a724f9b4)

### qml/services/Upscayl.qml

- L258 `IpcHandler {`; keys: dynamic (15162b4530bbb2e5)

### qml/services/Wallpapers.qml

- L770 `IpcHandler {`; keys: dynamic (e368746f91a014d6)

### qml/services/WindowSwitcher.qml

- L763 `delegate: GlobalShortcut {`; keys: dynamic (617546a19b6a8cd1)
- L801 `return &#x27;hl.bind(&quot;ALT + ${key}&quot;, function() __ii_alt_tab_key(&quot;${key}&quot;) end, { repeating = true })&#x27;;`; keys: ALT+${KEY} (aad0d0b03892761b)
- L862 `hl.bind(k, function() __ii_alt_tab_key(k) end, { repeating = true })`; keys: dynamic (32bce699517cdcfa)
- L863 `hl.bind(&quot;SHIFT + &quot; .. k, function() __ii_alt_tab_key(k) end, { repeating = true })`; keys: SHIFT (5d5d966ff5acbf49)
- L878 `hl.bind(k, release, { release = true, ignore_mods = true, transparent = true, non_consuming = true, description = &quot;${root.bindTag}&quot; })`; keys: ${ROOT.BINDTAG} (a9daa433af3eba1f)
- L881 `hl.bind(&quot;Return&quot;, finish(&quot;Commit&quot;), { ignore_mods = true })`; keys: RETURN (650804172b7d88c9)
- L882 `hl.bind(&quot;KP_Enter&quot;, finish(&quot;Commit&quot;), { ignore_mods = true })`; keys: KP_ENTER (0c42d4aeb1332a11)
- L883 `hl.bind(&quot;Delete&quot;, function() g(&quot;Close&quot;) end, { ignore_mods = true })`; keys: DELETE (2d8b4d1b89b7ba02)
- L884 `hl.bind(&quot;BackSpace&quot;, back, { ignore_mods = true, repeating = true })`; keys: BACKSPACE (67ef2482c6ec5dad)
- L886 `hl.bind(k, function() g(k) end, { ignore_mods = true, repeating = true })`; keys: dynamic (51b26713a698ef4c)
- L888 `hl.bind(&quot;Home&quot;, function() g(&quot;Home&quot;) end, { ignore_mods = true })`; keys: HOME (5bd8e8b8fbb57b53)
- L889 `hl.bind(&quot;End&quot;, function() g(&quot;End&quot;) end, { ignore_mods = true })`; keys: END (2da3915e5b66a255)
- L890 `hl.bind(&quot;mouse_down&quot;, function() g(&quot;Next&quot;) end, { ignore_mods = true })`; keys: MOUSE_DOWN (16f787baac38bf84)
- L891 `hl.bind(&quot;mouse_up&quot;, function() g(&quot;Prev&quot;) end, { ignore_mods = true })`; keys: MOUSE_UP (e5ece8414c669340)
- L895 `hl.bind(k, release, { release = true, ignore_mods = true, non_consuming = true })`; keys: dynamic (f92d5f6f5fef78ac)
- L897 `hl.bind(&quot;Escape&quot;, escape, { ignore_mods = true })`; keys: ESCAPE (712fb892f2a8a289)
- L900 `hl.bind(&quot;ALT + &quot; .. k, function() __ii_alt_tab_key(k) end, { repeating = true })`; keys: ALT (bd70d796c3ed2747)
- L901 `hl.bind(&quot;ALT + SHIFT + &quot; .. k, function() __ii_alt_tab_key(k) end, { repeating = true })`; keys: ALT+SHIFT (d1e3a53a2548d228)
- L904 `hl.bind(&quot;ALT + code:&quot; .. d[2], digit(d[1]), { repeating = true })`; keys: ALT+CODE: (706bd182fb929e0e)
- L905 `hl.bind(&quot;ALT + SHIFT + code:&quot; .. d[2], digit(d[1]), { repeating = true })`; keys: ALT+SHIFT+CODE: (71256b429c64e672)
- L907 `hl.bind(&quot;catchall&quot;, function() end, { ignore_mods = true })`; keys: CATCHALL (eb9995ae37c23a3c)
- L910 `hl.bind(&quot;Escape&quot;, finish(&quot;Cancel&quot;), { ignore_mods = true })`; keys: ESCAPE (660e6eac84cc0357)
- L912 `hl.bind(&quot;Tab&quot;, function() g(&quot;Next&quot;) end, { repeating = true })`; keys: TAB (cf1e1ffca5e3cc40)
- L913 `hl.bind(&quot;SHIFT + Tab&quot;, function() g(&quot;Prev&quot;) end, { repeating = true })`; keys: SHIFT+TAB (fba6042b6af4b8e6)
- L915 `hl.bind(&quot;code:&quot; .. d[2], digit(d[1]), { repeating = true })`; keys: CODE: (299066982d2ce84e)
- L916 `hl.bind(&quot;SHIFT + code:&quot; .. d[2], digit(d[1]), { repeating = true })`; keys: SHIFT+CODE: (0a6a6462ea707983)
- L918 `hl.bind(&quot;catchall&quot;, function() end, { ignore_mods = true })`; keys: CATCHALL (fed747e1f5aa8558)
- L934 `hl.bind(k, release, { release = true, ignore_mods = true, transparent = true, non_consuming = true, description = &quot;${root.bindTag}&quot; })`; keys: ${ROOT.BINDTAG} (f5ea9d1cf0b10c2a)
- L938 `hl.bind(k, release, { release = true, ignore_mods = true, non_consuming = true })`; keys: dynamic (4f14bad48e9012ef)
- L946 `hl.bind(&quot;mouse_down&quot;, function() __ii_alt_tab_g(&quot;Next&quot;) end, { ignore_mods = true })`; keys: MOUSE_DOWN (9e13365107c8aad5)
- L947 `hl.bind(&quot;mouse_up&quot;, function() __ii_alt_tab_g(&quot;Prev&quot;) end, { ignore_mods = true })`; keys: MOUSE_UP (dfb6823455c1ccf1)
- L965 `lines.push(&#x27;hl.bind(&quot;ALT + ${key}&quot;, function() hl.dispatch(hl.dsp.submap(&quot;${S}&quot;)); __ii_alt_tab_q = 0; __ii_alt_tab_key(&quot;${key}&quot;) end, { description = &quot;${root.bindTag}&quot; })&#x27;);`; keys: ALT+${KEY} (73d724457fcd3a51)
- L1011 `hl.bind(&quot;ALT + Tab&quot;, ${enter(&quot;Next&quot;)}, { description = &quot;${root.bindDescription}&quot; })`; keys: ALT+TAB (7c360711ac5bea57)
- L1012 `hl.bind(&quot;ALT + SHIFT + Tab&quot;, ${enter(&quot;Prev&quot;)}, { description = &quot;${root.bindDescriptionBack}&quot; })`; keys: ALT+SHIFT+TAB (30e0b7f55b001cf4)
- L1015 `hl.bind(&quot;ALT + Tab&quot;, ${inside(&quot;Next&quot;)}, { repeating = true })`; keys: ALT+TAB (fae77dc35d19b02a)
- L1016 `hl.bind(&quot;ALT + SHIFT + Tab&quot;, ${inside(&quot;Prev&quot;)}, { repeating = true })`; keys: ALT+SHIFT+TAB (73fba4e042df2f2e)
- L1022 `hl.bind(&quot;ALT + ${K}&quot;, ${enter(&quot;SameNext&quot;)}, { description = &quot;${root.bindDescriptionSame}&quot; })`; keys: ALT+${K} (5302abdc39a435ae)
- L1023 `hl.bind(&quot;ALT + SHIFT + ${K}&quot;, ${enter(&quot;SamePrev&quot;)}, { description = &quot;${root.bindDescriptionSameBack}&quot; })`; keys: ALT+SHIFT+${K} (3bc75ac05e28f709)
- L1025 `hl.bind(&quot;ALT + ${K}&quot;, ${inside(&quot;SameNext&quot;)}, { repeating = true })`; keys: ALT+${K} (ecbe477e816ec4d3)
- L1026 `hl.bind(&quot;ALT + SHIFT + ${K}&quot;, ${inside(&quot;SamePrev&quot;)}, { repeating = true })`; keys: ALT+SHIFT+${K} (91e594ba1ac26e38)
- L1041 `bind =&gt; Number(bind.keycode ?? 0) === 49 \|\| [&quot;grave&quot;, &quot;twosuperior&quot;, &quot;dead_grave&quot;].includes(String(bind.key ?? &quot;&quot;)),`; keys: &gt; NUMBER(BIND.KEYCODE ?? 0) === 49 \|\| [&quot;GRAVE&quot;+&quot;TWOSUPERIOR&quot; (91913a4ee5a28b8b)

### qml/services/XdgDesktopPortal.qml

- L287 `+ &quot;[ -f \&quot;$portal\&quot; ] \|\| continue; id=${portal##*/}; id=${id%.portal}; &quot;`; keys: dynamic (5061c556bd6b1758)

### qml/services/modes/conditions/ShortcutCondition.qml

- L15 `readonly property GlobalShortcut shortcut: GlobalShortcut {`; keys: dynamic (482afa2b136aa376)

### qml/apps/calendar.qml

- L291 `IpcHandler {`; keys: dynamic (e73805039ec9b6e1)

### qml/apps/clock.qml

- L50 `IpcHandler {`; keys: dynamic (d843ac494f228b1e)

### qml/apps/email.qml

- L72 `IpcHandler {`; keys: dynamic (7340c50fe6b64939)

### qml/apps/filemanager.qml

- L197 `IpcHandler {`; keys: dynamic (3686ee7f21ca2ded)
- L280 `Shortcut { sequence: &quot;Ctrl+T&quot;; onActivated: store.newTab(&quot;home&quot;) }`; keys: CTRL+T (b8c89d01cf6f32df)
- L281 `Shortcut { sequence: &quot;Ctrl+Shift+T&quot;; onActivated: store.reopenClosedTab() }`; keys: CTRL+SHIFT+T (b49687233cf7f018)
- L282 `Shortcut { sequence: &quot;Ctrl+W&quot;; onActivated: store.closeTab(store.activeTabId) }`; keys: CTRL+W (47e3a3bafca76a21)
- L283 `Shortcut { sequence: &quot;Ctrl+Tab&quot;; onActivated: store.cycleTab(1) }`; keys: CTRL+TAB (8d8aec209bbdc407)
- L284 `Shortcut { sequence: &quot;Ctrl+Shift+Tab&quot;; onActivated: store.cycleTab(-1) }`; keys: CTRL+SHIFT+TAB (f0e49b0994e8af0b)
- L285 `Shortcut { sequence: &quot;Ctrl+Backtab&quot;; onActivated: store.cycleTab(-1) }`; keys: CTRL+BACKTAB (cba65243f054d85e)
- L286 `Shortcut { sequence: &quot;Ctrl+PgDown&quot;; onActivated: store.cycleTab(1) }`; keys: CTRL+PGDOWN (2ef2e42c726b3263)
- L287 `Shortcut { sequence: &quot;Ctrl+PgUp&quot;; onActivated: store.cycleTab(-1) }`; keys: CTRL+PGUP (f89bb1b61cff158c)
- L288 `Shortcut { sequence: &quot;Alt+1&quot;; onActivated: store.switchTabIndex(1) }`; keys: ALT+1 (3ca180dcad068cf7)
- L289 `Shortcut { sequence: &quot;Alt+2&quot;; onActivated: store.switchTabIndex(2) }`; keys: ALT+2 (7ed62476403c171f)
- L290 `Shortcut { sequence: &quot;Alt+3&quot;; onActivated: store.switchTabIndex(3) }`; keys: ALT+3 (6254067ea60424ed)
- L291 `Shortcut { sequence: &quot;Alt+4&quot;; onActivated: store.switchTabIndex(4) }`; keys: ALT+4 (7db47d0a69efef14)
- L292 `Shortcut { sequence: &quot;Alt+5&quot;; onActivated: store.switchTabIndex(5) }`; keys: ALT+5 (a5c72bd53011ca77)
- L293 `Shortcut { sequence: &quot;Alt+6&quot;; onActivated: store.switchTabIndex(6) }`; keys: ALT+6 (8df04c90b5df6293)
- L294 `Shortcut { sequence: &quot;Alt+7&quot;; onActivated: store.switchTabIndex(7) }`; keys: ALT+7 (4c6452f735b29bce)
- L295 `Shortcut { sequence: &quot;Alt+8&quot;; onActivated: store.switchTabIndex(8) }`; keys: ALT+8 (74a4865a2af51190)
- L296 `Shortcut { sequence: &quot;Alt+9&quot;; onActivated: store.switchTabIndex(9) }`; keys: ALT+9 (0bc1486e92ce3055)
- L298 `Shortcut { sequence: &quot;Ctrl+F&quot;; onActivated: toolbar.focusSearch() }`; keys: CTRL+F (756e1fee4c6202b2)
- L299 `Shortcut { sequence: &quot;Ctrl+L&quot;; onActivated: toolbar.focusBreadcrumbEdit() }`; keys: CTRL+L (2cc61cbd00fd84d3)
- L300 `Shortcut { sequence: &quot;Alt+Left&quot;; onActivated: store.back() }`; keys: ALT+LEFT (f978104b34416fff)
- L301 `Shortcut { sequence: &quot;Alt+Right&quot;; onActivated: store.forward() }`; keys: ALT+RIGHT (745c4a8c5c85e99d)
- L302 `Shortcut { sequence: &quot;Alt+Up&quot;; onActivated: store.up() }`; keys: ALT+UP (9ab25aec39296f0a)
- L303 `Shortcut { sequence: &quot;Alt+Home&quot;; onActivated: store.navigate(&quot;home&quot;) }`; keys: ALT+HOME (f483ff4d80e966a1)
- L304 `Shortcut { sequence: &quot;Ctrl+H&quot;; onActivated: { store.showHidden = !store.showHidden; store.scheduleSave(); } }`; keys: CTRL+H (79bec0f727c265c1)
- L305 `Shortcut { sequence: &quot;Ctrl+B&quot;; onActivated: store.toggleSidebar() }`; keys: CTRL+B (9c90eb8020ff5266)
- L306 `Shortcut { sequence: &quot;Ctrl+I&quot;; onActivated: store.toggleDetailsPanel() }`; keys: CTRL+I (1e4434990d3efb22)
- L307 `Shortcut { sequence: &quot;Alt+Return&quot;; onActivated: store.toggleDetailsPanel() }`; keys: ALT+RETURN (2a8ce2457eea45c3)
- L308 `Shortcut { sequence: &quot;Ctrl+,&quot;; onActivated: store.navigate(&quot;settings&quot;) }`; keys: CTRL+COMMA (5f3868326d07b7de)
- L309 `Shortcut { sequence: &quot;F3&quot;; onActivated: store.toggleSplit() }`; keys: F3 (1a7b17aa0678e6e3)
- L310 `Shortcut { sequence: &quot;F5&quot;; onActivated: { const fv = panesHost.activeFolderView(); if (fv) fv.reload(true); } }`; keys: F5 (72de64c66525803b)
- L311 `Shortcut { sequence: &quot;F6&quot;; onActivated: store.toggleFocusOtherPane() }`; keys: F6 (20fc9abfaeb0caee)
- L312 `Shortcut {`; keys: dynamic (0a969bab7f771e4c)
- L313 `sequence: &quot;F4&quot;`; keys: F4 (339d055265279d81)
- L322 `Shortcut {`; keys: dynamic (a1ab7b4f7528662f)
- L323 `sequence: &quot;Ctrl+Shift+C&quot;`; keys: CTRL+SHIFT+C (09d0faa9e02ae876)
- L334 `Shortcut { sequence: &quot;Ctrl+1&quot;; enabled: root.fileShortcutsEnabled; onActivated: store.setPane({ view: &quot;grid&quot; }) }`; keys: CTRL+1 (4f4c39c80865a120)
- L335 `Shortcut { sequence: &quot;Ctrl+2&quot;; enabled: root.fileShortcutsEnabled; onActivated: store.setPane({ view: &quot;list&quot; }) }`; keys: CTRL+2 (664d5c53bed29a0e)
- L336 `Shortcut { sequence: &quot;Ctrl++&quot;; enabled: root.fileShortcutsEnabled; onActivated: store.adjustTileSize(24) }`; keys: CTRL (739747d21c0177a0)
- L337 `Shortcut { sequence: &quot;Ctrl+=&quot;; enabled: root.fileShortcutsEnabled; onActivated: store.adjustTileSize(24) }`; keys: CTRL+= (9453fd52d65d7cd1)
- L338 `Shortcut { sequence: &quot;Ctrl+-&quot;; enabled: root.fileShortcutsEnabled; onActivated: store.adjustTileSize(-24) }`; keys: CTRL+- (5019400eeb3fdfaa)
- L339 `Shortcut { sequence: &quot;Ctrl+0&quot;; enabled: root.fileShortcutsEnabled; onActivated: store.adjustTileSize(0) }`; keys: CTRL+0 (6080155abd2c09f7)
- L342 `Shortcut {`; keys: dynamic (a247b3e0ccce1c2e)
- L343 `sequence: &quot;Ctrl+Z&quot;`; keys: CTRL+Z (2118e2daedceb3c1)
- L347 `Shortcut {`; keys: dynamic (79d3bbb8166453cd)
- L348 `sequence: &quot;Ctrl+R&quot;`; keys: CTRL+R (f6b8c48d8552c6a2)
- L357 `Shortcut {`; keys: dynamic (5ac13692f83868d2)
- L358 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (b54e1a5e4560f698)
- L367 `Shortcut {`; keys: dynamic (b8c86b146c6133ea)
- L368 `sequence: &quot;Ctrl+S&quot;`; keys: CTRL+S (92ea63406c6af4d0)
- L372 `Shortcut {`; keys: dynamic (df01987253b7ba5f)
- L373 `sequence: &quot;Delete&quot;`; keys: DELETE (4e42946abdca7cbc)

### qml/apps/files.qml

- L31 `IpcHandler {`; keys: dynamic (0f6dd7a7a3e5b124)

### qml/apps/gallery.qml

- L130 `IpcHandler {`; keys: dynamic (91ca8403adfe1cc1)
- L170 `Shortcut {`; keys: dynamic (705c8d6afe348349)
- L171 `sequence: &quot;/&quot;`; keys: / (3e4be4ad9a7d69a1)
- L176 `Shortcut {`; keys: dynamic (077bbf104898146e)
- L177 `sequence: &quot;Escape&quot;`; keys: ESCAPE (a5b369ae1d944599)

### qml/apps/modules/common/Config.qml

- L63 `+ &quot;try:\n    data = json.load(open(f))\nexcept (OSError, ValueError):\n    data = {}\n&quot;`; keys: dynamic (7e190c1851372425)
- L65 `+ &quot;for k in keys[:-1]:\n    if not isinstance(node.get(k), dict):\n        node[k] = {}\n    node = node[k]\n&quot;`; keys: dynamic (b026556491ed4c19)

### qml/apps/services/EmailService.qml

- L311 `IpcHandler {`; keys: dynamic (b0c77fe6cdd80f74)

### qml/extras/Main.qml

- L378 `IpcHandler {`; keys: dynamic (cd27b1cd7b6acf23)

### qml/modules/common/idleDim/IdleDim.qml

- L45 `IpcHandler {`; keys: dynamic (20258d2abbfd3c1d)

### qml/modules/common/onScreenKeyboard/OnScreenKeyboard.qml

- L169 `IpcHandler {`; keys: dynamic (23ef7fa920627c30)
- L185 `GlobalShortcut {`; keys: dynamic (6597dbbfe5ace618)
- L194 `GlobalShortcut {`; keys: dynamic (b99f613507e26d9e)
- L203 `GlobalShortcut {`; keys: dynamic (76722e236f5fd9c3)

### qml/modules/ii/background/BackgroundRoot.qml

- L989 `GlobalShortcut {`; keys: dynamic (342c7c0f4b3e7377)

### qml/modules/ii/cheatsheet/commands/CheatsheetCommands.qml

- L182 `Shortcut {`; keys: dynamic (b51ccdffedc63d09)
- L184 `sequence: &quot;Ctrl+F&quot;`; keys: CTRL+F (a4d9515e39c15292)
- L187 `Shortcut {`; keys: dynamic (8d38f09b29b237c0)
- L189 `sequence: &quot;Ctrl+N&quot;`; keys: CTRL+N (15bc07e14f2f85d7)
- L192 `Shortcut {`; keys: dynamic (e238d519471b28fd)
- L194 `sequence: &quot;Ctrl+I&quot;`; keys: CTRL+I (9bd093feb4bc9cfa)
- L197 `Shortcut {`; keys: dynamic (22593a17c17db01f)
- L199 `sequence: &quot;Down&quot;`; keys: DOWN (0d371aa9728df8c6)
- L202 `Shortcut {`; keys: dynamic (1b71db60ce4ec943)
- L204 `sequence: &quot;Up&quot;`; keys: UP (d2fc3eaf864b930d)
- L207 `Shortcut {`; keys: dynamic (592f4e2cfe074144)
- L209 `sequences: [&quot;Ctrl+Return&quot;, &quot;Ctrl+Enter&quot;]`; keys: CTRL+RETURN / CTRL+ENTER (29d8558d21bef30a)
- L212 `Shortcut {`; keys: dynamic (d0e39caf17380b94)
- L214 `sequence: &quot;Ctrl+E&quot;`; keys: CTRL+E (d0ce3cc65b76db55)
- L217 `Shortcut {`; keys: dynamic (066ef2d025f128fe)
- L219 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (05727018ace1915a)
- L225 `Shortcut {`; keys: dynamic (f8bea04bd6b8a991)
- L227 `sequence: &quot;Escape&quot;`; keys: ESCAPE (3d7aeaa42f4750c8)
- L248 `Shortcut {`; keys: dynamic (2d704e8938159948)
- L250 `sequences: [&quot;Alt+&quot; + (tagShortcut.index + 1), &quot;Alt+&quot; + tagShortcut.shiftedDigits[tagShortcut.index]]`; keys: ALT / ALT (66e65db9a255199d)
- L1018 `Shortcut {`; keys: dynamic (286df4afc479ffab)
- L1020 `sequence: &quot;Down&quot;`; keys: DOWN (471251e214a86fee)
- L1023 `Shortcut {`; keys: dynamic (78474475ddb9ef41)
- L1025 `sequence: &quot;Up&quot;`; keys: UP (ebb1932ac3a7bddc)
- L1028 `Shortcut {`; keys: dynamic (d2fcdb1ccdc0d24f)
- L1030 `sequences: [&quot;Ctrl+Return&quot;, &quot;Ctrl+Enter&quot;]`; keys: CTRL+RETURN / CTRL+ENTER (e5a4c5f58be7780f)

### qml/modules/ii/cheatsheet/commands/CommandForm.qml

- L121 `Shortcut {`; keys: dynamic (e4c3ddf3b7824fd7)
- L123 `sequences: [&quot;Ctrl+Return&quot;, &quot;Ctrl+Enter&quot;]`; keys: CTRL+RETURN / CTRL+ENTER (dfdcaefe7831f5f9)
- L126 `Shortcut {`; keys: dynamic (7768fb5d4147b188)
- L128 `sequence: &quot;Escape&quot;`; keys: ESCAPE (7f52d9da1500d37e)

### qml/modules/ii/clock/ClockApp.qml

- L81 `GlobalShortcut {`; keys: dynamic (41659cb64b217d71)
- L87 `GlobalShortcut {`; keys: dynamic (1ce02911344d4d21)
- L93 `GlobalShortcut {`; keys: dynamic (0d3bf29797839d32)
- L99 `IpcHandler {`; keys: dynamic (0f369c8f1e9eef0f)

### qml/modules/ii/health/HealthApp.qml

- L79 `GlobalShortcut {`; keys: dynamic (b796ad2d99544d5a)
- L85 `GlobalShortcut {`; keys: dynamic (62331807767b5b77)
- L91 `IpcHandler {`; keys: dynamic (462f1bb8cee0f23d)

### qml/modules/ii/health/tabs/CrashesTab.qml

- L673 `+ &#x27; &lt;font color=&quot;${frame.own ? ClockStyle.colOnErrorContainer : ClockStyle.colSubtext}&quot;&gt;· ${frame.modelData.module ?? &quot;&quot;}&lt;/font&gt;&#x27;`; keys: dynamic (adaf652a0e2edfd7)

### qml/modules/ii/health/tabs/SystemTab.qml

- L83 `+ (top.length &gt; 0 ? Translation.tr(&quot;Slowest: %1.&quot;).arg(top.map(u =&gt; &#x27;${u.unit} ${HealthText.seconds(u.ms)}&#x27;).join(&quot;, &quot;)) : &quot;&quot;),`; keys: dynamic (3cbfc70669585bd1)

### qml/modules/ii/liveDraw/LiveDrawOverlay.qml

- L35 `GlobalShortcut {`; keys: dynamic (9b2990dc912cadc5)
- L41 `GlobalShortcut {`; keys: dynamic (166426398fcb92d6)
- L47 `GlobalShortcut {`; keys: dynamic (f310ac7a86c66fd3)
- L61 `IpcHandler {`; keys: dynamic (cbc269a9b48225ad)

### qml/modules/ii/modes/forms/TriggerShortcut.qml

- L110 `text: &#x27;hl.bind(&quot;SUPER + SHIFT + R&quot;, hl.dsp.global(&quot;${form.globalName}&quot;))\n&#x27;`; keys: SUPER+SHIFT+R (c26c88a342107926)
- L111 `+ &#x27;bind = SUPER SHIFT, R, global, ${form.globalName}&#x27;`; keys: dynamic (1d377c00e6b3324b)

### qml/modules/ii/notes/NotesApp.qml

- L82 `GlobalShortcut {`; keys: dynamic (1f219b9ebdf7d1f7)
- L88 `GlobalShortcut {`; keys: dynamic (7c64de306e5b28d2)
- L94 `GlobalShortcut {`; keys: dynamic (cc96de1e21a73fbd)
- L100 `IpcHandler {`; keys: dynamic (14dd70eafa385756)

### qml/modules/ii/notes/NotesAppContent.qml

- L250 `Shortcut {`; keys: dynamic (f2ee1bd5eefd4be6)
- L251 `sequences: [&quot;Ctrl+N&quot;]`; keys: CTRL+N (ab91293a202540da)
- L256 `Shortcut {`; keys: dynamic (36f170f8456ae7bd)
- L257 `sequences: [&quot;Ctrl+F&quot;]`; keys: CTRL+F (d41e11ac6990f578)
- L262 `Shortcut {`; keys: dynamic (d144433b9bae6d6a)
- L263 `sequences: [&quot;Ctrl+Shift+F&quot;]`; keys: CTRL+SHIFT+F (66e7d089298a21fc)
- L268 `Shortcut {`; keys: dynamic (4d90db84722755b9)
- L269 `sequences: [&quot;Escape&quot;]`; keys: ESCAPE (e5cd0994fa061a80)

### qml/modules/ii/regionSelector/RegionSelection.qml

- L1039 `Shortcut {`; keys: dynamic (62a0607ce70b35ad)
- L1040 `sequence: &quot;Escape&quot;`; keys: ESCAPE (c4ba0464e25a18b8)
- L1044 `Shortcut {`; keys: dynamic (e14e2fbc7215d132)
- L1045 `sequence: &quot;Ctrl+Z&quot;`; keys: CTRL+Z (6803339d9bb991f9)

### qml/modules/ii/regionSelector/RegionSelector.qml

- L165 `IpcHandler {`; keys: dynamic (e133d7fa86c526ec)
- L197 `GlobalShortcut {`; keys: dynamic (9f66d6ac9deb39af)
- L202 `GlobalShortcut {`; keys: dynamic (2ff38b21275afeca)
- L207 `GlobalShortcut {`; keys: dynamic (ecffb93bab43596f)
- L212 `GlobalShortcut {`; keys: dynamic (646dc8322fdd40ea)
- L217 `GlobalShortcut {`; keys: dynamic (4f3671241cd3c7c7)

### qml/modules/ii/screenTranslator/ScreenTranslator.qml

- L43 `IpcHandler {`; keys: dynamic (2dcc999750cdef69)
- L51 `GlobalShortcut {`; keys: dynamic (b8d4cf496c15c578)

### qml/modules/ii/topLayer/TopLayerPanel.qml

- L427 `Shortcut {`; keys: dynamic (c21cc69afc8bf573)
- L428 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (9cc641f5dca70146)
- L432 `Shortcut {`; keys: dynamic (010aa6172945dfa4)
- L433 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (19db1228b29b1b6d)
- L437 `Shortcut {`; keys: dynamic (72e5d7efa237f20b)
- L438 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (0bddb149e6fdeabb)
- L1168 `Shortcut {`; keys: dynamic (df2e97f4bc45dd76)
- L1169 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (470592279f8fd3f8)
- L1173 `Shortcut {`; keys: dynamic (1b88b968bb4a7b8c)
- L1174 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (9abbf7e6a1e64a91)
- L1178 `Shortcut {`; keys: dynamic (0999c10938b91a95)
- L1179 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (b26a1397fccc158e)

### qml/modules/ii/topLayer/search/SearchDrop.qml

- L25 `IpcHandler {`; keys: dynamic (a6b6a3d0490cc78e)

### qml/modules/ii/vitals/VitalsApp.qml

- L74 `GlobalShortcut {`; keys: dynamic (89b49686585398cc)
- L80 `GlobalShortcut {`; keys: dynamic (2d42be1aff29a41c)
- L86 `IpcHandler {`; keys: dynamic (e0f85b71c1c3207a)

### qml/modules/tablet/hubMode/TabletHubMode.qml

- L153 `IpcHandler {`; keys: dynamic (75939c5b73cf2eca)

### qml/modules/tablet/liveDraw/TabletLiveDraw.qml

- L29 `IpcHandler {`; keys: dynamic (610630f23e6c0777)

### qml/modules/tablet/recents/TabletRecentCard.qml

- L124 `+ &#x27;&amp;&amp; dest=&quot;$dir/Screenshot_${stamp}.png&quot; &amp;&amp; mv &#x27;${tempPath}&#x27; &quot;$dest&quot; &#x27;`; keys: dynamic (8410c76699d43837)

### qml/modules/waffle/actionCenter/WaffleActionCenter.qml

- L73 `IpcHandler {`; keys: dynamic (29ed0b714f30dbda)
- L81 `GlobalShortcut {`; keys: dynamic (064e8fb29bd359f8)
- L88 `IpcHandler {`; keys: dynamic (3fb96d9f005e8b78)
- L96 `GlobalShortcut {`; keys: dynamic (61ed0fe59f25925e)

### qml/modules/waffle/notificationCenter/WaffleNotificationCenter.qml

- L71 `IpcHandler {`; keys: dynamic (95ba22b762d759dd)
- L79 `GlobalShortcut {`; keys: dynamic (42a6840b391a13f1)

### qml/modules/waffle/onScreenDisplay/WaffleOSD.qml

- L149 `IpcHandler {`; keys: dynamic (7fdfe89d581e97db)
- L157 `GlobalShortcut {`; keys: dynamic (a317d5ce1e484485)

### qml/modules/waffle/screenSnip/WScreenSnip.qml

- L61 `IpcHandler {`; keys: dynamic (e05a1d1b64c15b14)
- L81 `GlobalShortcut {`; keys: dynamic (b2c64f197d17603b)
- L86 `GlobalShortcut {`; keys: dynamic (43f7b203beeda38c)
- L91 `GlobalShortcut {`; keys: dynamic (6f114085b8ab5068)
- L96 `GlobalShortcut {`; keys: dynamic (f7cb174d1da425fa)
- L101 `GlobalShortcut {`; keys: dynamic (6c32fd3cb3a362ca)

### qml/modules/waffle/sessionScreen/WaffleSessionScreen.qml

- L73 `IpcHandler {`; keys: dynamic (5b2c52b00785f8f4)
- L89 `GlobalShortcut {`; keys: dynamic (957e2b96f6d0b487)
- L98 `GlobalShortcut {`; keys: dynamic (55cf5f8d08dfb189)
- L107 `GlobalShortcut {`; keys: dynamic (cf7afe39bd3c29b2)

### qml/modules/waffle/startMenu/WaffleStartMenu.qml

- L87 `IpcHandler {`; keys: dynamic (eab0e66bb995f297)
- L104 `GlobalShortcut {`; keys: dynamic (a17673b7bf57effd)
- L112 `GlobalShortcut {`; keys: dynamic (f3835b3922b57f89)
- L134 `GlobalShortcut {`; keys: dynamic (e16027ad57c7cba4)
- L143 `GlobalShortcut {`; keys: dynamic (cb94f2619011c53c)
- L152 `GlobalShortcut {`; keys: dynamic (e0db17212bd0f618)

### qml/modules/waffle/taskView/WaffleTaskView.qml

- L80 `IpcHandler {`; keys: dynamic (e549c38c809f31ba)
- L103 `GlobalShortcut {`; keys: dynamic (eeb00db371445301)

### qml/ryoku/StandaloneApps.qml

- L240 `IpcHandler {`; keys: dynamic (878f4fa6416f61e8)
- L260 `GlobalShortcut {`; keys: dynamic (b17c2b982b00d695)
- L266 `GlobalShortcut {`; keys: dynamic (8eec32b7415a27c3)
- L272 `IpcHandler {`; keys: dynamic (082dcb03e202fbaa)
- L292 `GlobalShortcut {`; keys: dynamic (068b7321ef200b42)
- L298 `GlobalShortcut {`; keys: dynamic (e06555477631fe29)
- L305 `IpcHandler {`; keys: dynamic (ea1acf75965c7be3)
- L365 `IpcHandler {`; keys: dynamic (c356caba8e6ac3a7)
- L381 `GlobalShortcut {`; keys: dynamic (7e2e230de11fc9de)
- L387 `GlobalShortcut {`; keys: dynamic (462a550cfe3f9745)
- L393 `GlobalShortcut {`; keys: dynamic (85696eeabcab3db1)
- L399 `IpcHandler {`; keys: dynamic (934b1823dc3519cc)
- L411 `GlobalShortcut {`; keys: dynamic (d95a85845d0cbde7)
- L417 `IpcHandler {`; keys: dynamic (805542f31151a042)
- L441 `GlobalShortcut {`; keys: dynamic (d53204694ba9c21a)
- L447 `GlobalShortcut {`; keys: dynamic (f30e3199502047c4)
- L453 `IpcHandler {`; keys: dynamic (63b07e5ebe2309dd)
- L477 `GlobalShortcut {`; keys: dynamic (833e45cac10096f6)
- L483 `IpcHandler {`; keys: dynamic (3734a25485e35d9d)
- L507 `GlobalShortcut {`; keys: dynamic (fef10d34fc1c91cc)
- L513 `GlobalShortcut {`; keys: dynamic (49ea2972e756ec3d)
- L519 `IpcHandler {`; keys: dynamic (d631dfe78d91e5b1)
- L535 `GlobalShortcut {`; keys: dynamic (0a7bdf3035d236fa)
- L541 `IpcHandler {`; keys: dynamic (b6efef5e4af716e0)
- L553 `GlobalShortcut {`; keys: dynamic (f7ae8bfb69091e1d)
- L559 `IpcHandler {`; keys: dynamic (3725968e9b134bbd)
- L571 `IpcHandler {`; keys: dynamic (8feac325b63d8205)
- L591 `GlobalShortcut {`; keys: dynamic (56a1e8027535afd9)
- L597 `GlobalShortcut {`; keys: dynamic (9d1a2502a8f67250)
- L603 `IpcHandler {`; keys: dynamic (4869689a49d1f1c5)
- L627 `GlobalShortcut {`; keys: dynamic (92448d57101b6a73)
- L633 `GlobalShortcut {`; keys: dynamic (3995debbb5b4dd98)
- L639 `GlobalShortcut {`; keys: dynamic (521bfbc2fd9bc4f4)
- L645 `IpcHandler {`; keys: dynamic (7edc69bc9cd9d82d)
- L683 `GlobalShortcut {`; keys: dynamic (e41eab284d6e8781)
- L689 `IpcHandler {`; keys: dynamic (9f43cf45a3488dd2)
- L709 `GlobalShortcut {`; keys: dynamic (e17abd5bcc270979)

### qml/apps/calendar/dashboard/spaces/SpaceSheet.qml

- L627 `+ (stepRow.modelData.taskId ? StudyService.linksOf({ type: &quot;task&quot;, id: stepRow.modelData.taskId }).filter(ref =&gt; ref.type !== &quot;space&quot;).length : 0))`; keys: dynamic (ca770bfebee0aabe)

### qml/modules/common/functions/devtools.js

- L19946 `out.push(&#x27;${indent}hl.bind(&quot;${hkbEscapeLuaString(combo)}&quot;, function() end${optsStr})&#x27;);`; keys: ${HKBESCAPELUASTRING(COMBO)} (df8466b4a01bfb62)
- L19951 `out.push(&#x27;${indent}hl.bind(&quot;${hkbEscapeLuaString(combo)}&quot;, ${actionRes.expr}${optsStr})&#x27;);`; keys: ${HKBESCAPELUASTRING(COMBO)} (731e453b1af8ee3d)
- L19954 `out.push(&#x27;${indent}-- hl.bind(&quot;${hkbEscapeLuaString(combo)}&quot;, &quot;${hkbEscapeLuaString(e.dispatcher)}&quot;${dispArg}${optsStr})&#x27;);`; keys: ${HKBESCAPELUASTRING(COMBO)} (ff2aeccfcce49b59)
- L20083 `error: &quot;No valid keybinds found. Use Lua hl.bind(...), hyprland.conf (bind = ...), or Super+Key: dispatcher [arg].&quot;`; keys: NO VALID KEYBINDS FOUND. USE LUA HL.BIND(...), HYPRLAND.CONF (BIND = ...), OR SUPER+KEY: DISPATCHER [ARG]. (fd3bc2dff54913c3)

### qml/modules/common/functions/packGlyph.js

- L34 `+ &#x27;&lt;rect width=&quot;192&quot; height=&quot;192&quot; fill=&quot;${color}&quot; mask=&quot;url(#iiGlyph)&quot;/&gt;&#x27;;`; keys: dynamic (6a68bb92c8629f5a)

### qml/modules/ii/cheatsheet/CheatsheetController.qml

- L27 `GlobalShortcut {`; keys: dynamic (b2952bdbc8f9c8c3)
- L35 `GlobalShortcut {`; keys: dynamic (eacb8cfc0c7e6b0f)
- L43 `GlobalShortcut {`; keys: dynamic (ec56570d6adcade0)

### qml/services/AppSearch.qml

- L30 `+ &#x27; bootSettled=${PanelSchedule.bootSettled} idle=${PanelSchedule.idle} hold=${PanelSchedule.hold}&#x27;`; keys: dynamic (88fb832750beb4f4)
- L31 `+ &#x27; waiting=${PanelSchedule.waiting.length} incubating=${PanelSchedule.incubatingCount}&#x27;`; keys: dynamic (0a6eb29d0a9fe6b3)
- L32 `+ &#x27; frameOwner=${PanelSchedule.frameOwner?.startupSurface ?? &quot;none&quot;} configReady=${Config.ready}&#x27;;`; keys: dynamic (d84d37e25c59639c)
- L134 `+ &#x27; XDG_DATA_DIRS=${JSON.stringify(Quickshell.env(&quot;XDG_DATA_DIRS&quot;) ?? &quot;&quot;)} HOME=${JSON.stringify(Quickshell.env(&quot;HOME&quot;) ?? &quot;&quot;)}&#x27;;`; keys: dynamic (5f39a20faa83f184)
- L158 `IpcHandler {`; keys: dynamic (5ea1e307d59a2879)
- L166 `+ &#x27; loadRequested=${root._loadRequested} frecency=${root.frecencySearch} sloppy=${root.sloppySearch}&#x27;`; keys: dynamic (1dd9a95993f9c5f2)
- L167 `+ &#x27; fuzzyThreshold=${root.fuzzyThreshold} relativeCutoff=${root.fuzzyRelativeCutoff} ${root._panelState()}&#x27;;`; keys: dynamic (7f13ba1438b5b1f6)
- L245 `+ &#x27; best=${rawFuzzy.length &gt; 0 ? rawFuzzy[0].score.toFixed(3) : &quot;-&quot;}&#x27;);`; keys: dynamic (30dd762224a0a705)
- L331 `+ &#x27; list=${root.list.length} hits=${results.length} top=${JSON.stringify(results.slice(0, 5).map(e =&gt; e.name))}&#x27;);`; keys: dynamic (3491f7154006b69d)

### qml/services/Hotspot.qml

- L308 `IpcHandler {`; keys: dynamic (9fc3f99e4b8ebc2b)

### qml/services/IiLinkUsbService.qml

- L159 `IpcHandler {`; keys: dynamic (b9f8615bbc23ff75)

### qml/services/ProgressService.qml

- L403 `IpcHandler {`; keys: dynamic (b48344bf5cb1178c)

### qml/services/SpaceSessions.qml

- L84 `IpcHandler {`; keys: dynamic (f2ab960a9225f81e)

### qml/services/WellbeingService.qml

- L83 `IpcHandler {`; keys: dynamic (855c7761ae29f4f3)

### qml/modules/common/utils/ScreenshotAction.qml

- L97 `+ &#x27;${cleanup}&#x27;];`; keys: dynamic (d2bad0e25ce361af)

### qml/services/Todo.qml

- L1044 `IpcHandler {`; keys: dynamic (2555e05700559b2c)

### qml/services/WidgetExtensionManager.qml

- L523 `IpcHandler {`; keys: dynamic (1b6b4d9a7662b495)

### qml/apps/calculator.qml

- L46 `IpcHandler {`; keys: dynamic (0850686ace68ad90)

### qml/apps/camera.qml

- L78 `IpcHandler {`; keys: dynamic (efd293b53849c89b)
- L329 `Shortcut { sequence: &quot;Space&quot;; onActivated: store.shutter() }`; keys: SPACE (e2c623f409e1518c)
- L330 `Shortcut { sequence: &quot;Return&quot;; onActivated: store.shutter() }`; keys: RETURN (ad1d9465dbf8ce26)
- L331 `Shortcut { sequence: &quot;Enter&quot;; onActivated: store.shutter() }`; keys: ENTER (a6e1b3e29d84a510)
- L332 `Shortcut { sequence: &quot;Escape&quot;; onActivated: root.handleEscape() }`; keys: ESCAPE (52ae68f64503baad)
- L333 `Shortcut { sequence: &quot;P&quot;; onActivated: store.setMode(&quot;photo&quot;) }`; keys: P (2f73fe7f0709a263)
- L334 `Shortcut { sequence: &quot;V&quot;; onActivated: store.setMode(&quot;video&quot;) }`; keys: V (1c3ba93b41bf65b9)
- L335 `Shortcut { sequence: &quot;T&quot;; onActivated: store.cycleTimer() }`; keys: T (0b8c0248a39be9c4)
- L336 `Shortcut { sequence: &quot;B&quot;; onActivated: store.toggleBurst() }`; keys: B (93c50e4923715c2a)
- L337 `Shortcut { sequence: &quot;G&quot;; onActivated: store.toggleGrid() }`; keys: G (e4ddbc54fcb95055)
- L338 `Shortcut { sequence: &quot;M&quot;; onActivated: store.toggleMirror() }`; keys: M (c0d71df5ffedba9b)
- L339 `Shortcut { sequence: &quot;F&quot;; onActivated: store.toggleFilterStrip() }`; keys: F (d2043f13d8f7090b)
- L340 `Shortcut { sequence: &quot;C&quot;; onActivated: if (!store.recording) store.cycleDevice() }`; keys: C (694e18211b147f4e)
- L341 `Shortcut { sequence: &quot;+&quot;; onActivated: store.zoomIn() }`; keys: dynamic (5d72b6d70ea9ea82)
- L342 `Shortcut { sequence: &quot;=&quot;; onActivated: store.zoomIn() }`; keys: = (bad7a64a330dae71)
- L343 `Shortcut { sequence: &quot;-&quot;; onActivated: store.zoomOut() }`; keys: - (d3c30a4d76cbf9e4)
- L344 `Shortcut { sequence: &quot;0&quot;; onActivated: store.resetZoom() }`; keys: 0 (c86436dfe032907a)
- L345 `Shortcut { sequence: &quot;Ctrl+,&quot;; onActivated: store.toggleSheet() }`; keys: CTRL+COMMA (646d3e601fd823ce)

### qml/apps/monitor.qml

- L41 `IpcHandler {`; keys: dynamic (589e7a025b049a38)

### qml/apps/monitor/MonitorAppContent.qml

- L18 `Shortcut {`; keys: dynamic (8467b3e6a4bb57be)
- L19 `sequences: [&quot;Ctrl+F&quot;]`; keys: CTRL+F (e22aa1f10df38a25)

### qml/apps/monitor/pages/HomePage.qml

- L889 `+ &#x27;C${f(e + a)},${f(h * 0.10)} ${f(e + a)},${f(h * 0.16)} ${f(e)},${f(h * 0.26)}&#x27;`; keys: dynamic (94cf25599e4e4c48)
- L890 `+ &#x27;S${f(e - a)},${f(h * 0.42)} ${f(e)},${f(h * 0.51)}&#x27;`; keys: dynamic (d484eba4abebe925)
- L891 `+ &#x27;S${f(e + a)},${f(h * 0.68)} ${f(e)},${f(h * 0.77)}&#x27;`; keys: dynamic (20a0523c9a23568e)
- L892 `+ &#x27;S${f(e - a * 0.75)},${f(h * 0.92)} ${f(e)},${f(h)}&#x27;`; keys: dynamic (402bee47814ef75a)
- L893 `+ &#x27;L${f(rB)},${f(h)}Q0,${f(h)} 0,${f(h - rB)}Z&#x27;;`; keys: dynamic (4a417329c27bd30f)

### qml/apps/music.qml

- L217 `IpcHandler {`; keys: dynamic (0462e9db2d355580)

### qml/apps/music/chrome/MusicShell.qml

- L175 `Shortcut {`; keys: dynamic (2cc0cdcd9b4a22f6)
- L176 `sequence: &quot;Ctrl+F&quot;`; keys: CTRL+F (a57fcab4f75e14aa)
- L180 `Shortcut {`; keys: dynamic (cbee56b0eae236c6)
- L181 `sequences: [&quot;F5&quot;, &quot;Ctrl+R&quot;]`; keys: F5 / CTRL+R (694532e1c5c5965f)
- L186 `Shortcut {`; keys: dynamic (1181f8572e2271df)
- L187 `sequence: &quot;Alt+Left&quot;`; keys: ALT+LEFT (524bf64ab2011a62)
- L191 `Shortcut {`; keys: dynamic (86c09c3cb42d38f1)
- L192 `sequence: &quot;Alt+Right&quot;`; keys: ALT+RIGHT (a72d5d84a5c933a1)
- L196 `Shortcut {`; keys: dynamic (c0ba4a9c665af2b3)
- L197 `sequence: &quot;Space&quot;`; keys: SPACE (a58cd13c29a77dba)
- L201 `Shortcut {`; keys: dynamic (c1d0433a69a18a66)
- L202 `sequence: &quot;Ctrl+Right&quot;`; keys: CTRL+RIGHT (0db1e3ceee296f55)
- L205 `Shortcut {`; keys: dynamic (f52bab4eccfe1d8d)
- L206 `sequence: &quot;Ctrl+Left&quot;`; keys: CTRL+LEFT (9d5d631d34ec9659)
- L209 `Shortcut {`; keys: dynamic (95f7b88387aeedda)
- L210 `sequence: &quot;Ctrl+Up&quot;`; keys: CTRL+UP (aaa011c49878f372)
- L213 `Shortcut {`; keys: dynamic (054004b42f06e720)
- L214 `sequence: &quot;Ctrl+Down&quot;`; keys: CTRL+DOWN (44515d9a77f3d385)
- L217 `Shortcut {`; keys: dynamic (c5a6470ceb70b2e7)
- L218 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (63375e7bc4b83e2e)
- L222 `Shortcut {`; keys: dynamic (e1b1266fe7ce71ea)
- L223 `sequence: &quot;M&quot;`; keys: M (23a2b6896295fd5c)
- L228 `Shortcut {`; keys: dynamic (0281f774a033af7e)
- L229 `sequence: &quot;Ctrl+A&quot;`; keys: CTRL+A (123ea880e2ca257f)
- L236 `Shortcut {`; keys: dynamic (b6761d6b488912a2)
- L237 `sequence: &quot;Escape&quot;`; keys: ESCAPE (d449ac18159d70b4)
- L241 `Shortcut {`; keys: dynamic (47434b026736856c)
- L242 `sequences: [&quot;F11&quot;, &quot;F&quot;]`; keys: F11 / F (f32e58af6e0c6299)
- L246 `Shortcut {`; keys: dynamic (fb57989022ad4e21)
- L247 `sequence: &quot;Escape&quot;`; keys: ESCAPE (e183462b29076604)
- L251 `Shortcut {`; keys: dynamic (71086e1f5907b753)
- L252 `sequence: &quot;Ctrl+B&quot;`; keys: CTRL+B (f755848c7ab32cf5)
- L255 `Shortcut {`; keys: dynamic (4087bcff74341651)
- L256 `sequence: &quot;Ctrl+M&quot;`; keys: CTRL+M (dad9b9316fa63c56)
- L259 `Shortcut {`; keys: dynamic (c9c2974e1178070f)
- L260 `sequence: &quot;L&quot;`; keys: L (36cfc9e66ae54290)
- L264 `Shortcut {`; keys: dynamic (1e3e306781191861)
- L265 `sequence: &quot;S&quot;`; keys: S (b550e3db39ad7ead)
- L269 `Shortcut {`; keys: dynamic (2f885606c3c6830f)
- L270 `sequence: &quot;R&quot;`; keys: R (6263a137cbde6fd8)
- L274 `Shortcut {`; keys: dynamic (36607b7fea77b791)
- L275 `sequence: &quot;Q&quot;`; keys: Q (d891ebe6380672e5)

### qml/apps/notes.qml

- L86 `IpcHandler {`; keys: dynamic (047f0f6746a577f1)

### qml/apps/notes/NotesAppContent.qml

- L301 `Shortcut {`; keys: dynamic (7bbd62ea747f1212)
- L302 `sequences: [&quot;Ctrl+N&quot;]`; keys: CTRL+N (4f8e7fbcc514e8d3)
- L307 `Shortcut {`; keys: dynamic (56a2587e500126af)
- L308 `sequences: [&quot;Ctrl+F&quot;]`; keys: CTRL+F (d5b4ecc9253fd443)
- L313 `Shortcut {`; keys: dynamic (498dc17d7ba93675)
- L314 `sequences: [&quot;Ctrl+Shift+F&quot;]`; keys: CTRL+SHIFT+F (26bb0f8a1576755a)
- L319 `Shortcut {`; keys: dynamic (88134d8e7730795c)
- L320 `sequences: [&quot;Escape&quot;]`; keys: ESCAPE (d9e1db639930c70b)

### qml/apps/programs.qml

- L54 `IpcHandler {`; keys: dynamic (2b4a0d14ea9e29d6)

### qml/apps/texteditor.qml

- L86 `IpcHandler {`; keys: dynamic (026d3da75d165ab7)
- L203 `Shortcut { sequence: &quot;Ctrl+N&quot;; context: Qt.WindowShortcut; onActivated: appStore.newDocument(&quot;&quot;) }`; keys: CTRL+N (4ebe0579dea396df)
- L204 `Shortcut { sequence: &quot;Ctrl+O&quot;; context: Qt.WindowShortcut; onActivated: appStore.requestOpenFilePicker() }`; keys: CTRL+O (9acb4c03befa124e)
- L205 `Shortcut { sequence: &quot;Ctrl+S&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc) appStore.requestSave(appStore.activeDoc.docId) }`; keys: CTRL+S (5a89a6805e60f06f)
- L206 `Shortcut { sequence: &quot;Ctrl+Shift+S&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc) appStore.openSheet(&quot;saveAs&quot;, { docId: appStore.activeDoc.docId }) }`; keys: CTRL+SHIFT+S (e14afad66d2757cb)
- L207 `Shortcut { sequence: &quot;Ctrl+W&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.settingsTabActive) appStore.closeSettingsTab(); else if (appStore.activeDoc) appStore.closeTab(appStore.activeDoc.docId, false) }`; keys: CTRL+W (2e18a7dd67973e38)
- L208 `Shortcut { sequence: &quot;Ctrl+Shift+T&quot;; context: Qt.WindowShortcut; onActivated: appStore.reopenClosedTab() }`; keys: CTRL+SHIFT+T (29efe929925d8e2a)
- L209 `Shortcut { sequence: &quot;Ctrl+Tab&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabRelative(1) }`; keys: CTRL+TAB (70de64116e1c7a9f)
- L210 `Shortcut { sequence: &quot;Ctrl+Shift+Tab&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabRelative(-1) }`; keys: CTRL+SHIFT+TAB (40f3a08ff610ce1a)
- L211 `Shortcut { sequence: &quot;Alt+1&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabByIndex(0) }`; keys: ALT+1 (5940316a8504c8dd)
- L212 `Shortcut { sequence: &quot;Alt+2&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabByIndex(1) }`; keys: ALT+2 (82befd7f2cc8163d)
- L213 `Shortcut { sequence: &quot;Alt+3&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabByIndex(2) }`; keys: ALT+3 (4e8eeddf2d239c61)
- L214 `Shortcut { sequence: &quot;Alt+4&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabByIndex(3) }`; keys: ALT+4 (9a85b6c98bc39515)
- L215 `Shortcut { sequence: &quot;Alt+5&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabByIndex(4) }`; keys: ALT+5 (300f3969d7055a0c)
- L216 `Shortcut { sequence: &quot;Alt+6&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabByIndex(5) }`; keys: ALT+6 (07ede6818f4d3aed)
- L217 `Shortcut { sequence: &quot;Alt+7&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabByIndex(6) }`; keys: ALT+7 (8bfcd322d6f27c8d)
- L218 `Shortcut { sequence: &quot;Alt+8&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabByIndex(7) }`; keys: ALT+8 (74de272e840365c2)
- L219 `Shortcut { sequence: &quot;Alt+9&quot;; context: Qt.WindowShortcut; onActivated: appStore.switchTabByIndex(8) }`; keys: ALT+9 (42c22ac3c9a52280)
- L220 `Shortcut { sequence: &quot;Ctrl+P&quot;; context: Qt.WindowShortcut; onActivated: appStore.openGoTo(&quot;&quot;) }`; keys: CTRL+P (a86eed5c48944c10)
- L221 `Shortcut { sequence: &quot;Ctrl+G&quot;; context: Qt.WindowShortcut; onActivated: appStore.openGoTo(&quot;:&quot;) }`; keys: CTRL+G (be7868ae846f1c91)
- L222 `Shortcut { sequence: &quot;Ctrl+F&quot;; context: Qt.WindowShortcut; onActivated: appStore.openFind(false) }`; keys: CTRL+F (0b1211ea9e586480)
- L223 `Shortcut { sequence: &quot;Ctrl+H&quot;; context: Qt.WindowShortcut; onActivated: appStore.openFind(true) }`; keys: CTRL+H (d4d1dbfdc95f8c7c)
- L224 `Shortcut { sequence: &quot;Ctrl+1&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc) appStore.setMode(appStore.activeDoc.docId, &quot;write&quot;) }`; keys: CTRL+1 (4207516203a9c76d)
- L225 `Shortcut { sequence: &quot;Ctrl+2&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc &amp;&amp; toolbar.tierInfo.allowSplit) appStore.setMode(appStore.activeDoc.docId, &quot;split&quot;) }`; keys: CTRL+2 (e737080e9233871a)
- L226 `Shortcut { sequence: &quot;Ctrl+3&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc) appStore.setMode(appStore.activeDoc.docId, &quot;read&quot;) }`; keys: CTRL+3 (d06b64515135490d)
- L227 `Shortcut { sequence: &quot;Ctrl+B&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc) appStore.formatActionRequested(appStore.activeDoc.docId, &quot;bold&quot;) }`; keys: CTRL+B (53e1ce7172a5a109)
- L228 `Shortcut { sequence: &quot;Ctrl+I&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc) appStore.formatActionRequested(appStore.activeDoc.docId, &quot;italic&quot;) }`; keys: CTRL+I (e27e468cfed41943)
- L229 `Shortcut { sequence: &quot;Ctrl+K&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc) appStore.formatActionRequested(appStore.activeDoc.docId, &quot;link&quot;) }`; keys: CTRL+K (177277038f4574ee)
- L230 `Shortcut { sequence: &quot;Ctrl+E&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc) appStore.formatActionRequested(appStore.activeDoc.docId, &quot;code&quot;) }`; keys: CTRL+E (ac1fd51a0c49c3af)
- L231 `Shortcut { sequence: &quot;Ctrl+Shift+H&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc) appStore.formatActionRequested(appStore.activeDoc.docId, &quot;heading&quot;) }`; keys: CTRL+SHIFT+H (7df996fafbec9897)
- L232 `Shortcut { sequence: &quot;Ctrl+Return&quot;; context: Qt.WindowShortcut; onActivated: if (appStore.activeDoc) appStore.toggleTask(appStore.activeDoc.docId, appStore.activeDoc.line - 1) }`; keys: CTRL+RETURN (03de7bca023dd235)
- L233 `Shortcut { sequence: &quot;Ctrl+=&quot;; context: Qt.WindowShortcut; onActivated: settingsMgr.adjustFontSize(1) }`; keys: CTRL+= (1046d45170d6e4fb)
- L234 `Shortcut { sequence: &quot;Ctrl++&quot;; context: Qt.WindowShortcut; onActivated: settingsMgr.adjustFontSize(1) }`; keys: CTRL (9f6b1030e419a3a3)
- L235 `Shortcut { sequence: &quot;Ctrl+-&quot;; context: Qt.WindowShortcut; onActivated: settingsMgr.adjustFontSize(-1) }`; keys: CTRL+- (3efea5789b8e0e77)
- L236 `Shortcut { sequence: &quot;Ctrl+0&quot;; context: Qt.WindowShortcut; onActivated: settingsMgr.resetFontSize() }`; keys: CTRL+0 (20514e77c5845dba)
- L237 `Shortcut { sequence: &quot;Ctrl+,&quot;; context: Qt.WindowShortcut; onActivated: appStore.openSettingsTab() }`; keys: CTRL+COMMA (b7af6c4d9f46d841)
- L238 `Shortcut { sequence: &quot;F11&quot;; context: Qt.WindowShortcut; onActivated: appStore.toggleFocusMode() }`; keys: F11 (425986a2fcdb7d43)
- L239 `Shortcut { sequence: &quot;Escape&quot;; context: Qt.WindowShortcut; onActivated: appStore.handleEscape() }`; keys: ESCAPE (a6e838dd218bfc13)

### qml/apps/video.qml

- L18 `IpcHandler {`; keys: dynamic (c893e4464ebcdb2f)

### qml/apps/video/VideoWindow.qml

- L427 `Shortcut {`; keys: dynamic (c83ff65e38ba6f4b)
- L428 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (5a3bdcc94219f822)
- L431 `Shortcut {`; keys: dynamic (3ee528eee6e2034b)
- L432 `sequence: &quot;Ctrl+Shift+O&quot;`; keys: CTRL+SHIFT+O (487262d338ad18b9)
- L435 `Shortcut {`; keys: dynamic (eb98e70a82411036)
- L436 `sequence: &quot;Ctrl+L&quot;`; keys: CTRL+L (50a0b662ee280edb)
- L439 `Shortcut {`; keys: dynamic (da1bc827d3a570f8)
- L440 `sequence: &quot;Ctrl+,&quot;`; keys: CTRL+COMMA (f1bdcdb31949abe6)
- L443 `Shortcut {`; keys: dynamic (195a6c6506cb4702)
- L444 `sequence: &quot;Ctrl+W&quot;`; keys: CTRL+W (56805df01f282442)

### qml/apps/weather.qml

- L49 `IpcHandler {`; keys: dynamic (6356332c36caf837)

### qml/ryoku/RyokuWallpaperStill.qml

- L13 `+ &quot;/quickshell/shell/modules/wallpaper/Wallpaper.qml&quot;, { screen: feed.screen })`; keys: dynamic (ca01e32c2dd4889f)

### qml/apps/iitools.qml

- L44 `IpcHandler {`; keys: dynamic (0926a15157117bce)

### qml/apps/iitools/ToolsAppContent.qml

- L34 `Shortcut {`; keys: dynamic (08efa353a2b7765e)
- L37 `sequences: [&#x27;Ctrl+${index + 1}&#x27;]`; keys: dynamic (88f435052bc7224a)
