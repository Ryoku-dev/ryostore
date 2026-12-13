# Contributing to RyoStore

Keep one item in one folder, with a clear owner and independently usable parts.
Python 3.11 or newer runs the catalogue tools. Native checks also need the current
Ryoku v2 Hyperion checkout and its packaged QML dependencies.

Start with [the first-item walkthrough](docs/first-item.md), then read
[the acceptance requirements](docs/submissions.md). You write `item.toml`, code,
tests and documentation. `tools/build.py` generates the file manifest and shop
registry; neither JSON file needs to be written by hand.

1. Create a local branch and scaffold an item:
   `python3 tools/new.py subshell my-desktop` (add `--bar-only` for a bar without a complete preset).
   New shell templates start unlisted. Replace the sample preview and author details.
2. Follow [the modular subshell guide](docs/modular-subshells.md) to build a new
   design, or [the porting walkthrough](docs/porting.md) to bring existing code.
   Use [the platform API](docs/shells.md) and [metadata reference](docs/items.md).
3. Keep each real bar, dock, launcher and full-desktop extra separate. Declare
   only the parts the code actually supplies. Test every entry alone and mixed
   with another package before calling it modular.
   Preserve authored shapes and typography for the optional Subshell design
   mode; both that mode and the four Ryoku styles keep the Settings palette.
   Include the [shortcut ledger and announcement](docs/upstream-maintenance.md#shortcut-ownership-and-contribution-gates).
   Preserve Ryoku's wallpaper, clipboard, control-menu and Hub actions.
4. Capture real, readable previews using [the showcase guide](docs/showcases.md).
   Every supplied component needs its own images; a wallpaper alone is not a preview.
   Embed **at least four distinct screenshots in every product PR**, including
   updates and paused/unlisted candidates.
5. Bump `version`, run `python3 tools/build.py subshells/<id>`, then
   `python3 tools/test.py subshells/<id>`. Run tooling tests with
   `python3 -m unittest discover -s tests -p 'test_*.py'`.
   Generated manifests and registries belong in the change; never hand-edit them.
6. Include native load/show/hide/unload and mixed-selection evidence, source and
   wallpaper provenance, dependency/file/network details, and the folder map in
   the item's README. Review [the acceptance gates](docs/review.md), including
   current resource measurements. `python3 tools/build.py --check` is the final
   generated-file and measurement gate.
7. Before submission, test the final commit on a Ryoku machine and have another
   person review it running. Fill in the PR template with their accounts, exact
   commit, machine, commands, results and accessible evidence. Select `community`;
   `official` requires a maintainer's authorization. CODEOWNER approval is required
   in addition to CI. Do not describe screenshots as hardware or release certification.

Submissions must be useful to the community, distinct from existing offerings
and complete in behavior and design. Default replacements must be equal or
better. Disclose settings impact; every override needs an off-by-default toggle,
cleanup, restore and clean uninstall. Forced changes and low-effort filler are
not accepted. **18+ content is declined**; declared or maintainer-confirmed cases
are automatically closed. Specific extreme hate-content concerns go to human
review; ordinary expression is not rejected by a keyword filter. The full
[requirements and enforcement boundaries](docs/submissions.md) apply to both tags.

Ryoku ships Kairos and Orpheus. Their implementations stay in Ryoku. Optional
subshells live here. Nacre, Obi, Sumi, legacy rices, Ryotunes skins, decor/launcher
art, account profiles and software/tool installation bundles are retired offerings. Fastfetch
presets and emblems remain in the legacy catalogue under Decor; developer tools
in this repository are maintained tooling, not products to install.

You maintain what you submit. Preserve upstream licences, NOTICE and provenance;
explain how future upstream changes will be ported. Keep incomplete work
`listed = false`. To show an existing candidate while preventing downloads, use
`downloadPaused = true` with an honest `downloadPauseReason`. Installed copies
remain removable. Removing a pause is a release decision after the checks pass.
