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
| dynamic / unnamed | qs -c shell ipc call background toggleCenteredWallpaper | ported | Target background (toggleCenteredWallpaper) flips end-4-PC&#x27;s centered wallpaper option. Ryogami draws the desktop wallpaper, so it only shows on the item&#x27;s lock surface. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | ryoku-shell lock | platform | Locking is Ryoku&#x27;s lock route. Upstream&#x27;s LockScreen panel that holds the lock target is never loaded, the item&#x27;s lock surface draws inside Ryoku&#x27;s lock process instead. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | Target bar (toggle, open, close) is live while the end-4-PC bar is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call mediaControls toggle | ported | Target mediaControls (toggle, open, close) is live while the complete end-4-PC subshell is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream&#x27;s OSD panel that holds the osdVolume target is not loaded. Ryoku&#x27;s OSD feed shows end-4-PC&#x27;s indicator when volume or brightness changes. |
| dynamic / unnamed | qs -c shell ipc call osk toggle | ported | Target osk (toggle, open, close) is live while the complete end-4-PC subshell is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call overlay toggle | ported | Target overlay (toggle) is live while the complete end-4-PC subshell is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call search toggle | ported | Target search (toggle, open, close, workspacesToggle, clipboardToggle) is live while an end-4-PC launcher, overview or clipboard part is selected. Ryoku&#x27;s launcher route opens the same overview. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call session toggle | ported | Target session (toggle, open, close) is live while the end-4-PC session screen is the power menu. Ryoku&#x27;s power route opens it too. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call settings toggle | ported | Target settings (toggle, open, close) opens end-4-PC&#x27;s settings window while the complete subshell is selected. Hub calls settings open for the item&#x27;s settings entry. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft toggle | ported | Target sidebarLeft (toggle, open, close) is live while the complete end-4-PC subshell is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | ryoku-shell quicksettings | ported | Ryoku&#x27;s control menu window hosts end-4-PC&#x27;s right sidebar content, so upstream&#x27;s SidebarRight panel and its sidebarRight target are not loaded. The control menu route opens it. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | Target bar (toggle, open, close) from the vertical bar, live while the end-4-PC bar is selected in vertical mode. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call wallpaperSelector toggle | ported | Target wallpaperSelector (toggle, random) is live while the end-4-PC wallpaper selector is the wallpaper picker. random applies through Ryogami. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream&#x27;s GlobalShortcut wrapper only activates on Hyprland and the port&#x27;s WM never reports it, so it registers nothing. Each upstream shortcut name has its own row. |
| dynamic / unnamed | qs -c shell ipc call mpris playPause | ported | Target mpris (playPause, previous, next, pauseAll) is live while an end-4-PC part that shows media is loaded. Ryoku&#x27;s media keys already drive MPRIS. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut workspaceNumber. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. Hold-Super workspace numbers need key press and release events from the compositor and have no IPC equivalent. |
| dynamic / unnamed | qs -c shell ipc call background toggleCenteredWallpaper | ported | Upstream shortcut centeredWallpaperToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is background toggleCenteredWallpaper over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | ryoku-shell lock | platform | Upstream shortcut lock. Locking is Ryoku&#x27;s lock route, upstream&#x27;s LockScreen panel is never loaded. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut lockFocus. Hyprland refocus workaround for the lock screen. Ryoku&#x27;s lock process owns lock focus. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | Upstream shortcut barToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call bar open | ported | Upstream shortcut barOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call bar close | ported | Upstream shortcut barClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call mediaControls toggle | ported | Upstream shortcut mediaControlsToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is mediaControls toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call mediaControls open | ported | Upstream shortcut mediaControlsOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is mediaControls open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call mediaControls close | ported | Upstream shortcut mediaControlsClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is mediaControls close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut osdVolumeTrigger. Upstream&#x27;s OSD panel is not loaded. Ryoku&#x27;s OSD feed shows end-4-PC&#x27;s indicator on volume changes. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut osdVolumeHide. Upstream&#x27;s OSD panel is not loaded. Ryoku&#x27;s OSD hides the indicator on its own timeout. |
| dynamic / unnamed | qs -c shell ipc call osk toggle | ported | Upstream shortcut oskToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is osk toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call osk open | ported | Upstream shortcut oskOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is osk open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call osk close | ported | Upstream shortcut oskClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is osk close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call overlay toggle | ported | Upstream shortcut overlayToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is overlay toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call search toggle | ported | Upstream shortcut searchToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is search toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call search close | ported | Upstream shortcut overviewWorkspacesClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is search close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call search workspacesToggle | ported | Upstream shortcut overviewWorkspacesToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is search workspacesToggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut searchToggleRelease. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. Opening search on Super release needs press and release events and a catch-all submap. Ryoku&#x27;s launcher route opens the overview. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut searchToggleReleaseInterrupt. Only pairs with searchToggleRelease, which is not ported. |
| dynamic / unnamed | qs -c shell ipc call search clipboardToggle | ported | Upstream shortcut overviewClipboardToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is search clipboardToggle over IPC, and Ryoku&#x27;s clipboard route opens it when the end-4-PC clipboard is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut overviewEmojiToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. Upstream has no IPC call for it. Typing the emoji prefix in the overview search does the same. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut overviewSymbolsToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. Upstream has no IPC call for it. Typing the symbols prefix in the overview search does the same. |
| dynamic / unnamed | qs -c shell ipc call session toggle | ported | Upstream shortcut sessionToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is session toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call session open | ported | Upstream shortcut sessionOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is session open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call session close | ported | Upstream shortcut sessionClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is session close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call settings toggle | ported | Upstream shortcut settingsToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is settings toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft toggle | ported | Upstream shortcut sidebarLeftToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is sidebarLeft toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft open | ported | Upstream shortcut sidebarLeftOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is sidebarLeft open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft close | ported | Upstream shortcut sidebarLeftClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is sidebarLeft close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut sidebarLeftToggleDetach. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. Ctrl+D inside the left sidebar detaches it, upstream has no IPC call for it. |
| dynamic / unnamed | ryoku-shell quicksettings | ported | Upstream shortcut sidebarRightToggle. Ryoku&#x27;s control menu window hosts end-4-PC&#x27;s right sidebar and its route opens and closes it. |
| dynamic / unnamed | ryoku-shell quicksettings | ported | Upstream shortcut sidebarRightOpen. Ryoku&#x27;s control menu route opens end-4-PC&#x27;s right sidebar. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut sidebarRightClose. Escape or the control menu route closes end-4-PC&#x27;s right sidebar, Ryoku has no separate close route. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | Upstream shortcut barToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call bar open | ported | Upstream shortcut barOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call bar close | ported | Upstream shortcut barClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call wallpaperSelector toggle | ported | Upstream shortcut wallpaperSelectorToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is wallpaperSelector toggle over IPC, and Ryoku&#x27;s wallpaper route opens it when it is the selected picker. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call wallpaperSelector random | ported | Upstream shortcut wallpaperSelectorRandom. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is wallpaperSelector random over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call background toggleCenteredWallpaper | ported | Target background (toggleCenteredWallpaper) flips end-4-PC&#x27;s centered wallpaper option. Ryogami draws the desktop wallpaper, so it only shows on the item&#x27;s lock surface. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | ryoku-shell lock | platform | Locking is Ryoku&#x27;s lock route. Upstream&#x27;s LockScreen panel that holds the lock target is never loaded, the item&#x27;s lock surface draws inside Ryoku&#x27;s lock process instead. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | Target bar (toggle, open, close) is live while the end-4-PC bar is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call mediaControls toggle | ported | Target mediaControls (toggle, open, close) is live while the complete end-4-PC subshell is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream&#x27;s OSD panel that holds the osdVolume target is not loaded. Ryoku&#x27;s OSD feed shows end-4-PC&#x27;s indicator when volume or brightness changes. |
| dynamic / unnamed | qs -c shell ipc call osk toggle | ported | Target osk (toggle, open, close) is live while the complete end-4-PC subshell is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call overlay toggle | ported | Target overlay (toggle) is live while the complete end-4-PC subshell is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call search toggle | ported | Target search (toggle, open, close, workspacesToggle, clipboardToggle) is live while an end-4-PC launcher, overview or clipboard part is selected. Ryoku&#x27;s launcher route opens the same overview. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call session toggle | ported | Target session (toggle, open, close) is live while the end-4-PC session screen is the power menu. Ryoku&#x27;s power route opens it too. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call settings toggle | ported | Target settings (toggle, open, close) opens end-4-PC&#x27;s settings window while the complete subshell is selected. Hub calls settings open for the item&#x27;s settings entry. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft toggle | ported | Target sidebarLeft (toggle, open, close) is live while the complete end-4-PC subshell is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | ryoku-shell quicksettings | ported | Ryoku&#x27;s control menu window hosts end-4-PC&#x27;s right sidebar content, so upstream&#x27;s SidebarRight panel and its sidebarRight target are not loaded. The control menu route opens it. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | Target bar (toggle, open, close) from the vertical bar, live while the end-4-PC bar is selected in vertical mode. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call wallpaperSelector toggle | ported | Target wallpaperSelector (toggle, random) is live while the end-4-PC wallpaper selector is the wallpaper picker. random applies through Ryogami. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream&#x27;s GlobalShortcut wrapper only activates on Hyprland and the port&#x27;s WM never reports it, so it registers nothing. Each upstream shortcut name has its own row. |
| dynamic / unnamed | qs -c shell ipc call mpris playPause | ported | Target mpris (playPause, previous, next, pauseAll) is live while an end-4-PC part that shows media is loaded. Ryoku&#x27;s media keys already drive MPRIS. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut workspaceNumber. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. Hold-Super workspace numbers need key press and release events from the compositor and have no IPC equivalent. |
| dynamic / unnamed | qs -c shell ipc call background toggleCenteredWallpaper | ported | Upstream shortcut centeredWallpaperToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is background toggleCenteredWallpaper over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | ryoku-shell lock | platform | Upstream shortcut lock. Locking is Ryoku&#x27;s lock route, upstream&#x27;s LockScreen panel is never loaded. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut lockFocus. Hyprland refocus workaround for the lock screen. Ryoku&#x27;s lock process owns lock focus. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | Upstream shortcut barToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call bar open | ported | Upstream shortcut barOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call bar close | ported | Upstream shortcut barClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call mediaControls toggle | ported | Upstream shortcut mediaControlsToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is mediaControls toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call mediaControls open | ported | Upstream shortcut mediaControlsOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is mediaControls open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call mediaControls close | ported | Upstream shortcut mediaControlsClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is mediaControls close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut osdVolumeTrigger. Upstream&#x27;s OSD panel is not loaded. Ryoku&#x27;s OSD feed shows end-4-PC&#x27;s indicator on volume changes. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut osdVolumeHide. Upstream&#x27;s OSD panel is not loaded. Ryoku&#x27;s OSD hides the indicator on its own timeout. |
| dynamic / unnamed | qs -c shell ipc call osk toggle | ported | Upstream shortcut oskToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is osk toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call osk open | ported | Upstream shortcut oskOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is osk open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call osk close | ported | Upstream shortcut oskClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is osk close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call overlay toggle | ported | Upstream shortcut overlayToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is overlay toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call search toggle | ported | Upstream shortcut searchToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is search toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call search close | ported | Upstream shortcut overviewWorkspacesClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is search close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call search workspacesToggle | ported | Upstream shortcut overviewWorkspacesToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is search workspacesToggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut searchToggleRelease. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. Opening search on Super release needs press and release events and a catch-all submap. Ryoku&#x27;s launcher route opens the overview. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut searchToggleReleaseInterrupt. Only pairs with searchToggleRelease, which is not ported. |
| dynamic / unnamed | qs -c shell ipc call search clipboardToggle | ported | Upstream shortcut overviewClipboardToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is search clipboardToggle over IPC, and Ryoku&#x27;s clipboard route opens it when the end-4-PC clipboard is selected. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut overviewEmojiToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. Upstream has no IPC call for it. Typing the emoji prefix in the overview search does the same. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut overviewSymbolsToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. Upstream has no IPC call for it. Typing the symbols prefix in the overview search does the same. |
| dynamic / unnamed | qs -c shell ipc call session toggle | ported | Upstream shortcut sessionToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is session toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call session open | ported | Upstream shortcut sessionOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is session open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call session close | ported | Upstream shortcut sessionClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is session close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call settings toggle | ported | Upstream shortcut settingsToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is settings toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft toggle | ported | Upstream shortcut sidebarLeftToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is sidebarLeft toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft open | ported | Upstream shortcut sidebarLeftOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is sidebarLeft open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft close | ported | Upstream shortcut sidebarLeftClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is sidebarLeft close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut sidebarLeftToggleDetach. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. Ctrl+D inside the left sidebar detaches it, upstream has no IPC call for it. |
| dynamic / unnamed | ryoku-shell quicksettings | ported | Upstream shortcut sidebarRightToggle. Ryoku&#x27;s control menu window hosts end-4-PC&#x27;s right sidebar and its route opens and closes it. |
| dynamic / unnamed | ryoku-shell quicksettings | ported | Upstream shortcut sidebarRightOpen. Ryoku&#x27;s control menu route opens end-4-PC&#x27;s right sidebar. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut sidebarRightClose. Escape or the control menu route closes end-4-PC&#x27;s right sidebar, Ryoku has no separate close route. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | Upstream shortcut barToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar toggle over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call bar open | ported | Upstream shortcut barOpen. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar open over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call bar close | ported | Upstream shortcut barClose. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is bar close over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call wallpaperSelector toggle | ported | Upstream shortcut wallpaperSelectorToggle. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is wallpaperSelector toggle over IPC, and Ryoku&#x27;s wallpaper route opens it when it is the selected picker. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call wallpaperSelector random | ported | Upstream shortcut wallpaperSelectorRandom. Upstream&#x27;s Hyprland global shortcut does not register under Ryoku. The same action is wallpaperSelector random over IPC. Add a chord for it in Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |

## Upstream definitions

### qml/end4pc/GlobalStates.qml

- L142 `CompositorGlobalShortcut {`; keys: dynamic (f1c2a930c5f0f8aa)
- L149 `IpcHandler {`; keys: dynamic (5bba2c583763845e)
- L156 `CompositorGlobalShortcut {`; keys: dynamic (41e124a271b0f81c)

### qml/end4pc/modules/common/models/quickToggles/BluetoothToggle.qml

- L13 `+ (BluetoothStatus.activeDeviceCount &gt; 1 ? &#x27; +${BluetoothStatus.activeDeviceCount - 1}&#x27; : &quot;&quot;)`; keys: dynamic (368228f6bfac6270)

### qml/end4pc/modules/common/panels/lock/LockScreen.qml

- L106 `IpcHandler {`; keys: dynamic (db23cb7a0a88e39d)
- L117 `CompositorGlobalShortcut {`; keys: dynamic (8512efc5917d2b10)
- L126 `CompositorGlobalShortcut {`; keys: dynamic (ba305e7d17a8b84e)

### qml/end4pc/modules/common/utils/ScreenshotAction.qml

- L36 `+ &#x27;-crop ${rw}x${rh}+${rx}+${ry} +repage&#x27;`; keys: dynamic (ed9f629c70d4dd55)

### qml/end4pc/modules/ii/bar/Bar.qml

- L297 `IpcHandler {`; keys: dynamic (ddf4b3ad268ec6aa)
- L313 `CompositorGlobalShortcut {`; keys: dynamic (b39e9c2dc85ac6a2)
- L322 `CompositorGlobalShortcut {`; keys: dynamic (e0068e0a95c2c5dc)
- L331 `CompositorGlobalShortcut {`; keys: dynamic (c02c9f3ff905fd78)

### qml/end4pc/modules/ii/mediaControls/MediaControls.qml

- L264 `IpcHandler {`; keys: dynamic (f8c79da426d4d4a9)
- L283 `CompositorGlobalShortcut {`; keys: dynamic (f762b9419ed188a4)
- L291 `CompositorGlobalShortcut {`; keys: dynamic (2f211378b5cb37e7)
- L299 `CompositorGlobalShortcut {`; keys: dynamic (fc51efdc81133002)

### qml/end4pc/modules/ii/onScreenDisplay/OnScreenDisplay.qml

- L207 `IpcHandler {`; keys: dynamic (17132788a4c2c6c9)
- L222 `CompositorGlobalShortcut {`; keys: dynamic (58a9c5bf5cc2c5b4)
- L230 `CompositorGlobalShortcut {`; keys: dynamic (1b263725a5ed22a6)

### qml/end4pc/modules/ii/onScreenKeyboard/OnScreenKeyboard.qml

- L136 `IpcHandler {`; keys: dynamic (8e9bda152300cb55)
- L152 `CompositorGlobalShortcut {`; keys: dynamic (27460ea55fb81639)
- L161 `CompositorGlobalShortcut {`; keys: dynamic (7dd08cb4ad09f890)
- L170 `CompositorGlobalShortcut {`; keys: dynamic (855a3a505752e3df)

### qml/end4pc/modules/ii/overlay/Overlay.qml

- L78 `IpcHandler {`; keys: dynamic (e682826e59676f1a)
- L86 `CompositorGlobalShortcut {`; keys: dynamic (81156a703d057a15)

### qml/end4pc/modules/ii/overview/Overview.qml

- L197 `IpcHandler {`; keys: dynamic (8b85c72bd737bb0a)
- L220 `CompositorGlobalShortcut {`; keys: dynamic (bf6ac7e258374aeb)
- L228 `CompositorGlobalShortcut {`; keys: dynamic (92866cd5a7fa0886)
- L236 `CompositorGlobalShortcut {`; keys: dynamic (497c51144536591b)
- L244 `CompositorGlobalShortcut {`; keys: dynamic (6bb02134a5a47f11)
- L260 `CompositorGlobalShortcut {`; keys: dynamic (2b97d6ec4e23954f)
- L268 `CompositorGlobalShortcut {`; keys: dynamic (246a4f1cd02c5973)
- L277 `CompositorGlobalShortcut {`; keys: dynamic (270b01073105901f)
- L286 `CompositorGlobalShortcut {`; keys: dynamic (5a106b40965866f3)

### qml/end4pc/modules/ii/sessionScreen/SessionScreen.qml

- L303 `IpcHandler {`; keys: dynamic (bcfca9baf64b134f)
- L319 `CompositorGlobalShortcut {`; keys: dynamic (2bfa15e5f9333600)
- L332 `CompositorGlobalShortcut {`; keys: dynamic (0f47228cf610ba67)
- L341 `CompositorGlobalShortcut {`; keys: dynamic (04bfd20f19786f32)

### qml/end4pc/modules/ii/settings/Settings.qml

- L167 `IpcHandler {`; keys: dynamic (f1baf964455db1b4)
- L174 `CompositorGlobalShortcut {`; keys: dynamic (1b5a47d3c9027354)

### qml/end4pc/modules/ii/sidebarLeft/SidebarLeft.qml

- L321 `IpcHandler {`; keys: dynamic (294b4b531aa7367a)
- L337 `CompositorGlobalShortcut {`; keys: dynamic (8131184fbe20467f)
- L346 `CompositorGlobalShortcut {`; keys: dynamic (a0e09a003b7a94b6)
- L355 `CompositorGlobalShortcut {`; keys: dynamic (3668e0d489b21929)
- L364 `CompositorGlobalShortcut {`; keys: dynamic (cfa6fa849189e82f)

### qml/end4pc/modules/ii/sidebarRight/SidebarRight.qml

- L185 `IpcHandler {`; keys: dynamic (b035b809d2160610)
- L201 `CompositorGlobalShortcut {`; keys: dynamic (4adc5201c4de2b90)
- L209 `CompositorGlobalShortcut {`; keys: dynamic (9db931031b5c96f2)
- L217 `CompositorGlobalShortcut {`; keys: dynamic (a8bfb4c224c4ac5d)

### qml/end4pc/modules/ii/sidebarRight/quickToggles/classicStyle/BluetoothToggle.qml

- L26 `+ (BluetoothStatus.activeDeviceCount &gt; 1 ? &#x27; +${BluetoothStatus.activeDeviceCount - 1}&#x27; : &quot;&quot;)`; keys: dynamic (9c498c86a985a464)

### qml/end4pc/modules/ii/verticalBar/VerticalBar.qml

- L288 `IpcHandler {`; keys: dynamic (2adcc957a09d7ef8)
- L295 `CompositorGlobalShortcut {`; keys: dynamic (02d70d2e12a1cab8)
- L300 `CompositorGlobalShortcut {`; keys: dynamic (cc639442f480276d)
- L305 `CompositorGlobalShortcut {`; keys: dynamic (378393e74c9c0b26)

### qml/end4pc/modules/ii/wallpaperSelector/WallpaperSelector.qml

- L129 `IpcHandler {`; keys: dynamic (048acc9d30176d80)
- L141 `CompositorGlobalShortcut {`; keys: dynamic (a20d76060fbf4360)
- L149 `CompositorGlobalShortcut {`; keys: dynamic (93483a3798cb559d)

### qml/end4pc/services/Ai.qml

- L731 `+ &#x27; ${headerString}&#x27;`; keys: dynamic (cedccb90609d1c00)
- L732 `+ (authHeader ? &#x27; ${authHeader}&#x27; : &quot;&quot;)`; keys: dynamic (4b3910bceb463864)
- L733 `+ &#x27; --data &#x27;${CF.StringUtils.shellSingleQuoteEscape(JSON.stringify(data))}&#x27;&#x27;`; keys: dynamic (6a87ff32b987917e)

### qml/end4pc/services/CompositorGlobalShortcut.qml

- L15 `sourceComponent: GlobalShortcut {`; keys: dynamic (f3ec81d0f41f8a22)

### qml/end4pc/services/LatexRenderer.qml

- L61 `+ &quot;&#x27;-output=${imagePath}&#x27; &quot;`; keys: dynamic (054d3a0278252f3c)
- L62 `+ &quot;&#x27;-textsize=${Appearance.font.pixelSize.normal}&#x27; &quot;`; keys: dynamic (a81a923fc893eb08)
- L63 `+ &quot;&#x27;-padding=${renderPadding}&#x27; &quot;`; keys: dynamic (1f2c3771ec194137)
- L65 `+ &quot;&#x27;-foreground=${Appearance.colors.colOnLayer1}&#x27; &quot;`; keys: dynamic (27b468cb327c70f5)

### qml/end4pc/services/MprisController.qml

- L181 `IpcHandler {`; keys: dynamic (769abf8abb06b87d)

### qml/end4pc/services/ai/GeminiApiStrategy.qml

- L216 `+ &#x27; -H &quot;x-goog-api-key: \$${apiKeyEnvVarName}&quot;&#x27;`; keys: dynamic (39ac2e34eb11c8bc)
- L220 `+ &#x27; -H &quot;X-Goog-Upload-Header-Content-Length: ${NUM_BYTES}&quot;&#x27;`; keys: dynamic (180a5f5e46760bab)
- L221 `+ &#x27; -H &quot;X-Goog-Upload-Header-Content-Type: \${${fileMimeTypeVarName}}&quot;&#x27;`; keys: dynamic (34340513225decba)
- L223 `+ &#x27; -d &quot;{&#x27;file&#x27;: {&#x27;display_name&#x27;: &#x27;Image&#x27;}}&quot; 2&gt; /dev/null&#x27;`; keys: dynamic (c3be4227f61f060c)
- L232 `+ &#x27; -H &quot;x-goog-api-key: \$${apiKeyEnvVarName}&quot;&#x27;`; keys: dynamic (5d8e1672730d1cef)
- L233 `+ &#x27; -H &quot;Content-Length: ${NUM_BYTES}&quot;&#x27;`; keys: dynamic (d3f93b6c5cf65e8d)
- L236 `+ &#x27; --data-binary &quot;@​${IMAGE_PATH}&quot; 2&gt; /dev/null &gt; &quot;${tmp_file_info_file}&quot;&#x27;`; keys: dynamic (83d6e6eddabab555)

### GlobalStates.qml

- L142 `CompositorGlobalShortcut {`; keys: dynamic (ebaeb5da180b662f)
- L149 `IpcHandler {`; keys: dynamic (0dda5385f9225e8c)
- L156 `CompositorGlobalShortcut {`; keys: dynamic (43ff8ef818f1461c)

### modules/common/models/quickToggles/BluetoothToggle.qml

- L13 `+ (BluetoothStatus.activeDeviceCount &gt; 1 ? &#x27; +${BluetoothStatus.activeDeviceCount - 1}&#x27; : &quot;&quot;)`; keys: dynamic (7dc38550795650ed)

### modules/common/panels/lock/LockScreen.qml

- L106 `IpcHandler {`; keys: dynamic (df4d6d87c65df9fa)
- L117 `CompositorGlobalShortcut {`; keys: dynamic (b7bdbc2ad3fcd18f)
- L126 `CompositorGlobalShortcut {`; keys: dynamic (0126bace721c5bec)

### modules/common/utils/ScreenshotAction.qml

- L36 `+ &#x27;-crop ${rw}x${rh}+${rx}+${ry} +repage&#x27;`; keys: dynamic (fcf8a419f9fc7340)

### modules/ii/bar/Bar.qml

- L297 `IpcHandler {`; keys: dynamic (b8a0a98814fa4d7b)
- L313 `CompositorGlobalShortcut {`; keys: dynamic (bf2b3e5177696e41)
- L322 `CompositorGlobalShortcut {`; keys: dynamic (ef489c5883634488)
- L331 `CompositorGlobalShortcut {`; keys: dynamic (616d5a3d98392af1)

### modules/ii/mediaControls/MediaControls.qml

- L264 `IpcHandler {`; keys: dynamic (c58904b2cf281ea3)
- L283 `CompositorGlobalShortcut {`; keys: dynamic (67fd10ab57d70ad4)
- L291 `CompositorGlobalShortcut {`; keys: dynamic (ab34b0d270fbe6a9)
- L299 `CompositorGlobalShortcut {`; keys: dynamic (8c5e9ea8541de0f7)

### modules/ii/onScreenDisplay/OnScreenDisplay.qml

- L207 `IpcHandler {`; keys: dynamic (bb342b63d3fb8620)
- L222 `CompositorGlobalShortcut {`; keys: dynamic (d76afbde33074702)
- L230 `CompositorGlobalShortcut {`; keys: dynamic (62c933cb55c38336)

### modules/ii/onScreenKeyboard/OnScreenKeyboard.qml

- L136 `IpcHandler {`; keys: dynamic (37acd45b1129717c)
- L152 `CompositorGlobalShortcut {`; keys: dynamic (3cda7fb969604c42)
- L161 `CompositorGlobalShortcut {`; keys: dynamic (f627ca34d753923b)
- L170 `CompositorGlobalShortcut {`; keys: dynamic (644638c1e244ef55)

### modules/ii/overlay/Overlay.qml

- L78 `IpcHandler {`; keys: dynamic (f5bec2782de89b4f)
- L86 `CompositorGlobalShortcut {`; keys: dynamic (84c14b3f793283c3)

### modules/ii/overview/Overview.qml

- L197 `IpcHandler {`; keys: dynamic (97ea3c2cb0498b97)
- L220 `CompositorGlobalShortcut {`; keys: dynamic (8a53b51e0138b71e)
- L228 `CompositorGlobalShortcut {`; keys: dynamic (eaec651e8f1d7311)
- L236 `CompositorGlobalShortcut {`; keys: dynamic (28d615c4020f79ca)
- L244 `CompositorGlobalShortcut {`; keys: dynamic (8e868d7e86a214bb)
- L260 `CompositorGlobalShortcut {`; keys: dynamic (1d4453ef573977ea)
- L268 `CompositorGlobalShortcut {`; keys: dynamic (5bce57ef29a9eb74)
- L277 `CompositorGlobalShortcut {`; keys: dynamic (b182041c8a35d311)
- L286 `CompositorGlobalShortcut {`; keys: dynamic (2512286a088907bd)

### modules/ii/sessionScreen/SessionScreen.qml

- L303 `IpcHandler {`; keys: dynamic (0bd9fcd0c44bca30)
- L319 `CompositorGlobalShortcut {`; keys: dynamic (a71dc07eee20ae6b)
- L332 `CompositorGlobalShortcut {`; keys: dynamic (d6e9e7ab85b5cf80)
- L341 `CompositorGlobalShortcut {`; keys: dynamic (f3885b9ada11a74b)

### modules/ii/settings/Settings.qml

- L170 `IpcHandler {`; keys: dynamic (c1cb26167cd444c5)
- L177 `CompositorGlobalShortcut {`; keys: dynamic (93c022c4619a53e0)

### modules/ii/sidebarLeft/SidebarLeft.qml

- L356 `IpcHandler {`; keys: dynamic (f5e28cfd997350d6)
- L372 `CompositorGlobalShortcut {`; keys: dynamic (8cd418333565e8de)
- L381 `CompositorGlobalShortcut {`; keys: dynamic (d2001a330fade4e0)
- L390 `CompositorGlobalShortcut {`; keys: dynamic (8bc91e12f1be371f)
- L399 `CompositorGlobalShortcut {`; keys: dynamic (85ada39dc6bde6c6)

### modules/ii/sidebarRight/SidebarRight.qml

- L185 `IpcHandler {`; keys: dynamic (ebc64cec83f44e30)
- L201 `CompositorGlobalShortcut {`; keys: dynamic (00fae48332e1f964)
- L209 `CompositorGlobalShortcut {`; keys: dynamic (ff8063b452e72374)
- L217 `CompositorGlobalShortcut {`; keys: dynamic (ab5fc54d6870d878)

### modules/ii/sidebarRight/quickToggles/classicStyle/BluetoothToggle.qml

- L26 `+ (BluetoothStatus.activeDeviceCount &gt; 1 ? &#x27; +${BluetoothStatus.activeDeviceCount - 1}&#x27; : &quot;&quot;)`; keys: dynamic (4bd560e1e6fe088a)

### modules/ii/verticalBar/VerticalBar.qml

- L288 `IpcHandler {`; keys: dynamic (f75b947c16a23a5e)
- L295 `CompositorGlobalShortcut {`; keys: dynamic (aa3e2be7b9f8e986)
- L300 `CompositorGlobalShortcut {`; keys: dynamic (8af1933e268d95c4)
- L305 `CompositorGlobalShortcut {`; keys: dynamic (d5f12d1478b2fdea)

### modules/ii/wallpaperSelector/WallpaperSelector.qml

- L129 `IpcHandler {`; keys: dynamic (00ca6ec71b07aad5)
- L141 `CompositorGlobalShortcut {`; keys: dynamic (4f6af4150d9981da)
- L149 `CompositorGlobalShortcut {`; keys: dynamic (d22438461bed377a)

### services/Ai.qml

- L731 `+ &#x27; ${headerString}&#x27;`; keys: dynamic (bff2749e0d0cf7a5)
- L732 `+ (authHeader ? &#x27; ${authHeader}&#x27; : &quot;&quot;)`; keys: dynamic (1421a3031e23a199)
- L733 `+ &#x27; --data &#x27;${CF.StringUtils.shellSingleQuoteEscape(JSON.stringify(data))}&#x27;&#x27;`; keys: dynamic (0c8243cd74555229)

### services/CompositorGlobalShortcut.qml

- L15 `sourceComponent: GlobalShortcut {`; keys: dynamic (9c12c00a0a5e6c23)

### services/LatexRenderer.qml

- L61 `+ &quot;&#x27;-output=${imagePath}&#x27; &quot;`; keys: dynamic (b9c258b7d8a0ca68)
- L62 `+ &quot;&#x27;-textsize=${Appearance.font.pixelSize.normal}&#x27; &quot;`; keys: dynamic (f9e64825973203a4)
- L63 `+ &quot;&#x27;-padding=${renderPadding}&#x27; &quot;`; keys: dynamic (2408df9d5a7c3fe0)
- L65 `+ &quot;&#x27;-foreground=${Appearance.colors.colOnLayer1}&#x27; &quot;`; keys: dynamic (3026877a159e6185)

### services/MprisController.qml

- L181 `IpcHandler {`; keys: dynamic (1858c03d62277fd8)

### services/ai/GeminiApiStrategy.qml

- L216 `+ &#x27; -H &quot;x-goog-api-key: \$${apiKeyEnvVarName}&quot;&#x27;`; keys: dynamic (30aa02ffbd435a1f)
- L220 `+ &#x27; -H &quot;X-Goog-Upload-Header-Content-Length: ${NUM_BYTES}&quot;&#x27;`; keys: dynamic (e15c20cfe0c4d564)
- L221 `+ &#x27; -H &quot;X-Goog-Upload-Header-Content-Type: \${${fileMimeTypeVarName}}&quot;&#x27;`; keys: dynamic (8b85133ece81467d)
- L223 `+ &#x27; -d &quot;{&#x27;file&#x27;: {&#x27;display_name&#x27;: &#x27;Image&#x27;}}&quot; 2&gt; /dev/null&#x27;`; keys: dynamic (97d5de3a84559edc)
- L232 `+ &#x27; -H &quot;x-goog-api-key: \$${apiKeyEnvVarName}&quot;&#x27;`; keys: dynamic (b64bc16fa950dcea)
- L233 `+ &#x27; -H &quot;Content-Length: ${NUM_BYTES}&quot;&#x27;`; keys: dynamic (f900f2d307b01d6c)
- L236 `+ &#x27; --data-binary &quot;@​${IMAGE_PATH}&quot; 2&gt; /dev/null &gt; &quot;${tmp_file_info_file}&quot;&#x27;`; keys: dynamic (ccf3bb15a7e5eb92)
