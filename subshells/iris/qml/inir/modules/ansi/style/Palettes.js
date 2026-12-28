.pragma library
// Palettes of one hue, by the light they give.
var lights = { amber: "#FFB454", green: "#7CF29A", ice: "#9FD8FF", night: "#FF6A55" }
// Palettes with colours of their own, by night and by day: the ground, the ink, then red, green, yellow, blue, magenta
// and cyan.
var written = {
    vga: { night: ["#0000A0", "#DDE1EE", "#FF7A7A", "#55FF55", "#FFFF55", "#9DBBFF", "#FF86FF", "#55FFFF"],
        day: ["#C6C6C6", "#101010", "#980000", "#005200", "#5E4200", "#0000A8", "#820082", "#005656"] },
    cga: { night: ["#000000", "#FFFFFF", "#FF55FF", "#55FFFF", "#FFFFFF", "#55FFFF", "#FF55FF", "#55FFFF"],
        day: ["#FFFFFF", "#000000", "#A800A8", "#007474", "#000000", "#007474", "#A800A8", "#007474"] },
    paper: { night: ["#1F1A15", "#EADFC9", "#E58A6F", "#A9BC78", "#DDB466", "#8FB2CF", "#CB9BBD", "#86C1B6"],
        day: ["#F3EBDA", "#2A241D", "#9C3524", "#45602A", "#775410", "#2B5580", "#74386A", "#256360"] }
}
var names = ["terminal", "mono", "amber", "green", "ice", "night", "vga", "cga", "paper", "own"]
