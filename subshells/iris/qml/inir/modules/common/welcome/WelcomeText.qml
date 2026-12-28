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

StyledText {
    readonly property var root: WelcomeHost.wizard
    defaultFont: root.welcomeFontMain
    color: root.welcomeOnSurface
    font.letterSpacing: 0
    font.variableAxes: ({})
}
