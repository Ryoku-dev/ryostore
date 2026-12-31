import QtQuick
import "../kit"

Row_ {
    id: root
    property string key: ""
    property var options: []            // [[value, words], ...]
    Tabs { size: 12.5; model: root.options.map(o => o[1]); index: Math.max(0, root.options.findIndex(o => o[0] === Prefs[root.key])); onChosen: i => Prefs.set(root.key, root.options[i][0]) }
}
