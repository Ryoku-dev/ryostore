.pragma library
// Where Ryoku's default differs from upstream's defaults/config.json. Applied under the person's values and never
// stored. Shared options are not here: their default is Ryoku's own setting (SettingsBridge.js).
var values = {
    // Shima is the iRiS family unless another is picked. Its panels come from its plugin.json.
    "panelFamily": "iris",
    // Ryoku makes the palette and themes these programs itself.
    "appearance.wallpaperTheming.enableTerminal": false,
    "appearance.wallpaperTheming.enableSpicetify": false,
    "appearance.wallpaperTheming.enableSteam": false,
    "appearance.wallpaperTheming.enableCava": false,
    // Music on the edges moves the frame, as in Shima 3: upstream's wave is a faint glow on the wallpaper, behind windows.
    "iris.surround.music": "frame",
    // The guard undoes a jump it did not make itself: Ryoku's volume slider would spring back.
    "audio.protection.enable": false,
    // Ryoku reloads niri at every colour change; a load that fails still says so.
    "reloadToasts.enable": false,
    // Empty would run the system's package manager; Ryoku updates with its own command.
    "apps.update": "ryoku-app terminal -- ryoku update"
}

function over(tree) {
    for (var path in values) {
        var keys = path.split("."), at = tree
        for (var i = 0; i < keys.length - 1; i++)
            at = at[keys[i]] = at[keys[i]] || {}
        var value = values[path]
        at[keys[keys.length - 1]] = Array.isArray(value) ? value.slice() : value
    }
    return tree
}
