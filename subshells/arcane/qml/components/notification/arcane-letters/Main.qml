pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import shell.services as R
import "../../../shared" as S

Item {
    id: root
    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: false
    readonly property bool urgent: notification && notification.urgency === NotificationUrgency.Critical
    readonly property var actions: notification ? (notification.actions || []).filter(a=>a.identifier!=="default") : []
    readonly property string iconSource: notification ? (showImages && notification.image ? R.Notifs.imageUrl(notification.image,false) : notification.appIcon && !String(notification.appIcon).startsWith("material:") ? R.Notifs.imageUrl(notification.appIcon,true) : "") : ""
    implicitWidth: 366*us
    implicitHeight: plate.height*us
    function activate() {
        if (!notification) return
        const action=(notification.actions || []).find(a=>a.identifier==="default")
        if(action) action.invoke()
        else R.Notifs.removePopup(notification)
    }
    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME")+"/.config")+"/ryoku/subshells/arcane/settings.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter { id: prefs; property bool darkPaper: false }
    }
    S.ArcanePalette { id: scheme; night: prefs.darkPaper }
    S.Paper {
        id: plate
        width: 366
        height: Math.max(106,contents.implicitHeight+32)
        scale: root.us
        transformOrigin: Item.TopLeft
        colors: scheme
        Rectangle { x: 5; y: 8; width: 3; height: parent.height-16; color: root.urgent ? scheme.red : scheme.rule }
        TapHandler {
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onTapped: (point,button) => {
                if (!root.notification) return
                if(button===Qt.RightButton) R.Notifs.dismiss(root.notification)
                else if(button===Qt.MiddleButton) R.Notifs.removePopup(root.notification)
                else root.activate()
            }
        }
        RowLayout {
            id: contents
            x: 17; y: 16
            width: parent.width-34
            spacing: 13
            Rectangle {
                Layout.alignment: Qt.AlignTop
                Layout.preferredWidth: 52
                Layout.preferredHeight: 64
                color: scheme.pale
                border.color: scheme.rule
                Image { id: noticeIcon; anchors.fill: parent; anchors.margins: 9; source: root.iconSource; fillMode: Image.PreserveAspectFit; visible: status===Image.Ready }
                Text { anchors.centerIn: parent; visible: noticeIcon.status!==Image.Ready; text: root.urgent ? "!" : "✷"; font.pixelSize: 29; color: scheme.red; font.family: scheme.serif }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5
                RowLayout {
                    Layout.fillWidth: true
                    Text { Layout.fillWidth: true; text: String(root.notification?.appName || "Notification").toUpperCase(); elide: Text.ElideRight; color: scheme.muted; font.family: scheme.serif; font.pixelSize: 10; font.letterSpacing: 1.2 }
                    S.InkButton { colors: scheme; text: "×"; implicitWidth: 28; implicitHeight: 25; Accessible.name: "Dismiss notification"; onClicked: if(root.notification) R.Notifs.dismiss(root.notification) }
                }
                Text { Layout.fillWidth: true; text: root.notification?.summary || ""; textFormat: Text.PlainText; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; font.family: scheme.serif; font.pixelSize: 17; color: scheme.ink }
                Text { Layout.fillWidth: true; visible: !!text; text: root.notification?.body || ""; textFormat: Text.PlainText; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight; font.family: scheme.serif; font.pixelSize: 13; color: scheme.muted }
                Flow {
                    Layout.fillWidth: true
                    visible: root.actions.length>0
                    spacing: 4
                    Repeater {
                        model: root.actions
                        delegate: S.InkButton {
                            required property var modelData
                            colors: scheme
                            ornamental: true
                            text: modelData.text || modelData.identifier
                            width: Math.min(225,implicitWidth)
                            onClicked: modelData.invoke()
                        }
                    }
                }
            }
        }
    }
}
