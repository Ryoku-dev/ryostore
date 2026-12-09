.pragma library

// Translation for yu-panda parts. As in Ryoku, the English source string is the
// key. Each part keeps its own catalog, { "<lang>": { "English": "..." } }, and
// passes Ryoku's current language (I18n.lang from Ryoku.Ui.Singletons), so the
// text follows the language set in Ryoku and changes live. A missing language or
// string shows the English source.
//
//   tr(catalog, I18n.lang, "Style")
//   tr(catalog, I18n.lang, "%1 results", [3])

function table(catalog, lang) {
    const code = String(lang || "");
    if (catalog[code])
        return catalog[code];
    // "pt_PT" falls back to any catalog of the same base language
    const base = code.split(/[_-]/)[0];
    for (const key in catalog)
        if (key.split(/[_-]/)[0] === base)
            return catalog[key];
    return null;
}

function tr(catalog, lang, text, args) {
    const found = table(catalog || {}, lang);
    let out = found && found[text] !== undefined ? found[text] : text;
    for (let i = 0; args && i < args.length; i++)
        out = out.split("%" + (i + 1)).join(String(args[i]));
    return out;
}
