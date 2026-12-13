# Agents

The Agents widget is Nomarchy's usage panel. On Ryoku it displays usage
records without owning AI credentials or account state.

`Panel.qml` draws the bar button and popup. `Main.qml` discovers records,
refreshes them and handles optional cross-device aggregation. `Agent.qml`
watches one record.

## Ryoku data flow

`omarchy-agent-usage-update` runs the installed usage adapters and writes one
JSON record per provider under:

```text
${XDG_STATE_HOME:-~/.local/state}/ryoku/subshells/nomarchy/agents/usage/
```

Ryoku ships adapters for Claude and Codex. They translate the existing
`~/.cache/claude-usage.json` and `~/.cache/codex-usage.json` caches into the
record format consumed by this panel. They do not read credentials, contact a
provider or change an account. A stale source remains visible and is labelled
as last-known usage.

Rāshin owns AI credentials and accounts. The capability probe reports account
management as unavailable, so the panel does not show rename, sign-in or
sign-out controls, and the add screen offers no subscriptions or providers.

Starting agents is the panel's, as in Omarchy:

- **Terminal button** — a line with a coding harness of its own (Claude Code,
  Codex, Grok Build, Antigravity, Copilot, Cursor CLI, Devin, Hermes, Kimi,
  Muse, OpenCode, Qwen Code, DeepSeek Harness) opens it in a terminal through
  `omarchy-agent --agent`; a pay-as-you-go provider opens OpenCode on one of
  its models (`omarchy-agent --provider`). A CLI that isn't installed is
  installed first in a terminal (`omarchy-install-ai-cli`, through
  `ryoku-host pkg install --aur`). The terminal is Ryoku's Default Apps one.
- **Make icons** — the line in use opens into theme, plugin, app and game
  icons, and the starter tiles under the lines do the same with the default
  agent (`omarchy-agent-make`). Game Vibes isn't part of Nomarchy, so a game
  is asked for as a prompt.
- **Default** — the star beside a line makes it the default agent
  (`omarchy-default-agent --select`, kept in `~/.config/omarchy/defaults/agent`).
  Right click on the bar button starts it (`omarchy-agent --pick`); with no
  default and nothing to star, it opens Ryoku Ask.
- **Instructions** — the hero's notebook button edits `~/.agents/AGENTS.md`,
  linked into each harness's global instructions
  (`omarchy-agent-instructions --edit`), in the Default Apps editor.
- **Local models** — with Omarchy's local models engine (`omarchy-local-ai`)
  installed, the `omarchy.local-models` service follows it and the panel
  draws a line for each coding model, with start, stop, share, update, logs
  and remove, and offers models to set up under +. Without the engine, none of
  this shows and nothing of it runs. Sharing needs the SSH server Ryoku
  manages; without one, sharing opens Ryoku Settings' VPN page.

The record boundary remains open to extensions. A marketplace plugin can
write another valid provider record, such as Grok usage, and the panel will
discover it without a code change. An optional `assets/<id>.svg` supplies its
mark; `assets/<id>-light.svg` can provide a light-surface variant.

## Panel

The panel is one list of lines in the order you drag them into: one per
provider, and one per account when a record lists several. Each line can show:

- current limit windows and reset times, with a model-scoped allowance drawn
  as a tick on its window's meter;
- a small info mark when the numbers are not current, saying why on hover;
- prepaid balance data when a record supplies it;
- pay-as-you-go spend: the last 30 days as a bar a day, or this month
  against a monthly cap;
- the account name and plan, with the email on hover.

The hero line rotates through today's and this week's totals across every
provider. A line whose provider has a desktop app installed (Claude, ChatGPT
for Codex, Grok, Antigravity, Cursor, Hermes, OpenCode) offers a button that
focuses or opens it. Delete, or the X on the line, hides that provider after
asking (a local model is removed); account lines never change an account.

The bar button interactions are:

- left click opens or closes the panel;
- middle click refreshes the records;
- right click starts the default agent.

Arrow keys or `h`, `j`, `k`, `l` move through available panel actions, and
`1` to `9` jump to a line. Ctrl+Up and Ctrl+Down reorder lines. Dragging a
provider mark does the same. `r` refreshes, Tab moves to the next bar panel
and Escape closes.

The provider order is stored at:

```text
${XDG_STATE_HOME:-~/.local/state}/ryoku/subshells/nomarchy/agents/order.json
```

IPC remains compatible with Nomarchy:

```text
omarchy-shell omarchy.agents <open|close|toggle|refresh>
```

## Settings

Settings live in the `omarchy.agents` entry of
`~/.config/omarchy/shell.json`.

| Key | Default | What it does |
|---|---|---|
| `refreshIntervalSec` | `900` | How often usage records regenerate |
| `syncMode` | `"Off"` | Writes this machine's snapshot and merges other snapshots when enabled |
| `syncDir` | `""` | Folder containing synchronized snapshots |
| `syncFileName` | `<hostname>.json` | This machine's snapshot filename |
| `syncDeviceId` | hostname | Stable device name stored in the snapshot |
| `providers` | `{}` | Per-provider visibility settings |

Examples:

```bash
omarchy bar set omarchy.agents refreshIntervalSec 300 --json
omarchy bar set omarchy.agents syncDir '~/Sync/agent-usage'
omarchy bar set omarchy.agents providers '{
  "claude": { "enabled": true },
  "codex": { "enabled": false }
}' --json
```

Provider enablement defaults to true. A disabled provider is hidden and
skipped during refresh.

With sync enabled, device-scoped totals are added across snapshots and active
days are merged by date. Rate limits and account-scoped values stay local.
