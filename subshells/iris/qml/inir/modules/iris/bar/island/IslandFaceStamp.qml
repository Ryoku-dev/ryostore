import QtQuick
import inir.services
import inir.modules.iris.style
import inir.modules.iris.components

// The day as a date stamp: its name over its number; one line where the body is slim.
Grid {
    id: stamp
    required property IslandFace face
    property bool inline: !stamp.face.stacks && !stamp.face.upright
    columns: stamp.inline ? 2 : 1
    columnSpacing: Math.round(4 * stamp.face.d)
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter
    IrisText {
        text: stamp.face.weekday
        font.pixelSize: IrisStyle.typeCaption
        font.weight: IrisStyle.weight(Font.DemiBold)
        color: IrisStyle.textSecondary
    }
    IrisText {
        text: Translation.locale.toString(stamp.face.now, "d")
        font.pixelSize: IrisStyle.typeLabel
        font.family: stamp.face.figureFace
        font.weight: IrisStyle.weight(Font.Bold)
        font.features: ({ "tnum": 1 })
        color: IrisStyle.text
    }
}
