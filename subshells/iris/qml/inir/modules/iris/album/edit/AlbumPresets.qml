pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// Saved desktops along the edit shelf: each one a picture of the desktop it brings back (this wallpaper, its widgets where
// they stood, each as it looks), worn with a click, Undo takes it back. The person's own are renamed and removed in place.
ListView {
    id: root

    property string outputName: ""
    property real screenWidth: 1920
    property real screenHeight: 1080
    // url(key): a widget's picture (WidgetPortraits).
    property var pictureOf: null
    readonly property real d: IrisStyle.density
    readonly property real gap: Math.round(12 * root.d)
    readonly property real head: Math.round(34 * root.d)
    readonly property real ratio: Math.max(0.4, Math.min(0.8, root.screenHeight / Math.max(1, root.screenWidth)))
    readonly property real cardWidth: Math.round((root.height - root.head) / root.ratio)
    readonly property string worn: { Config.revision; return DesktopPresets.wornId() }
    property string naming: ""

    orientation: ListView.Horizontal
    // Few enough to fit stand in the middle of the shelf.
    readonly property real spare: Math.max(0, root.width - (root.count + 1) * (root.cardWidth + root.gap) + root.gap)
    leftMargin: Math.round(root.spare / 2)
    spacing: root.gap
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    model: ScriptModel { values: DesktopPresets.presets.concat(DesktopPresets.factory); objectProp: "id" }
    AlbumShore { parent: root; flick: root }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const touch = event.phase !== Qt.NoScrollPhase
            const step = touch ? event.pixelDelta.y || event.pixelDelta.x : event.angleDelta.y / 120 * (root.cardWidth + root.gap)
            const least = root.originX - root.leftMargin
            slide.stop()
            const to = Math.max(least, Math.min(Math.max(least, root.originX + root.contentWidth - root.width), root.contentX - step))
            if (touch) { root.contentX = to; return }
            slide.to = to
            slide.start()
        }
    }
    NumberAnimation { id: slide; target: root; property: "contentX"; duration: IrisStyle.duration(220); easing.type: IrisStyle.feedbackEasing }

    header: Item {
        width: root.cardWidth + root.gap
        height: root.height
        IrisButton {
            id: save
            width: root.cardWidth
            height: root.height - root.head
            colBackground: IrisTone.key
            colBackgroundHover: IrisTone.hover
            buttonRadius: IrisStyle.radiusTile
            buttonRadiusPressed: IrisStyle.radiusTile
            Accessible.name: Translation.tr("Save this desktop")
            onClicked: {
                root.naming = DesktopPresets.save("")
                root.positionViewAtBeginning()
            }
            MaterialSymbol {
                anchors.centerIn: parent
                text: "add"
                iconSize: Math.round(32 * root.d)
                color: IrisTone.ink
            }
        }
        IrisText {
            x: Math.round(2 * root.d)
            y: root.height - root.head
            width: root.cardWidth - x
            height: root.head
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            text: Translation.tr("Save this desktop")
            color: IrisTone.ink
            font.pixelSize: IrisStyle.typeLabel
            font.weight: IrisStyle.weight(Font.DemiBold)
        }
    }

    delegate: IrisPosterCard {
        id: preset
        required property var modelData
        readonly property bool own: !DesktopPresets.isFactory(preset.modelData.id)
        width: root.cardWidth
        height: root.height
        captioned: true
        ink: IrisTone.ink
        mark: IrisTone.ink
        title: preset.modelData.name
        chosen: root.worn === preset.modelData.id
        restGlyph: preset.chosen ? "check" : ""
        naming: root.naming === preset.modelData.id
        Accessible.name: Translation.tr("Wear %1").arg(preset.modelData.name)
        Accessible.onPressAction: DesktopPresets.wear(preset.modelData.id)
        onClicked: DesktopPresets.wear(preset.modelData.id)
        onActiveFocusChanged: if (preset.activeFocus) root.positionViewAtIndex(preset.ListView.view ? root.model.values.indexOf(preset.modelData) : 0, ListView.Contain)
        onNamed: name => { root.naming = ""; DesktopPresets.rename(preset.modelData.id, name) }
        onNamingLeft: root.naming = ""
        tooled: preset.own
        tools: [
            IrisIconButton {
                implicitWidth: Math.round(28 * root.d)
                implicitHeight: implicitWidth
                materialIcon: "edit"
                iconSize: Math.round(16 * root.d)
                Accessible.name: Translation.tr("Rename")
                tooltip: Accessible.name
                onClicked: root.naming = preset.modelData.id
            },
            IrisIconButton {
                implicitWidth: Math.round(28 * root.d)
                implicitHeight: implicitWidth
                materialIcon: "delete"
                iconSize: Math.round(16 * root.d)
                Accessible.name: Translation.tr("Remove %1").arg(preset.modelData.name)
                tooltip: Accessible.name
                onClicked: DesktopPresets.remove(preset.modelData.id)
            }
        ]

        Repeater {
            model: DesktopPresets.placesOn(preset.modelData.id, root.outputName)
            delegate: Item {
                id: place
                required property var modelData
                readonly property real k: preset.artWidth / Math.max(1, root.screenWidth)
                readonly property real share: place.modelData.size === "small" ? 0.75 : place.modelData.size === "large" ? 1.4 : 1
                x: Math.round(place.modelData.x * preset.artWidth)
                y: Math.round(place.modelData.y * preset.artHeight)
                width: shot.painted ? Math.max(4, Math.round(shot.implicitWidth * place.k)) : Math.round(preset.artWidth * 0.12 * place.share)
                height: shot.painted ? Math.max(4, Math.round(shot.implicitHeight * place.k)) : Math.round(preset.artHeight * 0.16 * place.share)
                // Its own picture at the scale of the desktop, on the plate it stands on in the gallery.
                Rectangle {
                    anchors.fill: parent
                    radius: Math.round(4 * root.d) // iris-literal: a widget in miniature, at the preview's scale
                    color: IrisTone.card
                }
                Image {
                    id: shot
                    anchors.fill: parent
                    source: root.pictureOf ? root.pictureOf(place.modelData.key) : ""
                    asynchronous: true
                    retainWhileLoading: true
                    smooth: true
                    mipmap: true
                    fillMode: Image.PreserveAspectFit
                    visible: shot.painted
                    property bool painted: false
                    Component.onCompleted: shot.painted = shot.status === Image.Ready
                    onStatusChanged: {
                        if (shot.status === Image.Ready) shot.painted = true
                        else if (shot.status === Image.Null || shot.status === Image.Error) shot.painted = false
                    }
                }

            }
        }
    }
}
