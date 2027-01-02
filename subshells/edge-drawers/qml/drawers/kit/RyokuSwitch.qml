import QtQuick
import Lithic

// Ryoku's own switch, as a picture of `on`: the row it is in takes the click.
Toggle {
    id: picture
    required property Item row
    property bool hot: false
    checked: picture.row.value
    focusPolicy: Qt.NoFocus
    previewState: picture.hot ? "hover" : ""
}
