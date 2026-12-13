import QtQuick
Item {
    id: root
    property string name: ""
    property bool dark: false
    implicitWidth: 18
    implicitHeight: 18
    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("icons/"+root.name+(root.dark ? "-dark" : "")+".svg")
        sourceSize.width: Math.ceil(width*Screen.devicePixelRatio)
        sourceSize.height: Math.ceil(height*Screen.devicePixelRatio)
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
}
