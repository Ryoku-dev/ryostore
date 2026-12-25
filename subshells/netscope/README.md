# Hi Widgets

A collection of lightweight, customizable desktop widgets for [Ryoku](https://github.com/Ryoku-dev/ryoku).

## What it does

Hi Widgets provides useful information and functionality directly on your Ryoku desktop through two widgets:

### NetScope
- Displays live network download and upload speeds.
- Uses Ryoku's shared network monitoring service.
- Automatically adapts to your desktop's Material You theme.
- Requires no additional configuration.

### LeetTrack
- Displays your total solved LeetCode problems.
- Shows Easy, Medium, and Hard statistics.
- Includes a visual progress bar.
- Fetches public statistics through the LeetCode GraphQL API.
- Saves your username locally.
- Supports full and compact layouts.

## How you use it

1. Install Hi Widgets through Ryostore.
2. Open Ryoku's desktop widget system.
3. Add NetScope or LeetTrack to your desktop.

**NetScope:** Works automatically once added.

**LeetTrack:** Enter your LeetCode username and select Fetch stats. Your username is saved locally and restored automatically when the widget starts again.

Username storage location:

```text
~/.local/state/ryoku/leettrack-username.txt
```

## Why install it

Hi Widgets brings useful information closer to your workspace without requiring separate applications or constantly opening a terminal.

NetScope provides an always-visible overview of network activity, while LeetTrack makes it easy to keep track of your LeetCode progress.

Both widgets are designed to integrate naturally with Ryoku's desktop environment, keeping the experience lightweight, consistent, and customizable.

## Requirements

- Ryoku 2.0 or later.

## Installation

Hi Widgets is distributed through Ryostore. Install it and add either widget through Ryoku's desktop widget system.

## Credits

- [Ryoku](https://github.com/Ryoku-dev/ryoku) — Desktop shell and widget framework.
- [Quickshell](https://github.com/quickshell-mirror/quickshell) — QML-based shell framework.
- [LeetCode](https://leetcode.com/) — Public coding statistics.

## License

Licensed under **GPL-3.0-or-later**. See [LICENSE](LICENSE) for details.