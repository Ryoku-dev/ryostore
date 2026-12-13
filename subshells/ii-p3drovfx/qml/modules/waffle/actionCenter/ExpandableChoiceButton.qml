import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "../../.."
import "../../../services"
import "../../../services/network"
import "../../common"
import "../../common/functions"
import "../../common/widgets"
import "../looks"
import "."

WChoiceButton {
    id: root

    property bool expanded: false
    checked: expanded
    clip: true

    horizontalPadding: 12
    verticalPadding: 6
    animateChoiceHighlight: false

    Behavior on implicitHeight {
        animation: Looks.transition.resize.createObject(this)
    }
    onClicked: expanded = !expanded
}
