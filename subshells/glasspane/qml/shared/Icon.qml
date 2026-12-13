import QtQuick
import Quickshell
import shell.services as R
Item {
    id: root
    property string appId: ""
    property string path: ""
    property string themeName: ""
    property color ink: "#606060"
    property bool tray: false
    implicitWidth: 32
    implicitHeight: 32
    readonly property var entry: R.Dock.entryFor(appId)
    readonly property string preferred: R.Icons.path(themeName || entry?.icon || "",true)
    readonly property string fallback: R.Icons.appIcon(appId)
    readonly property var candidates: [preferred,path,fallback].filter((v,i,a)=>!!v && a.indexOf(v)===i)
    property int attempt: 0
    onCandidatesChanged: attempt=0
    readonly property string resolved: candidates[attempt] || ""
    Image {
        id: art
        anchors.fill: parent
        source: root.resolved
        sourceSize.width: Math.ceil(width*Screen.devicePixelRatio)
        sourceSize.height: Math.ceil(height*Screen.devicePixelRatio)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: !root.tray
        visible: status===Image.Ready
        onStatusChanged: if(status===Image.Error && root.attempt<root.candidates.length-1) root.attempt++
    }
    Image {
        anchors.fill: parent
        visible: !art.visible
        source: Qt.resolvedUrl("icons/application.svg")
        sourceSize.width: Math.ceil(width*Screen.devicePixelRatio)
        sourceSize.height: Math.ceil(height*Screen.devicePixelRatio)
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
}
