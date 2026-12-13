# Test Gokko

These checks produce evidence for review; they do not grant owner acceptance.

## Package checks

From the store root:

```sh
python3 tools/test.py subshells/gokko
python3 tools/build.py subshells/gokko
python3 tools/build.py --check
python3 -B tools/upstream.py derive gokko
python3 -B tools/upstream.py status gokko --fetch
```

`test_components.py` checks the package contract: every part has its entry,
the default preset selects every part, the seam singletons resolve, no QML file
names the compositor or calls systemctl, the Apple marks are replaced by the
Ryoku logo, and every IPC target carries the `macshell-` prefix.
`test_icons.py` covers the reversible icon-theme activation.

`status --fetch` fills `data/upstream/lock.json` and writes the divergence
report; it must stay under the integration's patched-line budget.

## Real install and removal

Build the matching store backend from the Ryoku checkout, then run the portable
test with its executable:

```sh
python3 subshells/gokko/tests/install_check.py \
  --ryoku-root /path/to/hyperion \
  --ryostore /path/to/built/ryostore
```

It uses a temporary home and a local catalogue containing only Gokko to
exercise file hashes, packed installation, contribution activation, the default
preset, a mixed selection and removal, preserving unrelated settings. It never
writes to the repository or public store.

## Runtime

0.5.0 replaced Gokko's reorganised tree with MacShell's own files, so the 0.4
runtime, appearance and capture harnesses (which loaded the old `gokko` types)
were retired with it. Load the item in the nested-niri lab instead and check, per
part and with the default preset: the bar, Control Center, Spotlight and its
clipboard panel, the switcher, the wallpaper picker (Ryogami applies the choice),
the volume popup, the Dock and its settings window, the desktop widgets and the
lock screen. Then mix each part with Ryoku's own and remove the item.

`capture-wallpaper.svg` is the neutral backdrop the previous captures used.
