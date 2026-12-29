import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

// Whoever sits here: their picture (a press gives it a new one), their name, and what keeps notifications quiet while
// something does; the bell silences them. No ground of its own: the column opens on the person, not on a box.
Item {
    id: root
    // The column says the date in another card: this line keeps to the name.
    property bool dated: false
    readonly property string quiet: Notifications.manualDndActive ? Translation.tr("Do Not Disturb")
        : Notifications.quietHoursActive ? Translation.tr("Quiet hours")
        : Notifications.gameModeSuppressionActive ? Translation.tr("Game mode") : ""
    signal pictureAsked()
    implicitHeight: PrismTheme.dp(48)

    PrismAvatar {
        id: face
        x: PrismTheme.dp(4)
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: PrismTheme.dp(40)
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: PrismTheme.spotScrim
            opacity: faceArea.containsMouse || faceArea.activeFocus ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
            PrismGlyph {
                anchors.centerIn: parent
                text: "photo_camera"
                iconSize: PrismTheme.dp(17)
                color: PrismTheme.paper
            }
        }
        MouseArea {
            id: faceArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("Profile picture")
            Accessible.onPressAction: root.pictureAsked()
            Keys.onReturnPressed: root.pictureAsked()
            Keys.onSpacePressed: root.pictureAsked()
            onClicked: root.pictureAsked()
        }
    }
    Column {
        anchors.left: face.right
        anchors.leftMargin: PrismTheme.dp(12)
        anchors.right: bell.left
        anchors.rightMargin: PrismTheme.dp(8)
        anchors.verticalCenter: parent.verticalCenter
        spacing: PrismTheme.dp(1)
        PrismText {
            width: parent.width
            text: face.name
            font.pixelSize: PrismTheme.row
            font.weight: Font.DemiBold
            font.letterSpacing: -PrismTheme.row * 0.01
        }
        PrismText {
            width: parent.width
            visible: text.length > 0
            text: root.quiet.length > 0 ? root.quiet : root.dated ? "" : Translation.locale.toString(DateTime.clock.date, "dddd d MMMM")
            color: PrismTheme.ink2
            font.pixelSize: PrismTheme.small
        }
    }
    PrismRound {
        id: bell
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: PrismTheme.dp(32)
        ghost: !Notifications.silent
        lit: Notifications.silent
        glyph: Notifications.silent ? "notifications_off" : "notifications"
        glyphSize: PrismTheme.dp(17)
        Accessible.name: Translation.tr("Do Not Disturb")
        Accessible.checkable: true
        Accessible.checked: Notifications.silent
        Accessible.description: Notifications.silent ? Translation.tr("On") : Translation.tr("Off")
        onClicked: Notifications.toggleSilent()
    }
}
