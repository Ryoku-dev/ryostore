## Upstream update: ii-p3drovfx

- [P3DROVFX/ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx): [bb2c5683444d → 9de3d259a005](https://github.com/P3DROVFX/ii-p3drovfx/compare/bb2c5683444dead983e163f8e1d9ee87082765bf...9de3d259a005e35610138c2304914a444b2af400)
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
- All 144 conflicts are retained in `data/upstream/report.json`.

### To fix before this can merge

`build.py --check` fails until these are gone.

- [ ] subshells/ii-p3drovfx/data/scripts/ai/settings_source_index.json: source files changed; regenerate with python3 data/scripts/ai/ai_settings_index.py compile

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
- qml/apps/texteditor/TeDocument.qml
- qml/apps/texteditor/TeRecovery.qml
- qml/apps/texteditor/TeSession.qml
- qml/apps/texteditor/TeSettings.qml
- qml/apps/texteditor/TeStore.qml
- qml/apps/texteditor/TeStyle.qml
- qml/apps/texteditor/TeSystemIntegration.qml
- qml/apps/texteditor/chrome/TeBanner.qml
- qml/apps/texteditor/chrome/TeFindBar.qml
- qml/apps/texteditor/chrome/TeMoreMenu.qml
- qml/apps/texteditor/chrome/TePathPill.qml
- All 84 adopted files are retained in `data/upstream/report.json`.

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
| apps/GlobalStates.qml | qml/apps/GlobalStates.qml | shared | merged; local changes preserved |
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
| apps/filemanager/views/FolderArt.qml | qml/apps/filemanager/views/FolderArt.qml | shared | merged; local changes preserved |
| apps/services/CalculatorService.qml | qml/apps/services/CalculatorService.qml | services | conflict |
| apps/services/TransferService.qml | qml/apps/services/TransferService.qml | services | merged; local changes preserved |
| apps/settingsApp/GlobalStates.qml | qml/apps/settingsApp/GlobalStates.qml | settings | merged; local changes preserved |
| apps/texteditor.qml | qml/apps/texteditor.qml | shared | shortcut review |
| apps/texteditor/TeDocument.qml | qml/apps/texteditor/TeDocument.qml | shared | adopted |
| apps/texteditor/TeRecovery.qml | qml/apps/texteditor/TeRecovery.qml | shared | adopted |
| apps/texteditor/TeSession.qml | qml/apps/texteditor/TeSession.qml | shared | adopted |
| apps/texteditor/TeSettings.qml | qml/apps/texteditor/TeSettings.qml | settings | adopted |
| apps/texteditor/TeStore.qml | qml/apps/texteditor/TeStore.qml | shared | adopted |
| apps/texteditor/TeStyle.qml | qml/apps/texteditor/TeStyle.qml | shared | adopted |
| apps/texteditor/TeSystemIntegration.qml | qml/apps/texteditor/TeSystemIntegration.qml | shared | adopted |

All 148 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- GlobalStates.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- apps/calculator.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/texteditor.qml: 38 added/changed, 0 removed/changed definitions, listed in the report.
- services/AppSearch.qml: 9 added/changed, 0 removed/changed definitions, listed in the report.
- services/IiLinkService.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/LauncherSearch.qml: 0 added/changed, 0 removed/changed definitions, listed in the report.
- services/ProgressService.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/notes.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/settingsApp/SettingsSession.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/vitals.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- apps/weather.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- modules/ii/cheatsheet/CheatsheetController.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- services/IiLinkUsbService.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- services/SpaceSessions.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.
- services/maintenance/QuickshellRebuild.qml: 1 added/changed, 0 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [02b1264fb6e4](https://github.com/P3DROVFX/ii-p3drovfx/commit/02b1264fb6e482ceb824227b0d3ac98f82c4a799) — P3DROVFX: fix: fix the progress bar from dock pomodoro using high cpu and avoid recoloring icons when using media mode
- [042f02d596c3](https://github.com/P3DROVFX/ii-p3drovfx/commit/042f02d596c3350cbd707a440080df0c4b70f06b) — P3DROVFX: fix(file-manager): prevent stuck 0% live notifications on small transfers
- [d1fa4a58fb08](https://github.com/P3DROVFX/ii-p3drovfx/commit/d1fa4a58fb0837df3e575941254a2c7fdb324894) — P3DROVFX: fix(iiLink): require sshfs for phone storage and explain when it is missing
- [92112b363958](https://github.com/P3DROVFX/ii-p3drovfx/commit/92112b363958c2f9cd66b72c689fcdcedccb8f76) — Scrimas: feat(desktop): outlined folder symbols that fill on hover, as an option
- [775109b88ef2](https://github.com/P3DROVFX/ii-p3drovfx/commit/775109b88ef27d81ba7f210e8a247892ea4dce02) — Scrimas: fix(desktop): cross-fade folder symbols between outlined and filled
- [2b000efab8cd](https://github.com/P3DROVFX/ii-p3drovfx/commit/2b000efab8cdcfb8e89c9016be9a93d8482710a9) — Scrimas: feat(desktop): folder symbols grow as they fill, instead of turning bold
- [a41eebdb3575](https://github.com/P3DROVFX/ii-p3drovfx/commit/a41eebdb357589414938a6459cf0f063f5b029e6) — P3DROVFX: feat(apps): add a text editor to the shell
- [802974d21f5a](https://github.com/P3DROVFX/ii-p3drovfx/commit/802974d21f5a04519ab3cb37e31b5c97c7a5baec) — P3DROVFX: feat(apps): add a calculator app to the shell
- [2479041abb51](https://github.com/P3DROVFX/ii-p3drovfx/commit/2479041abb51b126517ced6cffb0c2723078eb9f) — P3DROVFX: fix(presets): preserve widget scale and adapt placement across displays
- [9de3d259a005](https://github.com/P3DROVFX/ii-p3drovfx/commit/9de3d259a005e35610138c2304914a444b2af400) — P3DROVFX: fix(glass): clamp monitor-edge sample padding

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
