import QtQuick
import shell.modules.stage.frame

// Ryoku's Stage Editor shrinks the desktop into a card, and the dock goes in
// it. Main.qml loads this inside Ryoku only.
StageFramedLayer {
    id: root
    screenName: ""
    edge: "bottom"
    restThickness: 0
    screenWidth: 0
    screenHeight: 0
}
