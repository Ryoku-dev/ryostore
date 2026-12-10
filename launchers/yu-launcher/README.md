# Yu Launcher

The yu-panda app launcher: what Super+Space opens once you pick it. Apps, files
and a web search in the active yu-panda style (Oriental Brutalismo, Galdr,
Shizuka), with your image, the weather, the player and the Bluetooth device
beside them. Colours come from your colour scheme.

## Install

RyoStore -> App launchers -> **Yu Launcher**, then Settings (`Super+comma`) -> App
Launcher, pick it and save. To go back, pick another launcher there.

From the repository, while developing: `dev/launcher-local.sh yu-launcher`
(a ryostore checkout next to the repo, or `RYOSTORE_CHECKOUT`).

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

## Options

Open **Yu Settings** from the app menu, page **Launcher**. Every style keeps its
own options: what you set while Galdr is chosen does not change Shizuka. The app
writes `~/.config/yu-panda/launcher.json`, and the launcher follows the file and
the chosen style live.

```json
{
    "mode": "centered",
    "styles": {
        "galdr": { "mode": "fullscreen", "iconSize": "small" }
    }
}
```

For each key, the value under `styles.<id>` wins. The top-level key is the
fallback for every style (a file written before options were per style keeps
working), then the default below. Keys nobody knows are preserved.
**Restore default** removes the chosen style's own values, so the top-level
fallback applies again, and the defaults where there is none.

| Key | Values | Default |
| --- | --- | --- |
| `mode` | `centered`, `fullscreen` | `centered` |
| `image` | `""` for the style's own picture, `"none"`, or an absolute path | `""` |
| `hero` | image, clock and weather card | `true` |
| `media` | now playing card | `true` |
| `bluetooth` | Bluetooth card | `true` |
| `files` | file results while searching | `true` |
| `decor` | style decorations | `true` |
| `iconSize` | `tiny`, `small`, `medium` | `medium` |
| `engine` | `duckduckgo`, `google` | `duckduckgo` |

The style is the one chosen in the app (`~/.config/yu-panda/style.json`). The
icon size changed from the launcher (keys, wheel or footer control) is saved for
that style.

Each style brings its own picture (`assets/hero-<style>.webp`). In Yu Settings,
**Original** brings it back, **Choose** takes one of yours, **Remove** shows
none. In Ryoku's game mode nothing animates (`~/.local/state/ryoku/flags.json`
is read for that).

## Sound source

With two or more players, the label with `⇄` on the music card goes to the next
one (`Auto` follows the shell). The bar and the dock follow the same choice,
kept in `~/.local/state/yu-panda/media-source.json`.

## Language

The launcher follows the language set in Ryoku (English and Brazilian
Portuguese), greeting, date, weather and category names included. The strings are
in `lib/strings.js`. Brand kanji and runes stay as they are.

## Keys

| Key | Action |
| --- | --- |
| arrows | move the selection |
| Enter | open |
| Tab, Shift+Tab | next or previous category |
| Ctrl+P | play or pause |
| Ctrl `+`, Ctrl `-`, Ctrl `0`, Ctrl+wheel | larger, smaller, back to medium icons |
| Esc, click outside | close |

## What it runs

- `fd` under your home folder while you type (files option), at most 3 seconds,
  six folders deep, hidden and ignored files left out.
- `xdg-open` for a file result or the web search.
- Apps start through the shell's `AppLaunch`.

How often each app was opened is kept in
`~/.local/state/yu-panda/launcher-usage.json`, and the chosen sound source in
`media-source.json` beside it. `mkdir` makes those folders. It reads
`~/.config/yu-panda/` and Ryoku's flags file (game mode), and writes
`launcher.json` there when you change the icon size. No network requests of its
own.

It needs `fd` for file results; without it only apps and the web are listed.

## Maintenance

Maintained by Panda (GitHub: [satodu](https://github.com/satodu)). Report
problems at <https://github.com/satodu/yu-panda/issues>. Updates follow Ryoku's
releases; if this item can no longer be maintained, that will be said here so it
can be retired instead of breaking desktops.

## Licence

GPL-3.0-or-later; see `LICENSE`.
