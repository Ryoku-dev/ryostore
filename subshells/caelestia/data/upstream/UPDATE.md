## Upstream update: caelestia

- [caelestia-dots/shell](https://github.com/caelestia-dots/shell): [18e5e002c550 → 886941fe29f8](https://github.com/caelestia-dots/shell/compare/18e5e002c5504e32842fa5d7e0af997f24a8779e...886941fe29f8bcefe0a0d2cddeb6bd3ed0eee20e)
- [caelestia-dots/cli](https://github.com/caelestia-dots/cli): [0a8354190367 → e4ab3b834cc8](https://github.com/caelestia-dots/cli/compare/0a835419036758daa3600c50a52f38f2a4136e80...e4ab3b834cc8bcb58e620fd447b144481b9e328f)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Warnings

- Derive on upstream head failed: caelestia-dots/cli:src/caelestia/data/schemes/*/*/*.txt: sources from a second upstream are read offline only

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
| flake.lock | outside port | shared | outside port |
| plugin/src/Caelestia/Config/utilitiesconfig.hpp | data/source/plugin/Config/utilitiesconfig.hpp | shared | merged; local changes preserved |
| services/Hypr.qml | qml/services/Hypr.qml | services | merged; local changes preserved |
| caelestia-dots/cli:.github/workflows/update-image.yml | outside port | shared | outside port |
| caelestia-dots/cli:flake.lock | outside port | shared | outside port |

### Changed shortcut definitions

- services/Hypr.qml: 1 added/changed, 1 removed/changed definitions, listed in the report.

### Contributor credit

Upstream commits (original authors and links):

- [e2548b68985b](https://github.com/caelestia-dots/shell/commit/e2548b68985bd4f5103e58b34c1eb519b9192842) — Danny Atropos: fix(services): prevent caps/num lock binds from being shadowed (#2425)
- [39fab9b5c7d8](https://github.com/caelestia-dots/shell/commit/39fab9b5c7d8d8e3544af9396e4936eaea29ce45) — Danny Atropos: fix(config): import vmap in utilitiesconfig (#2430)
- [886941fe29f8](https://github.com/caelestia-dots/shell/commit/886941fe29f8bcefe0a0d2cddeb6bd3ed0eee20e) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [567814da9271](https://github.com/caelestia-dots/cli/commit/567814da9271772869e4d19cc3c06f37e70566b5) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [4f895548b3e1](https://github.com/caelestia-dots/cli/commit/4f895548b3e1b4b86aed18ac91a74c68fafa5f6f) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [86d44cad45a5](https://github.com/caelestia-dots/cli/commit/86d44cad45a50c8bb210659d4aef75f36f7cf136) — github-actions[bot]: chore(nix): update flake inputs [CI]
- [686e9c08cc1b](https://github.com/caelestia-dots/cli/commit/686e9c08cc1bb3b01becc9daa2520d3acabb3179) — 2 * r + 2 * t: ci: add workflow to generate CI image (#196)
- [e4ab3b834cc8](https://github.com/caelestia-dots/cli/commit/e4ab3b834cc8bcb58e620fd447b144481b9e328f) — github-actions[bot]: chore(nix): update flake inputs [CI]

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.
