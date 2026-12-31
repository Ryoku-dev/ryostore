import QtQuick
import "../kit"

Row_ {
    id: root
    property string key: ""
    Flip { label: root.label; on: Prefs[root.key]; onToggled: v => Prefs.set(root.key, v) }
}
