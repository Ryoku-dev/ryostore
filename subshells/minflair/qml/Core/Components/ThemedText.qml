import QtQuick
import ".."
import "../Services"

Text {
    property int customSize: Constants.sizeSm

    font.family: Constants.fontFamily
    font.pixelSize: Math.round(customSize * SettingsService.fontScale)
    color: Theme.fg
}
