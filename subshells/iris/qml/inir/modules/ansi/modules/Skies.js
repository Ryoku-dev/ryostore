.pragma library
// wttr's skies: the drawings are Igor Chubin's (github.com/chubin/wttr.in, Apache-2.0), shortened to five rows. `hue` is
// the terminal colour each is drawn in: 0 red, 1 green, 2 yellow, 3 blue, 4 magenta, 5 cyan.
var skies = {
    sun: { hue: 2, art: ["    \\   /    ", "     .-.     ", "  - (   ) -  ", "     `-'     ", "    /   \\    "] },
    moon: { hue: 4, art: ["     _.._    ", "   .' .-'`   ", "  /  /       ", "  \\  '.___.  ", "   `._   _.  "] },
    partly: { hue: 2, art: ["   \\  /      ", " _ /\"\".-.    ", "   \\_(   ).  ", "   /(___(__) ", "             "] },
    cloud: { hue: 5, art: ["             ", "     .--.    ", "  .-(    ).  ", " (___.__)__) ", "             "] },
    fog: { hue: 5, art: ["             ", " _ - _ - _ - ", "  _ - _ - _  ", " _ - _ - _ - ", "             "] },
    rain: { hue: 3, art: ["     .-.     ", "    (   ).   ", "   (___(__)  ", "   ' ' ' '   ", "  ' ' ' '    "] },
    snow: { hue: 5, art: ["     .-.     ", "    (   ).   ", "   (___(__)  ", "    *  *  *  ", "   *  *  *   "] },
    storm: { hue: 2, art: ["     .-.     ", "    (   ).   ", "   (___(__)  ", "    /_  /_   ", "     /   /   "] }
}
function of(code, night) {
    var n = Number(code)
    if (n === 113) return night ? skies.moon : skies.sun
    if (n === 116) return skies.partly
    if (n === 119 || n === 122) return skies.cloud
    if (n === 143 || n === 248 || n === 260) return skies.fog
    if ([200, 386, 389, 392, 395].indexOf(n) >= 0) return skies.storm
    if ([179, 182, 227, 230, 317, 320, 323, 326, 329, 332, 335, 338, 350, 368, 371, 374, 377].indexOf(n) >= 0) return skies.snow
    return skies.rain
}
