import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.services.network
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.waffle.looks
import inir.modules.waffle.actionCenter

WChoiceButton {
    id: root

    property bool expanded: false
    checked: expanded
    clip: true

    horizontalPadding: 12
    verticalPadding: 6
    animateChoiceHighlight: false
    // From the control's own reading of its content: `contentItem.implicitHeight` is read once here, and a row whose
    // second line or button appears later stayed as tall as its first.
    implicitHeight: implicitContentHeight + topPadding + bottomPadding

    Behavior on implicitHeight {
        animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
    }
    onClicked: expanded = !expanded
}
