# Yu OSD

The pill Ryoku shows when the volume, microphone, brightness or keyboard layout
changes, in three styles: Oriental Brutalismo (blocks and a seal square), Galdr
(crystal shards and a light) and Shizuka (one brush stroke). Colours come from
your colour scheme.

- Muted state, and a second colour above 100% when volume boost is on.
- Lying at the foot of the screen, or standing at its right side, per style.
- Reduced motion and Ryoku's game mode remove the movement.

## Install

RyoStore -> On-screen displays -> **Yu OSD**, then Settings -> Overlays and pick
it. To try it: the Try button there.

## Style and options: Yu Settings

The style and the position are chosen in **Yu Settings** (page
**Notifications**). It comes with **Yu Bar**: install that item and its menu
button opens the app. Without the bar, get the app once:

```sh
git clone https://github.com/satodu/yu-panda ~/.local/share/yu-panda && ~/.local/share/yu-panda/app/install-app.sh
```

Keep the folder: the app runs from it. Without the app the pill uses the Oriental
Brutalismo style, at the bottom.

## What it runs and touches

Nothing is started and no device is read: it draws what the shell gives it. It
reads `~/.config/yu-panda/style.json` and `osd.json`, and for game mode
`~/.local/state/ryoku/flags.json`.

## Maintenance

Maintained by Panda (GitHub: [satodu](https://github.com/satodu)). Report
problems at <https://github.com/satodu/yu-panda/issues>. Updates follow Ryoku's
releases; if this item can no longer be maintained, that will be said here so it
can be retired instead of breaking desktops.

## Licence

GPL-3.0-or-later; see `LICENSE`.
