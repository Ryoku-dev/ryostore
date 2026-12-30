pragma ComponentBehavior: Bound
import QtQuick
import "../components"
import Ryoku.Ui.Singletons
import "PythonOpts.js" as PythonOpts

// Options for the Python video widget: the file to play, typed like the image
// widget's path, and whether it plays with sound.
Column {
    id: opts

    property string widget: ""
    property var config: null
    width: parent ? parent.width : 0
    spacing: Tokens.s1

    readonly property var store: PythonOpts.read(opts.config, opts.widget)
    readonly property string imagePath: String(opts.store.imagePath || "")
    readonly property bool muted: opts.store.muted !== false

    MenuSection { label: I18n.tr("Video"); gloss: "映像" }
    MenuTextField {
        label: I18n.tr("Video")
        placeholder: I18n.tr("Video path")
        text: opts.imagePath
        onCommitted: (v) => PythonOpts.put(opts.config, opts.widget, "imagePath", v.trim())
    }
    MenuRow {
        visible: opts.imagePath !== ""
        label: I18n.tr("Sound")
        value: opts.muted ? I18n.tr("Off") : I18n.tr("On")
        on: !opts.muted
        closeOnTrigger: false
        onTriggered: PythonOpts.put(opts.config, opts.widget, "muted", !opts.muted)
    }
    MenuRow {
        visible: opts.imagePath !== ""
        label: I18n.tr("Clear")
        onTriggered: PythonOpts.put(opts.config, opts.widget, "imagePath", "")
    }
}
