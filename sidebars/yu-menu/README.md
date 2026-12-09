# Yu Menu

The panel Super+Escape opens, as the quick menu of **Yu Bar**: brightness of each
monitor, night light and its warmth, do not disturb, keep awake, game mode,
screenshot, launcher and settings, in Oriental Brutalismo, Galdr or Shizuka.

It replaces Ryoku's Controls panel while it is chosen, so the session actions,
Wi-Fi and Bluetooth pages of that panel are not there; Yu Bar has them in its own
panels.

## Install

RyoStore -> Sidebars -> **Yu Menu**, then Settings -> Overlays -> Super+Esc panel
and pick it. To go back, pick Ryoku's there.

## Style: Yu Settings

The style is chosen in **Yu Settings**. It comes with **Yu Bar**: install that
item and its menu button opens the app. Without the bar, get the app once:

```sh
git clone https://github.com/satodu/yu-panda ~/.local/share/yu-panda && ~/.local/share/yu-panda/app/install-app.sh
```

Keep the folder: the app runs from it. Without the app the panel uses the Oriental
Brutalismo style.

## What it runs and touches

The shell's own services for brightness (Ryoku's, over DDC), night light, the
desktop switches and the launcher. `ryoku-cmd-ryoshot` and `ryoku-shell
settings` on their buttons. Reads `~/.config/yu-panda/style.json`,
`/proc/uptime` and Ryoku's flags file. It carries a copy of Yu Bar's parts,
which runs `mkdir -p ~/.local/state/yu-panda` once when loaded.

## Maintenance

Maintained by Panda (GitHub: [satodu](https://github.com/satodu)). Report
problems at <https://github.com/satodu/yu-panda/issues>. Updates follow Ryoku's
releases; if this item can no longer be maintained, that will be said here so it
can be retired instead of breaking desktops.

## Licence

GPL-3.0-or-later; see `LICENSE`.
