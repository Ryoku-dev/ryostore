## Upstream update: ii-p3drovfx

- [P3DROVFX/ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx): [9de3d259a005 → b91c7a30ab49](https://github.com/P3DROVFX/ii-p3drovfx/compare/9de3d259a005e35610138c2304914a444b2af400...b91c7a30ab4931bbc1da22401331000387c996a7)
- [end-4/rounded-polygon-qmljs](https://github.com/end-4/rounded-polygon-qmljs): [e31ec4cb4ebf → e31ec4cb4ebf](https://github.com/end-4/rounded-polygon-qmljs/compare/e31ec4cb4ebf6a46b267f5c42eabf6874916fa16...e31ec4cb4ebf6a46b267f5c42eabf6874916fa16)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve ii-p3drovfx <file>`.

- [ ] qml/GlobalStates.qml (GlobalStates.qml): 53 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/SettingsWindow.qml (SettingsWindow.qml): overlapping upstream and local edits
- [ ] qml/apps/calendar.qml (apps/calendar.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/calendar/TimetableBlockGrab.qml (apps/calendar/TimetableBlockGrab.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableCurrentTime.qml (apps/calendar/TimetableCurrentTime.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableDayColumn.qml (apps/calendar/TimetableDayColumn.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableEdgeGrab.qml (apps/calendar/TimetableEdgeGrab.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableGesture.qml (apps/calendar/TimetableGesture.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableGestureLayer.qml (apps/calendar/TimetableGestureLayer.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/calendar/TimetableGrid.qml (apps/calendar/TimetableGrid.qml): not allowed by the store&#x27;s checks: repeating 16 ms Timer whose running (root.selection !== null) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/apps/calendar/TimetableGrid.qml&quot;, &quot;key&quot;: &quot;Timer@​1&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​1)
- [ ] qml/apps/calendar/TimetableTimeColumn.qml (apps/calendar/TimetableTimeColumn.qml): removed or moved upstream but still listed in the Ryoku adapter qml/apps/calendar/qmldir; update both by hand
- [ ] qml/apps/clock.qml (apps/clock.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/email.qml (apps/email.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/filemanager.qml (apps/filemanager.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/gallery.qml (apps/gallery.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/modules/common/draw/DrawCanvas.qml (apps/modules/common/draw/DrawCanvas.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/modules/common/draw/DrawCanvas.qml
- [ ] qml/apps/modules/common/draw/DrawSurface.qml (apps/modules/common/draw/DrawSurface.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/modules/common/draw/DrawSurface.qml
- [ ] qml/apps/modules/common/draw/StrokeGeometry.js (apps/modules/common/draw/StrokeGeometry.js): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/modules/common/draw/StrokeGeometry.js
- [ ] qml/apps/notes.qml (apps/notes.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/notes/UsageActivityHeatmap.qml (apps/notes/UsageActivityHeatmap.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/notes/UsageActivityHeatmap.qml
- [ ] qml/apps/services/Ai.qml (apps/services/Ai.qml): overlapping upstream and local edits
- [ ] qml/apps/services/EmailService.qml (apps/services/EmailService.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/services/FileManagerService.qml (apps/services/FileManagerService.qml): overlapping upstream and local edits
- [ ] qml/apps/services/LatexRenderer.qml (apps/services/LatexRenderer.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/LatexRenderer.qml
- [ ] qml/apps/services/NotesService.qml (apps/services/NotesService.qml): overlapping upstream and local edits
- [ ] qml/apps/services/SpacesService.qml (apps/services/SpacesService.qml): not allowed by the store&#x27;s checks: &#x27;../modules/common/functions/SpaceLogic.js&#x27; may load one of qml/modules/common/functions/SpaceLogic.js, which part &#x27;bar&#x27; does not hold; declare it with the row&#x27;s include, [shell] barInclude or [shell] shared
- [ ] qml/apps/services/VitalsTypes.qml (apps/services/VitalsTypes.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/VitalsTypes.qml
- [ ] qml/apps/services/ai/AiTypingIndicator.qml (apps/services/ai/AiTypingIndicator.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/ai/AiTypingIndicator.qml
- [ ] qml/apps/services/notes/NotesDocument.js (apps/services/notes/NotesDocument.js): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/notes/NotesDocument.js
- [ ] qml/apps/services/notes/NotesDocumentFile.qml (apps/services/notes/NotesDocumentFile.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/notes/NotesDocumentFile.qml
- [ ] qml/apps/services/notes/NotesLinkPreview.qml (apps/services/notes/NotesLinkPreview.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/notes/NotesLinkPreview.qml
- [ ] qml/apps/services/notes/NotesMarkdown.js (apps/services/notes/NotesMarkdown.js): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/notes/NotesMarkdown.js
- [ ] qml/apps/services/notes/NotesMigration.js (apps/services/notes/NotesMigration.js): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/notes/NotesMigration.js
- [ ] qml/apps/services/notes/NotesRevisions.qml (apps/services/notes/NotesRevisions.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/notes/NotesRevisions.qml
- [ ] qml/apps/services/notes/NotesSearchIndex.js (apps/services/notes/NotesSearchIndex.js): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/notes/NotesSearchIndex.js
- [ ] qml/apps/services/notes/NotesShortcuts.js (apps/services/notes/NotesShortcuts.js): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/notes/NotesShortcuts.js
- [ ] qml/apps/services/notes/NotesStore.qml (apps/services/notes/NotesStore.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/notes/NotesStore.qml
- [ ] qml/apps/services/notes/NotesTemplates.js (apps/services/notes/NotesTemplates.js): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/notes/NotesTemplates.js
- [ ] qml/apps/services/vitals (apps/services/vitals): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/services/vitals
- [ ] qml/apps/settingsApp/.active-branch (apps/settingsApp/.active-branch): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/.active-branch
- [ ] qml/apps/settingsApp/.active-commit (apps/settingsApp/.active-commit): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/.active-commit
- [ ] qml/apps/settingsApp/.active-fork (apps/settingsApp/.active-fork): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/.active-fork
- [ ] qml/apps/settingsApp/CONTRIBUTORS.json (apps/settingsApp/CONTRIBUTORS.json): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/CONTRIBUTORS.json
- [ ] qml/apps/settingsApp/SettingsSession.qml (apps/settingsApp/SettingsSession.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/settingsApp/SettingsWindow.qml (apps/settingsApp/SettingsWindow.qml): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/SettingsWindow.qml
- [ ] qml/apps/settingsApp/assets (apps/settingsApp/assets): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/assets
- [ ] qml/apps/settingsApp/defaults (apps/settingsApp/defaults): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/defaults
- [ ] qml/apps/settingsApp/modules (apps/settingsApp/modules): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/modules
- [ ] qml/apps/settingsApp/scripts (apps/settingsApp/scripts): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/scripts
- [ ] qml/apps/settingsApp/services (apps/settingsApp/services): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/services
- [ ] qml/apps/settingsApp/translations (apps/settingsApp/translations): Mapped upstream symlink/submodule refused: dots/.config/quickshell/ii/apps/settingsApp/translations
- [ ] qml/apps/vitals.qml (apps/vitals.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/apps/weather.qml (apps/weather.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/modules/common/Appearance.qml (modules/common/Appearance.qml): overlapping upstream and local edits
- [ ] qml/modules/common/DevToolsRegistry.qml (modules/common/DevToolsRegistry.qml): overlapping upstream and local edits
- [ ] qml/modules/common/PanelSchedule.qml (modules/common/PanelSchedule.qml): not allowed by the store&#x27;s checks: repeating 8 ms Timer whose running (!root.hold &amp;&amp; root.canGrant) is not bound to visibility or activity; gate it on visibility or activity, or list {&quot;item&quot;: &quot;subshells/ii-p3drovfx&quot;, &quot;check&quot;: &quot;timer&quot;, &quot;file&quot;: &quot;qml/modules/common/PanelSchedule.qml&quot;, &quot;key&quot;: &quot;Timer@​3&quot;} with a reason in tools/behaviour-allowlist.json (Timer Timer@​3)
- [ ] qml/modules/common/SettingsPageRegistry.qml (modules/common/SettingsPageRegistry.qml): overlapping upstream and local edits
- [ ] qml/modules/common/panels/lock/LockScreen.qml (modules/common/panels/lock/LockScreen.qml): 4 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/modules/common/utils/ScreenshotAction.qml (modules/common/utils/ScreenshotAction.qml): overlapping upstream and local edits
- [ ] qml/modules/common/widgets/ContentSection.qml (modules/common/widgets/ContentSection.qml): overlapping upstream and local edits
- All 148 conflicts are retained in `data/upstream/report.json`.

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/ii-p3drovfx/data/scripts/ai/settings_source_index.json: source files changed; regenerate with python3 data/scripts/ai/ai_settings_index.py compile

### Adopted upstream files

- qml/apps/filemanager/chrome/FileManagerMenuHost.qml
- qml/apps/filemanager/hubs/FolderSpaceView.qml
- qml/modules/common/widgets/M3ETreemapChart.qml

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
| apps/README.md | outside port | shared | excluded: Upstream documentation, not part of the payload. |
| apps/filemanager.qml | qml/apps/filemanager.qml | shared | shortcut review |
| apps/filemanager/FileManagerStore.qml | qml/apps/filemanager/FileManagerStore.qml | shared | merged; local changes preserved |
| apps/filemanager/chrome/FileManagerMenuHost.qml | qml/apps/filemanager/chrome/FileManagerMenuHost.qml | shared | adopted |
| apps/filemanager/chrome/FileManagerOnboarding.qml | qml/apps/filemanager/chrome/FileManagerOnboarding.qml | shared | merged; local changes preserved |
| apps/filemanager/chrome/FileManagerSidebar.qml | qml/apps/filemanager/chrome/FileManagerSidebar.qml | bar | merged; local changes preserved |
| apps/filemanager/details/DetailsPanel.qml | qml/apps/filemanager/details/DetailsPanel.qml | shared | merged; local changes preserved |
| apps/filemanager/hubs/FolderSpaceView.qml | qml/apps/filemanager/hubs/FolderSpaceView.qml | shared | adopted |
| apps/filemanager/hubs/WorkspacesView.qml | qml/apps/filemanager/hubs/WorkspacesView.qml | shared | merged; local changes preserved |
| apps/filemanager/views/FileTileDelegate.qml | qml/apps/filemanager/views/FileTileDelegate.qml | shared | merged; local changes preserved |
| apps/filemanager/views/FolderView.qml | qml/apps/filemanager/views/FolderView.qml | shared | merged; local changes preserved |
| apps/filemanager/views/PanesHost.qml | qml/apps/filemanager/views/PanesHost.qml | shared | merged; local changes preserved |
| apps/gallery.qml | qml/apps/gallery.qml | shared | shortcut review |
| apps/gallery/GalleryAppBar.qml | qml/apps/gallery/GalleryAppBar.qml | bar | merged; local changes preserved |
| apps/modules/common/Config.qml | qml/apps/modules/common/Config.qml | shared | merged; local changes preserved |
| apps/modules/ii/contextMenu | qml/apps/modules/ii/contextMenu | shared | manual review |
| apps/modules/ii/editMode/EditDragArea.qml | qml/apps/modules/ii/editMode/EditDragArea.qml | shared | manual review |
| apps/modules/ii/editMode/EditPanelRow.qml | qml/apps/modules/ii/editMode/EditPanelRow.qml | shared | manual review |
| apps/services/ContextMenus.qml | qml/apps/services/ContextMenus.qml | services | manual review |
| apps/services/FileManagerService.qml | qml/apps/services/FileManagerService.qml | services | conflict |
| modules/common/Config.qml | qml/modules/common/Config.qml | shared | merged; local changes preserved |
| modules/common/ShellActionRegistry.qml | qml/modules/common/ShellActionRegistry.qml | shared | merged; local changes preserved |
| modules/common/widgets/M3ESideSheetSlot.qml | qml/modules/common/widgets/M3ESideSheetSlot.qml | shared | merged; local changes preserved |
| modules/common/widgets/M3ESunburstChart.qml | qml/modules/common/widgets/M3ESunburstChart.qml | shared | merged; local changes preserved |
| modules/common/widgets/M3ETreemapChart.qml | qml/modules/common/widgets/M3ETreemapChart.qml | shared | adopted |
| modules/settings/configs/OverlaysConfig.qml | qml/modules/settings/configs/OverlaysConfig.qml | settings | conflict |
| modules/settings/configs/contextMenus/ContextMenusStage.qml | qml/modules/settings/configs/contextMenus/ContextMenusStage.qml | settings | merged; local changes preserved |
| modules/welcome/WelcomeShellAppsPage.qml | qml/modules/welcome/WelcomeShellAppsPage.qml | shared | merged; local changes preserved |
| scripts/filemanager/spacelens_helper.py | data/scripts/filemanager/spacelens_helper.py | shared | merged; local changes preserved |
| scripts/filemanager/system_integration.py | data/scripts/filemanager/system_integration.py | shared | merged; local changes preserved |
| scripts/gallery/set_default_viewer.sh | data/scripts/gallery/set_default_viewer.sh | shared | merged; local changes preserved |
| scripts/texteditor/system_integration.sh | data/scripts/texteditor/system_integration.sh | shared | merged; local changes preserved |
| services/ContextMenus.qml | qml/services/ContextMenus.qml | services | merged; local changes preserved |
| services/TaskbarApps.qml | qml/services/TaskbarApps.qml | bar, services | merged; local changes preserved |
| shell.qml | outside port | shared | excluded: ii&#x27;s entry point and startup services; Ryoku&#x27;s entries (qml/components/bar/ii-p3drovfx, qml/extras, qml/components) load each panel instead. |
| apps/calculator.qml | qml/apps/calculator.qml | shared | conflict |
| apps/calendar/TimetableGrid.qml | qml/apps/calendar/TimetableGrid.qml | shared | conflict |
| apps/notes.qml | qml/apps/notes.qml | shared | conflict |
| apps/services/CalculatorService.qml | qml/apps/services/CalculatorService.qml | services | conflict |
| apps/services/SpacesService.qml | qml/apps/services/SpacesService.qml | services | conflict |
| apps/settingsApp/SettingsSession.qml | qml/apps/settingsApp/SettingsSession.qml | settings | conflict |
| apps/texteditor.qml | qml/apps/texteditor.qml | shared | conflict |
| apps/texteditor/editor/TeHighlighterBridge.qml | qml/apps/texteditor/editor/TeHighlighterBridge.qml | shared | conflict |
| apps/vitals.qml | qml/apps/vitals.qml | shared | conflict |
| apps/weather.qml | qml/apps/weather.qml | shared | conflict |

All 50 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- apps/filemanager.qml: 38 added/changed, 0 removed/changed definitions, listed in the report.
- apps/gallery.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- apps/calculator.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/notes.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/settingsApp/SettingsSession.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/texteditor.qml: 38 added/changed, 0 removed/changed definitions, listed in the report.
- apps/vitals.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/weather.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/cheatsheet/CheatsheetController.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- services/IiLinkUsbService.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- services/SpaceSessions.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- services/maintenance/QuickshellRebuild.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [a8d980653699](https://github.com/P3DROVFX/ii-p3drovfx/commit/a8d98065369972d504fafc5cf16dff8555a43ca9) — Scrimas: fix(file-manager): keep the revealed item above the selection bar
- [8475ad23b3cb](https://github.com/P3DROVFX/ii-p3drovfx/commit/8475ad23b3cb0b39872ae77171d6796a6a0a3d2a) — Scrimas: fix(file-manager): drop corner pills from file tiles
- [1feeef1cb592](https://github.com/P3DROVFX/ii-p3drovfx/commit/1feeef1cb592726b2e3b6679b7fb63dac92eeb69) — Scrimas: feat(file-manager): route right-click menus through the menu registry
- [ba1295ada3de](https://github.com/P3DROVFX/ii-p3drovfx/commit/ba1295ada3de722f9751c178e98d36d6c544337a) — Scrimas: feat(file-manager): show what takes space in a folder from its status pill
- [e89e7d6a4a0c](https://github.com/P3DROVFX/ii-p3drovfx/commit/e89e7d6a4a0c348a472a941b0a3c2e868f22f987) — Scrimas: fix(file-manager): slide the details sheet and glide the grid with it
- [3e9f6490524f](https://github.com/P3DROVFX/ii-p3drovfx/commit/3e9f6490524f0b7e9c11d709276489b906f592b6) — Scrimas: fix(file-manager): glide on every side sheet and rail push, fix details shortcuts
- [b155a254b093](https://github.com/P3DROVFX/ii-p3drovfx/commit/b155a254b09391028b1e46ce96d1d69950f4eb63) — Scrimas: feat(file-manager): allow a themed icon in place of the built-in logo
- [7e468f00f602](https://github.com/P3DROVFX/ii-p3drovfx/commit/7e468f00f602c29e073cd1bef40ceddfc8fd4a9b) — Scrimas: feat(apps): allow themed icons for every shell app
- [3c8f1f518f69](https://github.com/P3DROVFX/ii-p3drovfx/commit/3c8f1f518f698a0f1a225ac4e5fb43a7cd6600ec) — Scrimas: fix(file-manager): keep the type-ahead pill clear of the status pill
- [b91c7a30ab49](https://github.com/P3DROVFX/ii-p3drovfx/commit/b91c7a30ab4931bbc1da22401331000387c996a7) — Scrimas: fix(file-manager): stop the sidebar section binding loop

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
