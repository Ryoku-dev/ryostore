import QtQuick
import Quickshell
// An entry of a tray app's menu, or the menu itself.
QtObject {
    property string text: ""
    property string icon: ""
    property bool isSeparator: false
    property bool enabled: true
    property int buttonType: QsMenuButtonType.None
    property int checkState: Qt.Unchecked
    property var entries: []
    readonly property bool hasChildren: entries.length > 0
    signal triggered()
}
