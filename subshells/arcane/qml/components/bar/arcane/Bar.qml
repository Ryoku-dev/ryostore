pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import shell.services as R
import Ryoku.Ui.Singletons
import "Cards.js" as C

Item {
    id: root
    required property var colors
    required property string output
    property bool motion: true
    property bool showMedia: true
    property bool showWeather: true
    property bool opened: false
    property bool preview: false
    property string barStyle: "framed"
    property string barLayout: "spread"
    property string fitAlignment: "center"
    property var moduleOrder: C.moduleIds
    property var hiddenModules: []
    property var modulePositions: ({})
    signal draw(string card)
    signal settingsRequested()
    signal wallpapersRequested()
    readonly property var spaces: C.workspaces(Wm.workspaces || [], output)
    readonly property var audio: R.Audio.sink ? R.Audio.sink.audio : null
    readonly property var modules: {
        const items = C.normalizeOrder(moduleOrder).filter(id => !hiddenModules.includes(id)
            && (id !== "media" || (showMedia && R.Media.present))
            && (id !== "weather" || (showWeather && R.Weather.available))
            && (id !== "battery" || R.Battery.present))
        return items.includes("arcane") || items.includes("settings") ? items : items.concat("settings")
    }
    readonly property var groups: C.groupModules(modules,modulePositions)
    readonly property bool fitted: barLayout === "fit"
    readonly property bool pills: barStyle === "pills"
    readonly property real fitX: fit.x
    readonly property real fitWidth: fit.width
    readonly property real centreX: middle.x+middle.width/2
    readonly property var placedGroups: groups
    SystemClock { id: clock; precision: SystemClock.Minutes }
    implicitHeight: 48

    Paper {
        visible: !root.pills
        x: root.fitted ? fit.x-10 : 0
        width: root.fitted ? fit.width+20 : root.width
        height: root.height
        colors: root.colors
    }
    component ModuleButton: InkButton {
        required property string moduleId
        colors: root.colors
        animate: root.motion
        pill: root.pills
        height: 34
        implicitWidth: Math.min(moduleId === "media" ? 190 : 250, Math.max(34,contentItem.implicitWidth+22))
        marked: moduleId === "arcane" ? root.opened : moduleId === "notifications" && R.Notifs.hasUnread
        Accessible.name: C.moduleNames[moduleId] || moduleId
        text: {
            switch(moduleId) {
            case "arcane": return "✷  ARCANE"
            case "media": return "☾  "+R.Media.line
            case "clock": return "☉  "+Qt.formatTime(clock.date,"hh:mm")+"  ·  "+Qt.formatDate(clock.date,"ddd dd MMM")
            case "weather": return R.Weather.temp
            case "network": return "☆  "+(R.Network.connection.online ? "Linked" : "Offline")
            case "audio": return "♫  "+(root.audio ? (root.audio.muted ? "Mute" : Math.round(root.audio.volume*100)+"%") : "—")
            case "notifications": return R.Notifs.hasUnread ? "✉  New" : "✉"
            case "battery": return R.Battery.pct+"%"
            case "wallpapers": return "▧"
            case "settings": return "⚙"
            }
            return ""
        }
        onClicked: {
            switch(moduleId) {
            case "arcane": root.draw(""); break
            case "media": root.draw("moon"); break
            case "clock": case "weather": root.draw("sun"); break
            case "network": root.draw("star"); break
            case "audio": root.draw("temperance"); break
            case "notifications": root.draw("priestess"); break
            case "battery": root.draw("wheel"); break
            case "wallpapers": root.wallpapersRequested(); break
            case "settings": root.settingsRequested(); break
            }
        }
    }
    component Strip: Flickable {
        id: strip
        property var ids: []
        property string alignment: "left"
        implicitWidth: row.implicitWidth
        height: 38
        contentWidth: Math.max(width,row.implicitWidth)
        contentHeight: height
        clip: true
        interactive: row.implicitWidth > width
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.HorizontalFlick
        Row {
            id: row
            x: strip.alignment === "right" ? Math.max(0,strip.width-width) : strip.alignment === "center" ? Math.max(0,(strip.width-width)/2) : 0
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.pills ? 8 : 6
            Repeater {
                model: strip.ids
                delegate: Loader {
                    required property string modelData
                    sourceComponent: modelData === "workspaces" ? workspaceComponent : buttonComponent
                    Component {
                        id: buttonComponent
                        ModuleButton { moduleId: modelData }
                    }
                    Component {
                        id: workspaceComponent
                        Flickable {
                            width: Math.min(260,workspaceRow.implicitWidth)
                            height: 34
                            contentWidth: workspaceRow.implicitWidth
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds
                            Row {
                                id: workspaceRow
                                spacing: 4
                                anchors.verticalCenter: parent.verticalCenter
                                Repeater {
                                    model: root.spaces
                                    delegate: InkButton {
                                        required property var modelData
                                        required property int index
                                        colors: root.colors
                                        pill: root.pills
                                        animate: root.motion
                                        height: 34
                                        implicitWidth: Math.max(30,contentItem.implicitWidth+14)
                                        text: C.label(modelData,index)
                                        marked: modelData.active === true
                                        onClicked: if (!root.preview) Wm.focusWorkspace(C.key(modelData))
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    Strip {
        id: fit
        visible: root.fitted
        ids: visible ? root.modules : []
        width: Math.max(0,Math.min(implicitWidth,root.width-32))
        x: root.fitAlignment === "left" ? 16 : root.fitAlignment === "right" ? root.width-width-16 : (root.width-width)/2
        anchors.verticalCenter: parent.verticalCenter
    }
    Strip {
        id: middle
        visible: !root.fitted
        ids: visible ? root.groups.middle : []
        width: Math.max(0,Math.min(implicitWidth,root.width-32-2*Math.max(root.groups.left.length ? Math.min(120,root.width*0.15) : 0,root.groups.right.length ? Math.min(120,root.width*0.15) : 0)))
        anchors.centerIn: parent
        alignment: "center"
    }
    Strip {
        visible: !root.fitted
        ids: visible ? root.groups.left : []
        x: 16
        width: Math.max(0,middle.x-28)
        anchors.verticalCenter: parent.verticalCenter
    }
    Strip {
        visible: !root.fitted
        ids: visible ? root.groups.right : []
        x: middle.x+middle.width+12
        width: Math.max(0,root.width-x-16)
        alignment: "right"
        anchors.verticalCenter: parent.verticalCenter
    }
}
