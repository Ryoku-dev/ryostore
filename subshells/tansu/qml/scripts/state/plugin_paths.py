# Where Tansu's plugins live. All of it but the plugins' saved settings sits in the item's
# community folder, which goes when Tansu is removed.
import os
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
sys.dont_write_bytecode = True
import community_parts as cp  # noqa: E402

ITEM = "tansu"
home = cp.home_of(ITEM)
repos = home / "parts"
plugins = home / "plugins"  # one link per plugin, into its repository
lockfile = home / "plugins-lock.json"
listcache = home / "list.json"
seen = home / "updates-seen"
_state = os.environ.get("XDG_STATE_HOME") or ""
state = pathlib.Path(_state if os.path.isabs(_state) else os.path.expanduser("~/.local/state"), "ryoku/subshells", ITEM, "plugins")


def index():
    """The helper's record of what is installed; an unreadable one reads as switched off."""
    import json
    try:
        return json.loads((home / "index.json").read_text(encoding="utf-8"))
    except FileNotFoundError:
        return {}
    except (OSError, ValueError):
        return {"off": "The list of installed plugins could not be read."}


def records(root):
    """A repository's plugin folders as the maker's scan prints them: \\036<path>\\037<QML files>, then plugin.json."""
    out = []
    for manifest in sorted(list(root.glob("plugin.json")) + list(root.glob("*/plugin.json")) + list(root.glob("*/*/plugin.json"))):
        folder = manifest.parent
        rel = folder.relative_to(root).as_posix()
        files = " ".join(f for f in ("Widget.qml", "Bar.qml", "Popup.qml", "Service.qml") if (folder / f).is_file())
        out.append(f"\x1e{'' if rel == '.' else rel}\x1f{files}\n{manifest.read_text(encoding='utf-8', errors='replace')}")
    return "\n".join(out)
