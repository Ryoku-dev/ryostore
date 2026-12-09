# Yu Card

A Ryoku notification card in three styles: Oriental Brutalismo (hard block and
seal), Galdr (cut crystal and runes) and Shizuka (ink on paper). Colours come
from your colour scheme.

- Countdown drawn the style's way; images follow your notification setting.
- A click on the card runs the default action; the other actions wait behind the
  expand button; a used action dismisses the card.
- Reduced motion removes the decorative movement.

## Install

RyoStore -> Notifications -> **Yu Card**, then Settings -> Overlays and pick it.

## Style and options: Yu Settings

The style and this item's options are chosen in **Yu Settings**. It comes with
**Yu Bar**: install that item and its menu button opens the app. Without the bar,
get the app once from the project's repository:

```sh
git clone https://github.com/satodu/yu-panda ~/.local/share/yu-panda && ~/.local/share/yu-panda/app/install-app.sh
```

It adds **Yu Settings** to the app menu. Keep the folder: the app runs from it.
Without the app the item uses the Oriental Brutalismo style and its default
options.

## What it runs and touches

Nothing is started. It reads `~/.config/yu-panda/style.json`. Dismissing and actions go through the shell.

## Maintenance

Maintained by Panda (GitHub: [satodu](https://github.com/satodu)). Report
problems at <https://github.com/satodu/yu-panda/issues>. Updates follow Ryoku's
releases; if this item can no longer be maintained, that will be said here so it
can be retired instead of breaking desktops.

## Licence

GPL-3.0-or-later; see `LICENSE`.
