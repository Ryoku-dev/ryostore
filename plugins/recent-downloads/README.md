# Recent Downloads

A minimal Ryoku QS Bar button with a searchable, sortable list of the latest files in your Downloads folder.

![Recent Downloads panel](assets/preview-widget.png)

The glyph on the bar is shown in [the bar capture](assets/preview-panel.png).

## What it does

Click the down-arrow glyph to open a panel of completed downloads. Each row shows the file name, size and age; click a row to open the file with the desktop's default application. The panel has:

- a name filter (case-insensitive substring match),
- type chips for **All / Docs / Images / Media / Archives / Other**,
- a status line showing how many of the scanned files are displayed and the active sort order,
- a refresh button, a five-second refresh while open, and an **Open Downloads folder** action.

The bar glyph shows an optional count badge of the files found. All file names render as plain text, so a downloaded file cannot inject rich text into the panel.

## Install

Install from Ryoku Settings → Add-ons → Plugins → Recent Downloads. It is a community plugin (`official: false`); Ryoku does not review or maintain it.

## How it plugs in

The plugin registers as a `topbarGlyph`. It ships no default bar lane: in **QS Bar Settings → Layout → Add widget**, add **Recent Downloads**, then place and reorder it. The choice persists in Ryoku's bar layout.

| Setting | Type | Default | Effect |
| --- | --- | --- | --- |
| `sortBy` | choice | `newest` | `newest`, `oldest`, `name` (A–Z), `largest`, `smallest` |
| `limit` | int | `10` | Rows shown in the panel, clamped to 5–30 |
| `showCount` | toggle | `true` | Show the file count badge on the bar glyph |

Settings are declared in `manifest.json`, read from `pluginApi.pluginSettings` behind defaults, and clamped/allowlisted in `service/Main.qml`. No setting is ever interpolated into a command line.

## Security and privacy

`bin/recent-downloads` reads names, paths, sizes and modification times in the XDG Downloads directory. It skips hidden files, symlinks, directories and common partial-download suffixes, scans at most 4,000 entries per run and returns at most 60 files. If the scan cap is reached, the helper reports `truncated` together with the `scanCap` value, and the panel renders **scan capped at &lt;cap&gt;** from that data so the list is not mistaken for complete; the count badge and status use the true number of eligible files found, not the 60-row cap. It writes nothing, contacts no network host, and requests no privilege. `xdg-open` receives a single, separate path argument, and the service only passes paths inside the resolved Downloads directory (`allowedPath`). No file content is read.

Dependencies: Python 3, `xdg-user-dir` (with a `~/Downloads` fallback) and `xdg-open`, all declared in the manifest. There are no network or privileged capabilities.

## Develop tree

- `service/Main.qml`: settings, bounded state, path guard and open actions.
- `content/Widget.qml`: themed glyph, count badge and tooltip.
- `content/Panel.qml`: search, type filters, sorting, file list and status.
- `bin/recent-downloads`: read-only XDG Downloads scanner.
- `assets/`: real captures of the glyph and panel.

## Credits and maintenance

Written by Manish (<159711477+mannish01@users.noreply.github.com>), MIT licensed. The contributor maintains this plugin: compatibility, updates and security fixes are reported and released through <https://github.com/mannish01/Recent-Downloads>.
