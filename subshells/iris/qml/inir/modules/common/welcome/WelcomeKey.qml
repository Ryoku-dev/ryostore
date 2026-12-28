import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions

Rectangle {
    readonly property var root: WelcomeHost.wizard
    id: keyCap
    property string key: ""

    implicitWidth: keyLabel.implicitWidth + 14
    implicitHeight: 24
    radius: root.welcomeKeyRadius
    color: ColorUtils.applyAlpha(root.welcomeOnSurface, 0.1)

    WelcomeText {
        id: keyLabel
        anchors.centerIn: parent
        text: keyCap.key
        font.family: root.welcomeFontMain
        font.pixelSize: root.welcomeFontMeta
        font.weight: Font.Medium
        color: root.welcomeOnSurface
    }
}
