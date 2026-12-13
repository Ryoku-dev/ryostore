pragma ComponentBehavior: Bound
import QtQuick
import "../components"
import Ryoku.Ui.Singletons
import "PythonOpts.js" as PythonOpts

// Options for the Python text widget: the words it shows and, optionally, an
// installed font family to draw them in (empty follows the style's font).
Column {
    id: opts

    property string widget: ""
    property var config: null
    width: parent ? parent.width : 0
    spacing: Tokens.s1

    readonly property var store: PythonOpts.read(opts.config, opts.widget)

    MenuSection { label: I18n.tr("Text"); gloss: "文字" }
    MenuTextField {
        label: I18n.tr("Text")
        placeholder: I18n.tr("Enter text")
        text: String(opts.store.textContent || "")
        onCommitted: (v) => PythonOpts.put(opts.config, opts.widget, "textContent", v)
    }
    MenuTextField {
        label: I18n.tr("Font")
        placeholder: I18n.tr("Style font")
        text: String(opts.store.fontFamily || "")
        onCommitted: (v) => PythonOpts.put(opts.config, opts.widget, "fontFamily", v.trim())
    }
}
