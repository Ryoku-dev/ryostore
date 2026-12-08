# DeepSeek Balance

Shows how much money is left on a DeepSeek API account, as a quiet mono figure
on the QS Bar (`¥1.67`), with a panel for the details.

## What it does

- **Glyph** (`content/Widget.qml`): the total of the chosen wallet, shown as
  currency symbol plus amount. It warms from the theme ink towards the fixed sun
  red as the balance closes in on zero, and shows a dash until the first poll
  lands.
- **Panel** (`content/Panel.qml`): one line per currency with total, topped-up
  and granted amounts, when the balance was last checked, and a REFRESH button
  that asks the API immediately.
- **Service** (`service/Main.qml`): runs `bin/deepseek-balance` on a timer,
  parses its JSON and shares the state with the views.

## What it runs

- `bin/deepseek-balance` — a Python 3 script (`python3` is listed in
  `dependencies.commands`). It sends one `GET https://api.deepseek.com/user/balance`
  request with the key and prints the reply as JSON. `api.deepseek.com` is the
  only host in `capabilities.network`. No other command is executed, no shell is
  involved (argv arrays only).

## How the red scale is learned

Every poll records the high-water mark of each wallet in
`$XDG_STATE_HOME/ryoku/plugins/deepseek-balance/peak.json`, so the figure is
white after a real top-up and reddens as that money is spent. The usual flow:
top up 30 CNY and the scale becomes 30 until the wallet empties; an emptied
wallet drops the mark to zero, so the next top-up sets a fresh scale. The mark
survives reboots, and the first poll after login or at any point in the day
updates it — a daily check adds nothing a 15-minute poll does not already see.
With learning off (or before the first top-up), the scale is the hand-set
top-up size.

## What it reads

The API key, in one of two places:

1. **A file you own** — the `keyFile` setting, by default
   `~/.config/ryoku/deepseek.key` (plain text holding only the key):

   ```
   install -m 600 /dev/null ~/.config/ryoku/deepseek.key
   printf '%s' 'sk-…' > ~/.config/ryoku/deepseek.key
   ```

   This is the safer option: the key stays out of Ryoku's settings store.

2. **The `apiKey` setting** — type or paste it in QS Bar Settings > Community.
   It is passed to the collector through the environment, never on the command
   line, so it does not show up in the process list. Note that this stores it in
   plain text in `~/.config/ryoku/plugins.json`.

An empty `apiKey` means "read the file". The key is never stored in this
plugin's tree, its README, or its git history.

## What it writes

`peak.json` in `pluginApi.stateDir`
(`$XDG_STATE_HOME/ryoku/plugins/deepseek-balance/`), holding only
`{"peaks": {"CNY": 30.0, "USD": 0.0}, "peakAt": <epoch>}` — the biggest balance
seen per currency, written atomically and only when it changes. The balance
figures themselves stay in the shell's memory.

## Settings

| key          | type   | default                     | description                                   |
| ------------ | ------ | --------------------------- | --------------------------------------------- |
| pollMin      | int    | 15                          | How often to ask the API, in minutes (1–1440) |
| currency     | choice | auto                        | Which wallet the glyph shows; `auto` picks the funded one |
| lowWarnBelow | int    | 10                          | Top-up size used for the red scale until a real top-up is learned; 0 = never red |
| scaleToTopUp | toggle | true                        | Scale the red ramp from the biggest top-up seen (kept in `peak.json`) instead of the fixed size |
| showMark     | toggle | true                        | Draw the small mark beside the figure          |
| apiKey       | text   | (empty)                     | Paste a key here instead of a file; empty = read `keyFile` |
| keyFile      | text   | ~/.config/ryoku/deepseek.key | Where the API key lives                        |

## Privileges

None. The plugin never escalates and runs no privileged command.

## Preview

`assets/preview-widget.png` is a capture of the widget on the bar.

## Build, check, install

```
ryoku plugin validate .
ryoku plugin add . --bar --yes
```

## Author

endless <endless@localhost>: this plugin is community-made (`official` is false).
