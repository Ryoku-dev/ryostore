import QtQuick
import inir.modules.iris.style
import inir.modules.iris.components

// A face's time: one line along the edge, hours over minutes on a side one.
Item {
    id: clock
    required property IslandFace face
    readonly property bool upright: clock.face.upright
    implicitWidth: clock.upright ? stack.implicitWidth : line.implicitWidth
    implicitHeight: clock.upright ? stack.implicitHeight : line.implicitHeight
    IrisClock {
        id: line
        visible: !clock.upright
        pixelSize: clock.face.figure
        family: clock.face.figureFace
        separatorColor: clock.face.mark
    }
    Loader {
        id: stack
        active: clock.upright
        sourceComponent: IslandStackedClock {
            // Two figures wide, clear of a rim drawn on the body.
            pixelSize: Math.min(clock.face.figure, Math.round(clock.face.h * (clock.face.edge ? 0.38 : 0.44)))
            accent: clock.face.mark
        }
    }
}
