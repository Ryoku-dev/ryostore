import QtQuick
import "../../../modules/background"

// Caelestia's background layer pieces (upstream modules/background) as Ryoku
// desktop widgets: the desktop clock and the audio visualiser. Ryogami draws
// the wallpaper and Ryoku's widget host places, sizes and enables each face,
// replacing upstream's background.desktopClock.position and .enabled keys; the
// clock's own look keys (scale, colours, plate, shadow) and the visualiser's
// (rounding, spacing, auto-hide) still come from Caelestia's settings.
Item {
    id: face

    property string faceId: "clock"
    property string kind: "face"
    property string prefix: "caelestiaClock"
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: "default"
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})

    // the visualiser's auto-hide (bars only over a desktop without tiled windows)
    readonly property bool slotHidden: face.faceId === "visualiser" && !!loader.item && !loader.item.shouldBeActive

    implicitWidth: loader.item ? loader.item.implicitWidth * face.scaleCfg : 0
    implicitHeight: loader.item ? loader.item.implicitHeight * face.scaleCfg : 0
    width: implicitWidth
    height: implicitHeight

    Loader {
        id: loader

        scale: face.scaleCfg
        transformOrigin: Item.TopLeft
        sourceComponent: face.faceId === "visualiser" ? visualiser : clock
    }

    Component {
        id: clock

        DesktopClock {}
    }

    Component {
        id: visualiser

        Visualiser {
            screen: face.screen
        }
    }
}
