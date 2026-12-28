.pragma library
// The builders every page is written with. A key is under `ansi.` unless the row says `base`.
function toggle(key, label, note) {
    return { type: "switch", key: key, label: label, note: note || "" }
}
function choice(key, label, options, note) {
    return { type: "choice", key: key, label: label, note: note || "",
             options: options.map(function (option) { return { value: option[0], label: option[1] } }) }
}
// `unit`: "percent", "px", "ms", "times"… (Option.qml writes them out).
function level(key, label, from, to, step, unit, note) {
    return { type: "level", key: key, label: label, note: note || "", from: from, to: to, step: step, unit: unit || "" }
}
function text(key, label, placeholder, note) {
    return { type: "text", key: key, label: label, note: note || "", placeholder: placeholder || "" }
}
// A colour: one of the look's by its name, or one mixed by hand. `own` takes only the second.
function tone(key, label, note, own) {
    return { type: "tone", key: key, label: label, note: note || "", own: own === true, keywords: ["color"] }
}
// A choice of looks, each drawn as what it gives (Drawn.qml's `art`).
function drawn(art, row) {
    row.draw = art
    return row
}
// A row that only means something while `condition` holds (the view's `holds`); one more joins with " & ".
function when(row, condition) {
    row.when = row.when ? row.when + " & " + condition : condition
    return row
}
function screens(key, label, note) {
    return { type: "screens", key: key, label: label, note: note || "" }
}
// A setting of the shell itself, at its full path in the config; `fallback` is how iNiR ships it.
function system(path, label, kind, fallback, more) {
    var row = { type: kind, base: true, key: path, label: label, note: "", fallback: fallback, options: [] }
    for (var name in (more || {}))
        row[name] = more[name]
    row.options = row.options.map(function (option) { return { value: option[0], label: option[1] } })
    return row
}
// One thing to do instead of a value; the view's `act` does it.
function action(act, label, note, button) {
    return { type: "action", act: act, label: label, note: note || "", button: button }
}
// A whole group of the compositor's own settings (CompositorSettingRows), as Niri or Umbriel can do them now.
function compositorGroup(title, group) {
    return { title: title, group: group, rows: [] }
}
