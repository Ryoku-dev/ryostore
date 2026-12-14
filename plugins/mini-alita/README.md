# Mini Alita

![Mini Alita desktop widget](assets/preview-widget.png)

An animated companion for the Ryoku wallpaper. Mini Alita idles on the desktop
and waves with a brief red pixel effect when clicked. She stays behind
application windows. Ryoku handles placement, scale, and the widget's
right-click settings.

## Install

```sh
ryoku plugin add https://github.com/Apersant1/mini-alita --yes
```

Enable the plugin in **Ryoku Settings → Add-ons → Plugins** and select
**Desktop widget**. Choose **Reduce motion** in the widget settings for a
stationary pose.

## Data and capabilities

The plugin reads its bundled PNG frames and the Reduce motion setting provided
by Ryoku. It has no network access, external commands, or privilege requests.
Ryoku stores the widget placement and user settings. The plugin itself writes
no files and does not read Codex activity or chat data.

The source code is MIT-licensed. The animation frames depict the submitter's
custom Mini Alita companion and are bundled with the widget. See
[ASSETS.md](ASSETS.md) for attribution and scope.
