.pragma library

// CHROMA theme browser rows: the 25 themes of StateStore.qml (aethctl/chroma-shell
// ac23177b) in upstream order. Each names its preset (data/presets/<preset>.json),
// which Ryoku applies to the whole desktop; the colours draw the card. The active
// theme is the preset Ryoku applied last (the shells index's lookApplied).
var themes = [
    { preset: "chroma-voltage", name: "VOLTAGE", family: "CHROMA ORIGINAL", light: false,
      surface: "#11141d", surfaceHover: "#252a38", border: "#303442", text: "#f2f2f7", ink: "#090a10",
      colours: ["#ff4f79", "#ff9f43", "#ffe66d", "#45f0a8", "#42c8ff"] },
    { preset: "chroma-toxic", name: "TOXIC", family: "CHROMA ORIGINAL", light: false,
      surface: "#151a15", surfaceHover: "#2b3529", border: "#394238", text: "#f1f6e9", ink: "#090a10",
      colours: ["#b7ff2a", "#ff7b2f", "#f7ff4a", "#35f0a1", "#16d9ff"] },
    { preset: "chroma-ultraviolet", name: "ULTRAVIOLET", family: "CHROMA ORIGINAL", light: false,
      surface: "#171522", surfaceHover: "#302b43", border: "#403951", text: "#f4f0ff", ink: "#090a10",
      colours: ["#ff3ca6", "#ff6b45", "#e8dd56", "#53efc4", "#4d8dff"] },
    { preset: "chroma-solar-flare", name: "SOLAR FLARE", family: "CHROMA ORIGINAL", light: false,
      surface: "#211611", surfaceHover: "#432c20", border: "#573a29", text: "#fff2df", ink: "#0d0908",
      colours: ["#ff365f", "#ff722f", "#ffc83d", "#e7ff4f", "#54d6ff"] },
    { preset: "chroma-aqua-circuit", name: "AQUA CIRCUIT", family: "CHROMA ORIGINAL", light: false,
      surface: "#102126", surfaceHover: "#204149", border: "#2b5660", text: "#eaffff", ink: "#061012",
      colours: ["#ff4f8b", "#ff9b49", "#eaf55e", "#42f5c2", "#24d8ff"] },
    { preset: "chroma-candy-static", name: "CANDY STATIC", family: "CHROMA ORIGINAL", light: false,
      surface: "#1b1722", surfaceHover: "#372c42", border: "#493a56", text: "#fff3ff", ink: "#0b0910",
      colours: ["#ff4e88", "#ff8f66", "#fff06a", "#60f0b8", "#66d7ff"] },
    { preset: "chroma-catppuccin-mocha", name: "CATPPUCCIN MOCHA", family: "COMMUNITY CLASSIC", light: false,
      surface: "#313244", surfaceHover: "#585b70", border: "#45475a", text: "#cdd6f4", ink: "#11111b",
      colours: ["#f38ba8", "#fab387", "#f9e2af", "#a6e3a1", "#74c7ec"] },
    { preset: "chroma-gruvbox-dark", name: "GRUVBOX DARK", family: "COMMUNITY CLASSIC", light: false,
      surface: "#3c3836", surfaceHover: "#665c54", border: "#504945", text: "#ebdbb2", ink: "#1d2021",
      colours: ["#fb4934", "#fe8019", "#fabd2f", "#b8bb26", "#83a598"] },
    { preset: "chroma-tokyo-night", name: "TOKYO NIGHT", family: "COMMUNITY CLASSIC", light: false,
      surface: "#24283b", surfaceHover: "#3b4261", border: "#3b4261", text: "#c0caf5", ink: "#101014",
      colours: ["#f7768e", "#ff9e64", "#e0af68", "#9ece6a", "#7dcfff"] },
    { preset: "chroma-nord", name: "NORD", family: "COMMUNITY CLASSIC", light: false,
      surface: "#3b4252", surfaceHover: "#4c566a", border: "#4c566a", text: "#eceff4", ink: "#242933",
      colours: ["#bf616a", "#d08770", "#ebcb8b", "#a3be8c", "#88c0d0"] },
    { preset: "chroma-rose-pine", name: "ROSÉ PINE", family: "COMMUNITY CLASSIC", light: false,
      surface: "#26233a", surfaceHover: "#524f67", border: "#403d52", text: "#e0def4", ink: "#191724",
      colours: ["#eb6f92", "#f6c177", "#ebbcba", "#9ccfd8", "#31748f"] },
    { preset: "chroma-kanagawa", name: "KANAGAWA", family: "COMMUNITY CLASSIC", light: false,
      surface: "#2a2a37", surfaceHover: "#54546d", border: "#363646", text: "#dcd7ba", ink: "#16161d",
      colours: ["#e46876", "#ffa066", "#e6c384", "#98bb6c", "#7e9cd8"] },
    { preset: "chroma-dracula", name: "DRACULA", family: "COMMUNITY CLASSIC", light: false,
      surface: "#343746", surfaceHover: "#55586a", border: "#44475a", text: "#f8f8f2", ink: "#191a21",
      colours: ["#ff5555", "#ffb86c", "#f1fa8c", "#50fa7b", "#8be9fd"] },
    { preset: "chroma-everforest-dark", name: "EVERFOREST DARK", family: "COMMUNITY CLASSIC", light: false,
      surface: "#343f44", surfaceHover: "#475258", border: "#4f5b58", text: "#d3c6aa", ink: "#232a2e",
      colours: ["#e67e80", "#e69875", "#dbbc7f", "#a7c080", "#83c092"] },
    { preset: "chroma-matrix", name: "MATRIX", family: "CHROMA DARK", light: false,
      surface: "#08120a", surfaceHover: "#15301a", border: "#1f4427", text: "#d8ffe0", ink: "#031006",
      colours: ["#58ff7b", "#9dff72", "#d7ff68", "#5ce8a0", "#47d8bc"] },
    { preset: "chroma-moonlight", name: "MOONLIGHT", family: "CHROMA DARK", light: false,
      surface: "#141a34", surfaceHover: "#29345c", border: "#34436d", text: "#e8ebff", ink: "#090b18",
      colours: ["#ff6f9d", "#f0a36f", "#f4d87a", "#79e6c1", "#62d7ff"] },
    { preset: "chroma-ember", name: "EMBER", family: "CHROMA DARK", light: false,
      surface: "#241914", surfaceHover: "#493125", border: "#5a3d2d", text: "#f8eadc", ink: "#140b07",
      colours: ["#f36c5b", "#ef8b4a", "#f6c66b", "#b5d98d", "#76b8c4"] },
    { preset: "chroma-aurora", name: "AURORA", family: "CHROMA DARK", light: false,
      surface: "#10222a", surfaceHover: "#234650", border: "#2d5963", text: "#eaffff", ink: "#061012",
      colours: ["#ff5c91", "#ff9364", "#f4e66b", "#57f0bd", "#42d8f5"] },
    { preset: "chroma-midnight-signal", name: "MIDNIGHT SIGNAL", family: "CHROMA DARK", light: false,
      surface: "#0f1830", surfaceHover: "#21325a", border: "#2a3f6c", text: "#e6efff", ink: "#070b16",
      colours: ["#ff5472", "#ff8b55", "#f1d56a", "#67e3c1", "#4ac9ff"] },
    { preset: "chroma-sunlight", name: "SUNLIGHT", family: "CHROMA LIGHT", light: true,
      surface: "#fffdf7", surfaceHover: "#ead3ad", border: "#d6bd94", text: "#35291d", ink: "#24180e",
      colours: ["#e85568", "#ee8b32", "#d7a817", "#2ba879", "#278dc1"] },
    { preset: "chroma-paperwave", name: "PAPERWAVE", family: "CHROMA LIGHT", light: true,
      surface: "#faf9f6", surfaceHover: "#d1ccc1", border: "#bbb5aa", text: "#2e3036", ink: "#18191c",
      colours: ["#c95267", "#d27c4d", "#b99a38", "#3a956e", "#3a85a9"] },
    { preset: "chroma-glacier", name: "GLACIER", family: "CHROMA LIGHT", light: true,
      surface: "#f9fdfe", surfaceHover: "#c6dce1", border: "#a9c4cb", text: "#263841", ink: "#101820",
      colours: ["#cf566e", "#d47d4e", "#bd9b35", "#2d9e84", "#238fb7"] },
    { preset: "chroma-sakura-day", name: "SAKURA DAY", family: "CHROMA LIGHT", light: true,
      surface: "#fffaf8", surfaceHover: "#e3c6c8", border: "#cda9ae", text: "#432d36", ink: "#24151d",
      colours: ["#d84f78", "#df765a", "#c79b42", "#3d9877", "#448fab"] },
    { preset: "chroma-mono-dark", name: "MONO DARK", family: "MONOCHROME", light: false,
      surface: "#141414", surfaceHover: "#303030", border: "#3d3d3d", text: "#dddddd", ink: "#050505",
      colours: ["#f2f2f2", "#d8d8d8", "#bebebe", "#a4a4a4", "#8a8a8a"] },
    { preset: "chroma-mono-light", name: "MONO LIGHT", family: "MONOCHROME", light: true,
      surface: "#ffffff", surfaceHover: "#cdcdcd", border: "#b7b7b7", text: "#333333", ink: "#111111",
      colours: ["#111111", "#333333", "#555555", "#777777", "#999999"] }
]

// The theme Ryoku applied last ({item, category, preset} from the shells index), or -1.
function activeIndex(applied) {
    if (!applied || applied.item !== "chroma")
        return -1
    for (var i = 0; i < themes.length; ++i)
        if (themes[i].preset === applied.preset)
            return i
    return -1
}
