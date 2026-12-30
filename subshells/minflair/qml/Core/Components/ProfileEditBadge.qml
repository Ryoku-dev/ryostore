import QtQuick
import ".."
import "."

SvgIcon {
    icon: "picture"
    isCircle: true
    bgColor: Qt.alpha(Theme.opaqueBg, Constants.secondaryIconOpacity)

    Behavior on opacity {
        NumberAnimation {
            duration: Constants.animFast
        }

    }

}
