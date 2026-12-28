pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import inir.modules.common
import inir.modules.waffle.looks

WSettingsRow {
    id: root
    
    property int value: 0
    property int from: 0
    property int to: 100
    property int stepSize: 1
    property string suffix: ""
    property string displayText: root.value + root.suffix
    property string specialValueText: ""
    
    control: Component {
        RowLayout {
            spacing: Looks.dp(2)
            
            WBorderlessButton {
                id: decrementBtn
                focusPolicy: Qt.NoFocus
                implicitWidth: Looks.dp(32)
                implicitHeight: Looks.dp(32)
                enabled: root.value > root.from
                radius: Looks.settings.radiusMedium
                
                contentItem: FluentIcon {
                    anchors.centerIn: parent
                    icon: "subtract"
                    implicitSize: Looks.dp(13)
                    color: {
                        if (!decrementBtn.enabled) return Looks.colors.subfg
                        if (decrementBtn.hovered) return Looks.colors.accent
                        return Looks.colors.fg
                    }
                    opacity: decrementBtn.enabled ? 1 : 0.35
                    
                    Behavior on color {
                        animation: ColorAnimation { duration: Looks.transition.enabled ? 70 : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                    }
                }
                
                onClicked: root.value = Math.max(root.from, root.value - root.stepSize)
            }
            
            Rectangle {
                id: valueBox
                implicitWidth: Math.max(Looks.dp(58), valueText.implicitWidth + Looks.dp(20))
                implicitHeight: Looks.dp(32)
                radius: Looks.settings.radiusLarge
                activeFocusOnTab: true
                Accessible.role: Accessible.SpinBox
                Accessible.name: root.label
                Keys.onUpPressed: incrementBtn.clicked()
                Keys.onRightPressed: incrementBtn.clicked()
                Keys.onDownPressed: decrementBtn.clicked()
                Keys.onLeftPressed: decrementBtn.clicked()
                WFocusVisual { shown: valueBox.activeFocus; radius: valueBox.radius }
                color: Looks.colors.inputBg
                border.width: 1
                border.color: Looks.settings.strokeStrong
                
                WText {
                    id: valueText
                    anchors.centerIn: parent
                    text: root.value === root.from && root.specialValueText ? root.specialValueText : root.displayText
                    font.pixelSize: Looks.settings.body
                    font.family: Looks.font.family.ui
                    font.weight: Looks.font.weight.strong
                }
            }
            
            WBorderlessButton {
                id: incrementBtn
                focusPolicy: Qt.NoFocus
                implicitWidth: Looks.dp(32)
                implicitHeight: Looks.dp(32)
                enabled: root.value < root.to
                radius: Looks.settings.radiusMedium
                
                contentItem: FluentIcon {
                    anchors.centerIn: parent
                    icon: "add"
                    implicitSize: Looks.dp(13)
                    color: {
                        if (!incrementBtn.enabled) return Looks.colors.subfg
                        if (incrementBtn.hovered) return Looks.colors.accent
                        return Looks.colors.fg
                    }
                    opacity: incrementBtn.enabled ? 1 : 0.35
                    
                    Behavior on color {
                        animation: ColorAnimation { duration: Looks.transition.enabled ? 70 : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                    }
                }
                
                onClicked: root.value = Math.min(root.to, root.value + root.stepSize)
            }
        }
    }
}
