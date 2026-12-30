import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

Item {
    id: root
    signal settings()
    signal power()
    height: Look.px(62); implicitHeight: height
    Capsule { anchors.fill: parent; rim: Look.px(4); fill: Look.void_; dotted: true }
    Rectangle {
        id: face
        x: Look.px(8); width: Look.px(46); height: width; radius: width / 2; anchors.verticalCenter: parent.verticalCenter
        color: Agents.accent
        Portrait { anchors.fill: parent; anchors.margins: Look.px(2); source: "file://" + Quickshell.env("HOME") + "/.face"; letter: Ryoku.Session.user.slice(0, 1).toUpperCase() }
    }
    Column {
        anchors { left: face.right; leftMargin: Look.px(12); right: keys.left; rightMargin: Look.px(10); verticalCenter: parent.verticalCenter }
        spacing: -Look.px(2)
        Say { width: parent.width; voice: "act"; size: 19; text: Ryoku.Session.user }
        Say { width: parent.width; voice: "micro"; size: 13; text: I18n.tr("Up %1").arg(Ryoku.Session.uptimeText) + "  /  " + Ryoku.Session.host }
    }
    Row {
        id: keys
        spacing: Look.px(8)
        anchors { right: parent.right; rightMargin: Look.px(9); verticalCenter: parent.verticalCenter }
        Dial { size: 44; icon: "settings"; tip: I18n.tr("Settings"); press.activeFocusOnTab: true; onClicked: root.settings(); FocusRing { on: parent.press.activeFocus } }
        Dial { size: 44; icon: "power_settings_new"; tip: I18n.tr("Power"); press.activeFocusOnTab: true; onClicked: root.power(); Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border.width: Look.px(3); border.color: parent.press.activeFocus ? Look.volt : Look.danger } }
    }
}
