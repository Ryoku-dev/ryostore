.pragma library
// Signs worth having at hand, by what they are for. The emoji come from the shell's own list.
var sets = [
    { id: "lines", title: "Lines", signs: "─│┌┐└┘├┤┬┴┼╭╮╰╯━┃┏┓┗┛┣┫┳┻╋═║╔╗╚╝╠╣╦╩╬┄┆┈┊╌╎╱╲╳╴╵╶╷" },
    { id: "blocks", title: "Blocks", signs: "█▉▊▋▌▍▎▏▁▂▃▄▅▆▇▀▐░▒▓▖▗▘▙▚▛▜▝▞▟■□▪▫▬▲△▶▷▼▽◀◁◆◇○◌●◐◑◒◓◢◣◤◥" },
    { id: "arrows", title: "Arrows", signs: "←↑→↓↔↕↖↗↘↙⇐⇑⇒⇓⇔⇕↩↪↰↱↲↳↵↶↷↺↻⟵⟶⟷➜➤" },
    { id: "text", title: "Punctuation", signs: "–—…·•‣†‡§¶©®™°ªº№«»‹›“”‘’„‚¡¿‽⁂☐☑☒✓✗★☆♥♦♣♠♪♫" },
    { id: "maths", title: "Maths", signs: "±×÷≠≈≡≤≥≪≫∞√∛∑∏∫∂∆∇∈∉∋∅∩∪⊂⊃⊆⊇∧∨¬∀∃∴∵∝∠⊥∥‰½⅓⅔¼¾⅛⁰¹²³⁴⁵⁶⁷⁸⁹₀₁₂₃₄₅₆₇₈₉" },
    { id: "money", title: "Money", signs: "$€£¥¢₿₩₹₽₺₴₦₫₱₲₡₪₵₸" },
    { id: "greek", title: "Greek", signs: "αβγδεζηθικλμνξοπρστυφχψωΓΔΘΛΞΠΣΦΨΩ" },
    { id: "letters", title: "Letters", signs: "áéíóúüñàèìòùâêîôûäëïöçãõåæœøßðþłšžčćđğışÁÉÍÓÚÜÑÇÆŒØÐÞŁŠŽ" }
]
// The engine's strings are in halves: a sign past the first plane is two of them.
function code(sign) {
    var found = []
    for (var i = 0; i < sign.length; i++) {
        var at = sign.charCodeAt(i)
        if (at >= 0xd800 && at < 0xdc00 && i + 1 < sign.length) at = (at - 0xd800) * 0x400 + sign.charCodeAt(++i) - 0xdc00 + 0x10000
        found.push("U+" + at.toString(16).toUpperCase().padStart(4, "0"))
    }
    return found.join(" ")
}
