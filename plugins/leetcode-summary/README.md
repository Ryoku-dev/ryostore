# LeetCode Summary

A community plugin for Ryoku Linux with **one shared data source and two hosts**:
a small `LC` glyph on the bar with a click-through panel, and a matching
paper-and-ink tile on the desktop. Both show your LeetCode solved counts, global
rank, difficulty split, streak, acceptance, language mix and a 12-week activity
map. The username is a setting, so **each installer sees their own summary** —
type a username into the panel and press Enter to switch instantly.

This replaces the separate LeetCode Pulse desktop plugin: the bar glyph and the
desktop tile are two views of the same plugin, like Coffee and VPN do, so there
is only one helper and one settings block to maintain.

It uses the same public [alfa-leetcode-api](https://github.com/alfaarghya/alfa-leetcode-api)
as the author's portfolio (`alfa-leetcode-api.onrender.com`). No token, login or
API key is needed.

## Files

- `service/Main.qml`: polls the helper every `pollSeconds` (default 600s, range
  120–3600), keeps the last good snapshot and exposes it to both views. An empty
  username is a no-op, so a fresh install never shows someone else's profile.
- `content/Widget.qml`: the view both hosts mount; dispatches on density to
  `Glyph.qml` at `glyph` and `Card.qml` at `compact`.
- `content/Glyph.qml`: the bar glyph. Shows the solved count when `showCount`
  is on and a tooltip with the handle, rank, streak and acceptance rate.
- `content/Card.qml`: the desktop tile with the same stats, a difficulty bar,
  a 12-column activity grid (one column per week, today outlined), accepted /
  submission totals, an optional solved-progress track and the top languages.
  A click opens your profile; hovering highlights the card. The status pill
  distinguishes `SET USERNAME`, `IDLE`, `SYNCING`, `SAVED` and `LIVE`.
- `content/Panel.qml`: the click-through summary with the editable username field
  and accepted / submission totals.
- `bin/leetcode_summary.py`: fetches `/profile`, `/solved`, `/calendar` and
  `/language` in parallel, computes the compact figures and caches a good snapshot.

## Settings

| key         | type   | default   | description                          |
| ----------- | ------ | --------- | ------------------------------------ |
| username    | text   | (empty)   | LeetCode handle; set it in the panel  |
| pollSeconds | int    | 600       | Refresh interval, 120–3600 seconds   |
| showCount   | toggle | true      | Show the solved count next to `LC`   |

The panel's username field writes through `pluginApi.saveSetting`; settings can
also be changed under **QS Bar Settings > Community > LeetCode Summary**.

## Privacy and safety

- Only two network hosts: the public stats API and `leetcode.com`, opened only
  when you click **OPEN PROFILE**.
- The username is URL-encoded as one path component and never passed to a shell.
- Writes only `summary.json` under `pluginApi.stateDir`. A partial API outage
  never overwrites a good cache, and a cache is only read for the username it
  belongs to. Offline, both views show the saved snapshot with `SAVED.`.
- No credentials, no privileged commands, no binary blobs.

## Preview

Bar glyph / panel:

![LeetCode Summary panel](assets/preview-widget.png)

Desktop tile:

![LeetCode Summary desktop tile](assets/preview-desktop.png)

## Build, check, install

```
ryoku plugin validate .
ryoku plugin add . --bar --yes
```

Then enable the desktop tile too under **QS Bar Settings > Community >
LeetCode Summary**, and place it with `ryoku-plugins-place leetcode-summary
desktopWidget <x> <y> <scale> <locked>` if it does not appear. Both views share
the same username and polling settings.

## Author

Manish <159711477+mannish01@users.noreply.github.com>: community-made (`official` is false).
