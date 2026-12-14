import QtQml

QtObject {
    property int id
    property string name
    property int x
    property int y
    property int width
    property int height
    property real scale: 1
    property bool focused
    property HyprlandWorkspace activeWorkspace: null
    property var lastIpcObject: ({})
}
