import QtQuick
import inir.modules.waffle.looks
FaceText {
    property real size: Looks.dp(36)
    property bool capitals: false
    figures: true
    font.pixelSize: size
    font.weight: Font.DemiBold
    font.capitalization: capitals ? Font.AllUppercase : Font.MixedCase
    font.letterSpacing: -size * 0.024
}
