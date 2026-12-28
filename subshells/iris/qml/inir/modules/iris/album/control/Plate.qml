import QtQuick
import inir.modules.iris.style

// What parts a group of controls from the one above (`controlPlate`): a line of the page over the notices, nothing under
// the controls or the song. Album lays no card in the panel.
Item {
    property Item host: null
    Rectangle {
        visible: parent.host?.plateKind === "block"
        width: parent.width
        height: 1
        color: IrisTone.line
    }
}
