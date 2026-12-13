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
| dynamic / unnamed | not ported | excluded | Receives the colour the picker returns and shows it; the picker itself starts from imi&#x27;s own UI, so this callback gets no chord. |
| dynamic / unnamed | qs -c shell ipc call launchVideoEditor handle &lt;path&gt; | ported | IPC target &#x27;launchVideoEditor&#x27; (handle), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call videoEditorRender open | ported | IPC target &#x27;videoEditorRender&#x27; (mock, open, openFile, toggle, toggleFile, close, back), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call videoEditor toggle | ported | IPC target &#x27;videoEditor&#x27; (toggle, toggleFile, open, openFile, close), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call videoEditor toggle | ported | Upstream shortcut videoEditorToggle. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is videoEditor toggle over IPC. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call recordingToolbar toggle | ported | IPC target &#x27;recordingToolbar&#x27; opens Imi&#x27;s recording toolbar; capture runs through Ryoku&#x27;s Recorder. Add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call recordingToolbar toggle | ported | Upstream shortcut recordingToolbarToggle. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is recordingToolbar toggle over IPC. Add a chord in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call settings toggle | ported | IPC target &#x27;settings&#x27; (toggle, open, openPage, openSection, openSubPage), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call welcome toggle | ported | IPC target &#x27;welcome&#x27; (toggle, open, close), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call imi-osd toggle | ported | IPC target &#x27;imi-osd&#x27; (trigger, toggle, hide, open, pill), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call settings toggle | ported | Upstream shortcut settingsToggle. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is settings toggle over IPC. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call imi-phone keyboard | ported | IPC target &#x27;imi-phone&#x27; (keyboard, mirror, closeMirror, mirrorWindow, stopMirroring, toggleRecording), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call searchPanel open &lt;panelId&gt; | ported | IPC target &#x27;searchPanel&#x27; (open), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarRight toggle | ported | IPC target &#x27;sidebarRight&#x27; (toggle, close, open), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call appDrawer toggle | ported | Upstream shortcut appDrawerToggle. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is appDrawer toggle over IPC. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call recents toggle | ported | Upstream shortcut recentsToggle. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is recents toggle over IPC. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call appDrawer toggle | ported | IPC target &#x27;appDrawer&#x27; (toggle, close, open), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call tabletApp open &lt;appId&gt; | ported | IPC target &#x27;tabletApp&#x27; (open, close), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call recents toggle | ported | IPC target &#x27;recents&#x27; (toggle, close, open), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft toggle | ported | IPC target &#x27;sidebarLeft&#x27; (toggle, close, open), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarRight toggle | ported | Upstream shortcut sidebarRightToggle. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is sidebarRight toggle over IPC. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarRight open | ported | Upstream shortcut sidebarRightOpen. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is sidebarRight open over IPC. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarRight close | ported | Upstream shortcut sidebarRightClose. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is sidebarRight close over IPC. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft toggle | ported | Upstream shortcut sidebarLeftToggle. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is sidebarLeft toggle over IPC. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft open | ported | Upstream shortcut sidebarLeftOpen. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is sidebarLeft open over IPC. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call sidebarLeft close | ported | Upstream shortcut sidebarLeftClose. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. The same action is sidebarLeft close over IPC. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | Upstream shortcut workspaceNumber. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it. Hold-Super workspace numbers need key press and release events from the compositor and have no IPC equivalent. |
| dynamic / unnamed | qs -c shell ipc call editMode toggle | ported | IPC target &#x27;editMode&#x27; (toggle, open, close), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call editMode toggle | ported | Upstream shortcut editModeToggle, which upstream binds to Super+Shift+E. Quickshell&#x27;s global shortcut registers on Hyprland only and Ryoku installs no bind for it (Super+Shift+E is unused by Ryoku; Super+Shift+D stays Ryoku&#x27;s Stage Editor). The same action is editMode toggle over IPC; the imi desktop mounts Edit Mode&#x27;s chrome while the mode is on. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call mediaMode toggle | ported | IPC target &#x27;mediaMode&#x27; (toggle, open, close, chooseFiles, chooseFolder, setImmersiveLayout, setPanelsVisible, setImmersiveOptionsOpen, setMusicVideo, musicVideoStatus), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call imi open | ported | IPC target &#x27;imi&#x27; (open, openSettings, toggle), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | qs -c shell ipc call imi-desktopIcons refresh | ported | IPC target &#x27;imi-desktopIcons&#x27; (toggleHidden, refresh, newFolder, newFile, openFolder, sort, align, undo, biggerIcons, smallerIcons), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| SUPER+SHIFT+R | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call launcherSearch setQuery &lt;q&gt; | ported | IPC target &#x27;launcherSearch&#x27; (setQuery), live while the imi subshell is loaded. Add a chord for it in Ryoku Settings &gt; Windows &gt; Keyboard shortcuts. |
| dynamic / unnamed | not ported | excluded | osdCapsLock observes a non-consuming lock-key release. A global command would intercept the lock key. |
| dynamic / unnamed | not ported | excluded | osdNumLock observes a non-consuming lock-key release. A global command would intercept the lock key. |
| dynamic / unnamed | qs -c shell ipc call osdVolume toggle | ported | The loaded component exposes osdVolume.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call osdVolume trigger | ported | The loaded component exposes osdVolume.trigger() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call osdVolume hide | ported | The loaded component exposes osdVolume.hide() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call osdVolume toggle | ported | The loaded component exposes osdVolume.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call osdVolume trigger | ported | The loaded component exposes osdVolume.trigger() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call osdVolume hide | ported | The loaded component exposes osdVolume.hide() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call dynamicIsland toggleDashboard | ported | The loaded component exposes dynamicIsland.toggleDashboard() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | The loaded component exposes bar.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call bar toggle | ported | The loaded component exposes bar.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call bar open | ported | The loaded component exposes bar.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call bar close | ported | The loaded component exposes bar.close() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call clock toggle | ported | The loaded component exposes clock.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call clock open | ported | The loaded component exposes clock.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call clock close | ported | The loaded component exposes clock.close() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call clock toggle | ported | The loaded component exposes clock.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | bedtime IPC. The schedule is edited in the clock. No global key changes an active bedtime routine. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | googleDriveBackup IPC. A backup affects remote data. Leave start and cancel with the backup UI. |
| dynamic / unnamed | not ported | excluded | reminders IPC. Reminder actions require the selected reminder or a new reminder payload. |
| dynamic / unnamed | not ported | excluded | remindersSync IPC. Account synchronization is controlled from the reminders UI. |
| dynamic / unnamed | qs -c shell ipc call mediaControls toggle | ported | The loaded component exposes mediaControls.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call mediaControls toggle | ported | The loaded component exposes mediaControls.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call mediaControls open | ported | The loaded component exposes mediaControls.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call mediaControls close | ported | The loaded component exposes mediaControls.close() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call modes toggle | ported | The loaded component exposes modes.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call modes open | ported | The loaded component exposes modes.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call modes close | ported | The loaded component exposes modes.close() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| RETURN | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | qs -c shell ipc call session toggle | ported | The loaded component exposes session.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call session toggle | ported | The loaded component exposes session.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call session open | ported | The loaded component exposes session.open() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call session close | ported | The loaded component exposes session.close() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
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
| dynamic / unnamed | not ported | excluded | Detaching the left sidebar requires its current output and attachment state. The open and close commands do not preserve that interaction. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| ESCAPE | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | alarmService IPC. Alarm management acts on a particular alarm or wake event. |
| dynamic / unnamed | not ported | excluded | barPopup IPC. Popup selection requires a widget name. Named popup endpoints are inventoried separately. |
| dynamic / unnamed | not ported | excluded | barPopups IPC. Popup selection requires a widget name. Named popup endpoints are inventoried separately. |
| dynamic / unnamed | qs -c shell ipc call clockPopup toggle | ported | The loaded component exposes clockPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barClockPopup toggle | ported | The loaded component exposes barClockPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call weatherPopup toggle | ported | The loaded component exposes weatherPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barWeatherPopup toggle | ported | The loaded component exposes barWeatherPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call batteryPopup toggle | ported | The loaded component exposes batteryPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barBatteryPopup toggle | ported | The loaded component exposes barBatteryPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call bluetoothPopup toggle | ported | The loaded component exposes bluetoothPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barBluetoothPopup toggle | ported | The loaded component exposes barBluetoothPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call resourcesPopup toggle | ported | The loaded component exposes resourcesPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barResourcesPopup toggle | ported | The loaded component exposes barResourcesPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call keyboardLayoutPopup toggle | ported | The loaded component exposes keyboardLayoutPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barKeyboardPopup toggle | ported | The loaded component exposes barKeyboardPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call activeWindowPopup toggle | ported | The loaded component exposes activeWindowPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barActiveWindowPopup toggle | ported | The loaded component exposes barActiveWindowPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call sportsPopup toggle | ported | The loaded component exposes sportsPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barSportsPopup toggle | ported | The loaded component exposes barSportsPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call portWatcherPopup toggle | ported | The loaded component exposes portWatcherPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barPortWatcherPopup toggle | ported | The loaded component exposes barPortWatcherPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call privacyPopup toggle | ported | The loaded component exposes privacyPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barPrivacyPopup toggle | ported | The loaded component exposes barPrivacyPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call aiPlanUsagePopup toggle | ported | The loaded component exposes aiPlanUsagePopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barAiPlanUsagePopup toggle | ported | The loaded component exposes barAiPlanUsagePopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call mediaPopup toggle | ported | The loaded component exposes mediaPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barMediaPopup toggle | ported | The loaded component exposes barMediaPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call trayPopup toggle | ported | The loaded component exposes trayPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barTrayPopup toggle | ported | The loaded component exposes barTrayPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call recordPopup toggle | ported | The loaded component exposes recordPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barRecordPopup toggle | ported | The loaded component exposes barRecordPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call dictationPopup toggle | ported | The loaded component exposes dictationPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barDictationPopup toggle | ported | The loaded component exposes barDictationPopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call modePopup toggle | ported | The loaded component exposes modePopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barModePopup toggle | ported | The loaded component exposes barModePopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call screenSharePopup toggle | ported | The loaded component exposes screenSharePopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barScreenSharePopup toggle | ported | The loaded component exposes barScreenSharePopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call shellUpdatePopup toggle | ported | The loaded component exposes shellUpdatePopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | qs -c shell ipc call barShellUpdatePopup toggle | ported | The loaded component exposes barShellUpdatePopup.toggle() over Quickshell IPC. Bind the command in Ryoku Settings if needed. |
| dynamic / unnamed | not ported | excluded | calendar IPC. The calendar handles app arguments or account synchronization in context. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |
| dynamic / unnamed | not ported | excluded | modes IPC. Routine selection and activation depend on the user’s saved mode identifiers. |
| dynamic / unnamed | not ported | excluded | This registration depends on a user-defined mode or action. A fixed shortcut would address the wrong entry. |
| dynamic / unnamed | not ported | excluded | In-window shortcut or script line; it registers no global chord and ships with its file. |

## Upstream definitions

### qml/GlobalStates.qml

- L1695 `IpcHandler {`; keys: dynamic (7923a3dc7e26c33d)
- L1727 `IpcHandler {`; keys: dynamic (1db27704cadaf2be)
- L1747 `IpcHandler {`; keys: dynamic (e794a142b458681a)
- L1791 `IpcHandler {`; keys: dynamic (ecca019ba13942b9)
- L1818 `GlobalShortcut {`; keys: dynamic (0456140836f5e310)
- L1869 `IpcHandler {`; keys: dynamic (717acbf4d39586c4)
- L1906 `GlobalShortcut {`; keys: dynamic (3436c3e49ffb0eae)
- L2051 `IpcHandler {`; keys: dynamic (31bc45941f3bcd5f)
- L2075 `IpcHandler {`; keys: dynamic (4f8683ae2aad0449)
- L2092 `IpcHandler {`; keys: dynamic (afa67f9976c3ccfd)
- L2127 `GlobalShortcut {`; keys: dynamic (f2fa7007b0127654)
- L2678 `IpcHandler {`; keys: dynamic (93d23af65ff0b9fb)
- L3150 `IpcHandler {`; keys: dynamic (e522320e1d2f9fe1)
- L3281 `IpcHandler {`; keys: dynamic (e9a566fd75e0bcdf)
- L3300 `GlobalShortcut {`; keys: dynamic (721f759ea85b171d)
- L3306 `GlobalShortcut {`; keys: dynamic (49a8f57a223f1e2e)
- L3313 `IpcHandler {`; keys: dynamic (94c253dd536b518a)
- L3331 `IpcHandler {`; keys: dynamic (62ba6a06e6421471)
- L3344 `IpcHandler {`; keys: dynamic (1eef4be4c33f2853)
- L3361 `IpcHandler {`; keys: dynamic (a4fea2a0b504662e)
- L3375 `GlobalShortcut {`; keys: dynamic (b3c20b7e9a1746cf)
- L3382 `GlobalShortcut {`; keys: dynamic (882331028618ff96)
- L3389 `GlobalShortcut {`; keys: dynamic (1435f7a9ed413b75)
- L3398 `GlobalShortcut {`; keys: dynamic (9281a59032246182)
- L3405 `GlobalShortcut {`; keys: dynamic (7d90b7d20a9e1d0a)
- L3412 `GlobalShortcut {`; keys: dynamic (4171a591f1eb25ad)
- L3420 `GlobalShortcut {`; keys: dynamic (74014a9180fb7e9f)
- L3439 `IpcHandler {`; keys: dynamic (240bfec6e7d3dbf0)
- L3455 `GlobalShortcut {`; keys: dynamic (c7741e770d642e93)
- L3462 `IpcHandler {`; keys: dynamic (bde675e1099dae7e)

### qml/extras/modes/forms/TriggerShortcut.qml

- L109 `text: &#x27;hl.bind(&quot;SUPER + SHIFT + R&quot;, hl.dsp.global(&quot;${form.globalName}&quot;))\n&#x27;`; keys: SUPER+SHIFT+R (2cf33a39b2bfa491)
- L110 `+ &#x27;bind = SUPER SHIFT, R, global, ${form.globalName}&#x27;`; keys: dynamic (05a0003b22b9927f)

### qml/shared/Runtime.qml

- L88 `IpcHandler {`; keys: dynamic (f63fd3507f14b96e)

### qml/shared/services/LauncherSearch.qml

- L3801 `IpcHandler {`; keys: dynamic (0c3de579664a078f)

### qml/shared/shortcuts/DesktopShortcuts.qml

- L1654 `IpcHandler {`; keys: dynamic (56f5ccb9b1d3b4b6)

### qml/bar/feedback/osd/OnScreenDisplay.qml

- L320 `GlobalShortcut {`; keys: dynamic (4d62897b016a31b6)
- L326 `GlobalShortcut {`; keys: dynamic (6828e1ea433a7dba)
- L1783 `IpcHandler {`; keys: dynamic (5b52e1375303120d)
- L1810 `GlobalShortcut {`; keys: dynamic (3d2392f07e54940a)
- L1818 `GlobalShortcut {`; keys: dynamic (a5164d4b586c52ee)

### qml/bar/feedback/osd/minimalist/MinimalistOsd.qml

- L298 `IpcHandler {`; keys: dynamic (7bb5361c25469375)
- L313 `GlobalShortcut {`; keys: dynamic (3f98889bfb80a108)
- L321 `GlobalShortcut {`; keys: dynamic (1d700d1daf8f960f)

### qml/bar/island/styles/notch/NotchIsland.qml

- L235 `IpcHandler {`; keys: dynamic (df8ef3dd169f84ad)

### qml/bar/vertical/VerticalBar.qml

- L379 `IpcHandler {`; keys: dynamic (ca0e7590e90499bd)
- L395 `GlobalShortcut {`; keys: dynamic (ffeef2f34eb93423)
- L404 `GlobalShortcut {`; keys: dynamic (119730f980678a84)
- L413 `GlobalShortcut {`; keys: dynamic (d5baa72a3967468f)

### qml/dock/clockapp/ClockApp.qml

- L68 `GlobalShortcut {`; keys: dynamic (95c47989b324f164)
- L74 `GlobalShortcut {`; keys: dynamic (003bebbd0e4be9b5)
- L80 `GlobalShortcut {`; keys: dynamic (081d0ed25b508c03)
- L86 `IpcHandler {`; keys: dynamic (6ee06ea616e78ed2)

### qml/dock/draw/LiveDrawWindow.qml

- L785 `+ &#x27;M${cx - r} ${cy}A${r} ${r} 0 1 0 ${cx + r} ${cy}A${r} ${r} 0 1 0 ${cx - r} ${cy}Z&#x27;`; keys: dynamic (fdc28a55239a914a)

### qml/dock/services/BedtimeService.qml

- L292 `IpcHandler {`; keys: dynamic (02a9fa3faf664672)
- L313 `+ &#x27; \| active ${root.active} \| tonight ${last ? Qt.formatTime(new Date(last.lastActive), &quot;HH:mm&quot;) + &quot; late &quot; + last.lateSeconds + &quot;s&quot; : &quot;-&quot;}&#x27;;`; keys: dynamic (cc1140ecbb3adaf6)

### qml/dock/services/GoogleDriveService.qml

- L703 `IpcHandler {`; keys: dynamic (b6beb2c50cb27544)

### qml/dock/services/RemindersService.qml

- L950 `IpcHandler {`; keys: dynamic (28fa7b917fd411a7)

### qml/dock/services/RemindersSync.qml

- L213 `IpcHandler {`; keys: dynamic (ede1b904de7cb3f1)

### qml/extras/mediaControls/MediaControls.qml

- L408 `IpcHandler {`; keys: dynamic (46fb947195b0d9c9)
- L427 `GlobalShortcut {`; keys: dynamic (9073c2d1ec07a8f1)
- L435 `GlobalShortcut {`; keys: dynamic (41e38b9769ed7445)
- L443 `GlobalShortcut {`; keys: dynamic (282a562dea01416b)

### qml/extras/modes/ModesApp.qml

- L42 `GlobalShortcut {`; keys: dynamic (62a49f23427e4902)
- L48 `GlobalShortcut {`; keys: dynamic (3f8e87a03d9a52ce)
- L54 `GlobalShortcut {`; keys: dynamic (5953af5b42f4425f)

### qml/extras/recordingToolbar/RecordingCountdownOverlay.qml

- L49 `Shortcut {`; keys: dynamic (e3591e69e44d07e2)
- L50 `sequence: &quot;Escape&quot;`; keys: ESCAPE (1a14c3ecfc338c27)

### qml/extras/recordingToolbar/RecordingToolbar.qml

- L67 `Shortcut {`; keys: dynamic (ad9255a9dee4b945)
- L68 `sequence: &quot;Escape&quot;`; keys: ESCAPE (757ad70e61be4cf3)
- L79 `Shortcut {`; keys: dynamic (874fc9f54a96a1c5)
- L80 `sequence: &quot;Return&quot;`; keys: RETURN (512467001d60edf7)

### qml/extras/sessionScreen/SessionScreen.qml

- L403 `IpcHandler {`; keys: dynamic (5790c7eca9c58e7f)
- L419 `GlobalShortcut {`; keys: dynamic (c6a8950ea2ba0b64)
- L428 `GlobalShortcut {`; keys: dynamic (f3bb884dc9da2c97)
- L437 `GlobalShortcut {`; keys: dynamic (cae57c05874d6610)

### qml/extras/sidebarPolicies/SidebarPolicies.qml

- L284 `Shortcut {`; keys: dynamic (b2e42ce5a14c8f8a)
- L285 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (e2c083e5d6d03cdc)
- L289 `Shortcut {`; keys: dynamic (562ec310dcb60b01)
- L290 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (00e040e7da7b6b2f)
- L294 `Shortcut {`; keys: dynamic (a76364a64555c1e1)
- L295 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (44d0d41204918614)
- L302 `Shortcut {`; keys: dynamic (31af9e7fdea927ab)
- L303 `sequences: [&quot;Ctrl+Tab&quot;, &quot;Ctrl+PgDown&quot;]`; keys: CTRL+TAB / CTRL+PGDOWN (84e6d0b993180cf6)
- L307 `Shortcut {`; keys: dynamic (28370f98c88286d4)
- L308 `sequences: [&quot;Ctrl+Shift+Tab&quot;, &quot;Ctrl+Backtab&quot;, &quot;Ctrl+PgUp&quot;]`; keys: CTRL+SHIFT+TAB / CTRL+BACKTAB / CTRL+PGUP (01b57f20ed86fcb4)
- L627 `Shortcut {`; keys: dynamic (083c7603548173f6)
- L628 `sequence: &quot;Ctrl+D&quot;`; keys: CTRL+D (e07db08e09fd32af)
- L632 `Shortcut {`; keys: dynamic (cb0a18ceb905a224)
- L633 `sequence: &quot;Ctrl+O&quot;`; keys: CTRL+O (f9af48e799f8f5ec)
- L637 `Shortcut {`; keys: dynamic (b966b1c270d0a6c6)
- L638 `sequence: &quot;Ctrl+P&quot;`; keys: CTRL+P (6341435fa5dacef5)
- L645 `Shortcut {`; keys: dynamic (2d707dfa86274306)
- L646 `sequences: [&quot;Ctrl+Tab&quot;, &quot;Ctrl+PgDown&quot;]`; keys: CTRL+TAB / CTRL+PGDOWN (c09ba0a38c7144be)
- L650 `Shortcut {`; keys: dynamic (eccb0c4bb5af3156)
- L651 `sequences: [&quot;Ctrl+Shift+Tab&quot;, &quot;Ctrl+Backtab&quot;, &quot;Ctrl+PgUp&quot;]`; keys: CTRL+SHIFT+TAB / CTRL+BACKTAB / CTRL+PGUP (dbbf37f6f0616e6f)
- L703 `GlobalShortcut {`; keys: dynamic (dc694bfebd13b957)

### qml/shared/common/models/quickToggles/BluetoothToggle.qml

- L13 `+ (BluetoothStatus.activeDeviceCount &gt; 1 ? &#x27; +${BluetoothStatus.activeDeviceCount - 1}&#x27; : &quot;&quot;)`; keys: dynamic (5f88d847797069e9)

### qml/shared/common/quickToggles/AndroidQuickPanel.qml

- L76 `Shortcut {`; keys: dynamic (0116bbd4c82c52e8)
- L77 `sequence: &quot;Escape&quot;`; keys: ESCAPE (abed28954700cbb9)

### qml/shared/common/quickToggles/classicStyle/BluetoothToggle.qml

- L26 `+ (BluetoothStatus.activeDeviceCount &gt; 1 ? &#x27; +${BluetoothStatus.activeDeviceCount - 1}&#x27; : &quot;&quot;)`; keys: dynamic (69207360ebceef28)

### qml/shared/services/AlarmService.qml

- L693 `IpcHandler {`; keys: dynamic (165dd78f76531902)

### qml/shared/services/BarPopupService.qml

- L32 `IpcHandler {`; keys: dynamic (b96ec226130b5f9e)
- L45 `IpcHandler {`; keys: dynamic (73cb1a3b1fefe652)
- L59 `IpcHandler {`; keys: dynamic (c23dfdfe91b0c305)
- L69 `IpcHandler {`; keys: dynamic (06ae950415d27151)
- L80 `IpcHandler {`; keys: dynamic (5fec1af1331123d3)
- L90 `IpcHandler {`; keys: dynamic (e1471873e026d034)
- L101 `IpcHandler {`; keys: dynamic (7883c3231f6ab0d3)
- L111 `IpcHandler {`; keys: dynamic (f2729e9664dcaad6)
- L122 `IpcHandler {`; keys: dynamic (fb295635f8526e6e)
- L132 `IpcHandler {`; keys: dynamic (9ed52b7d5adef1ac)
- L143 `IpcHandler {`; keys: dynamic (22fe950df7ab3479)
- L153 `IpcHandler {`; keys: dynamic (811540ca20604a67)
- L164 `IpcHandler {`; keys: dynamic (3d0c1f06c377a417)
- L174 `IpcHandler {`; keys: dynamic (68e2c740d7a84621)
- L185 `IpcHandler {`; keys: dynamic (5d913b69e425d805)
- L195 `IpcHandler {`; keys: dynamic (a39166f2aca75309)
- L206 `IpcHandler {`; keys: dynamic (16babbe7d5305817)
- L216 `IpcHandler {`; keys: dynamic (de7e3f06f94b38f6)
- L227 `IpcHandler {`; keys: dynamic (fc98285492fd7d25)
- L237 `IpcHandler {`; keys: dynamic (0f4265d6d5318b2d)
- L248 `IpcHandler {`; keys: dynamic (bb6cea922001b688)
- L258 `IpcHandler {`; keys: dynamic (9fe0c53ff707aefd)
- L269 `IpcHandler {`; keys: dynamic (a38dbc333233ec9a)
- L279 `IpcHandler {`; keys: dynamic (fb7460374c5a90d9)
- L290 `IpcHandler {`; keys: dynamic (0af4076488a1fcac)
- L300 `IpcHandler {`; keys: dynamic (4f50d75d1edce5f0)
- L311 `IpcHandler {`; keys: dynamic (76d75a181b26647d)
- L321 `IpcHandler {`; keys: dynamic (da4efca30eb04aaf)
- L332 `IpcHandler {`; keys: dynamic (1b07a92b381e58f7)
- L342 `IpcHandler {`; keys: dynamic (e819365c9c90674d)
- L353 `IpcHandler {`; keys: dynamic (60add9b2983b32b3)
- L363 `IpcHandler {`; keys: dynamic (39258e2c661bc1a5)
- L374 `IpcHandler {`; keys: dynamic (355851d5dc1aa7d9)
- L384 `IpcHandler {`; keys: dynamic (6b8e39844ce64a12)
- L395 `IpcHandler {`; keys: dynamic (d5d6fd88988516ae)
- L405 `IpcHandler {`; keys: dynamic (2f57ae8e9d1b33dc)
- L416 `IpcHandler {`; keys: dynamic (f83c844e6fabf36e)
- L426 `IpcHandler {`; keys: dynamic (bf8a8b9ba84b93ec)

### qml/shared/services/CalendarService.qml

- L598 `IpcHandler {`; keys: dynamic (f67fc2ea351dc61d)

### qml/shared/services/Modes.qml

- L1279 `+ &#x27;triggers=${trig} [${sat}] actions=${r.actions.length}${suffix}&#x27;;`; keys: dynamic (9a624031de6038f7)
- L1296 `+ &#x27;actions=${m.actions.length}${suffix}&#x27;;`; keys: dynamic (1cb757d4cdb648fe)
- L1306 `+ &#x27;ends=${ends}&#x27;);`; keys: dynamic (6c247bb44134c9b3)
- L1324 `+ &#x27;at ${root.clockText(s.dueAt, &quot;hh:mm:ss&quot;)}&#x27;);`; keys: dynamic (a9e2a480220d43c9)
- L1332 `IpcHandler {`; keys: dynamic (138aa438fcdef81f)

### qml/shared/services/modes/conditions/ShortcutCondition.qml

- L14 `readonly property GlobalShortcut shortcut: GlobalShortcut {`; keys: dynamic (bb3a1c0a439886ac)

### qml/shared/shortcuts/DesktopShortcutContextDialog.qml

- L94 `+ &#x27;cd -- &quot;$p&quot; 2&gt;/dev/null \|\| cd -- &quot;$(dirname -- &quot;$1&quot;)&quot; \|\| exit 1; exec ${terminal}${run}&#x27;,`; keys: dynamic (43c6660730402584)
