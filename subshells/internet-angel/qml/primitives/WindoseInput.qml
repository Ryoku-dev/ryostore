/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Rectangle {
    id: field

    property alias text: input.text
    property string placeholderText: ""
    property alias echoMode: input.echoMode
    property alias readOnly: input.readOnly
    property int fontSize: Typography.md

    signal accepted()
    signal textEdited(string value)
    signal escapePressed()

    function forceInputFocus() {
        input.forceActiveFocus();
    }

    function clearText() {
        input.text = "";
    }

    implicitWidth: 220
    implicitHeight: 32
    color: WindosePalette.inputBg
    border.width: 2
    border.color: input.activeFocus ? WindosePalette.ink : WindosePalette.inputBorder

    // Sunken top inner shadow (matching InputFieldBackground.png)
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 2
        height: 2
        color: WindosePalette.inputInnerShadow
    }
    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 2
        width: 2
        color: WindosePalette.inputInnerShadow
    }

    Text {
        visible: input.text.length === 0 && field.placeholderText.length > 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        text: field.placeholderText
        color: WindosePalette.inkMuted
        font.family: Typography.pixel
        font.pixelSize: field.fontSize
        renderType: Text.NativeRendering
        elide: Text.ElideRight
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        verticalAlignment: TextInput.AlignVCenter
        color: WindosePalette.ink
        selectionColor: WindosePalette.menuSelected
        selectedTextColor: WindosePalette.textOnSelected
        font.family: Typography.pixel
        font.pixelSize: field.fontSize
        renderType: Text.NativeRendering
        clip: true
        onAccepted: field.accepted()
        onTextChanged: field.textEdited(text)
        Keys.onEscapePressed: field.escapePressed()
    }
}
