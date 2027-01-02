import QtQuick
import QtQuick.Effects
import Lithic
import "../../../drawers/kit"
import shell.barkit as Style
import stage.modules.common.widgets as Stage

// What the tile shows when it is on the desktop: a picture cut to a card or to one of
// Ryoku's own shapes, or the drawers' icon on it. A file of its own, so that a hidden tile
// loads none of it.
Item {
    id: face

    property string image: ""            // a path
    property string shape: "Card"        // or a name MaterialShape knows
    property bool original: false        // in the drawers' own style, not Ryoku's
    property real corner: -1             // Ryoku's corner radius for the widget, -1 is its usual one
    readonly property bool broken: face.image !== "" && picture.status === Image.Error
    readonly property bool pictured: picture.status === Image.Ready

    component Form: Item {
        id: form
        property color color
        width: face.width
        height: face.height
        Loader {
            anchors.fill: parent
            sourceComponent: face.shape !== "Card" ? shaped : face.original ? plate : card
        }
        Component { id: shaped; Stage.MaterialShape { shapeString: face.shape; color: form.color } }
        // as the plates of the drawers: two corners cut, in any design
        Component { id: plate; CutRect { design: "lithic"; cut: form.width * 0.16; cutTopLeft: 0; cutBottomRight: 0; fill: form.color; strokeWidth: 0 } }
        Component { id: card; CutRect { cut: face.corner >= 0 ? face.corner : Lithic.cut.mid; fill: form.color; strokeWidth: 0 } }
    }
    Form { color: Theme.cardTop; visible: !face.pictured }
    Style.MaterialIcon {
        anchors.centerIn: parent
        visible: !face.pictured
        text: face.broken ? "broken_image" : "side_navigation"
        font.pixelSize: face.width * 0.42
        color: Theme.accent
    }
    Image {
        id: picture
        anchors.fill: parent
        source: face.image === "" ? "" : "file://" + face.image.split("/").map(encodeURIComponent).join("/")
        fillMode: Image.PreserveAspectCrop
        // no larger than it is shown, whatever the file is
        sourceSize: Qt.size(Math.ceil(face.width * Screen.devicePixelRatio), Math.ceil(face.height * Screen.devicePixelRatio))
        asynchronous: true
        visible: false
    }
    Item {
        id: cut
        anchors.fill: parent
        layer.enabled: true
        visible: false
        Form { color: "white" }
    }
    MultiEffect {
        anchors.fill: parent
        visible: face.pictured
        source: picture
        maskEnabled: true
        maskSource: cut
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
}
