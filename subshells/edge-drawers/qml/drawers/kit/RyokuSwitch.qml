import QtQuick
import Lithic

// Ryoku's own switch, as a picture: StyleSwitch.qml takes the click.
Toggle {
    id: picture
    property bool hot: false
    focusPolicy: Qt.NoFocus
    previewState: picture.hot ? "hover" : ""
}
