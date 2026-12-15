import QtQml

QtObject {
    property int backend
    property string key
    readonly property string id: key
    property string title
    property string artist
    property string album
    property real duration
    readonly property bool isValid: !!id
}
