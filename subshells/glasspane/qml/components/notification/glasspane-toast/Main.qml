pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import shell.services as R
import "../../../shared" as S

Item {
    id: root
    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: false
    readonly property var actions: notification ? (notification.actions || []).filter(a=>a.identifier!=="default") : []
    readonly property string imagePath: notification && showImages && notification.image ? R.Notifs.imageUrl(notification.image,false) : ""
    readonly property string iconPath: notification?.appIcon && !String(notification.appIcon).startsWith("material:") ? R.Notifs.imageUrl(notification.appIcon,true) : ""
    implicitWidth: 350*us
    implicitHeight: card.height*us
    function activate() {
        if(!notification) return
        const action=(notification.actions || []).find(a=>a.identifier==="default")
        if(action) action.invoke()
        else R.Notifs.removePopup(notification)
    }
    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME")+"/.config")+"/ryoku/subshells/glasspane/settings.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: prefs
            property string appearance: "light"
            property string accentChoice: "blue"
        }
    }
    S.Palette { id: scheme; appearance: prefs.appearance; accentChoice: prefs.accentChoice }
    Rectangle {
        id: card
        width: 350
        height: Math.max(94,body.implicitHeight+24)
        scale: root.us
        transformOrigin: Item.TopLeft
        radius: 8; color: scheme.panel; border.color: scheme.border
        TapHandler { acceptedButtons: Qt.LeftButton | Qt.RightButton; onTapped: (point,button)=> { if(button===Qt.RightButton) R.Notifs.dismiss(root.notification); else root.activate() } }
        ColumnLayout {
            id: body
            x: 13; y: 12; width: parent.width-26; spacing: 7
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                S.Icon { Layout.preferredWidth: 18; Layout.preferredHeight: 18; path: root.iconPath }
                Text { Layout.fillWidth: true; text: root.notification?.appName || "Notification"; color: scheme.muted; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
                S.Tile { colors: scheme; glyph: "close"; implicitWidth: 24; implicitHeight: 24; hint: "Dismiss"; onClicked: if(root.notification) R.Notifs.dismiss(root.notification) }
            }
            Text { Layout.fillWidth: true; text: root.notification?.summary || ""; color: scheme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; maximumLineCount: 2; wrapMode: Text.Wrap; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { Layout.fillWidth: true; visible: !!text; text: root.notification?.body || ""; color: scheme.ink; font.pixelSize: 12; maximumLineCount: 4; wrapMode: Text.Wrap; elide: Text.ElideRight; textFormat: Text.PlainText }
            Image { Layout.fillWidth: true; Layout.preferredHeight: 110; visible: !!root.imagePath; source: root.imagePath; fillMode: Image.PreserveAspectFit }
            Flow {
                Layout.fillWidth: true; visible: root.actions.length>0; spacing: 5
                Repeater {
                    model: root.actions
                    delegate: S.Tile {
                        required property var modelData
                        colors: scheme; text: modelData.text || modelData.identifier
                        onClicked: modelData.invoke()
                    }
                }
            }
        }
    }
}
