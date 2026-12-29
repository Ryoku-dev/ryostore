import QtQuick
import inir.modules.iris.style
import inir.modules.iris.components

IrisPosterCard {
    id: card

    property string glyph: "widgets"
    property color tint: IrisStyle.identityOf("gray")
    property string picture: ""

    calm: 0.42
    // The glyph already answers the hand. Only a real picture needs the wallpaper field.
    stirBackdrop: shot.painted
    restGlyph: card.chosen ? "check" : "add"
    Accessible.name: card.title

    IrisImage {
        id: shot
        readonly property real ratio: shot.implicitHeight > 0 ? shot.implicitWidth / shot.implicitHeight : 1
        width: Math.round(Math.min(card.artWidth - 2.4 * card.pad, (card.artHeight - 1.2 * card.pad) * shot.ratio))
        height: Math.round(width / shot.ratio)
        x: Math.round((card.artWidth - width) / 2)
        y: Math.round((card.artHeight - 1.2 * card.pad - height) / 2)
        decodeWidth: card.artWidth
        decodeHeight: card.artWidth
        source: card.picture
        fillMode: Image.PreserveAspectFit
        visible: shot.painted
    }
    Loader {
        anchors.fill: parent
        active: !shot.painted
        sourceComponent: IrisLight {
            glyph: card.glyph
            paper: false
            responsive: false
            centre: Qt.point(0.5, 0.46)
            reach: 0.92
            awake: card.hot || card.chosen
        }
    }
}
