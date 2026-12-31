import QtQuick
import Ryoku.Ui.Singletons

Column {
    id: pane
    required property var style
    property var target: null
    signal closeTray()

    width: parent ? parent.width : 364
    spacing: 12

    opacity: 0
    property real enterOffset: 8
    transform: Translate {
        y: pane.enterOffset
        Behavior on y { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 200; easing.type: Easing.OutExpo } }
    }
    Behavior on opacity { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 180 } }
    Component.onCompleted: { opacity = 1; enterOffset = 0; }

    Column {
        width: parent.width; spacing: 5
        Text { text: "Focused Window"; color: pane.style.primary; font { family: pane.style.fontSans; pixelSize: 11; weight: Font.Bold } }
        Text {
            width: parent.width; elide: Text.ElideRight; maximumLineCount: 2; wrapMode: Text.WordWrap
            text: pane.target?.title || "Active Window"
            color: pane.style.fg
            font { family: pane.style.fontSans; pixelSize: 15; weight: Font.Bold }
        }
        Rectangle {
            visible: Boolean(pane.target?.appId)
            height: 22; width: appTxt.implicitWidth + 14; radius: 11
            color: pane.style.accentWash(0.16)
            Text { id: appTxt; anchors.centerIn: parent; text: String(pane.target?.appId || ""); color: pane.style.primary; font { family: pane.style.fontMono; pixelSize: 10; weight: Font.Bold } }
        }
    }

    Rectangle {
        width: parent.width; height: 42; radius: pane.style.cardRadius
        color: clsHov.containsMouse ? Qt.alpha(pane.style.error, 0.22) : pane.style.cardFill
        border.width: 1; border.color: Qt.alpha(pane.style.error, clsHov.containsMouse ? 0.8 : 0.25)
        scale: clsHov.pressed ? 0.97 : 1.0
        Behavior on scale { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 90 } }
        Row {
            anchors.centerIn: parent; spacing: 8
            StrataIcon { anchors.verticalCenter: parent.verticalCenter; width: 13; height: 13; name: "close"; tint: pane.style.error }
            Text { anchors.verticalCenter: parent.verticalCenter; text: "Close Window"; color: pane.style.error; font { family: pane.style.fontSans; pixelSize: 13; weight: Font.Bold } }
        }
        MouseArea {
            id: clsHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onClicked: { if (pane.target) Wm.closeWindow(pane.target.id); pane.closeTray(); }
        }
    }
}
