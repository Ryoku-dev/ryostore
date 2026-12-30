import QtQuick
import "../kit"

// One yes or no preference.
Option {
    id: root
    property string key: ""
    width: parent?.width ?? 0
    Flip { label: root.label; on: Prefs[root.key]; onToggled: v => Prefs.set(root.key, v) }
}
