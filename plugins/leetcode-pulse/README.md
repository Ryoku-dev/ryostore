# LeetCode Pulse

A desktop tile with your LeetCode solved counts, rank, difficulty split, streak, acceptance and 12-week activity map.

![LeetCode Pulse preview](assets/preview-widget.png)

## What it does

`bin/leetcode_pulse.py` fetches four public endpoints from [alfa-leetcode-api](https://github.com/alfaarghya/alfa-leetcode-api) in parallel and prints one compact JSON snapshot. The service polls every 10 minutes by default, keeps the last good snapshot when the API is unreachable, and the tile renders the numbers with the active Ryoku palette. Clicking the tile opens your LeetCode profile. There is no LeetCode login and no token.

## Install

Install from Ryoku Settings → Add-ons → Plugins → LeetCode Pulse. It is a community plugin (`official: false`); Ryoku does not review or maintain it.

## How it plugs in

The plugin registers as a `desktopWidget`. After adding it, move, scale and lock the tile under **Ryoku Settings → Add-ons → Plugins**, or place it with `ryoku-plugins-place`. The tile reports its own size and uses only `Ryoku.PluginKit.Singletons` for colour, type and radius.

| Setting | Type | Default | Effect |
| --- | --- | --- | --- |
| `username` | text | `MANISHX01` | LeetCode username shown in the tile — set it to your own handle |
| `pollSeconds` | int | `600` | Refresh interval in seconds (60–3600) |

The default is the contributor's public profile so the tile has something useful to show on first install; every installer can change `username` in the plugin settings.

## Security and privacy

- **Network:** reads public profile, solved, calendar and language data from `alfa-leetcode-api.onrender.com`. `leetcode.com` is opened only on an explicit click. Both hosts are declared in `capabilities.network`.
- **Files:** writes only `pulse.json` under `pluginApi.stateDir` (`$XDG_STATE_HOME/ryoku/plugins/leetcode-pulse`), and only to show cached stats during an API outage. No other paths are touched.
- **Commands:** Python 3 only, declared in `dependencies.commands`. No privilege, no shell string built from settings or network data, no secrets, no binaries.
- The username is URL-encoded and passed as a single path component; no credentials are sent.

## Develop tree

- `service/Main.qml`: settings, polling, timeout guard and cached snapshot state.
- `content/Widget.qml`: the themed tile, difficulty bar and 12-week activity grid.
- `bin/leetcode_pulse.py`: parallel read-only API fetch, dots and cache helper.
- `assets/preview-widget.png`: capture of the rendered tile.

## Credits and maintenance

Written by Manish (<159711477+mannish01@users.noreply.github.com>), MIT licensed, and maintained at <https://github.com/mannish01/LeetCode-Pulse>. Statistics come from the community [alfa-leetcode-api](https://github.com/alfaarghya/alfa-leetcode-api) service; Ryoku and LeetCode are not affiliated with this plugin.
