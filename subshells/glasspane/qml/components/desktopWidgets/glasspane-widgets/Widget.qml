pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as R
import "../../../shared" as S

Item {
    id: root
    property string faceId: ""
    property string kind: "canvas"
    property string prefix: ""
    property var screen
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})
    readonly property bool managesOwnEffects: true
    readonly property real factor: Math.max(0.2,scaleCfg)
    readonly property bool compact: sizeCfg==="compact"
    readonly property int faceWidth: compact ? 236 : 336
    readonly property int faceHeight: faceId==="weather" ? (compact ? 142 : 218) : faceId==="media" ? (compact ? 152 : 190) : faceId==="quick" ? (compact ? 226 : 244)+(R.Devices.backlightAvailable ? 38 : 0) : (compact ? 168 : 204)
    implicitWidth: faceWidth*factor
    implicitHeight: faceHeight*factor
    width: implicitWidth
    height: implicitHeight

    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME")+"/.config")+"/ryoku/subshells/glasspane/settings.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: preferences
            property string appearance: "light"
            property string accentChoice: "blue"
            property bool translucent: true
            property bool frosted: true
            property real tintStrength: 0.65
        }
    }
    S.Palette {
        id: scheme
        appearance: preferences.appearance
        accentChoice: preferences.accentChoice
        translucent: preferences.translucent
        frosted: preferences.frosted
        tintStrength: preferences.tintStrength
    }
    Item {
        width: root.faceWidth
        height: root.faceHeight
        scale: root.factor
        transformOrigin: Item.TopLeft
        Card {
            anchors.fill: parent
            colors: scheme
            cornerRadius: root.radiusCfg>=0 ? root.radiusCfg : 12
            Loader {
                anchors.fill: parent
                anchors.margins: 16
                active: root.faceId!==""
                sourceComponent: ({weather:weather,media:media,quick:quick,system:system})[root.faceId] || null
            }
        }
    }
    Component { id: weather; Weather { colors: scheme; compact: root.compact } }
    Component { id: media; Media { colors: scheme; compact: root.compact } }
    Component { id: quick; QuickActions { colors: scheme; compact: root.compact; output: root.screen?.name || "" } }
    Component { id: system; SystemStats { colors: scheme; compact: root.compact } }
}
