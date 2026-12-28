import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// The gallery's one picture: the widget the hand is on, as it will look, with its name and the sizes it comes in under
// it. One picture gives way to the next in place. It can be pulled onto the desktop from here as from its row.
AlbumPull {
    id: root

    property var entry: null
    property var pictureOf: key => ""

    modelData: root.entry
    pictureUrl: root.pictureOf(root.key)
    picture: plate
    width: Math.round(plate.height * 1.5)
    enabled: root.entry !== null
    Accessible.role: Accessible.Button
    Accessible.name: root.on ? Translation.tr("%1, on the desktop").arg(root.entry?.name ?? "") : Translation.tr("Add %1").arg(root.entry?.name ?? "")
    Accessible.onPressAction: root.taken(false)

    readonly property real caption: Math.round(46 * root.d)
    property bool second: false
    onPictureUrlChanged: root.turn()
    Component.onCompleted: root.turn()
    function turn(): void {
        const next = root.second ? first : other
        next.source = root.pictureUrl
        root.second = !root.second
    }

    Rectangle {
        id: plate
        width: parent.width
        height: root.height - root.caption
        radius: IrisStyle.radiusTile
        color: root.containsMouse ? IrisTone.key : IrisTone.card
        opacity: root.lifted ? 0.4 : 1
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }

        component Shot: IrisImage {
            property bool up: false
            anchors.fill: parent
            anchors.margins: Math.round(8 * root.d)
            decodeWidth: Math.round(plate.width * 1.5)
            decodeHeight: Math.round(plate.width * 1.5)
            fillMode: Image.PreserveAspectFit
            opacity: up ? 1 : 0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(180); easing.type: IrisStyle.feedbackEasing } }
        }
        Shot { id: first; up: !root.second && root.pictured }
        Shot { id: other; up: root.second && root.pictured }
        MaterialSymbol {
            anchors.centerIn: parent
            visible: !root.pictured
            text: root.entry?.glyph || "widgets"
            fill: 1
            iconSize: Math.round(plate.height * 0.34)
            color: IrisTone.ink3
        }
    }
    Column {
        y: plate.height + Math.round(8 * root.d)
        width: parent.width
        IrisText {
            width: parent.width
            text: root.entry?.name ?? ""
            elide: Text.ElideRight
            color: IrisTone.ink
            font.pixelSize: IrisStyle.typeHeadline
            font.weight: IrisStyle.weight(Font.Bold)
        }
        IrisText {
            width: parent.width
            text: root.entry?.sizes ?? ""
            elide: Text.ElideRight
            color: IrisTone.ink2
            font.pixelSize: IrisStyle.typeMeta
        }
    }
}
