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
| dynamic / unnamed | hyprctl dispatch global quickshell:cheatsheetToggle | ported | Super+K reaches ii&#x27;s cheatsheet through Ryoku&#x27;s cheatsheet route when the ii cheatsheet component is selected. |
| dynamic / unnamed | hyprctl dispatch global quickshell:cheatsheetOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | hyprctl dispatch global quickshell:cheatsheetClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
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
| dynamic / unnamed | not ported | excluded | ii-p3drovfx-kdeconnect IPC. This service publishes state and contextual controls. A status query has no visible keyboard action. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call keyboardBacklight cycle | ported | The loaded component exposes keyboardBacklight.cycle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | keypress IPC. Keystroke display is opt-in and changes what appears on a shared screen. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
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
| dynamic / unnamed | not ported | excluded | quickshellRebuild IPC. Runtime maintenance is handled by Ryoku packages. |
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
| dynamic / unnamed | not ported | excluded | calendar IPC. The calendar handles app arguments or account synchronization in context. |
| dynamic / unnamed | not ported | excluded | clock IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | email IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| dynamic / unnamed | not ported | excluded | filemanager IPC. This standalone app handles launch arguments and lifecycle events outside the desktop shell. |
| CTRL+T | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+W | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+F | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| CTRL+L | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+LEFT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+RIGHT | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ALT+UP | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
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
| dynamic / unnamed | hyprctl dispatch global quickshell:clockClose | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call gallery open | ported | The loaded component exposes gallery.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:galleryOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call filemanager open | ported | The loaded component exposes filemanager.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | hyprctl dispatch global quickshell:fileManagerOpen | ported | Registered as Quickshell global shortcut while its ii panel is loaded. Ryoku installs no compositor bind; add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |

## Upstream definitions

### qml/GlobalStates.qml

- L1856 `IpcHandler {`; keys: dynamic (7923a3dc7e26c33d)
- L1888 `IpcHandler {`; keys: dynamic (1db27704cadaf2be)
- L1908 `IpcHandler {`; keys: dynamic (e794a142b458681a)
- L1952 `IpcHandler {`; keys: dynamic (ecca019ba13942b9)
- L1979 `GlobalShortcut {`; keys: dynamic (0456140836f5e310)
- L2028 `IpcHandler {`; keys: dynamic (717acbf4d39586c4)
- L2065 `GlobalShortcut {`; keys: dynamic (3436c3e49ffb0eae)
- L2248 `IpcHandler {`; keys: dynamic (31bc45941f3bcd5f)
- L2272 `IpcHandler {`; keys: dynamic (4f8683ae2aad0449)
- L2288 `IpcHandler {`; keys: dynamic (afa67f9976c3ccfd)
- L2309 `IpcHandler {`; keys: dynamic (93d23af65ff0b9fb)
- L2344 `GlobalShortcut {`; keys: dynamic (f2fa7007b0127654)
- L2931 `IpcHandler {`; keys: dynamic (e522320e1d2f9fe1)
- L3507 `IpcHandler {`; keys: dynamic (e9a566fd75e0bcdf)
- L3653 `IpcHandler {`; keys: dynamic (94c253dd536b518a)
- L3672 `GlobalShortcut {`; keys: dynamic (721f759ea85b171d)
- L3678 `GlobalShortcut {`; keys: dynamic (49a8f57a223f1e2e)
- L3685 `IpcHandler {`; keys: dynamic (62ba6a06e6421471)
- L3703 `IpcHandler {`; keys: dynamic (1eef4be4c33f2853)
- L3716 `IpcHandler {`; keys: dynamic (a4fea2a0b504662e)
- L3733 `IpcHandler {`; keys: dynamic (240bfec6e7d3dbf0)
- L3747 `GlobalShortcut {`; keys: dynamic (b3c20b7e9a1746cf)
- L3754 `GlobalShortcut {`; keys: dynamic (882331028618ff96)
- L3761 `GlobalShortcut {`; keys: dynamic (1435f7a9ed413b75)
- L3770 `GlobalShortcut {`; keys: dynamic (9281a59032246182)
- L3777 `GlobalShortcut {`; keys: dynamic (7d90b7d20a9e1d0a)
- L3784 `GlobalShortcut {`; keys: dynamic (4171a591f1eb25ad)
- L3792 `GlobalShortcut {`; keys: dynamic (74014a9180fb7e9f)
- L3811 `IpcHandler {`; keys: dynamic (bde675e1099dae7e)
- L3827 `GlobalShortcut {`; keys: dynamic (c7741e770d642e93)
- L3834 `IpcHandler {`; keys: dynamic (0ec8e03fa9c1d32f)

### qml/modules/common/Appearance.qml

- L339 `+ &quot;\|\| hyprctl eval &#x27;hl.config({ decoration = { blur = { enabled = true } } })&#x27;&quot;]);`; keys: dynamic (1164b33604bbcc8a)

### qml/modules/common/DevToolsRegistry.qml

- L1388 `sampleInput: &quot;bind = SUPER SHIFT, T, exec, kitty\nbindl = , Print, exec, grim\nSuper+Q: killactive\nCtrl+Alt+Delete → exit\nhl.bind(\&quot;SUPER + D\&quot;, hl.dsp.window.float({ action = \&quot;toggle\&quot; }))\nbind = SUPER, B, movefocsu, l&quot;,`; keys: ALT+BIND = SUPER SHIFT, T, EXEC, KITTY\NBINDL = , PRINT, EXEC, GRIM\NSUPER+Q: KILLACTIVE\NCTRL+DELETE → EXIT\NHL.BIND(\ (5b3f8227988377ed)

### qml/modules/common/draw/LiveDrawWindow.qml

- L814 `+ &#x27;M${cx - r} ${cy}A${r} ${r} 0 1 0 ${cx + r} ${cy}A${r} ${r} 0 1 0 ${cx - r} ${cy}Z&#x27;`; keys: dynamic (51aaeac87b586091)

### qml/modules/common/models/quickToggles/BluetoothToggle.qml

- L13 `+ (BluetoothStatus.activeDeviceCount &gt; 1 ? &#x27; +${BluetoothStatus.activeDeviceCount - 1}&#x27; : &quot;&quot;)`; keys: dynamic (7a2ae012d447e46c)

### qml/modules/common/panels/lock/LockScreen.qml

- L270 `IpcHandler {`; keys: dynamic (8821636c3df6889c)
- L288 `GlobalShortcut {`; keys: dynamic (4e61ed134d503429)
- L297 `GlobalShortcut {`; keys: dynamic (3dd676231c8660a8)
- L306 `GlobalShortcut {`; keys: dynamic (c1cd2cac6f86dcf2)

### qml/modules/common/quickToggles/AndroidQuickPanel.qml

- L77 `Shortcut {`; keys: dynamic (efe215e3fdd54099)
- L78 `sequence: &quot;Escape&quot;`; keys: ESCAPE (3a444c3cbcdfa500)

### qml/modules/common/quickToggles/classicStyle/BluetoothToggle.qml

- L27 `+ (BluetoothStatus.activeDeviceCount &gt; 1 ? &#x27; +${BluetoothStatus.activeDeviceCount - 1}&#x27; : &quot;&quot;)`; keys: dynamic (44ef54d7ac557500)

### qml/modules/ii/background/shortcuts/DesktopShortcutContextDialog.qml

- L93 `+ &#x27;cd -- &quot;$p&quot; 2&gt;/dev/null \|\| cd -- &quot;$(dirname -- &quot;$1&quot;)&quot; \|\| exit 1; exec ${terminal}${run}&#x27;,`; keys: dynamic (571f1e1030349785)

### qml/modules/ii/background/shortcuts/DesktopShortcuts.qml

- L1678 `IpcHandler {`; keys: dynamic (802a2988003dccb9)

### qml/modules/ii/bar/Bar.qml

- L51 `IpcHandler {`; keys: dynamic (c93e60b4b2891e03)
- L58 `GlobalShortcut {`; keys: dynamic (d913053f2a9043c8)
- L62 `GlobalShortcut {`; keys: dynamic (8f1eea877f14d97b)
- L66 `GlobalShortcut {`; keys: dynamic (49e00f6a6231227a)

### qml/modules/ii/cheatsheet/Cheatsheet.qml

- L763 `GlobalShortcut {`; keys: dynamic (3438cc2fe00b3bd0)
- L771 `GlobalShortcut {`; keys: dynamic (707abf579bac89ab)
- L779 `GlobalShortcut {`; keys: dynamic (1deeee96baa91922)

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

- L589 `Shortcut {`; keys: dynamic (11f2395d46bcf8a6)
- L591 `sequences: [&quot;Ctrl+1&quot;, &quot;Ctrl+&amp;&quot;]`; keys: CTRL+1 / CTRL+&amp; (64b4701a78b7f06d)
- L594 `Shortcut {`; keys: dynamic (7322f7458c1b34a6)
- L596 `sequences: [&quot;Ctrl+2&quot;, &quot;Ctrl+é&quot;]`; keys: CTRL+2 / CTRL+É (4f9b72b4400f2527)
- L599 `Shortcut {`; keys: dynamic (e95de3a8183cfae0)
- L601 `sequences: [&quot;Ctrl+3&quot;, &quot;Ctrl+\&quot;&quot;]`; keys: CTRL+3 / CTRL+\ (284670aee3a4f42e)
- L604 `Shortcut {`; keys: dynamic (10ef29c967116c42)
- L606 `sequences: [&quot;Ctrl+4&quot;, &quot;Ctrl+&#x27;&quot;]`; keys: CTRL+4 / CTRL (4e23201635d6a6e4)
- L609 `Shortcut {`; keys: dynamic (a4e3333aaa80ec44)
- L611 `sequences: [&quot;Ctrl+5&quot;, &quot;Ctrl+(&quot;]`; keys: CTRL+5 / CTRL+( (0fe7c01d6a6f0f9c)
- L614 `Shortcut {`; keys: dynamic (2034ff74fa990c74)
- L616 `sequences: [&quot;Ctrl+6&quot;, &quot;Ctrl+-&quot;]`; keys: CTRL+6 / CTRL+- (fa1c731732fec579)
- L619 `Shortcut {`; keys: dynamic (59dc10c1cbf895d2)
- L621 `sequences: [&quot;Ctrl+7&quot;, &quot;Ctrl+è&quot;]`; keys: CTRL+7 / CTRL+È (40ae60cc527c2ba3)
- L624 `Shortcut {`; keys: dynamic (44066cc77a502f25)
- L626 `sequences: [&quot;Ctrl+8&quot;, &quot;Ctrl+_&quot;]`; keys: CTRL+8 / CTRL+_ (1d87df5720a4675c)
- L629 `Shortcut {`; keys: dynamic (365fbcb348155054)
- L631 `sequences: [&quot;Ctrl+9&quot;, &quot;Ctrl+ç&quot;]`; keys: CTRL+9 / CTRL+Ç (2b96d639d0a78ee8)
- L635 `Shortcut {`; keys: dynamic (9cfef9a8974f46ba)
- L637 `sequences: [&quot;Ctrl+Alt+1&quot;, &quot;Ctrl+Alt+&amp;&quot;]`; keys: CTRL+ALT+1 / CTRL+ALT+&amp; (3556699311f2903a)
- L640 `Shortcut {`; keys: dynamic (0959656edb921c4c)
- L642 `sequences: [&quot;Ctrl+Alt+2&quot;, &quot;Ctrl+Alt+é&quot;]`; keys: CTRL+ALT+2 / CTRL+ALT+É (993a02eb5e22d2c6)
- L645 `Shortcut {`; keys: dynamic (b78f94bc6a4ee8a7)
- L647 `sequences: [&quot;Ctrl+Alt+3&quot;, &quot;Ctrl+Alt+\&quot;&quot;]`; keys: CTRL+ALT+3 / CTRL+ALT+\ (3102747bab991684)
- L650 `Shortcut {`; keys: dynamic (52386fbd4af0b0ab)
- L652 `sequences: [&quot;Ctrl+Alt+4&quot;, &quot;Ctrl+Alt+&#x27;&quot;]`; keys: CTRL+ALT+4 / CTRL+ALT (708abd71619e5230)
- L655 `Shortcut {`; keys: dynamic (e71d1eefaac51648)
- L657 `sequences: [&quot;Ctrl+Alt+5&quot;, &quot;Ctrl+Alt+(&quot;]`; keys: CTRL+ALT+5 / CTRL+ALT+( (5bf20f5c266c4a71)
- L660 `Shortcut {`; keys: dynamic (71207a1282edc238)
- L662 `sequences: [&quot;Ctrl+Alt+6&quot;, &quot;Ctrl+Alt+-&quot;]`; keys: CTRL+ALT+6 / CTRL+ALT+- (0f082f9a187f7c1d)
- L665 `Shortcut {`; keys: dynamic (ee5bcc21d4d596eb)
- L667 `sequences: [&quot;Ctrl+Alt+7&quot;, &quot;Ctrl+Alt+è&quot;]`; keys: CTRL+ALT+7 / CTRL+ALT+È (e63dc4043478e4c1)
- L670 `Shortcut {`; keys: dynamic (3dadebb156dfdd06)
- L672 `sequences: [&quot;Ctrl+Alt+8&quot;, &quot;Ctrl+Alt+_&quot;]`; keys: CTRL+ALT+8 / CTRL+ALT+_ (1e7f2352bc047fb1)
- L675 `Shortcut {`; keys: dynamic (572f5aedbd98bca9)
- L677 `sequences: [&quot;Ctrl+Alt+9&quot;, &quot;Ctrl+Alt+ç&quot;]`; keys: CTRL+ALT+9 / CTRL+ALT+Ç (b422013ff0ff618a)
- L681 `Shortcut {`; keys: dynamic (bd024554ff79c6c7)
- L683 `sequence: &quot;/&quot;`; keys: / (7d7bc1694f3b59a9)
- L687 `Shortcut {`; keys: dynamic (4f467723242ec661)
- L689 `sequence: &quot;Ctrl+N&quot;`; keys: CTRL+N (f0e9d8c2399d176b)
- L697 `Shortcut {`; keys: dynamic (e51813ba45d32f3e)
- L699 `sequence: &quot;Escape&quot;`; keys: ESCAPE (ce5ccedbdeec652a)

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

- L240 `IpcHandler {`; keys: dynamic (966d9b1526deb36a)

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

- L308 `GlobalShortcut {`; keys: dynamic (8156fd83e8e1e10c)
- L314 `GlobalShortcut {`; keys: dynamic (5aee68e8ef10c2a3)
- L1771 `IpcHandler {`; keys: dynamic (10a5309f98c22060)
- L1798 `GlobalShortcut {`; keys: dynamic (3478e9391d1fea59)
- L1806 `GlobalShortcut {`; keys: dynamic (de63b5d7075fb39a)

### qml/modules/ii/onScreenDisplay/minimalist/MinimalistOsd.qml

- L298 `IpcHandler {`; keys: dynamic (48fb201930d25cdc)
- L313 `GlobalShortcut {`; keys: dynamic (5af12d4de096d231)
- L321 `GlobalShortcut {`; keys: dynamic (31e1b6937a49107b)

### qml/modules/ii/overlay/Overlay.qml

- L78 `IpcHandler {`; keys: dynamic (c0ffb5ba5f432332)
- L86 `GlobalShortcut {`; keys: dynamic (af6446d68254c269)
- L96 `IpcHandler {`; keys: dynamic (5eed1a3ca8325ce4)
- L115 `GlobalShortcut {`; keys: dynamic (552faf1cca8fd51a)

### qml/modules/ii/overview/Overview.qml

- L504 `Shortcut {`; keys: dynamic (8cad236c17de6f8d)
- L506 `sequence: &quot;Escape&quot;`; keys: ESCAPE (72b62e5e49501668)
- L878 `IpcHandler {`; keys: dynamic (a217ac8c879e659f)
- L932 `GlobalShortcut {`; keys: dynamic (5c6080319f4651ea)
- L940 `GlobalShortcut {`; keys: dynamic (4681b487f9b49e57)
- L948 `GlobalShortcut {`; keys: dynamic (c74a584dcbaf710d)
- L956 `GlobalShortcut {`; keys: dynamic (eb6bb1c8c3d04347)
- L964 `GlobalShortcut {`; keys: dynamic (08f89cd0277da7f0)
- L1001 `GlobalShortcut {`; keys: dynamic (a3ec59e909b02f0d)
- L1009 `GlobalShortcut {`; keys: dynamic (f6d1205ba8551dbb)
- L1019 `GlobalShortcut {`; keys: dynamic (ce30a990d0b9ebc1)
- L1029 `GlobalShortcut {`; keys: dynamic (988763654cddf2ae)
- L1039 `GlobalShortcut {`; keys: dynamic (d2db3cd07a4793f9)
- L1049 `GlobalShortcut {`; keys: dynamic (4d21ac555e633452)
- L1059 `GlobalShortcut {`; keys: dynamic (690bd9f5bf9c06f4)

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

- L284 `Shortcut {`; keys: dynamic (1d61da3c8e1578ea)
- L285 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (9bcadc3a7457f151)
- L289 `Shortcut {`; keys: dynamic (b7c378dbbc1b7efa)
- L290 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (76887334f3cc8289)
- L294 `Shortcut {`; keys: dynamic (a5a3c0912b9a3ca9)
- L295 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (4b582131cff7a81e)
- L302 `Shortcut {`; keys: dynamic (4eee68cf42f3525a)
- L303 `sequences: [&quot;Ctrl+Tab&quot;, &quot;Ctrl+PgDown&quot;]`; keys: CTRL+TAB / CTRL+PGDOWN (92b5a76122e31904)
- L307 `Shortcut {`; keys: dynamic (933323bcf3302818)
- L308 `sequences: [&quot;Ctrl+Shift+Tab&quot;, &quot;Ctrl+Backtab&quot;, &quot;Ctrl+PgUp&quot;]`; keys: CTRL+SHIFT+TAB / CTRL+BACKTAB / CTRL+PGUP (32272abc69d1bc54)
- L618 `Shortcut {`; keys: dynamic (b738bd996dbcad72)
- L619 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (a8e4af4e65da9429)
- L623 `Shortcut {`; keys: dynamic (ff79ee336e84ee5d)
- L624 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (e74a80cb5a028623)
- L628 `Shortcut {`; keys: dynamic (e766fdcce8943f59)
- L629 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (11be2e7844b25b33)
- L636 `Shortcut {`; keys: dynamic (12641abc8f25fe39)
- L637 `sequences: [&quot;Ctrl+Tab&quot;, &quot;Ctrl+PgDown&quot;]`; keys: CTRL+TAB / CTRL+PGDOWN (c75fd93dacd7cf4f)
- L641 `Shortcut {`; keys: dynamic (5ef0fb1b2d8b3228)
- L642 `sequences: [&quot;Ctrl+Shift+Tab&quot;, &quot;Ctrl+Backtab&quot;, &quot;Ctrl+PgUp&quot;]`; keys: CTRL+SHIFT+TAB / CTRL+BACKTAB / CTRL+PGUP (292ce467b841026d)
- L694 `GlobalShortcut {`; keys: dynamic (f296c102f277c52d)

### qml/modules/ii/usage/UsageApp.qml

- L87 `GlobalShortcut {`; keys: dynamic (6ada2ad3d25f1aeb)
- L93 `GlobalShortcut {`; keys: dynamic (67cb682dbf03d791)
- L99 `GlobalShortcut {`; keys: dynamic (02776bb9be9ee1e9)
- L105 `IpcHandler {`; keys: dynamic (f59ecac47596569f)

### qml/modules/ii/verticalBar/VerticalBar.qml

- L392 `IpcHandler {`; keys: dynamic (1f6b27cb0867f460)
- L408 `GlobalShortcut {`; keys: dynamic (b179176b7f07738d)
- L417 `GlobalShortcut {`; keys: dynamic (5e14ae0dd54ba592)
- L426 `GlobalShortcut {`; keys: dynamic (25c1263b417fbeca)

### qml/modules/ii/wallpaperSelector/WallpaperSelector.qml

- L83 `IpcHandler {`; keys: dynamic (901c66a9e424e290)
- L103 `GlobalShortcut {`; keys: dynamic (061156433e7a349c)
- L111 `GlobalShortcut {`; keys: dynamic (d5c34afee2db2ebc)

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

- L102 `IpcHandler {`; keys: dynamic (e63a21ff5b9c511d)

### qml/modules/waffle/bar/WaffleBar.qml

- L46 `IpcHandler {`; keys: dynamic (769e7c18f23f5ad0)
- L62 `GlobalShortcut {`; keys: dynamic (ee012cf2a4d4aa2d)
- L71 `GlobalShortcut {`; keys: dynamic (cb89856977badf81)
- L80 `GlobalShortcut {`; keys: dynamic (ae77d4e76d7f0102)

### qml/services/Ai.qml

- L2894 `IpcHandler {`; keys: dynamic (c92599c88b1c561d)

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

- L608 `IpcHandler {`; keys: dynamic (c6b6a887bdb6047c)

### qml/services/Cliphist.qml

- L498 `IpcHandler {`; keys: dynamic (b6c6140b89977d49)

### qml/services/ClosedWindows.qml

- L270 `GlobalShortcut {`; keys: dynamic (fb7867285eec0709)
- L276 `IpcHandler {`; keys: dynamic (375e7ddd1e7d48b8)

### qml/services/DictationService.qml

- L741 `GlobalShortcut {`; keys: dynamic (7263b8ebb505f843)
- L747 `GlobalShortcut {`; keys: dynamic (c02c4111e4ea30b3)

### qml/services/EasyEffects.qml

- L456 `+ &quot;v=$(easyeffects --version 2&gt;/dev/null \| grep -o &#x27;[0-9]\\+&#x27; \| head -1); echo \&quot;native ${v:-8}\&quot;; fi; &quot;`; keys: dynamic (57e1b164c3ff698f)
- L458 `+ &quot;v=$(flatpak info com.github.wwmm.easyeffects 2&gt;/dev/null \| awk &#x27;/Version:/{print $2}&#x27; \| cut -d. -f1); &quot;`; keys: dynamic (823f99fce8e24541)
- L459 `+ &quot;echo \&quot;flatpak ${v:-8}\&quot;; fi&quot;]`; keys: dynamic (42ffe92e00352380)
- L617 `+ &quot;printf &#x27;%s\\t&#x27; \&quot;$b\&quot;; tr -d &#x27;\\n\\r&#x27; &lt; \&quot;$f\&quot;; printf &#x27;\\n&#x27;; done&quot;, &quot;_&quot;, &#x27;${root.presetsDir}/${pipeline}&#x27;], (code, text) =&gt; {`; keys: dynamic (2bed242624460337)
- L641 `+ &quot;mv -f \&quot;$f.ii-tmp\&quot; \&quot;$f\&quot;&quot;, &quot;_&quot;, &#x27;${root.presetsDir}/${pipeline}&#x27;, name, text], code =&gt; {`; keys: dynamic (f6571e3f78c4d0b7)
- L708 `+ &quot;zenity --file-selection --file-filter=&#x27;EasyEffects presets \| *.json&#x27; 2&gt;/dev/null; else exit 3; fi&quot;], (code, text) =&gt; {`; keys: dynamic (51620bc6833b63d4)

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

- L517 `+ &#x27;{ [ -e &quot;$f&quot; ] \|\| : &gt; &quot;$f&quot;; } \|\| exit 1; &#x27;`; keys: dynamic (9737cbbb12e63f7e)

### qml/services/IiIconPack.qml

- L288 `IpcHandler {`; keys: dynamic (b976cf3216666aab)

### qml/services/IiLinkService.qml

- L5676 `IpcHandler {`; keys: dynamic (4e81a7f11a734849)

### qml/services/KdeConnectService.qml

- L488 `IpcHandler {`; keys: dynamic (cdd7c60afda47000)
- L2384 `+ &quot;if [ -z \&quot;$PREV_IP\&quot; ] \|\| [ \&quot;$PREV_IP\&quot; = \&quot;null\&quot; ]; then PREV_VAL=&#x27;192.168.1.50:5555&#x27;; else PREV_VAL=\&quot;${PREV_IP}:${PREV_PORT}\&quot;; fi; &quot;`; keys: dynamic (9d7fafcbacff0c71)
- L2439 `+ &quot;/^=/ { if (want != \&quot;\&quot; &amp;&amp; $8 == want) { print $8\&quot;:\&quot;$9; found = 1; exit } &quot;`; keys: dynamic (5fac281fe8b197f6)
- L2441 `+ &quot;END { if (!found &amp;&amp; f != \&quot;\&quot;) print f }&#x27;&quot;`; keys: dynamic (c4991518f60c6b39)

### qml/services/KeyboardBacklight.qml

- L294 `IpcHandler {`; keys: dynamic (5e3e2c5eb68b86dd)

### qml/services/KeypressService.qml

- L332 `IpcHandler {`; keys: dynamic (553081dcea15a505)

### qml/services/LatexRenderer.qml

- L61 `+ &quot;&#x27;-output=${imagePath}&#x27; &quot;`; keys: dynamic (fee969288c6d5d7f)
- L62 `+ &quot;&#x27;-textsize=${Appearance.font.pixelSize.normal}&#x27; &quot;`; keys: dynamic (302beb26f7472856)
- L63 `+ &quot;&#x27;-padding=${renderPadding}&#x27; &quot;`; keys: dynamic (54e9ee0c74b7f00d)
- L65 `+ &quot;&#x27;-foreground=${Appearance.colors.colOnLayer1}&#x27; &quot;`; keys: dynamic (ebb9b7e076ef6354)

### qml/services/LauncherSearch.qml

- L4101 `IpcHandler {`; keys: dynamic (20a565c6ad5b1968)

### qml/services/LocalMediaSelection.qml

- L171 `IpcHandler {`; keys: dynamic (7deb3fd2a316a652)

### qml/services/LocalSend.qml

- L628 `IpcHandler {`; keys: dynamic (c709f3565dc1f8c7)

### qml/services/Modes.qml

- L1376 `+ &#x27;triggers=${trig} [${sat}] actions=${r.actions.length}${suffix}&#x27;;`; keys: dynamic (92e3fef1bc50c8e9)
- L1393 `+ &#x27;actions=${m.actions.length}${suffix}&#x27;;`; keys: dynamic (4cb0987afc42afb4)
- L1403 `+ &#x27;ends=${ends}&#x27;);`; keys: dynamic (f619b2dd2278b2d2)
- L1421 `+ &#x27;at ${root.clockText(s.dueAt, &quot;hh:mm:ss&quot;)}&#x27;);`; keys: dynamic (37b55f47c9718e17)
- L1429 `IpcHandler {`; keys: dynamic (d7bf4fad5914805d)
- L1549 `+ (r.report?.summary ? &#x27;\n    ${r.report.summary}&#x27; : &quot;&quot;)`; keys: dynamic (7b206d27f2057d48)
- L1550 `+ ModeSchema.toArray(r.report?.details).map(d =&gt; &#x27;\n    ${d.label}: ${d.value}&#x27;).join(&quot;&quot;);`; keys: dynamic (74acaef7a7d97986)

### qml/services/MprisController.qml

- L718 `IpcHandler {`; keys: dynamic (e535052a40fbdf45)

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

- L73 `+ &quot;/Alarm\\{[0-9a-f]+ type / { pkg = $NF; sub(/\\}$/, \&quot;\&quot;, pkg); when = \&quot;\&quot;;&quot;`; keys: dynamic (7f32e152a3b941ce)
- L75 `+ &quot; /^ *Alarm clock:/ { print pkg, when } END { print \&quot;ok\&quot; }&#x27;&quot;`; keys: dynamic (b77a191f29d3f7af)
- L217 `IpcHandler {`; keys: dynamic (5d657890f84f829b)
- L227 `+ &#x27; \| ringing ${root.ringing} \| mismatch ${root.mismatch} \| notifications ${KdeConnectService.notificationCount}&#x27;`; keys: dynamic (30cd8200a9086ea6)
- L228 `+ &#x27; \| newest ${Array.from(KdeConnectService.notifications ?? []).slice().sort((a, b) =&gt; (b.time \|\| 0) - (a.time \|\| 0))`; keys: dynamic (d3e18e93180a3a59)

### qml/services/PhoneCallService.qml

- L366 `IpcHandler {`; keys: dynamic (2c72e483a821d716)

### qml/services/PhoneCameraService.qml

- L546 `IpcHandler {`; keys: dynamic (09798e043aa7c25f)

### qml/services/PhoneContactsService.qml

- L248 `IpcHandler {`; keys: dynamic (bc540eb14aaf4ebf)

### qml/services/PhoneGalleryService.qml

- L926 `IpcHandler {`; keys: dynamic (b73890e5b71a9649)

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

- L220 `+ &#x27;pactl load-module module-null-sink sink_name=${root.audioSink} rate=48000 channels=2 sink_properties=device.description=Phone &gt;/dev/null \|\| exit 1; &#x27;`; keys: dynamic (7eaf3b32156cc754)
- L221 `+ &#x27;pactl set-default-sink ${root.audioSink}; for i in $(pactl list short sink-inputs \| cut -f1); do pactl move-sink-input &quot;$i&quot; ${root.audioSink}; done; echo &quot;$prev&quot;&#x27;]`; keys: dynamic (295f9686ba721ef7)
- L856 `IpcHandler {`; keys: dynamic (06e268b2dd12b58d)

### qml/services/PresetStore.qml

- L1008 `IpcHandler {`; keys: dynamic (380ac143f6c6e92b)

### qml/services/QuickshellRebuild.qml

- L48 `IpcHandler {`; keys: dynamic (adff8693ba323312)

### qml/services/RemindersService.qml

- L944 `IpcHandler {`; keys: dynamic (8f589de92721e331)

### qml/services/RemindersSync.qml

- L215 `IpcHandler {`; keys: dynamic (2977b0b32aab082b)

### qml/services/ScreenTimeLimits.qml

- L904 `IpcHandler {`; keys: dynamic (583c9c1beed01ab4)

### qml/services/ShellUpdates.qml

- L395 `IpcHandler {`; keys: dynamic (0ed8d3a981631152)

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

- L310 `IpcHandler {`; keys: dynamic (02562a1b2b0f9aba)

### qml/services/ThemePreviewCache.qml

- L192 `+ &#x27;venv=&quot;\${ILLOGICAL_IMPULSE_VIRTUAL_ENV:-\${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/.venv}&quot;; &#x27;`; keys: dynamic (76cd522f06a0a8d9)
- L194 `+ &#x27;token=${PreviewLogic.shellQuote(token)}; tok=$(cat &quot;$token&quot; 2&gt;/dev/null \|\| echo 0); &#x27;`; keys: dynamic (bc8211ca90f546ed)
- L195 `+ &#x27;exec python3 ${PreviewLogic.shellQuote(script)} --path ${PreviewLogic.shellQuote(wallpaper)} &#x27;`; keys: dynamic (56023509c0695dee)
- L196 `+ &#x27;--mode ${mode} --termscheme ${PreviewLogic.shellQuote(termscheme)} --blend_bg_fg &#x27;`; keys: dynamic (bc1e6afe0459c34c)
- L197 `+ &#x27;--all-previews ${PreviewLogic.shellQuote(out)} &#x27;`; keys: dynamic (9f2bba54e3106f62)

### qml/services/TilingAssistant.qml

- L1045 `GlobalShortcut {`; keys: dynamic (c181c7b27b8ad19b)
- L1069 `GlobalShortcut {`; keys: dynamic (3fedfaff1dfad90e)
- L1096 `delegate: GlobalShortcut {`; keys: dynamic (3d0085a186d77db9)
- L1112 `GlobalShortcut {`; keys: dynamic (a14132b6ee4623ab)
- L1118 `GlobalShortcut {`; keys: dynamic (54c89f86d5c2e60a)

### qml/services/TimerService.qml

- L438 `IpcHandler {`; keys: dynamic (a78b94437e0632be)

### qml/services/TouchGestureService.qml

- L1142 `IpcHandler {`; keys: dynamic (248d68cb3aeb367b)

### qml/services/TypeToSearch.qml

- L288 `delegate: GlobalShortcut {`; keys: dynamic (cb963862a724f9b4)

### qml/services/Upscayl.qml

- L258 `IpcHandler {`; keys: dynamic (15162b4530bbb2e5)

### qml/services/Wallpapers.qml

- L753 `IpcHandler {`; keys: dynamic (e368746f91a014d6)

### qml/services/WindowSwitcher.qml

- L763 `delegate: GlobalShortcut {`; keys: dynamic (617546a19b6a8cd1)
- L801 `return &#x27;hl.bind(&quot;ALT + ${key}&quot;, function() __ii_alt_tab_key(&quot;${key}&quot;) end, { repeating = true })&#x27;;`; keys: ALT+${KEY} (aad0d0b03892761b)
- L861 `hl.bind(k, function() __ii_alt_tab_key(k) end, { repeating = true })`; keys: dynamic (32bce699517cdcfa)
- L862 `hl.bind(&quot;SHIFT + &quot; .. k, function() __ii_alt_tab_key(k) end, { repeating = true })`; keys: SHIFT (5d5d966ff5acbf49)
- L877 `hl.bind(k, release, { release = true, ignore_mods = true, transparent = true, non_consuming = true, description = &quot;${root.bindTag}&quot; })`; keys: ${ROOT.BINDTAG} (a9daa433af3eba1f)
- L880 `hl.bind(&quot;Return&quot;, finish(&quot;Commit&quot;), { ignore_mods = true })`; keys: RETURN (650804172b7d88c9)
- L881 `hl.bind(&quot;KP_Enter&quot;, finish(&quot;Commit&quot;), { ignore_mods = true })`; keys: KP_ENTER (0c42d4aeb1332a11)
- L882 `hl.bind(&quot;Delete&quot;, function() g(&quot;Close&quot;) end, { ignore_mods = true })`; keys: DELETE (2d8b4d1b89b7ba02)
- L883 `hl.bind(&quot;BackSpace&quot;, back, { ignore_mods = true, repeating = true })`; keys: BACKSPACE (67ef2482c6ec5dad)
- L885 `hl.bind(k, function() g(k) end, { ignore_mods = true, repeating = true })`; keys: dynamic (51b26713a698ef4c)
- L887 `hl.bind(&quot;Home&quot;, function() g(&quot;Home&quot;) end, { ignore_mods = true })`; keys: HOME (5bd8e8b8fbb57b53)
- L888 `hl.bind(&quot;End&quot;, function() g(&quot;End&quot;) end, { ignore_mods = true })`; keys: END (2da3915e5b66a255)
- L892 `hl.bind(k, release, { release = true, ignore_mods = true, non_consuming = true })`; keys: dynamic (f92d5f6f5fef78ac)
- L894 `hl.bind(&quot;Escape&quot;, escape, { ignore_mods = true })`; keys: ESCAPE (712fb892f2a8a289)
- L897 `hl.bind(&quot;ALT + &quot; .. k, function() __ii_alt_tab_key(k) end, { repeating = true })`; keys: ALT (bd70d796c3ed2747)
- L898 `hl.bind(&quot;ALT + SHIFT + &quot; .. k, function() __ii_alt_tab_key(k) end, { repeating = true })`; keys: ALT+SHIFT (d1e3a53a2548d228)
- L901 `hl.bind(&quot;ALT + code:&quot; .. d[2], digit(d[1]), { repeating = true })`; keys: ALT+CODE: (706bd182fb929e0e)
- L902 `hl.bind(&quot;ALT + SHIFT + code:&quot; .. d[2], digit(d[1]), { repeating = true })`; keys: ALT+SHIFT+CODE: (71256b429c64e672)
- L904 `hl.bind(&quot;catchall&quot;, function() end, { ignore_mods = true })`; keys: CATCHALL (eb9995ae37c23a3c)
- L907 `hl.bind(&quot;Escape&quot;, finish(&quot;Cancel&quot;), { ignore_mods = true })`; keys: ESCAPE (660e6eac84cc0357)
- L909 `hl.bind(&quot;Tab&quot;, function() g(&quot;Next&quot;) end, { repeating = true })`; keys: TAB (cf1e1ffca5e3cc40)
- L910 `hl.bind(&quot;SHIFT + Tab&quot;, function() g(&quot;Prev&quot;) end, { repeating = true })`; keys: SHIFT+TAB (fba6042b6af4b8e6)
- L912 `hl.bind(&quot;code:&quot; .. d[2], digit(d[1]), { repeating = true })`; keys: CODE: (299066982d2ce84e)
- L913 `hl.bind(&quot;SHIFT + code:&quot; .. d[2], digit(d[1]), { repeating = true })`; keys: SHIFT+CODE: (0a6a6462ea707983)
- L915 `hl.bind(&quot;catchall&quot;, function() end, { ignore_mods = true })`; keys: CATCHALL (fed747e1f5aa8558)
- L931 `hl.bind(k, release, { release = true, ignore_mods = true, transparent = true, non_consuming = true, description = &quot;${root.bindTag}&quot; })`; keys: ${ROOT.BINDTAG} (f5ea9d1cf0b10c2a)
- L935 `hl.bind(k, release, { release = true, ignore_mods = true, non_consuming = true })`; keys: dynamic (4f14bad48e9012ef)
- L952 `lines.push(&#x27;hl.bind(&quot;ALT + ${key}&quot;, function() hl.dispatch(hl.dsp.submap(&quot;${S}&quot;)); __ii_alt_tab_q = 0; __ii_alt_tab_key(&quot;${key}&quot;) end, { description = &quot;${root.bindTag}&quot; })&#x27;);`; keys: ALT+${KEY} (73d724457fcd3a51)
- L998 `hl.bind(&quot;ALT + Tab&quot;, ${enter(&quot;Next&quot;)}, { description = &quot;${root.bindDescription}&quot; })`; keys: ALT+TAB (7c360711ac5bea57)
- L999 `hl.bind(&quot;ALT + SHIFT + Tab&quot;, ${enter(&quot;Prev&quot;)}, { description = &quot;${root.bindDescriptionBack}&quot; })`; keys: ALT+SHIFT+TAB (30e0b7f55b001cf4)
- L1002 `hl.bind(&quot;ALT + Tab&quot;, ${inside(&quot;Next&quot;)}, { repeating = true })`; keys: ALT+TAB (fae77dc35d19b02a)
- L1003 `hl.bind(&quot;ALT + SHIFT + Tab&quot;, ${inside(&quot;Prev&quot;)}, { repeating = true })`; keys: ALT+SHIFT+TAB (73fba4e042df2f2e)
- L1009 `hl.bind(&quot;ALT + ${K}&quot;, ${enter(&quot;SameNext&quot;)}, { description = &quot;${root.bindDescriptionSame}&quot; })`; keys: ALT+${K} (5302abdc39a435ae)
- L1010 `hl.bind(&quot;ALT + SHIFT + ${K}&quot;, ${enter(&quot;SamePrev&quot;)}, { description = &quot;${root.bindDescriptionSameBack}&quot; })`; keys: ALT+SHIFT+${K} (3bc75ac05e28f709)
- L1012 `hl.bind(&quot;ALT + ${K}&quot;, ${inside(&quot;SameNext&quot;)}, { repeating = true })`; keys: ALT+${K} (ecbe477e816ec4d3)
- L1013 `hl.bind(&quot;ALT + SHIFT + ${K}&quot;, ${inside(&quot;SamePrev&quot;)}, { repeating = true })`; keys: ALT+SHIFT+${K} (91e594ba1ac26e38)
- L1028 `bind =&gt; Number(bind.keycode ?? 0) === 49 \|\| [&quot;grave&quot;, &quot;twosuperior&quot;, &quot;dead_grave&quot;].includes(String(bind.key ?? &quot;&quot;)),`; keys: &gt; NUMBER(BIND.KEYCODE ?? 0) === 49 \|\| [&quot;GRAVE&quot;+&quot;TWOSUPERIOR&quot; (91913a4ee5a28b8b)

### qml/services/XdgDesktopPortal.qml

- L287 `+ &quot;[ -f \&quot;$portal\&quot; ] \|\| continue; id=${portal##*/}; id=${id%.portal}; &quot;`; keys: dynamic (5061c556bd6b1758)

### qml/services/modes/conditions/ShortcutCondition.qml

- L15 `readonly property GlobalShortcut shortcut: GlobalShortcut {`; keys: dynamic (482afa2b136aa376)

### qml/apps/calendar.qml

- L101 `IpcHandler {`; keys: dynamic (e73805039ec9b6e1)

### qml/apps/clock.qml

- L50 `IpcHandler {`; keys: dynamic (d843ac494f228b1e)

### qml/apps/email.qml

- L72 `IpcHandler {`; keys: dynamic (7340c50fe6b64939)

### qml/apps/filemanager.qml

- L164 `IpcHandler {`; keys: dynamic (3686ee7f21ca2ded)
- L190 `Shortcut { sequence: &quot;Ctrl+T&quot;; onActivated: store.newTab(&quot;home&quot;) }`; keys: CTRL+T (b8c89d01cf6f32df)
- L191 `Shortcut { sequence: &quot;Ctrl+W&quot;; onActivated: store.closeTab(store.activeTabId) }`; keys: CTRL+W (47e3a3bafca76a21)
- L192 `Shortcut { sequence: &quot;Ctrl+F&quot;; onActivated: toolbar.focusSearch() }`; keys: CTRL+F (756e1fee4c6202b2)
- L193 `Shortcut { sequence: &quot;Ctrl+L&quot;; onActivated: toolbar.focusBreadcrumbEdit() }`; keys: CTRL+L (2cc61cbd00fd84d3)
- L194 `Shortcut { sequence: &quot;Alt+Left&quot;; onActivated: store.back() }`; keys: ALT+LEFT (f978104b34416fff)
- L195 `Shortcut { sequence: &quot;Alt+Right&quot;; onActivated: store.forward() }`; keys: ALT+RIGHT (745c4a8c5c85e99d)
- L196 `Shortcut { sequence: &quot;Alt+Up&quot;; onActivated: store.up() }`; keys: ALT+UP (9ab25aec39296f0a)

### qml/apps/files.qml

- L31 `IpcHandler {`; keys: dynamic (0f6dd7a7a3e5b124)

### qml/apps/gallery.qml

- L127 `IpcHandler {`; keys: dynamic (91ca8403adfe1cc1)
- L167 `Shortcut {`; keys: dynamic (705c8d6afe348349)
- L168 `sequence: &quot;/&quot;`; keys: / (3e4be4ad9a7d69a1)
- L173 `Shortcut {`; keys: dynamic (077bbf104898146e)
- L174 `sequence: &quot;Escape&quot;`; keys: ESCAPE (a5b369ae1d944599)

### qml/apps/modules/common/Config.qml

- L58 `+ &quot;try:\n    data = json.load(open(f))\nexcept (OSError, ValueError):\n    data = {}\n&quot;`; keys: dynamic (7e190c1851372425)
- L60 `+ &quot;for k in keys[:-1]:\n    if not isinstance(node.get(k), dict):\n        node[k] = {}\n    node = node[k]\n&quot;`; keys: dynamic (b026556491ed4c19)

### qml/apps/services/EmailService.qml

- L311 `IpcHandler {`; keys: dynamic (b0c77fe6cdd80f74)

### qml/extras/Main.qml

- L383 `IpcHandler {`; keys: dynamic (cd27b1cd7b6acf23)

### qml/modules/common/idleDim/IdleDim.qml

- L45 `IpcHandler {`; keys: dynamic (20258d2abbfd3c1d)

### qml/modules/common/onScreenKeyboard/OnScreenKeyboard.qml

- L169 `IpcHandler {`; keys: dynamic (23ef7fa920627c30)
- L185 `GlobalShortcut {`; keys: dynamic (6597dbbfe5ace618)
- L194 `GlobalShortcut {`; keys: dynamic (b99f613507e26d9e)
- L203 `GlobalShortcut {`; keys: dynamic (76722e236f5fd9c3)

### qml/modules/ii/background/BackgroundRoot.qml

- L889 `GlobalShortcut {`; keys: dynamic (342c7c0f4b3e7377)

### qml/modules/ii/cheatsheet/commands/CheatsheetCommands.qml

- L181 `Shortcut {`; keys: dynamic (b51ccdffedc63d09)
- L183 `sequence: &quot;Ctrl+F&quot;`; keys: CTRL+F (a4d9515e39c15292)
- L186 `Shortcut {`; keys: dynamic (8d38f09b29b237c0)
- L188 `sequence: &quot;Ctrl+N&quot;`; keys: CTRL+N (15bc07e14f2f85d7)
- L191 `Shortcut {`; keys: dynamic (e238d519471b28fd)
- L193 `sequence: &quot;Ctrl+I&quot;`; keys: CTRL+I (9bd093feb4bc9cfa)
- L196 `Shortcut {`; keys: dynamic (22593a17c17db01f)
- L198 `sequence: &quot;Down&quot;`; keys: DOWN (0d371aa9728df8c6)
- L201 `Shortcut {`; keys: dynamic (1b71db60ce4ec943)
- L203 `sequence: &quot;Up&quot;`; keys: UP (d2fc3eaf864b930d)
- L206 `Shortcut {`; keys: dynamic (592f4e2cfe074144)
- L208 `sequences: [&quot;Ctrl+Return&quot;, &quot;Ctrl+Enter&quot;]`; keys: CTRL+RETURN / CTRL+ENTER (29d8558d21bef30a)
- L211 `Shortcut {`; keys: dynamic (d0e39caf17380b94)
- L213 `sequence: &quot;Ctrl+E&quot;`; keys: CTRL+E (d0ce3cc65b76db55)
- L216 `Shortcut {`; keys: dynamic (066ef2d025f128fe)
- L218 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (05727018ace1915a)
- L224 `Shortcut {`; keys: dynamic (f8bea04bd6b8a991)
- L226 `sequence: &quot;Escape&quot;`; keys: ESCAPE (3d7aeaa42f4750c8)
- L247 `Shortcut {`; keys: dynamic (2d704e8938159948)
- L249 `sequences: [&quot;Alt+&quot; + (tagShortcut.index + 1), &quot;Alt+&quot; + tagShortcut.shiftedDigits[tagShortcut.index]]`; keys: ALT / ALT (66e65db9a255199d)
- L1017 `Shortcut {`; keys: dynamic (286df4afc479ffab)
- L1019 `sequence: &quot;Down&quot;`; keys: DOWN (471251e214a86fee)
- L1022 `Shortcut {`; keys: dynamic (78474475ddb9ef41)
- L1024 `sequence: &quot;Up&quot;`; keys: UP (ebb1932ac3a7bddc)
- L1027 `Shortcut {`; keys: dynamic (d2fcdb1ccdc0d24f)
- L1029 `sequences: [&quot;Ctrl+Return&quot;, &quot;Ctrl+Enter&quot;]`; keys: CTRL+RETURN / CTRL+ENTER (e5a4c5f58be7780f)

### qml/modules/ii/cheatsheet/commands/CommandForm.qml

- L120 `Shortcut {`; keys: dynamic (e4c3ddf3b7824fd7)
- L122 `sequences: [&quot;Ctrl+Return&quot;, &quot;Ctrl+Enter&quot;]`; keys: CTRL+RETURN / CTRL+ENTER (dfdcaefe7831f5f9)
- L125 `Shortcut {`; keys: dynamic (7768fb5d4147b188)
- L127 `sequence: &quot;Escape&quot;`; keys: ESCAPE (7f52d9da1500d37e)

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

- L1031 `Shortcut {`; keys: dynamic (62a0607ce70b35ad)
- L1032 `sequence: &quot;Escape&quot;`; keys: ESCAPE (c4ba0464e25a18b8)
- L1036 `Shortcut {`; keys: dynamic (e14e2fbc7215d132)
- L1037 `sequence: &quot;Ctrl+Z&quot;`; keys: CTRL+Z (6803339d9bb991f9)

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

- L416 `Shortcut {`; keys: dynamic (c21cc69afc8bf573)
- L417 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (9cc641f5dca70146)
- L421 `Shortcut {`; keys: dynamic (010aa6172945dfa4)
- L422 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (19db1228b29b1b6d)
- L426 `Shortcut {`; keys: dynamic (72e5d7efa237f20b)
- L427 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (0bddb149e6fdeabb)
- L1124 `Shortcut {`; keys: dynamic (df2e97f4bc45dd76)
- L1125 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (470592279f8fd3f8)
- L1129 `Shortcut {`; keys: dynamic (1b88b968bb4a7b8c)
- L1130 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (9abbf7e6a1e64a91)
- L1134 `Shortcut {`; keys: dynamic (0999c10938b91a95)
- L1135 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (b26a1397fccc158e)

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

- L154 `IpcHandler {`; keys: dynamic (878f4fa6416f61e8)
- L174 `GlobalShortcut {`; keys: dynamic (b17c2b982b00d695)
- L180 `GlobalShortcut {`; keys: dynamic (8eec32b7415a27c3)
- L186 `IpcHandler {`; keys: dynamic (082dcb03e202fbaa)
- L210 `GlobalShortcut {`; keys: dynamic (068b7321ef200b42)
- L216 `GlobalShortcut {`; keys: dynamic (e06555477631fe29)
- L222 `GlobalShortcut {`; keys: dynamic (7e2e230de11fc9de)
- L228 `IpcHandler {`; keys: dynamic (ea1acf75965c7be3)
- L266 `GlobalShortcut {`; keys: dynamic (462a550cfe3f9745)
- L272 `IpcHandler {`; keys: dynamic (c356caba8e6ac3a7)
- L292 `GlobalShortcut {`; keys: dynamic (85696eeabcab3db1)

### apps/calendar/dashboard/spaces/SpaceSheet.qml

- L627 `+ (stepRow.modelData.taskId ? StudyService.linksOf({ type: &quot;task&quot;, id: stepRow.modelData.taskId }).filter(ref =&gt; ref.type !== &quot;space&quot;).length : 0))`; keys: dynamic (88c7c6e17fb16324)

### apps/filemanager-picker.qml

- L792 `Shortcut {`; keys: dynamic (977a8780c916d29b)
- L793 `sequence: &quot;Escape&quot;`; keys: ESCAPE (9c48ef2637af28a1)
- L802 `Shortcut {`; keys: dynamic (3acedda09792b00c)
- L803 `sequence: &quot;Ctrl+L&quot;`; keys: CTRL+L (acc1f3284510cf4d)
- L811 `Shortcut {`; keys: dynamic (6d998342fb19c911)
- L812 `sequence: &quot;Ctrl+F&quot;`; keys: CTRL+F (58264a10f5885519)
- L818 `Shortcut {`; keys: dynamic (6d72e21b98b9d835)
- L819 `sequence: &quot;Ctrl+H&quot;`; keys: CTRL+H (1282ce74a6173a37)
- L825 `Shortcut {`; keys: dynamic (72a79078e0a59cf8)
- L826 `sequence: &quot;Ctrl+Shift+N&quot;`; keys: CTRL+SHIFT+N (4571c44de96bf7f3)
- L833 `Shortcut { sequence: &quot;Alt+Left&quot;; onActivated: root.goBack() }`; keys: ALT+LEFT (76be19a3b4d3968c)
- L834 `Shortcut { sequence: &quot;Alt+Right&quot;; onActivated: root.goForward() }`; keys: ALT+RIGHT (da1fd3c470f9fc6e)
- L835 `Shortcut { sequence: &quot;Alt+Up&quot;; onActivated: root.goUp() }`; keys: ALT+UP (27e008170d1e9291)
- L836 `Shortcut {`; keys: dynamic (86ecb5efdd50d75a)
- L837 `sequence: &quot;Return&quot;`; keys: RETURN (5f25c029d7753b74)

### apps/music/chrome/MusicShell.qml

- L161 `Shortcut {`; keys: dynamic (46fe86c51476fd94)
- L162 `sequence: &quot;Ctrl+F&quot;`; keys: CTRL+F (9c17a71ebeaa2c2d)
- L165 `Shortcut {`; keys: dynamic (99662020a788bf5e)
- L166 `sequences: [&quot;F5&quot;, &quot;Ctrl+R&quot;]`; keys: F5 / CTRL+R (2c8c167346c854c4)
- L171 `Shortcut {`; keys: dynamic (59156a5ffbf140cc)
- L172 `sequence: &quot;Alt+Left&quot;`; keys: ALT+LEFT (f6e7b60f6b3f21f0)
- L175 `Shortcut {`; keys: dynamic (9696262ef0070077)
- L176 `sequence: &quot;Alt+Right&quot;`; keys: ALT+RIGHT (839c171b203b176c)
- L179 `Shortcut {`; keys: dynamic (b4967279ea36a168)
- L180 `sequence: &quot;Space&quot;`; keys: SPACE (4c58e6f2b187971a)
- L184 `Shortcut {`; keys: dynamic (622c0791de16db78)
- L185 `sequence: &quot;Ctrl+Right&quot;`; keys: CTRL+RIGHT (944568bedc0a3a26)
- L188 `Shortcut {`; keys: dynamic (c4b7de6bfb402c39)
- L189 `sequence: &quot;Ctrl+Left&quot;`; keys: CTRL+LEFT (249f6c2c42b1b8f4)
- L192 `Shortcut {`; keys: dynamic (54363fb21f83b7cf)
- L193 `sequence: &quot;Ctrl+Up&quot;`; keys: CTRL+UP (dceaec934adab406)
- L196 `Shortcut {`; keys: dynamic (2015dd7f48c209a7)
- L197 `sequence: &quot;Ctrl+Down&quot;`; keys: CTRL+DOWN (e2e3165066aed479)
- L200 `Shortcut {`; keys: dynamic (b2c787baa38fd98e)
- L201 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (d9caa8f8dbb44cd4)
- L204 `Shortcut {`; keys: dynamic (b7166cc812e2854a)
- L205 `sequence: &quot;M&quot;`; keys: M (e85b0b0832bd6a0b)
- L210 `Shortcut {`; keys: dynamic (159a4cb5b16217f8)
- L211 `sequence: &quot;Ctrl+A&quot;`; keys: CTRL+A (cccfb3741bb9bcfc)
- L218 `Shortcut {`; keys: dynamic (06ddd296960914b0)
- L219 `sequence: &quot;Escape&quot;`; keys: ESCAPE (349fa19bcc8221e5)
- L223 `Shortcut {`; keys: dynamic (669ab46a73da4e5f)
- L224 `sequences: [&quot;F11&quot;, &quot;F&quot;]`; keys: F11 / F (c32a4ab3ea70a02c)
- L228 `Shortcut {`; keys: dynamic (3f7f68a3e0bb4649)
- L229 `sequence: &quot;Escape&quot;`; keys: ESCAPE (c5a9285b92b050e4)
- L233 `Shortcut {`; keys: dynamic (2c1f0ec328149c75)
- L234 `sequence: &quot;Ctrl+B&quot;`; keys: CTRL+B (8a568ea23520b937)
- L237 `Shortcut {`; keys: dynamic (4da502f712159b92)
- L238 `sequence: &quot;Ctrl+M&quot;`; keys: CTRL+M (802261ef3770ee16)
- L241 `Shortcut {`; keys: dynamic (9fb410076866f933)
- L242 `sequence: &quot;L&quot;`; keys: L (7ed1a465d6fc9a25)
- L246 `Shortcut {`; keys: dynamic (98d2f80c64630507)
- L247 `sequence: &quot;S&quot;`; keys: S (5f5d7de7d4a82baa)
- L251 `Shortcut {`; keys: dynamic (310a481f9fa2f71b)
- L252 `sequence: &quot;R&quot;`; keys: R (f892bcc847187720)
- L256 `Shortcut {`; keys: dynamic (badb76591831e76b)
- L257 `sequence: &quot;Q&quot;`; keys: Q (9ef28088259cb53b)

### apps/notes/NotesAppContent.qml

- L301 `Shortcut {`; keys: dynamic (cb9263cac35b5351)
- L302 `sequences: [&quot;Ctrl+N&quot;]`; keys: CTRL+N (a099ef8c606ee1f3)
- L307 `Shortcut {`; keys: dynamic (fa0758233aee7b19)
- L308 `sequences: [&quot;Ctrl+F&quot;]`; keys: CTRL+F (e488a99ab9f36f58)
- L313 `Shortcut {`; keys: dynamic (18d5f937cb9008c8)
- L314 `sequences: [&quot;Ctrl+Shift+F&quot;]`; keys: CTRL+SHIFT+F (424c20323466d9d5)
- L319 `Shortcut {`; keys: dynamic (bd0ccac3cae3fdf7)
- L320 `sequences: [&quot;Escape&quot;]`; keys: ESCAPE (167855cd87198042)

### modules/common/Appearance.qml

- L391 `+ &quot;\|\| hyprctl eval &#x27;hl.config({ decoration = { blur = { enabled = true } } })&#x27;&quot;]`; keys: dynamic (47fa2d7611a2ee1f)

### modules/common/DevToolsRegistry.qml

- L1399 `sampleInput: &quot;bind = SUPER SHIFT, T, exec, kitty\nbindl = , Print, exec, grim\nSuper+Q: killactive\nCtrl+Alt+Delete → exit\nhl.bind(\&quot;SUPER + D\&quot;, hl.dsp.window.float({ action = \&quot;toggle\&quot; }))\nbind = SUPER, B, movefocsu, l&quot;,`; keys: ALT+BIND = SUPER SHIFT, T, EXEC, KITTY\NBINDL = , PRINT, EXEC, GRIM\NSUPER+Q: KILLACTIVE\NCTRL+DELETE → EXIT\NHL.BIND(\ (b7e1bf4f98b3dde9)

### modules/common/draw/LiveDrawWindow.qml

- L816 `+ &#x27;M${cx - r} ${cy}A${r} ${r} 0 1 0 ${cx + r} ${cy}A${r} ${r} 0 1 0 ${cx - r} ${cy}Z&#x27;`; keys: dynamic (ea74abd49ebc8452)

### modules/common/functions/devtools.js

- L19946 `out.push(&#x27;${indent}hl.bind(&quot;${hkbEscapeLuaString(combo)}&quot;, function() end${optsStr})&#x27;);`; keys: ${HKBESCAPELUASTRING(COMBO)} (b86482631ced96a4)
- L19951 `out.push(&#x27;${indent}hl.bind(&quot;${hkbEscapeLuaString(combo)}&quot;, ${actionRes.expr}${optsStr})&#x27;);`; keys: ${HKBESCAPELUASTRING(COMBO)} (bd5fbf1a7db4e3ea)
- L19954 `out.push(&#x27;${indent}-- hl.bind(&quot;${hkbEscapeLuaString(combo)}&quot;, &quot;${hkbEscapeLuaString(e.dispatcher)}&quot;${dispArg}${optsStr})&#x27;);`; keys: ${HKBESCAPELUASTRING(COMBO)} (00a4041371a3fb07)
- L20083 `error: &quot;No valid keybinds found. Use Lua hl.bind(...), hyprland.conf (bind = ...), or Super+Key: dispatcher [arg].&quot;`; keys: NO VALID KEYBINDS FOUND. USE LUA HL.BIND(...), HYPRLAND.CONF (BIND = ...), OR SUPER+KEY: DISPATCHER [ARG]. (1cd8f5a8848aee3c)

### modules/common/quickToggles/AndroidQuickPanel.qml

- L82 `Shortcut {`; keys: dynamic (f54d18ee8eebe541)
- L83 `sequence: &quot;Escape&quot;`; keys: ESCAPE (e10e4d5af0b01c01)

### modules/common/utils/ScreenshotAction.qml

- L95 `+ &#x27;${cleanup}&#x27;];`; keys: dynamic (52fb1df5e70d1ae7)

### modules/ii/background/shortcuts/DesktopShortcutContextDialog.qml

- L110 `+ &#x27;cd -- &quot;$p&quot; 2&gt;/dev/null \|\| cd -- &quot;$(dirname -- &quot;$1&quot;)&quot; \|\| exit 1; exec ${terminal}${run}&#x27;,`; keys: dynamic (a4e6a8e5ec26bf41)

### modules/ii/bar/widgets/notifications/packGlyph.js

- L30 `+ &#x27;&lt;rect width=&quot;192&quot; height=&quot;192&quot; fill=&quot;${color}&quot; mask=&quot;url(#iiGlyph)&quot;/&gt;&#x27;;`; keys: dynamic (af7433cdfc1befa3)

### modules/ii/cheatsheet/CheatsheetWorkspaces.qml

- L591 `Shortcut {`; keys: dynamic (030db6689298380a)
- L593 `sequences: [&quot;Ctrl+1&quot;, &quot;Ctrl+&amp;&quot;]`; keys: CTRL+1 / CTRL+&amp; (c367b539fc98308d)
- L596 `Shortcut {`; keys: dynamic (f99840a702be1ba6)
- L598 `sequences: [&quot;Ctrl+2&quot;, &quot;Ctrl+é&quot;]`; keys: CTRL+2 / CTRL+É (08c15ee8d358943c)
- L601 `Shortcut {`; keys: dynamic (29ccdf58cbd47fa1)
- L603 `sequences: [&quot;Ctrl+3&quot;, &quot;Ctrl+\&quot;&quot;]`; keys: CTRL+3 / CTRL+\ (85e6247b015a3c34)
- L606 `Shortcut {`; keys: dynamic (d4c08637402dfe23)
- L608 `sequences: [&quot;Ctrl+4&quot;, &quot;Ctrl+&#x27;&quot;]`; keys: CTRL+4 / CTRL (ca20b59a23b99ca6)
- L611 `Shortcut {`; keys: dynamic (493fe5b330d2baad)
- L613 `sequences: [&quot;Ctrl+5&quot;, &quot;Ctrl+(&quot;]`; keys: CTRL+5 / CTRL+( (9db6e7f3ca670362)
- L616 `Shortcut {`; keys: dynamic (ed8f3686985313a3)
- L618 `sequences: [&quot;Ctrl+6&quot;, &quot;Ctrl+-&quot;]`; keys: CTRL+6 / CTRL+- (d8233d69b082d644)
- L621 `Shortcut {`; keys: dynamic (3096cdaf86d0af77)
- L623 `sequences: [&quot;Ctrl+7&quot;, &quot;Ctrl+è&quot;]`; keys: CTRL+7 / CTRL+È (fd30a752fff0146b)
- L626 `Shortcut {`; keys: dynamic (745b3f182e30b007)
- L628 `sequences: [&quot;Ctrl+8&quot;, &quot;Ctrl+_&quot;]`; keys: CTRL+8 / CTRL+_ (da815792957799e7)
- L631 `Shortcut {`; keys: dynamic (a6f88c1f623541cc)
- L633 `sequences: [&quot;Ctrl+9&quot;, &quot;Ctrl+ç&quot;]`; keys: CTRL+9 / CTRL+Ç (1a9434b19bc8978e)
- L637 `Shortcut {`; keys: dynamic (fae57ab150569c82)
- L639 `sequences: [&quot;Ctrl+Alt+1&quot;, &quot;Ctrl+Alt+&amp;&quot;]`; keys: CTRL+ALT+1 / CTRL+ALT+&amp; (e35447a2475482ae)
- L642 `Shortcut {`; keys: dynamic (8a1a155cdd9bf804)
- L644 `sequences: [&quot;Ctrl+Alt+2&quot;, &quot;Ctrl+Alt+é&quot;]`; keys: CTRL+ALT+2 / CTRL+ALT+É (c766b07254bcf40a)
- L647 `Shortcut {`; keys: dynamic (e17fa1c841b2ab65)
- L649 `sequences: [&quot;Ctrl+Alt+3&quot;, &quot;Ctrl+Alt+\&quot;&quot;]`; keys: CTRL+ALT+3 / CTRL+ALT+\ (08cfa3acd8e6dde5)
- L652 `Shortcut {`; keys: dynamic (126e7ad9cf091159)
- L654 `sequences: [&quot;Ctrl+Alt+4&quot;, &quot;Ctrl+Alt+&#x27;&quot;]`; keys: CTRL+ALT+4 / CTRL+ALT (ce175d68b96d70b3)
- L657 `Shortcut {`; keys: dynamic (8ffb3d7373153797)
- L659 `sequences: [&quot;Ctrl+Alt+5&quot;, &quot;Ctrl+Alt+(&quot;]`; keys: CTRL+ALT+5 / CTRL+ALT+( (6aab2c17b852bd87)
- L662 `Shortcut {`; keys: dynamic (8f0e565079d94faf)
- L664 `sequences: [&quot;Ctrl+Alt+6&quot;, &quot;Ctrl+Alt+-&quot;]`; keys: CTRL+ALT+6 / CTRL+ALT+- (bf5c375d12591758)
- L667 `Shortcut {`; keys: dynamic (581d55cfe685eb5d)
- L669 `sequences: [&quot;Ctrl+Alt+7&quot;, &quot;Ctrl+Alt+è&quot;]`; keys: CTRL+ALT+7 / CTRL+ALT+È (b666cda4e2eb2165)
- L672 `Shortcut {`; keys: dynamic (f661725a9214d8ea)
- L674 `sequences: [&quot;Ctrl+Alt+8&quot;, &quot;Ctrl+Alt+_&quot;]`; keys: CTRL+ALT+8 / CTRL+ALT+_ (8a5376daf91b6870)
- L677 `Shortcut {`; keys: dynamic (a4dbe04785135d12)
- L679 `sequences: [&quot;Ctrl+Alt+9&quot;, &quot;Ctrl+Alt+ç&quot;]`; keys: CTRL+ALT+9 / CTRL+ALT+Ç (33617ff7b366a73c)
- L683 `Shortcut {`; keys: dynamic (f61fc626355b1d08)
- L685 `sequence: &quot;/&quot;`; keys: / (1a4d4653ad4cc657)
- L689 `Shortcut {`; keys: dynamic (c569890eaa6ed779)
- L691 `sequence: &quot;Ctrl+N&quot;`; keys: CTRL+N (df984632159190d4)
- L699 `Shortcut {`; keys: dynamic (61b8788a2a8064fd)
- L701 `sequence: &quot;Escape&quot;`; keys: ESCAPE (09a70be3c59ff3a9)

### modules/ii/cheatsheet/commands/CheatsheetCommands.qml

- L182 `Shortcut {`; keys: dynamic (ebce2e883fd40c89)
- L184 `sequence: &quot;Ctrl+F&quot;`; keys: CTRL+F (b2d6f8c37ed2a28c)
- L187 `Shortcut {`; keys: dynamic (b5e375db22bb9bba)
- L189 `sequence: &quot;Ctrl+N&quot;`; keys: CTRL+N (5a315208b1ea5a4b)
- L192 `Shortcut {`; keys: dynamic (79be843004a787c5)
- L194 `sequence: &quot;Ctrl+I&quot;`; keys: CTRL+I (4fac0cc2e65f1fca)
- L197 `Shortcut {`; keys: dynamic (076b5d1e06837872)
- L199 `sequence: &quot;Down&quot;`; keys: DOWN (fe3aef03c3579743)
- L202 `Shortcut {`; keys: dynamic (6876a57ca7463293)
- L204 `sequence: &quot;Up&quot;`; keys: UP (907e99cfa38e93e1)
- L207 `Shortcut {`; keys: dynamic (972311d99b81796b)
- L209 `sequences: [&quot;Ctrl+Return&quot;, &quot;Ctrl+Enter&quot;]`; keys: CTRL+RETURN / CTRL+ENTER (4885f5aed96be64b)
- L212 `Shortcut {`; keys: dynamic (926e1255734852c7)
- L214 `sequence: &quot;Ctrl+E&quot;`; keys: CTRL+E (0115c53c1178d3f2)
- L217 `Shortcut {`; keys: dynamic (4022abc931f65b00)
- L219 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (9e75f58a1e9e5fe2)
- L225 `Shortcut {`; keys: dynamic (fe3b8faa8585c538)
- L227 `sequence: &quot;Escape&quot;`; keys: ESCAPE (729549f6978a1d23)
- L248 `Shortcut {`; keys: dynamic (0c4572f920fb5a82)
- L250 `sequences: [&quot;Alt+&quot; + (tagShortcut.index + 1), &quot;Alt+&quot; + tagShortcut.shiftedDigits[tagShortcut.index]]`; keys: ALT / ALT (a149e2beb72429e8)
- L1018 `Shortcut {`; keys: dynamic (fafc43a447760524)
- L1020 `sequence: &quot;Down&quot;`; keys: DOWN (33cdd7dfa03b1496)
- L1023 `Shortcut {`; keys: dynamic (cad646dac7c4d6be)
- L1025 `sequence: &quot;Up&quot;`; keys: UP (1eac29c470f2ef57)
- L1028 `Shortcut {`; keys: dynamic (212eab978932b02d)
- L1030 `sequences: [&quot;Ctrl+Return&quot;, &quot;Ctrl+Enter&quot;]`; keys: CTRL+RETURN / CTRL+ENTER (f9e6302ae4e5da7c)

### modules/ii/cheatsheet/commands/CommandForm.qml

- L121 `Shortcut {`; keys: dynamic (0f2b67865e1d6623)
- L123 `sequences: [&quot;Ctrl+Return&quot;, &quot;Ctrl+Enter&quot;]`; keys: CTRL+RETURN / CTRL+ENTER (bfc4248c4d9e1c6a)
- L126 `Shortcut {`; keys: dynamic (afebbb2f69bccb59)
- L128 `sequence: &quot;Escape&quot;`; keys: ESCAPE (8f01ca43536a4a13)

### modules/ii/overview/OverviewWindow.qml

- L272 `+ &#x27; &amp;&amp; notify-send -a Overview -i &#x27;${q(path)}&#x27; &#x27;${q(Translation.tr(&quot;Screenshot saved&quot;))}&#x27; &#x27;${q(root.appName)}&#x27;&#x27;]);`; keys: dynamic (e8ffb46a2fcd7fd1)

### modules/ii/regionSelector/RegionSelection.qml

- L1027 `Shortcut {`; keys: dynamic (f6ce0ea56aeabcad)
- L1028 `sequence: &quot;Escape&quot;`; keys: ESCAPE (a9dfab5aae575d12)
- L1032 `Shortcut {`; keys: dynamic (a872bcbe173a586f)
- L1033 `sequence: &quot;Ctrl+Z&quot;`; keys: CTRL+Z (5a5fdf5b866a444b)

### modules/ii/topLayer/TopLayerPanel.qml

- L427 `Shortcut {`; keys: dynamic (df993f804a8963f1)
- L428 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (81c7f06e191c7128)
- L432 `Shortcut {`; keys: dynamic (cc325e557e4d74c4)
- L433 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (ae33cf59a6ae75ae)
- L437 `Shortcut {`; keys: dynamic (08ffc60e2ddb65bd)
- L438 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (34ec933c42de93c1)
- L1134 `Shortcut {`; keys: dynamic (ed6eb3d71fc45ff4)
- L1135 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (24caf31545cb6baa)
- L1139 `Shortcut {`; keys: dynamic (cc1b68eb66ecab10)
- L1140 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (3177a429731227a7)
- L1144 `Shortcut {`; keys: dynamic (39d886557a734203)
- L1145 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (aabd24d34904a9be)

### modules/settings/configs/hyprland/HyprKeyCapture.qml

- L125 `: &#x27;hl.define_submap(&quot;${name}&quot;, function() hl.bind(&quot;ESCAPE&quot;, function() &#x27;`; keys: ${NAME} (901b4d1c20f99b7e)
- L126 `+ &#x27;hl.dispatch(hl.dsp.submap(&quot;reset&quot;)) end, { non_consuming = true }) end) &#x27;;`; keys: dynamic (eceee97a6bae7d0c)
- L129 `+ &#x27;if hl.get_current_submap() == &quot;&quot; then hl.dispatch(hl.dsp.submap(&quot;${name}&quot;)) end&#x27;]);`; keys: dynamic (984d9a55a1fbb6fc)

### modules/settings/configs/presets/PublishDialog.qml

- L90 `+ &#x27;exec grim ${onScreen}&#x27;${StringUtils.shellSingleQuoteEscape(target)}&#x27;&#x27;];`; keys: dynamic (bf9b28053b68b0e1)

### scripts/filemanager/save_target.py

- L5 `Prints one JSON object per call: {&quot;targets&quot;: [{&quot;path&quot;, &quot;exists&quot;, &quot;isDir&quot;, &quot;free&quot;}]}.`; keys: dynamic (893187364995e48f)

### scripts/hyprland/cursor_pictures.py

- L8 `Prints one line per theme: {&quot;theme&quot;: name, &quot;pictures&quot;: {shape: png path}}. A theme that ships`; keys: dynamic (0f0f213ed3b77fd2)

### scripts/programs/programs.py

- L428 `+ glob.glob(f&quot;/var/lib/dpkg/info/{glob.escape(name)}:*.list&quot;)`; keys: dynamic (4bd1aea84226dc88)

### scripts/settings/search_landmarks.py

- L16 `Prints {&quot;landmarks&quot;: [{pageId, subPage, key, subPageTitle}]}; keys are untranslated.`; keys: dynamic (c6c29870226eb1b5)
- L451 `+ list((p.get(&quot;searchSubPages&quot;) or {}).values()))`; keys: dynamic (c7284fca23638310)

### services/EasyEffects.qml

- L459 `+ &quot;v=$(easyeffects --version 2&gt;/dev/null \| grep -o &#x27;[0-9]\\+&#x27; \| head -1); echo \&quot;native ${v:-8}\&quot;; fi; &quot;`; keys: dynamic (12a67faa5d7d3678)
- L461 `+ &quot;v=$(flatpak info com.github.wwmm.easyeffects 2&gt;/dev/null \| awk &#x27;/Version:/{print $2}&#x27; \| cut -d. -f1); &quot;`; keys: dynamic (ad0a83ee0dc476f4)
- L462 `+ &quot;echo \&quot;flatpak ${v:-8}\&quot;; fi&quot;]`; keys: dynamic (5081d6ccc2cc9b2e)
- L620 `+ &quot;printf &#x27;%s\\t&#x27; \&quot;$b\&quot;; tr -d &#x27;\\n\\r&#x27; &lt; \&quot;$f\&quot;; printf &#x27;\\n&#x27;; done&quot;, &quot;_&quot;, &#x27;${root.presetsDir}/${pipeline}&#x27;], (code, text) =&gt; {`; keys: dynamic (9bbc70e7d69a7e75)
- L644 `+ &quot;mv -f \&quot;$f.ii-tmp\&quot; \&quot;$f\&quot;&quot;, &quot;_&quot;, &#x27;${root.presetsDir}/${pipeline}&#x27;, name, text], code =&gt; {`; keys: dynamic (568dc713bc5c244f)
- L711 `+ &quot;zenity --file-selection --file-filter=&#x27;EasyEffects presets \| *.json&#x27; 2&gt;/dev/null; else exit 3; fi&quot;], (code, text) =&gt; {`; keys: dynamic (14fa02c06bae44d9)

### services/GameDetector.qml

- L291 `+ &#x27;treating ${root.focusedWindow?.[&quot;class&quot;] ?? root.focusedAddress} as a game&#x27;);`; keys: dynamic (bd7d788916db86ea)
- L399 `+ &#x27;mangohud=${root.mangoHudGame \|\| &quot;-&quot;} gpuPolling=${root.gpuRequested} gpu=${root.gpuPercent}% &#x27;`; keys: dynamic (3a6ade72cccb9228)
- L400 `+ &#x27;focusedFullscreen=${root.focusedFullscreen}&#x27;);`; keys: dynamic (72e45606e507d60d)
- L407 `+ &#x27;${root.gpuHold.running ? &quot;counting&quot; : &quot;idle&quot;}&#x27;);`; keys: dynamic (833518c62128a1db)

### services/HyprlandData.qml

- L532 `+ &#x27;{ [ -e &quot;$f&quot; ] \|\| : &gt; &quot;$f&quot;; } \|\| exit 1; &#x27;`; keys: dynamic (05d04b1b1f5778d5)

### services/ThemePreviewCache.qml

- L219 `+ &#x27;venv=&quot;\${ILLOGICAL_IMPULSE_VIRTUAL_ENV:-\${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/.venv}&quot;; &#x27;`; keys: dynamic (34b36d0133501cc4)
- L221 `+ &#x27;token=${PreviewLogic.shellQuote(token)}; tok=$(cat &quot;$token&quot; 2&gt;/dev/null \|\| echo 0); &#x27;`; keys: dynamic (d41dfd276ec49c54)
- L222 `+ &#x27;exec python3 ${PreviewLogic.shellQuote(script)} --path ${PreviewLogic.shellQuote(wallpaper)} &#x27;`; keys: dynamic (8c39ec80d599bd97)
- L223 `+ &#x27;--mode ${mode} --termscheme ${PreviewLogic.shellQuote(termscheme)} --blend_bg_fg &#x27;`; keys: dynamic (07cfda6eab197f9b)
- L224 `+ &#x27;--all-previews ${PreviewLogic.shellQuote(out)} &#x27;`; keys: dynamic (819b7f29741f0ff6)
