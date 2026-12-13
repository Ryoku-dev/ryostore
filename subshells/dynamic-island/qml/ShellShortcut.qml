import QtQuick
import shell.barkit as Bar

Item {
    id: root
    property string name
    property string description
    signal pressed()
    Loader {
        active: Runtime.barUsers > 0
        sourceComponent: Bar.CustomShortcut {
            name: root.name
            description: root.description
            onPressed: root.pressed()
        }
    }
}
