import "../../shared/common"
import "../../shared/common/widgets"
import "../../shared/clock"
import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Layouts

/** 0–100 on the clock's filled field surface; empty means "not set" (null). */
HyperionShape.StyleRect {
    id: root

    property var value: null

    signal committed(var value)

    implicitWidth: 80
    implicitHeight: 40
    radius: ClockStyle.radiusSmall
    color: input.activeFocus ? ClockStyle.colFieldHover : ClockStyle.colField

    Behavior on color {
        animation: ClockStyle.motionFast.colorAnimation.createObject(this)
    }

    RowLayout {
        anchors {
            fill: parent
            leftMargin: ClockStyle.gap - 2
            rightMargin: ClockStyle.gap - 2
        }
        spacing: 2

        StyledTextInput {
            id: input
            Layout.fillWidth: true
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: root.value === null || root.value === undefined ? "" : String(root.value)
            color: ClockStyle.colOnSurface
            font.family: ClockStyle.fontMain
            font.variableAxes: ClockStyle.axesDigitsBold
            font.pixelSize: ClockStyle.textLarge + 1
            validator: IntValidator {
                bottom: 0
                top: 100
            }
            onEditingFinished: {
                const next = input.text.trim().length ? Number(input.text) : null;
                if (next !== root.value)
                    root.committed(next);
            }
        }

        StyledText {
            text: "%"
            font.pixelSize: ClockStyle.textNormal
            color: ClockStyle.colSubtext
        }
    }
}
