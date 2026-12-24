## Upstream update: ii-p3drovfx

- [P3DROVFX/ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx): [3086c28f452b → d66f3f1b7c83](https://github.com/P3DROVFX/ii-p3drovfx/compare/3086c28f452bd8f0328343898c115bb0f0c81cd6...d66f3f1b7c83752386d916c76e0bad3d225e1777)
- [end-4/rounded-polygon-qmljs](https://github.com/end-4/rounded-polygon-qmljs): [e31ec4cb4ebf → e31ec4cb4ebf](https://github.com/end-4/rounded-polygon-qmljs/compare/e31ec4cb4ebf6a46b267f5c42eabf6874916fa16...e31ec4cb4ebf6a46b267f5c42eabf6874916fa16)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### New upstream contributions

- New: widget media_lyrics
- New: widget github_contributions_2x1
- New: widget github_contributions_1x2

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve ii-p3drovfx <file>`.

- [ ] qml/GlobalStates.qml (GlobalStates.qml): 65 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/SettingsWindow.qml (SettingsWindow.qml): overlapping upstream and local edits
- [ ] qml/apps/calculator.qml (apps/calculator.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/calendar.qml (apps/calendar.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/calendar/TimetableBlockGrab.qml (apps/calendar/TimetableBlockGrab.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableCurrentTime.qml (apps/calendar/TimetableCurrentTime.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableDayColumn.qml (apps/calendar/TimetableDayColumn.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableEdgeGrab.qml (apps/calendar/TimetableEdgeGrab.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableGesture.qml (apps/calendar/TimetableGesture.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableGestureLayer.qml (apps/calendar/TimetableGestureLayer.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableGrid.qml (apps/calendar/TimetableGrid.qml): not allowed by the store&#x27;s checks: repeating 16 ms Timer whose running (root.selection !== null) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/calendar/TimetableGrid.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/calendar/TimetableTimeColumn.qml (apps/calendar/TimetableTimeColumn.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/camera.qml (apps/camera.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/camera/CameraStore.qml (apps/camera/CameraStore.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/camera/CameraStore.qml&quot;, &quot;key&quot;: &quot;loopbackPollTimer&quot;} with a reason in tools/behaviour-allowlist.json (Timer loopbackPollTimer)
- [ ] qml/apps/clock.qml (apps/clock.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/email.qml (apps/email.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/filemanager.qml (apps/filemanager.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/gallery.qml (apps/gallery.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/modules/common/draw/DrawCanvas.qml (apps/modules/common/draw/DrawCanvas.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/modules/common/draw/DrawCanvas.qml
- [ ] qml/apps/modules/common/draw/DrawSurface.qml (apps/modules/common/draw/DrawSurface.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/modules/common/draw/DrawSurface.qml
- [ ] qml/apps/modules/common/draw/StrokeGeometry.js (apps/modules/common/draw/StrokeGeometry.js): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/modules/common/draw/StrokeGeometry.js
- [ ] qml/apps/modules/common/utils (apps/modules/common/utils): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/modules/common/utils
- [ ] qml/apps/modules/ii/contextMenu (apps/modules/ii/contextMenu): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/modules/ii/contextMenu
- [ ] qml/apps/modules/ii/editMode/EditDragArea.qml (apps/modules/ii/editMode/EditDragArea.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/modules/ii/editMode/EditDragArea.qml
- [ ] qml/apps/modules/ii/editMode/EditPanelRow.qml (apps/modules/ii/editMode/EditPanelRow.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/modules/ii/editMode/EditPanelRow.qml
- [ ] qml/apps/music.qml (apps/music.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/music/nowplaying/MediaModeLyrics.qml (apps/music/nowplaying/MediaModeLyrics.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/music/nowplaying/MediaModeLyrics.qml
- [ ] qml/apps/music/nowplaying/shaders/lyricsBlur.frag.qsb (apps/music/nowplaying/shaders/lyricsBlur.frag.qsb): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/music/nowplaying/shaders/lyricsBlur.frag.qsb
- [ ] qml/apps/music/tests/base.qml (apps/music/tests/base.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/base.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/catalog_index.qml (apps/music/tests/catalog_index.qml): not allowed by the store&#x27;s checks: repeating 20 ms Timer whose running (!win.done) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/catalog_index.qml&quot;, &quot;key&quot;: &quot;driver&quot;} with a reason in tools/behaviour-allowlist.json (Timer driver)
- [ ] qml/apps/music/tests/centering.qml (apps/music/tests/centering.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/centering.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/cover_motion.qml (apps/music/tests/cover_motion.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/cover_motion.qml&quot;, &quot;key&quot;: &quot;driver&quot;} with a reason in tools/behaviour-allowlist.json (Timer driver)
- [ ] qml/apps/music/tests/familiar.qml (apps/music/tests/familiar.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/familiar.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/home_feed.qml (apps/music/tests/home_feed.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/home_feed.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/integrations.qml (apps/music/tests/integrations.qml): not allowed by the store&#x27;s checks: repeating 50 ms Timer whose running (!win.finished) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/integrations.qml&quot;, &quot;key&quot;: &quot;driver&quot;} with a reason in tools/behaviour-allowlist.json (Timer driver)
- [ ] qml/apps/music/tests/motion.qml (apps/music/tests/motion.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/motion.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/np_queue.qml (apps/music/tests/np_queue.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/np_queue.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/np_stages.qml (apps/music/tests/np_stages.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/np_stages.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/persistence.qml (apps/music/tests/persistence.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/persistence.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/queue_session.qml (apps/music/tests/queue_session.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/queue_session.qml&quot;, &quot;key&quot;: &quot;stepper&quot;} with a reason in tools/behaviour-allowlist.json (Timer stepper)
- [ ] qml/apps/music/tests/refresh.qml (apps/music/tests/refresh.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/refresh.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/relief.qml (apps/music/tests/relief.qml): not allowed by the store&#x27;s checks: repeating 100 ms Timer whose running (test.step &lt; 0) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/relief.qml&quot;, &quot;key&quot;: &quot;Timer@​3&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​3)
- [ ] qml/apps/music/tests/shell_check.qml (apps/music/tests/shell_check.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/shell_check.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/shot.qml (apps/music/tests/shot.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/shot.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/sources.qml (apps/music/tests/sources.qml): not allowed by the store&#x27;s checks: repeating 120 ms Timer whose running (!win.done &amp;&amp; !win.failed) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/sources.qml&quot;, &quot;key&quot;: &quot;driver&quot;} with a reason in tools/behaviour-allowlist.json (Timer driver)
- [ ] qml/apps/music/tests/stale_home.qml (apps/music/tests/stale_home.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/stale_home.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/stats.qml (apps/music/tests/stats.qml): not allowed by the store&#x27;s checks: repeating Timer with running: true; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/stats.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/music/tests/test_catalog_index.py (apps/music/tests/test_catalog_index.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_catalog_index.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_cover_motion.py (apps/music/tests/test_cover_motion.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_cover_motion.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_decades.py (apps/music/tests/test_decades.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_decades.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_integrations.py (apps/music/tests/test_integrations.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_integrations.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_mpris.py (apps/music/tests/test_mpris.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_mpris.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_np_queue.py (apps/music/tests/test_np_queue.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_np_queue.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_persistence.py (apps/music/tests/test_persistence.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_persistence.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_queue_link.py (apps/music/tests/test_queue_link.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_queue_link.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_queue_recommendations.py (apps/music/tests/test_queue_recommendations.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_queue_recommendations.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_queue_session.py (apps/music/tests/test_queue_session.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_queue_session.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_sources.py (apps/music/tests/test_sources.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_sources.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/test_ux_integration.py (apps/music/tests/test_ux_integration.py): not allowed by the store&#x27;s checks: calls hyprland directly (HYPRLAND_INSTANCE_SIGNATURE); declare requires.windowManager = &quot;hyprland&quot;, gate the part that reaches it on hyprland and list the file in its paths, use the Wm facade, or gate the call on the running compositor and list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;compositor&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/test_ux_integration.py&quot;, &quot;key&quot;: &quot;hyprland&quot;} with a reason in tools/behaviour-allowlist.json
- [ ] qml/apps/music/tests/toasts.qml (apps/music/tests/toasts.qml): not allowed by the store&#x27;s checks: repeating 50 ms Timer whose running (!!test.after) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/music/tests/toasts.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- All 226 conflicts are retained in `data/upstream/report.json`.

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/ii-p3drovfx/data/scripts/ai/settings_source_index.json: source files changed; regenerate with python3 data/scripts/ai/ai_settings_index.py compile

### Warnings

- Upstream changed the source of Ryoku adapter qml/modules/common/Directories.qml: modules/common/Directories.qml (Payload paths resolve inside the item instead of Quickshell.shellPath(); settings live in ~/.config/ryoku/subshells/ii-p3drovfx/settings.json and state/cache in the matching ryoku/subshells folders.)
- Upstream changed the source of Ryoku adapter qml/modules/common/functions/Session.qml: modules/common/functions/Session.qml (Session actions go through Ryoku&#x27;s SessionActions instead of systemctl, loginctl, hyprlock and pkill.)
- Upstream changed the source of Ryoku adapter data/scripts/colors/switchwall.sh: scripts/colors/switchwall.sh (Ryoku stand-in for upstream&#x27;s colour switcher, which every light/dark toggle, the colour picker and Edit Mode&#x27;s style history call: --mode applies the applied theme preset of this item in that mode (&#x27;ryoku-shell shells apply&#x27;), or sets Ryoku&#x27;s palette mode when there is none; --type sets the variant Ryoku&#x27;s wallpaper palette is generated with; --color hands off to Settings &gt; Style. The wallpaper ...
- Upstream changed the source of Ryoku adapter qml/services/MaterialThemeLoader.qml: services/MaterialThemeLoader.qml (Appearance.m3colors follows Ryoku&#x27;s Theme (Ryoku colours or the wallpaper, light or dark) instead of matugen&#x27;s colors.json and switchwall.sh.)
- Upstream changed the source of Ryoku adapter qml/services/Notifications.qml: services/Notifications.qml (Ryoku&#x27;s shell keeps the one notification server; upstream&#x27;s arrival handling runs on Ryoku&#x27;s tracked notifications, and do-not-disturb is Ryoku&#x27;s.)
- Upstream changed the source of Ryoku adapter qml/services/PresetStore.qml: services/PresetStore.qml (Ryoku seam: the preset in use is the theme Ryoku applied last (its shells index&#x27;s lookApplied) and reverting is there while Ryoku keeps the user&#x27;s own look, instead of presets.sh&#x27;s marker file in ~/.config/illogical-impulse.)

### Adopted upstream files

- qml/apps/calculator/CalculatorAppContent.qml
- qml/apps/calculator/components/CalcBase.qml
- qml/apps/calculator/components/CalcButton.qml
- qml/apps/calculator/components/CalcChip.qml
- qml/apps/calculator/components/CalcConfirmDialog.qml
- qml/apps/calculator/components/CalcDisplay.qml
- qml/apps/calculator/components/CalcEmptyState.qml
- qml/apps/calculator/components/CalcGuides.qml
- qml/apps/calculator/components/CalcHistoryList.qml
- qml/apps/calculator/components/CalcIconButton.qml
- qml/apps/calculator/components/CalcKey.qml
- qml/apps/calculator/components/CalcKeySound.qml
- qml/apps/calculator/components/CalcNavBar.qml
- qml/apps/calculator/components/CalcNavBlur.qml
- qml/apps/calculator/components/CalcOrnament.qml
- qml/apps/calculator/components/CalcPad.qml
- qml/apps/calculator/components/CalcRail.qml
- qml/apps/calculator/components/CalcSegmented.qml
- qml/apps/calculator/components/CalcSettingsRow.qml
- qml/apps/calculator/components/CalcSymbol.qml
- qml/apps/calculator/components/CalcText.qml
- qml/apps/calculator/components/CalcToggleRow.qml
- qml/apps/calculator/components/CalcUnitSheet.qml
- qml/apps/calculator/components/CalculatorStyle.qml
- qml/apps/calculator/logic/CalculatorLogic.js
- qml/apps/calculator/pages/CalculatorPage.qml
- qml/apps/calculator/pages/ConvertPage.qml
- qml/apps/calculator/pages/HistoryPage.qml
- qml/apps/calculator/pages/SettingsPage.qml
- qml/apps/calendar/EventTimeline.js
- qml/apps/calendar/dashboard/DashboardData.qml
- qml/apps/calendar/dashboard/DashboardFormat.qml
- qml/apps/calendar/dashboard/DashboardHost.qml
- qml/apps/calendar/dashboard/DashboardLogic.js
- qml/apps/calendar/dashboard/DashboardNav.qml
- qml/apps/calendar/dashboard/DashboardStyle.qml
- qml/apps/calendar/dashboard/components/AutomationRow.qml
- qml/apps/calendar/dashboard/components/CardEmpty.qml
- qml/apps/calendar/dashboard/components/CardHeader.qml
- qml/apps/calendar/dashboard/components/CountdownBadge.qml
- All 1001 adopted files are retained in `data/upstream/report.json`.

### Review and acceptance

- [ ] Verify independent/full/mixed entry loading and complete unload.
- [ ] Verify Settings palette and Ryoku/authored design modes.
- [ ] Review keybinding ports and announce remaps/exclusions.
- [ ] Capture changed UI and run version-matched resource measurements.
- [ ] Owner review; downloads stay paused until accepted.

### Ryoku platform shortcuts

Items never bind these chords; Ryoku routes them to the selected component.

| Shortcut | Ryoku command |
| --- | --- |
| SUPER+W | `ryogami wallpaper ui` |
| SUPER+V | `ryoku-shell clipboard` |
| SUPER+ESCAPE | `ryoku-shell quicksettings` |
| SUPER+COMMA | `ryoku-shell hub open` |
| SUPER+PERIOD | `ryoku-shell subshell-settings` |
| SUPER+SPACE | `ryoku-shell launcher` |
| SUPER+K | `ryoku-shell cheatsheet` |
| SUPER+TAB | `ryoku-shell overview` |
| SUPER+L | `ryoku-shell lock` |

The item’s `data/KEYBINDINGS.md` records each port, remap, exclusion and outstanding definition. Compositor keymaps are excluded automatically; only global shortcut and IPC definitions need a decision.

### Affected files and components

| Source | Port | Components | Result |
| --- | --- | --- | --- |
| GlobalStates.qml | qml/GlobalStates.qml | shared | shortcut review |
| SettingsWindow.qml | qml/SettingsWindow.qml | settings | conflict |
| apps/GlobalStates.qml | qml/apps/GlobalStates.qml | shared | merged; local changes preserved |
| apps/README.md | outside port | shared | excluded: Upstream documentation, not part of the payload. |
| apps/calculator.qml | qml/apps/calculator.qml | shared | shortcut review |
| apps/calculator/CalculatorAppContent.qml | qml/apps/calculator/CalculatorAppContent.qml | shared | adopted |
| apps/calculator/README.md | outside port | shared | excluded: Upstream documentation, not part of the payload. |
| apps/calculator/components/CalcBase.qml | qml/apps/calculator/components/CalcBase.qml | shared | adopted |
| apps/calculator/components/CalcButton.qml | qml/apps/calculator/components/CalcButton.qml | shared | adopted |
| apps/calculator/components/CalcChip.qml | qml/apps/calculator/components/CalcChip.qml | shared | adopted |
| apps/calculator/components/CalcConfirmDialog.qml | qml/apps/calculator/components/CalcConfirmDialog.qml | shared | adopted |
| apps/calculator/components/CalcDisplay.qml | qml/apps/calculator/components/CalcDisplay.qml | shared | adopted |
| apps/calculator/components/CalcEmptyState.qml | qml/apps/calculator/components/CalcEmptyState.qml | shared | adopted |
| apps/calculator/components/CalcGuides.qml | qml/apps/calculator/components/CalcGuides.qml | guide | adopted |
| apps/calculator/components/CalcHistoryList.qml | qml/apps/calculator/components/CalcHistoryList.qml | shared | adopted |
| apps/calculator/components/CalcIconButton.qml | qml/apps/calculator/components/CalcIconButton.qml | shared | adopted |
| apps/calculator/components/CalcKey.qml | qml/apps/calculator/components/CalcKey.qml | shared | adopted |
| apps/calculator/components/CalcKeySound.qml | qml/apps/calculator/components/CalcKeySound.qml | shared | adopted |
| apps/calculator/components/CalcNavBar.qml | qml/apps/calculator/components/CalcNavBar.qml | bar | adopted |
| apps/calculator/components/CalcNavBlur.qml | qml/apps/calculator/components/CalcNavBlur.qml | shared | adopted |
| apps/calculator/components/CalcOrnament.qml | qml/apps/calculator/components/CalcOrnament.qml | shared | adopted |
| apps/calculator/components/CalcPad.qml | qml/apps/calculator/components/CalcPad.qml | shared | adopted |
| apps/calculator/components/CalcRail.qml | qml/apps/calculator/components/CalcRail.qml | shared | adopted |
| apps/calculator/components/CalcSegmented.qml | qml/apps/calculator/components/CalcSegmented.qml | shared | adopted |
| apps/calculator/components/CalcSettingsRow.qml | qml/apps/calculator/components/CalcSettingsRow.qml | settings | adopted |
| apps/calculator/components/CalcSymbol.qml | qml/apps/calculator/components/CalcSymbol.qml | shared | adopted |
| apps/calculator/components/CalcText.qml | qml/apps/calculator/components/CalcText.qml | shared | adopted |
| apps/calculator/components/CalcToggleRow.qml | qml/apps/calculator/components/CalcToggleRow.qml | shared | adopted |
| apps/calculator/components/CalcUnitSheet.qml | qml/apps/calculator/components/CalcUnitSheet.qml | shared | adopted |
| apps/calculator/components/CalculatorStyle.qml | qml/apps/calculator/components/CalculatorStyle.qml | shared | adopted |
| apps/calculator/logic/CalculatorLogic.js | qml/apps/calculator/logic/CalculatorLogic.js | shared | adopted |
| apps/calculator/pages/CalculatorPage.qml | qml/apps/calculator/pages/CalculatorPage.qml | shared | adopted |
| apps/calculator/pages/ConvertPage.qml | qml/apps/calculator/pages/ConvertPage.qml | shared | adopted |
| apps/calculator/pages/HistoryPage.qml | qml/apps/calculator/pages/HistoryPage.qml | shared | adopted |
| apps/calculator/pages/SettingsPage.qml | qml/apps/calculator/pages/SettingsPage.qml | settings | adopted |
| apps/calendar.qml | qml/apps/calendar.qml | shared | shortcut review |
| apps/calendar/BirthdayChip.qml | qml/apps/calendar/BirthdayChip.qml | shared | merged; local changes preserved |
| apps/calendar/EventBlock.qml | qml/apps/calendar/EventBlock.qml | shared | merged; local changes preserved |
| apps/calendar/EventSidebar.qml | qml/apps/calendar/EventSidebar.qml | bar | merged; local changes preserved |
| apps/calendar/EventTimeline.js | qml/apps/calendar/EventTimeline.js | shared | adopted |
| apps/calendar/MonthUpcomingPanel.qml | qml/apps/calendar/MonthUpcomingPanel.qml | shared | merged; local changes preserved |
| apps/calendar/MonthView.qml | qml/apps/calendar/MonthView.qml | shared | merged; local changes preserved |
| apps/calendar/README.md | outside port | shared | excluded: Upstream documentation, not part of the payload. |
| apps/calendar/TimetableBlockGrab.qml | qml/apps/calendar/TimetableBlockGrab.qml | shared | conflict |
| apps/calendar/TimetableCurrentTime.qml | qml/apps/calendar/TimetableCurrentTime.qml | shared | conflict |

All 2052 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- GlobalStates.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- apps/calculator.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/calendar.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- apps/calendar/dashboard/spaces/SpaceSheet.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/camera.qml: 18 added/changed, 0 removed/changed definitions, listed in the report.
- apps/clock.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- apps/email.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- apps/filemanager-picker.qml: 10 added/changed, 0 removed/changed definitions, listed in the report.
- apps/filemanager.qml: 38 added/changed, 0 removed/changed definitions, listed in the report.
- apps/gallery.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- apps/music.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/music/chrome/MusicShell.qml: 21 added/changed, 0 removed/changed definitions, listed in the report.
- apps/notes.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/notes/NotesAppContent.qml: 5 added/changed, 0 removed/changed definitions, listed in the report.
- apps/programs.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/services/EmailService.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- apps/settingsApp/SettingsSession.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/texteditor.qml: 38 added/changed, 0 removed/changed definitions, listed in the report.
- apps/vitals.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/weather.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/Appearance.qml: 1 added/changed, 1 removed/changed definitions, listed in the report.
- modules/common/DevToolsRegistry.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/draw/LiveDrawWindow.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/functions/devtools.js: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/panels/lock/LockScreen.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/quickToggles/AndroidQuickPanel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/common/utils/ScreenshotAction.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/background/BackgroundRoot.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/background/shortcuts/DesktopShortcutContextDialog.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/background/shortcuts/DesktopShortcuts.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/bar/widgets/notifications/packGlyph.js: 1 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/cheatsheet/Cheatsheet.qml: 0 added/changed, 1 removed/changed definitions, listed in the report.
- modules/ii/cheatsheet/CheatsheetController.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/cheatsheet/CheatsheetWorkspaces.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/cheatsheet/commands/CheatsheetCommands.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/cheatsheet/commands/CommandForm.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/dynamicIsland/styles/notch/NotchIsland.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/liveDraw/LiveDrawOverlay.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/onScreenDisplay/OnScreenDisplay.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/overlay/Overlay.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/overview/Overview.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/overview/OverviewWindow.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/regionSelector/RegionSelection.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/sidebarPolicies/SidebarPolicies.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/topLayer/TopLayerPanel.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/topLayer/search/SearchDrop.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/verticalBar/VerticalBar.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/wallpaperSelector/WallpaperSelector.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/settings/configs/hyprland/HyprKeyCapture.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/settings/configs/presets/PublishDialog.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/tablet/liveDraw/TabletLiveDraw.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- modules/tablet/setup/TabletHelperSetup.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- scripts/filemanager/save_target.py: 1 added/changed, 0 removed/changed definitions, listed in the report.
- scripts/hyprland/cursor_pictures.py: 1 added/changed, 0 removed/changed definitions, listed in the report.
- scripts/programs/programs.py: 1 added/changed, 0 removed/changed definitions, listed in the report.
- scripts/settings/search_landmarks.py: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/Ai.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/AlarmService.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/AppSearch.qml: 9 added/changed, 0 removed/changed definitions, listed in the report.
- services/CalendarService.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [16b8fe9ffe1a](https://github.com/P3DROVFX/ii-p3drovfx/commit/16b8fe9ffe1a8b86dc52950941389b4a4659a45b) — P3DROVFX: feat(file-manager): add git &amp; github pages and services, commiting this the from file manager
- [d5c7eb371ec0](https://github.com/P3DROVFX/ii-p3drovfx/commit/d5c7eb371ec0d0bb0d413a4a643dbdf444a45b24) — P3DROVFX: fix(file-manager): fix paths breadcrumb alignment
- [5787f39c249b](https://github.com/P3DROVFX/ii-p3drovfx/commit/5787f39c249b642a398527551c12ceb5e059b7a8) — P3DROVFX: fix(file-manager): fix some shits and find the triple
- [dde45082672a](https://github.com/P3DROVFX/ii-p3drovfx/commit/dde45082672aa5f9ed1fd445d69fd42fcabce96c) — P3DROVFX: fix(file-manager): fix drag and drop and extract
- [9c3833d7cb2b](https://github.com/P3DROVFX/ii-p3drovfx/commit/9c3833d7cb2ba9f93ea126718168221bf5df7514) — P3DROVFX: feat(file-manager): add mouse/keyboard keybinds and change New FAB
- [c2f1b6a89e3b](https://github.com/P3DROVFX/ii-p3drovfx/commit/c2f1b6a89e3b21daaaeaafe911df8f143c11e285) — ChickenSoupe: feat(workspaces): Icon merge when under same scrolling column with toggleable setting
- [5f9402484bdf](https://github.com/P3DROVFX/ii-p3drovfx/commit/5f9402484bdff7be8b490881cbabc765346b6130) — ChickenSoupe: fix(settings): show column icon merge only for scrolling layout
- [d7b5a1c24c1a](https://github.com/P3DROVFX/ii-p3drovfx/commit/d7b5a1c24c1aca59531ff642b022f92fb65f65b2) — ChickenSoupe: fix(settings): name the column icon section Icon Merge
- [7e5cdff8f5b4](https://github.com/P3DROVFX/ii-p3drovfx/commit/7e5cdff8f5b41b9f7e8599feaebe0df1df6e2c6b) — P3DROVFX: feat(file-manager): add workspaces, games, smart folders and space lens page and reordening sidebar
- [4597f296eba0](https://github.com/P3DROVFX/ii-p3drovfx/commit/4597f296eba072da19587cf159a049d7382ba0dc) — P3DROVFX: feat(file-manager): add portal integration, keybind, .desktop and default file manager insidde settings
- [1d6a0abfb34c](https://github.com/P3DROVFX/ii-p3drovfx/commit/1d6a0abfb34c028557048280fb754d720b2d3ffe) — P3DROVFX: feat(file-manager): add new icons, improve toolbar, improve UI/UX and animations, fix some bugs
- [24b98085593c](https://github.com/P3DROVFX/ii-p3drovfx/commit/24b98085593c88a065c2fa54d3659b8259768c77) — P3DROVFX: feat(file-manager): improve workspaces and games hub, more keybinds, some fixes
- [626832b3fb29](https://github.com/P3DROVFX/ii-p3drovfx/commit/626832b3fb29fb6acde7d7a1734ac102c785f252) — P3DROVFX: feat(file-manager): add file manager propaganda, add his icon, some fixes
- [237b5b692fc1](https://github.com/P3DROVFX/ii-p3drovfx/commit/237b5b692fc1f3fa810cf6030663ee7e6b714a57) — P3DROVFX: feat(gallery): add his own logo, fix gradient blur and fix folders opening
- [482c366027e7](https://github.com/P3DROVFX/ii-p3drovfx/commit/482c366027e7b5e52c5d10ee2eaec408daf3ad97) — P3DROVFX: fix(booru): fix Danbooru API requests, mapping and preview downloads
- [7f5ba858a562](https://github.com/P3DROVFX/ii-p3drovfx/commit/7f5ba858a56225a1cbf9d8cdd74dfa9651440749) — P3DROVFX: feat(booru): fix all providers, add API key management and M3E redesign
- [caf9f8a79b3b](https://github.com/P3DROVFX/ii-p3drovfx/commit/caf9f8a79b3b495ecbf29a88c84fbefebf75db4d) — P3DROVFX: perf(file-manager): fix and improve ram usage by removing variable fonts, adding lazy loading and others
- [de422368f834](https://github.com/P3DROVFX/ii-p3drovfx/commit/de422368f834504846b5eefd47556f5bd702a74b) — Scrimas: fix(lock): stop the lock blur from leaking a shader per frame
- [2f7178911ca4](https://github.com/P3DROVFX/ii-p3drovfx/commit/2f7178911ca416cd2cf7b8d004e768b5ceea9477) — P3DROVFX: fix(file-manager): fix open in terminal
- [1d28235e2832](https://github.com/P3DROVFX/ii-p3drovfx/commit/1d28235e283201c3ea0a3c76c20840e0eff39f89) — yahya9090: fix(calendar-app): read the phone calendar feed from the shell&#x27;s cache
- [704e5080edee](https://github.com/P3DROVFX/ii-p3drovfx/commit/704e5080edee3748eadfbc8f25980b75bb53ff0e) — P3DROVFX: fix(dynamic-island): pass required panelWindow via Loader.setSource for overview
- [8a1bc38cef60](https://github.com/P3DROVFX/ii-p3drovfx/commit/8a1bc38cef60d597dc5ac83c7f1dc68f2a37db56) — P3DROVFX: fix(workspaces): merge scrolling columns in model and fix split icon edge cases
- [6736021b2c7b](https://github.com/P3DROVFX/ii-p3drovfx/commit/6736021b2c7b0219b621f5da67ee560d36cf1319) — P3DROVFX: fix(calendar-app): fix phone settings status, peers parsing, and config writes
- [6226e00dc6cb](https://github.com/P3DROVFX/ii-p3drovfx/commit/6226e00dc6cbad12574b83d802b97ba9db18151c) — Pedro Lucas: Merge pull request #188 from ChickenSoupe/feat/scrolling-column-icon-merge
- [07897ea3db18](https://github.com/P3DROVFX/ii-p3drovfx/commit/07897ea3db18a239b992c0de61fa3c3a0c9266c7) — Pedro Lucas: Merge pull request #190 from yahya9090/fix/calendar-app-phone-feed
- [3e6fccd9c822](https://github.com/P3DROVFX/ii-p3drovfx/commit/3e6fccd9c8224d9f039c9c205eba78c295b596fb) — P3DROVFX: fix(ii-link): prevent Wi-Fi screen freezes with immediate encoder info, HEVC config mirroring, forced IDR and UDP fallback
- [628417f32e18](https://github.com/P3DROVFX/ii-p3drovfx/commit/628417f32e18aa6b7fd295baead0525f9487ea6a) — alan7383: fix(profile): reload avatar when overwriting same profile image extension
- [bdb331bd4045](https://github.com/P3DROVFX/ii-p3drovfx/commit/bdb331bd4045649c4ecd42a9d0d8e27dfec34020) — Pedro Lucas: Merge pull request #191 from alan7383/fix/profile-avatar-reload
- [f95ee6dfc4d7](https://github.com/P3DROVFX/ii-p3drovfx/commit/f95ee6dfc4d740ce83743f7ea4f2eccfc7b91d4e) — P3DROVFX: feat(widgets): create github contributions desktop widget under utility widgets
- [9f8ebb725718](https://github.com/P3DROVFX/ii-p3drovfx/commit/9f8ebb7257182e32b8ba6aa145e124997bc079d3) — P3DROVFX: fix(booru): open post page when clicking image instead of direct file URL
- [36f2ae26fa52](https://github.com/P3DROVFX/ii-p3drovfx/commit/36f2ae26fa529221f3c71c54468187bc7797059c) — P3DROVFX: feat(wallpaper-engine): add a toggle to record wallpapers
- [8e353aef73ae](https://github.com/P3DROVFX/ii-p3drovfx/commit/8e353aef73aea6abcde5f3c0e8db49410a5a2c8e) — P3DROVFX: fix(file-manager): fix mount devices and change icons thumbnail in list view to their own art
- [3f8c0f0976d2](https://github.com/P3DROVFX/ii-p3drovfx/commit/3f8c0f0976d2e035ed32a2e17be7d2b4cc754de4) — P3DROVFX: feat(file-manager): add toggle to switch icons to material symbols instead of my artwork
- [c800ef1248e6](https://github.com/P3DROVFX/ii-p3drovfx/commit/c800ef1248e6834cff7a3772699e5c0da6e221ef) — P3DROVFX: feat(file-manager): add &quot;open with&quot; inside context menu
- [7c82a609fb25](https://github.com/P3DROVFX/ii-p3drovfx/commit/7c82a609fb254d6bbb1c43d95ac4f453cc5d4923) — Scrimas: feat(helpers): add &#x27;helpers build&#x27; command, keep local Rust builds on update
- [b5bf5230ee20](https://github.com/P3DROVFX/ii-p3drovfx/commit/b5bf5230ee203fb35276eaddb6d1f42d459c9ba7) — Scrimas: feat(setup): update finishes on the updater it fetched
- [3e82382ded9e](https://github.com/P3DROVFX/ii-p3drovfx/commit/3e82382ded9e74abdd5194a24d68bf5048335bd7) — P3DROVFX: fix(apps): make File Manager and Gallery window sizes adaptive
- [168e277ada12](https://github.com/P3DROVFX/ii-p3drovfx/commit/168e277ada124039bb035a8fc8006ac1ed211647) — P3DROVFX: fix(dynamic-island): support leaderboard sports (F1, individual golf)
- [06ee048922d5](https://github.com/P3DROVFX/ii-p3drovfx/commit/06ee048922d53eb6c58bfd8369314b9802b3b7ca) — P3DROVFX: fix(live-draw): eliminate highlighter light strips while drawing
- [d3ceb493c9de](https://github.com/P3DROVFX/ii-p3drovfx/commit/d3ceb493c9deda7d62d0adad7580dfa5df2f7447) — P3DROVFX: fix(media): clear stale cover art and support untagged playing media
- [4d215f3ef642](https://github.com/P3DROVFX/ii-p3drovfx/commit/4d215f3ef64207783657b6c6399d9c6ab62deac1) — P3DROVFX: feat(notes): add latex support to notes app
- [a5995c066ff6](https://github.com/P3DROVFX/ii-p3drovfx/commit/a5995c066ff6ff60e5d5b3e095ab7f1e61a8f271) — P3DROVFX: feat(apps): port Notes to individual app
- [95cb38b02895](https://github.com/P3DROVFX/ii-p3drovfx/commit/95cb38b02895d6385280be2046c21c05e200b666) — P3DROVFX: perf(file-manager): optimize launch time for file manager
- [29ffb33a142b](https://github.com/P3DROVFX/ii-p3drovfx/commit/29ffb33a142beb9f4685eb5cb722c50411736992) — P3DROVFX: perf(file-manager): make the search faster
- [d0f420abdd07](https://github.com/P3DROVFX/ii-p3drovfx/commit/d0f420abdd079c5541fcd97340444c78bfcb814d) — P3DROVFX: fix(zscroll): support mouse window resize
- [ec3335b39fb8](https://github.com/P3DROVFX/ii-p3drovfx/commit/ec3335b39fb8bf656623eb64ac580770479fa3e9) — P3DROVFX: fix(zscroll): handle splitratio and dead_acute bind
- [723c48645e3d](https://github.com/P3DROVFX/ii-p3drovfx/commit/723c48645e3d28116f46d4ed1f346dee0454cde3) — P3DROVFX: fix(file-manager): fix missing mounted devices and fs_helper fallback
- [daffc41cf3fc](https://github.com/P3DROVFX/ii-p3drovfx/commit/daffc41cf3fc7aa49d5b87c3dfe0ea471195fd8d) — P3DROVFX: feat(budsLink): add more toggles to control the earbuds in bluetooth page
- [de39ed9b67cf](https://github.com/P3DROVFX/ii-p3drovfx/commit/de39ed9b67cfeb68c9b1ef9652e43a2ce39f91d5) — P3DROVFX: feat(apps): add calendar, email and notes their own icon design
- [1cd8becf86cf](https://github.com/P3DROVFX/ii-p3drovfx/commit/1cd8becf86cf913a6108e0b51e9cdeb7f48cdb15) — P3DROVFX: fix(file-manager): fix transparency corner masks, fullscreen sizing, repos empty state, and close tooltip
- [6785d7f9c494](https://github.com/P3DROVFX/ii-p3drovfx/commit/6785d7f9c494bd436d054d358236fd758f5bb9e8) — P3DROVFX: fix(iilink): stop sshfs askpass prompts on island
- [5110dae729cc](https://github.com/P3DROVFX/ii-p3drovfx/commit/5110dae729cc60934d959f799d5f0fe617f7d9e3) — P3DROVFX: feat(file-manager): support USB MTP/PTP/AFC device discovery, mounting, and fast browsing
- [112bd06bf6b4](https://github.com/P3DROVFX/ii-p3drovfx/commit/112bd06bf6b4749fc944e2955d775c6facf982ab) — P3DROVFX: fix(file-manager): prevent MTP stalls from direct image reads, recursive du, and listDir cancellation
- [b53e9d818f7c](https://github.com/P3DROVFX/ii-p3drovfx/commit/b53e9d818f7cf1e742802e5c50b529f461ab4d94) — P3DROVFX: feat(AI): add support to llama.cpp in Ai Chat - Written by qwen4 35B running locally on my machine
- [bf05964601cf](https://github.com/P3DROVFX/ii-p3drovfx/commit/bf05964601cfa144634ff2c79f26d64e4af614ad) — Scrimas: fix(setup): show C++ helper builds under their heading with a live spinner
- [f5b1ea4b4b40](https://github.com/P3DROVFX/ii-p3drovfx/commit/f5b1ea4b4b40842f595fe976357f4153e3ff8781) — Scrimas: perf(helpers): keep cargo&#x27;s build cache across updates
- [e0a132c59bec](https://github.com/P3DROVFX/ii-p3drovfx/commit/e0a132c59bec22d15376a62a961303d22be3c7fe) — Scrimas: fix(helpers): hash build.rs, carry Cargo.lock, cap the build cache
- [3720355f046e](https://github.com/P3DROVFX/ii-p3drovfx/commit/3720355f046ebaa3de44f157f9cd4d190fb844ba) — Scrimas: revert(setup): stop carrying the Rust helpers&#x27; Cargo.lock across updates
- [e0053e2ddc0d](https://github.com/P3DROVFX/ii-p3drovfx/commit/e0053e2ddc0dc5c7495f2d174a2e1405f8e5e3ad) — Scrimas: fix(setup): keep the Rust build and download lines moving
- [6247e2dc1911](https://github.com/P3DROVFX/ii-p3drovfx/commit/6247e2dc1911ceb876a8ba6476026229c64cab07) — Scrimas: feat(helpers): download every Rust and C++ helper prebuilt
- [fb764bee2d95](https://github.com/P3DROVFX/ii-p3drovfx/commit/fb764bee2d959bbd897510d64adfe58d5a55578a) — Scrimas: ci(helpers): build every native helper in parallel and prune old releases
- [2bbe78a23b52](https://github.com/P3DROVFX/ii-p3drovfx/commit/2bbe78a23b529779d604f182c1eef75a2a814360) — Scrimas: feat(setup): download helpers first, build as the fallback
- [5c87b182192f](https://github.com/P3DROVFX/ii-p3drovfx/commit/5c87b182192f6526bb2136cc15a6606302ca3d51) — Scrimas: build(helpers): stop committing the C++ helper binaries
- [f2ea02e22fd2](https://github.com/P3DROVFX/ii-p3drovfx/commit/f2ea02e22fd2753b047a5e757b1bcd97eba1abe5) — Scrimas: feat(helpers): RustHelperBuild installs the download first
- [a27d32ccdcc8](https://github.com/P3DROVFX/ii-p3drovfx/commit/a27d32ccdcc87fc940dfb6c0a20e45a45ca4f265) — Scrimas: docs(helpers): install downloads, build is the alternative
- [db9e7aee786c](https://github.com/P3DROVFX/ii-p3drovfx/commit/db9e7aee786ce290352e59b93b884c24c567f313) — Scrimas: fix(helpers): a new download or build clears the other&#x27;s verdict
- [1fb9287d5117](https://github.com/P3DROVFX/ii-p3drovfx/commit/1fb9287d51179cab615761382e729a48dbac10df) — Scrimas: feat(settings): download the keyboard, gesture and tablet helpers
- [44ea8ce0bc89](https://github.com/P3DROVFX/ii-p3drovfx/commit/44ea8ce0bc89abb4f48a9b4f06519f69c2cbd5ba) — Scrimas: feat(health,usage): download their helpers, build here as the alternative
- [6dde8d5b1a64](https://github.com/P3DROVFX/ii-p3drovfx/commit/6dde8d5b1a64afa640600643280fa4c91912f400) — Scrimas: feat(gallery,filemanager): download the C++ accelerators when needed
- [07acfb0290e9](https://github.com/P3DROVFX/ii-p3drovfx/commit/07acfb0290e9a169abf7b9f581f46e2b63d2b25a) — Scrimas: i18n(helpers): strings for downloading the helpers (en_US, pt_BR)
- [9cae458032e6](https://github.com/P3DROVFX/ii-p3drovfx/commit/9cae458032e62a78528631990e9bf15e472186b6) — Scrimas: fix(helpers): a cancelled root prompt does not fall back to a build
- [18ec03eb0f27](https://github.com/P3DROVFX/ii-p3drovfx/commit/18ec03eb0f2768c46719e38c2327c73c9ec58e95) — Scrimas: fix(gallery,filemanager): a failed download keeps the working helper
- [698ecee45620](https://github.com/P3DROVFX/ii-p3drovfx/commit/698ecee4562014770d12814763e6f02719eb2220) — Scrimas: fix(health): build health_watch on musl for its prebuilt
- [fd6a6e8f57c9](https://github.com/P3DROVFX/ii-p3drovfx/commit/fd6a6e8f57c9dc6709077a4020716f0c3c08e06c) — P3DROVFX: fix(widgets): fix broken nagasaki clock desktop widget
- [a1f499d07c7c](https://github.com/P3DROVFX/ii-p3drovfx/commit/a1f499d07c7caa494ed579f6b0a87f4ff6f273ed) — Scrimas: fix(island): URL-loaded files find their sibling types on stock Quickshell
- [b3e77aaab85c](https://github.com/P3DROVFX/ii-p3drovfx/commit/b3e77aaab85c8c85b812e007bf3ada8930f05bbd) — P3DROVFX: fix(file-manager): fix github contributions tooltip position and track a project colors
- [7bce623147dc](https://github.com/P3DROVFX/ii-p3drovfx/commit/7bce623147dc1be2de577442164cba18f73c85fe) — Scrimas: feat(colors): group theme presets by colour
- [9b30dad6dc9b](https://github.com/P3DROVFX/ii-p3drovfx/commit/9b30dad6dc9bcda58abfc180e96eddfc3bbcabd2) — Scrimas: fix(ci): helper prune skips a head without prebuilt helpers; manual runs can prune
- [8e09b15d1ee1](https://github.com/P3DROVFX/ii-p3drovfx/commit/8e09b15d1ee1afac3a5d89c6c3cfcbbdb0537679) — P3DROVFX: fix(file-manager): fix delete keybind and some other small fixes
- [03c497bc1055](https://github.com/P3DROVFX/ii-p3drovfx/commit/03c497bc10554e96455bc988129849771b09cefb) — P3DROVFX: perf(presets): optimize presets switch
- [cab2a7ba96fd](https://github.com/P3DROVFX/ii-p3drovfx/commit/cab2a7ba96fd2adf79dd7cc3aa31dfd13a4dd406) — P3DROVFX: perf(presets): persist presets thumbnail cache
- [cca55b0577fc](https://github.com/P3DROVFX/ii-p3drovfx/commit/cca55b0577fcfbf1440eeb0352986e1e013f7aa3) — P3DROVFX: perf(quickshell): add renderless exclusive zone and async panel incubation - Under Testing
- [038cce203135](https://github.com/P3DROVFX/ii-p3drovfx/commit/038cce203135cbea7d5a6b8a2815c75fb65618a4) — P3DROVFX: feat(email): add personalized email design to amazon delivery
- [61380298d0e9](https://github.com/P3DROVFX/ii-p3drovfx/commit/61380298d0e950429a3b1b10157d2f2547808415) — P3DROVFX: feat(email): add more adaptative emails, some UI fixes and pagination
- [53fbfc04e542](https://github.com/P3DROVFX/ii-p3drovfx/commit/53fbfc04e542ccd28b115630521bb851f429df0b) — P3DROVFX: refactor(calendar): remake the week and 3 days view of calendar app and refactor the drag engine
- [bbf11b1bde58](https://github.com/P3DROVFX/ii-p3drovfx/commit/bbf11b1bde58fc3e10af4c2b668b1df20214e8fa) — P3DROVFX: ui(file-manager): adjus the colors of sidebar details and toolbar to be transparent too
- [886359878843](https://github.com/P3DROVFX/ii-p3drovfx/commit/8863598788431cb90d4ccc7e81e92bf4a08b3dc1) — P3DROVFX: feat(widgets): add lyrics desktop widget, widget under media players
- [2e194217d649](https://github.com/P3DROVFX/ii-p3drovfx/commit/2e194217d649b68e10853c334c3436095d8412f8) — P3DROVFX: perf(search): cap inline file search and stabilize connect drop mask
- [b13dcebe9f68](https://github.com/P3DROVFX/ii-p3drovfx/commit/b13dcebe9f682bdf593c0979f2b7e5215bfe9a2c) — P3DROVFX: refactor(osd): fix and refactor android OSD panel
- [4c488c705c1e](https://github.com/P3DROVFX/ii-p3drovfx/commit/4c488c705c1e977bbfcbd8164f6912ea8f833248) — P3DROVFX: fix(workspaces): fix workspace map on 1 monitor
- [9a88d6fbfb45](https://github.com/P3DROVFX/ii-p3drovfx/commit/9a88d6fbfb459d84e638f593ac404d086a92784e) — P3DROVFX: feat(wallpaper): add new wallpaper transitions - Shaders based from Skwd-wall
- [5290010547ae](https://github.com/P3DROVFX/ii-p3drovfx/commit/5290010547aeec506193c2fa39d970405b81170e) — P3DROVFX: feat(windows): add liquid glass to ii-p3drovfx, toggles inside windows page in settings, needs to build plugin
- [13fcaf82b80e](https://github.com/P3DROVFX/ii-p3drovfx/commit/13fcaf82b80e7fb76391a3327b1992a1715fa547) — P3DROVFX: fix(glass): port hyprglass patch to 0.57.x of hyprland
- [c11a943067a0](https://github.com/P3DROVFX/ii-p3drovfx/commit/c11a943067a08e70419330e0b4544afd2857a3fa) — P3DROVFX: fix(bar): fix bar auto-hide in connect mode with sidebars
- [678e35005cd4](https://github.com/P3DROVFX/ii-p3drovfx/commit/678e35005cd44f30896ad98a402d52e4e7a46536) — P3DROVFX: fix(dynamic-island): fix input mask size in connect mode
- [c4af31be47e3](https://github.com/P3DROVFX/ii-p3drovfx/commit/c4af31be47e38e2ed62ce4ca071a1e9ac9e1d009) — P3DROVFX: fix(search): fix shell app and frecency ranking
- [6c94bff99824](https://github.com/P3DROVFX/ii-p3drovfx/commit/6c94bff99824ce24f80b857809d8e759a4d06600) — P3DROVFX: fix(region-selector): fix google lens search
- [fd950db89017](https://github.com/P3DROVFX/ii-p3drovfx/commit/fd950db8901741af79e0638cdd300ecd4b633d15) — P3DROVFX: fix(file-manager): fic conflict sheet design
- [f846b891e3ac](https://github.com/P3DROVFX/ii-p3drovfx/commit/f846b891e3ac557c0549755a9c50d41e237f35a9) — Scrimas: fix(dock): island surfaces find their icons when the dock loads
- [3fbca492fff9](https://github.com/P3DROVFX/ii-p3drovfx/commit/3fbca492fff94011b7a46c1b06a54d3de7116319) — Scrimas: fix(glass): liquid glass is off by default
- The complete commit/author list is in `data/upstream/credits.json` and the report.

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
