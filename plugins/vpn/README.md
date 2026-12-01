# VPN

Watch and switch your VPN from the Ryoku bar. A Tailscale switch with the
tunnel's dossier, an **exit-node picker**, **automatic acceptance of advertised
routes**, and a **clean restart** that flushes stale routing tables — plus your
NetworkManager VPN and WireGuard profiles. Available as a bar panel
(`topbarGlyph`) or a desktop card (`desktopWidget`).

## Features

### Tailscale
- One-tap **turn on / off**, with the tunnel dossier: device, MagicDNS name,
  IPv4/IPv6 (copy the IP), tailnet, relay, peer count, version, and any health
  warnings Tailscale reports.
- **Exit-node picker** *(new in 2.1.0)* — when connected, every peer that
  advertises itself as an exit node is listed; tap **USE** to route all traffic
  through it (`tailscale set --exit-node=<ip> --exit-node-allow-lan-access`). The
  active node is marked **IN USE**; **STOP USING** clears it.
- **Accept advertised routes automatically** *(new in 2.1.0)* — when the
  *Accept advertised subnet routes automatically* setting is on (default), a
  subnet route another node announces is honoured by adding `--accept-routes` on
  turn-on and when an exit node is picked.
- **Clean restart** *(new in 2.1.0)* — the **CLEAN RESTART** button (two-tap
  confirm) clears the exit node, brings Tailscale down, then restarts the
  `tailscaled` daemon so the policy-routing table and the `ts-*` firewall chains
  are torn down and rebuilt from scratch, leaving no stale route behind after a
  killed session. The daemon restart goes through the edition-agnostic
  `ryoku-host` init seam.
- **Operator gate** — if Tailscale refuses a switch for want of an operator, the
  panel offers a one-time **AUTHORISE** that sets the current user as operator so
  later switches need no password.

### NetworkManager
- Lists your VPN and WireGuard profiles (never a `tun` device or an
  externally-managed connection); turn each on/off by UUID, with per-active
  address, gateway and DNS.

## Settings

| Key | Type | Default | What it does |
|---|---|---|---|
| `poll` | int (3–60) | 10 | Refresh cadence in seconds. |
| `barLabel` | choice | `name` | What rides beside the bar mark: nothing, the connection name, or the IPv4. |
| `confirmOff` | toggle | on | Ask before turning off an exit-node tunnel. |
| `acceptRoutes` | toggle | on | Accept advertised subnet routes automatically. |

## What it runs, reads and writes

- **Reads** VPN state by running `tailscale status --json` and
  `nmcli -t … connection/device show`. No files are read or written outside the
  plugin's own state.
- **Writes** only Tailscale/NetworkManager preferences, and only on an explicit
  tap: `tailscale up|down|set`, `nmcli connection up|down`.

### Capabilities

- **network**: `login.tailscale.com` — opening the admin console
  (`xdg-open`), on the **ADMIN CONSOLE** tap only.
- **privileged** (via `pkexec`, on an explicit tap only, polkit asks once):
  - `pkexec tailscale set --operator` — the one-time operator authorisation.
  - `pkexec ryoku-host svc --system restart tailscaled` — the clean-restart
    daemon flush, routed through the `ryoku-host` init seam so it works on any
    Ryoku edition (systemd, dinit, …).

### Dependencies

`tailscale`, `nmcli`, `wl-copy`, `xdg-open`, and `ryoku-host` (the platform init
seam, used for the clean restart) with a `tailscaled` service.

## Credits

Created and maintained by **neur0map** `<hello@ryoku.dev>`.
Exit-node picker, automatic route acceptance and clean-restart (2.1.0)
contributed by **Jarek Armengol** ([@Glitchboi-sudo](https://github.com/Glitchboi-sudo)).

## License

MIT.
