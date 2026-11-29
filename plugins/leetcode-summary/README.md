# LeetCode Summary

A community `topbarGlyph` plugin for Ryoku Linux. It puts a small `LC` glyph on
the bar; click it for a panel with your LeetCode solved counts, global rank,
difficulty split, streak, acceptance rate and a 12-week activity map. The
username is a setting that starts empty, so **each installer sees their own summary** — type a
username into the panel and press Enter to switch instantly.

It uses the same public [alfa-leetcode-api](https://github.com/alfaarghya/alfa-leetcode-api)
as the author's portfolio (`alfa-leetcode-api.onrender.com`). No token, login or
API key is needed.

## Files

- `service/Main.qml`: polls the helper every `pollSeconds` (default 600s, range
  120–3600), keeps the last good snapshot and exposes it to both views.
- `content/Widget.qml`: the bar glyph. Shows the solved count when `showCount`
  is on and a tooltip with the handle, rank and streak.
- `content/Panel.qml`: the click-through summary with the editable username field.
- `bin/leetcode_summary.py`: fetches `/profile`, `/solved` and `/calendar` in
  parallel, computes the compact figures and caches a good snapshot.

## Settings

| key         | type   | default   | description                          |
| ----------- | ------ | --------- | ------------------------------------ |
| username    | text   | (empty)   | LeetCode handle shown in the panel   |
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
  belongs to. Offline, the panel shows the saved snapshot with `SAVED.`.
- No credentials, no privileged commands, no binary blobs.

## Preview

![LeetCode Summary panel](assets/preview-widget.png)

## Build, check, install

```
ryoku plugin validate .
ryoku plugin add . --bar --yes
```

Enable it under **QS Bar Settings > Community**.

## Author

Manish <159711477+mannish01@users.noreply.github.com>: community-made (`official` is false).
