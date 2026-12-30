import QtQuick
import "../kit"

// One preference with a few named values: options is [[value, words], ...].
Option {
    id: root
    property string key: ""
    property var options: []
    width: parent?.width ?? 0
    Tabs {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(Look.px(112) * root.options.length, root.width * 0.52)
        size: 14
        model: root.options.map(o => o[1])
        index: Math.max(0, root.options.findIndex(o => o[0] === Prefs[root.key]))
        onChosen: i => Prefs.set(root.key, root.options[i][0])
    }
}
