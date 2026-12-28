import QtQuick
import inir.services
import inir.modules.iris.prism.core

// On and off (B · Carpeta, his 11-18 "tal cual a la imagen"): a short track, the person's accent with its own ink
// when on, a dark track with a grey knob when off. Nothing printed on it.
Item {
    id: root
    property bool checked: false
    signal toggled(bool value)

    readonly property real pad: PrismTheme.dp(3)
    implicitWidth: PrismTheme.dp(44)
    implicitHeight: PrismTheme.dp(26)
    opacity: root.enabled ? 1 : 0.4

    Accessible.role: Accessible.CheckBox
    Accessible.checkable: true
    Accessible.checked: root.checked
    Accessible.name: root.checked ? Translation.tr("On") : Translation.tr("Off")
    Accessible.onToggleAction: if (root.enabled) root.toggled(!root.checked)
    Accessible.onPressAction: if (root.enabled) root.toggled(!root.checked)
    activeFocusOnTab: root.enabled && root.visible
    Keys.onSpacePressed: root.toggled(!root.checked)
    Keys.onReturnPressed: root.toggled(!root.checked)

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: area.containsMouse ? PrismTheme.keyHover(PrismTheme.track) : PrismTheme.track
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(180); easing.type: Easing.OutCubic } }
    }
    // On, the accent comes up out of the track toward the knob.
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        opacity: root.checked ? 1 : 0
        visible: opacity > 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: PrismTheme.accentDeep }
            GradientStop { position: 0.72; color: PrismTheme.accent }
        }
        Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(220); easing.type: Easing.OutCubic } }
    }
    Rectangle {
        id: knob
        x: root.checked ? root.width - root.pad - width : root.pad
        y: root.pad
        width: root.height - 2 * root.pad
        height: width
        radius: width / 2
        color: root.checked ? PrismTheme.knobOn : PrismTheme.knobOff
        scale: area.pressed ? 0.9 : 1
        Behavior on x { NumberAnimation { duration: PrismTheme.ms(220); easing.type: Easing.OutCubic } }
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(180); easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: PrismTheme.ms(90); easing.type: Easing.OutCubic } }
    }
    Rectangle {
        visible: root.activeFocus && root.enabled
        anchors.fill: parent
        anchors.margins: -PrismTheme.dp(3)
        radius: height / 2
        color: "transparent"
        border.width: Math.max(1, PrismTheme.dp(1.5))
        border.color: PrismTheme.ink
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
