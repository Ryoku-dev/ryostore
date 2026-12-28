# Shima verification

Run from the catalogue checkout. Keep scratch outside the repositories:

```sh
export TMPDIR="$HOME/.cache/shima-checks"
mkdir -p "$TMPDIR"
export PYTHONDONTWRITEBYTECODE=1
python3 tools/test.py subshells/iris
python3 subshells/iris/tests/install_check.py \
  --ryoku-root /path/to/hyperion --ryostore /path/to/built/ryostore
```

The item suite covers public IDs, distinct full/bar entries, policy boundaries,
selected-launcher routing, icon fallback, standalone dock backing, safe private
migration, weather, the settings map, the helper and the bridges.

Migration covers generic legacy roots and Qt's former application-specific
state root.

`install_check.py` builds a private catalogue mirror with the actual catalogue
validator and this item's existing reviewed exceptions. It never writes shared
manifests or registries. It tests hashed packing, inactive storage, launcher-only
preparation, bar/full ownership, the complete preset, another bar and removal
with unrelated selections/settings preserved. Its result names a verified
`payload` directory. Rebuild after every item-file change, including media,
docs and tests, before claiming final packed verification.

The Store's pictures come from a whole hidden desktop; `screenshots/README.md` says how.

```sh
python3 subshells/iris/tests/session_check.py --help    # every family on niri, Hyprland or Umbriel: opens each panel, reads the log
python3 subshells/iris/tests/settings_walk.py --help    # opens every settings page and row
python3 subshells/iris/tests/desktop_check.py --help    # widgets and wallpaper of each family; --two adds a second screen
python3 subshells/iris/tests/stage_check.py --help      # Ryoku's own desktop behind Shima
```

Hardware controls (brightness, Bluetooth, battery, fingerprint) are not covered here.

`test_config_store.py` runs Config against a fake daemon in a headless `qs` (needs a Ryoku checkout, `RYOKU_ROOT`):
`python3 -m unittest tests/test_config_store.py`. `CONFIG_MEASURE=/nonexistent` also prints what start, a foreign
settings change and a slider drag cost. `RYOKU_SHELL_BIN` adds one run against a built `ryoku-shell` daemon; run it
where the desktop session is hidden.
