.pragma library
// A command's own colours, as the rich text Qt draws. `pal` is the sixteen colours on show.
function cube(n) {
    if (n >= 232) { var v = 8 + (n - 232) * 10; return "rgb(" + v + "," + v + "," + v + ")" }
    var steps = [0, 95, 135, 175, 215, 255], i = n - 16
    return "rgb(" + steps[Math.floor(i / 36)] + "," + steps[Math.floor(i / 6) % 6] + "," + steps[i % 6] + ")"
}
function escape(text) { return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;") }
function html(text, pal, limit) {
    // Everything a terminal obeys that is not a colour is dropped; a carriage return starts its line again.
    text = String(text).replace(/\u001b\][^\u0007\u001b]*(\u0007|\u001b\\)/g, "").replace(/\u001b\[[0-9;?]*[A-Za-ln-z]/g, "").replace(/\u001b[()][A-Z0-9]/g, "")
        .split("\n").slice(0, limit || 200).map(function (line) { return line.split("\r").pop() || line.replace(/\r/g, "") }).join("\n").replace(/\t/g, "        ")
    var out = "", look = {}
    text.split(/(\u001b\[[0-9;]*m)/).forEach(function (part) {
        var sgr = /^\u001b\[([0-9;]*)m$/.exec(part)
        if (!sgr) {
            if (part.length === 0) return
            var css = (look.fg ? "color:" + look.fg + ";" : "") + (look.bg ? "background-color:" + look.bg + ";" : "") + (look.bold ? "font-weight:bold;" : "") + (look.italic ? "font-style:italic;" : "") + (look.under ? "text-decoration:underline;" : "")
            if (look.swap) css = "color:" + (look.bg || pal[0]) + ";background-color:" + (look.fg || pal[15]) + ";"
            out += css.length > 0 ? "<span style=\"" + css + "\">" + escape(part) + "</span>" : escape(part)
            return
        }
        var codes = sgr[1].length ? sgr[1].split(";").map(Number) : [0]
        for (var i = 0; i < codes.length; i++) {
            var c = codes[i]
            if (c === 0) look = {}
            else if (c === 1) look.bold = true
            else if (c === 3) look.italic = true
            else if (c === 4) look.under = true
            else if (c === 7) look.swap = true
            else if (c === 22) look.bold = false
            else if (c === 23) look.italic = false
            else if (c === 24) look.under = false
            else if (c === 27) look.swap = false
            else if (c >= 30 && c <= 37) look.fg = String(pal[c - 30])
            else if (c >= 90 && c <= 97) look.fg = String(pal[c - 82])
            else if (c >= 40 && c <= 47) look.bg = String(pal[c - 40])
            else if (c >= 100 && c <= 107) look.bg = String(pal[c - 92])
            else if (c === 39) look.fg = ""
            else if (c === 49) look.bg = ""
            else if (c === 38 || c === 48) {
                var tone = ""
                if (codes[i + 1] === 5) { var n = codes[i + 2]; tone = n < 16 ? String(pal[n]) : cube(n); i += 2 }
                else if (codes[i + 1] === 2) { tone = "rgb(" + codes[i + 2] + "," + codes[i + 3] + "," + codes[i + 4] + ")"; i += 4 }
                if (c === 38) look.fg = tone; else look.bg = tone
            }
        }
    })
    return "<pre style=\"margin:0\">" + out + "</pre>"
}
