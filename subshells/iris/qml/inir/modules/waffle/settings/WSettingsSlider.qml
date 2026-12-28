pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsRow {
    id: root

    property real value: 0.5
    property real from: 0.0
    property real to: 1.0
    property real stepSize: 0.01
    property string suffix: ""
    property int displayDecimals: 0
    property int sliderWidth: 180
    property string tooltipContent: ""

    property string leadingIcon: ""
    property string trailingIcon: ""

    signal moved()

    control: Component {
        RowLayout {
            spacing: Looks.dp(10)

            FluentIcon {
                visible: root.leadingIcon !== ""
                icon: root.leadingIcon
                implicitSize: Looks.dp(14)
                color: Looks.colors.subfg
            }

            LSlider {
                id: slider
                implicitWidth: Lattice.s(root.sliderWidth)
                name: root.label
                from: root.from
                to: root.to
                value: root.value
                stepSize: root.stepSize
                ToolTip.visible: sliderHover.hovered && root.tooltipContent.length > 0
                ToolTip.text: root.tooltipContent
                HoverHandler { id: sliderHover }
                WheelHandler {
                    onWheel: event => slider.nudge(event.angleDelta.y > 0 ? 1 : -1)
                }
                onMoved: next => {
                    root.value = next
                    root.moved()
                }
            }

            FluentIcon {
                visible: root.trailingIcon !== ""
                icon: root.trailingIcon
                implicitSize: Looks.dp(18)
                color: Looks.colors.subfg
            }

            WText {
                Layout.preferredWidth: Looks.dp(44)
                horizontalAlignment: Text.AlignRight
                text: root.displayDecimals > 0
                    ? `${root.value.toFixed(root.displayDecimals)}${root.suffix}`
                    : `${Math.round(root.value)}${root.suffix}`
                font.pixelSize: Looks.settings.body
                font.family: Looks.font.family.ui
                font.weight: Looks.font.weight.strong
                font.features: { "tnum": 1 }
                color: Looks.colors.subfg
            }
        }
    }
}
