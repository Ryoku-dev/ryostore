pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// Saved desktops in the edit panel: each one a picture of the desktop it brings back (this wallpaper, its widgets where
// they stood, each as it looks), worn with a click, Undo takes it back. The person's own are renamed and removed in place.
GridView {
    id: root

    property string outputName: ""
    property real screenWidth: 1920
    property real screenHeight: 1080
    // url(key): a widget's picture (WidgetPortraits).
    property var pictureOf: null
    readonly property real d: IrisStyle.density
    readonly property real gap: Math.round(8 * root.d)
    readonly property int columns: Math.max(1, Math.floor(root.width / Math.round(150 * root.d)))
    readonly property real cardWidth: Math.floor((root.width - (root.columns - 1) * root.gap) / root.columns)
    readonly property real ratio: Math.max(0.4, Math.min(0.8, root.screenHeight / Math.max(1, root.screenWidth)))
    readonly property string worn: { Config.revision; return DesktopPresets.wornId() }
    property string naming: ""

    clip: true
    cellWidth: Math.floor(root.width / root.columns)
    cellHeight: Math.round(root.cardWidth * root.ratio) + Math.round(34 * root.d) + root.gap
    bottomMargin: Math.round(12 * root.d)
    boundsBehavior: Flickable.StopAtBounds
    model: ScriptModel { values: DesktopPresets.presets.concat(DesktopPresets.factory); objectProp: "id" }

    header: ColumnLayout {
        width: root.width
        spacing: Math.round(8 * root.d)
        IrisChip {
            Layout.fillWidth: true
            glyph: "add"
            label: Translation.tr("Save this desktop")
            emphasized: true
            onClicked: {
                root.naming = DesktopPresets.save("")
                root.positionViewAtBeginning()
            }
        }
        IrisText {
            Layout.fillWidth: true
            Layout.bottomMargin: Math.round(8 * root.d)
            text: Translation.tr("Save how this desktop looks and wear it again whenever you like.")
            color: IrisStyle.textSecondary
            font.pixelSize: IrisStyle.typeMeta
            wrapMode: Text.WordWrap
        }
    }

    delegate: Item {
        id: cell
        required property var modelData
        required property int index
        readonly property bool own: !DesktopPresets.isFactory(cell.modelData.id)
        width: root.cellWidth
        height: root.cellHeight

        IrisPosterCard {
            id: preset
            x: Math.round((cell.index % root.columns) * (root.cardWidth + root.gap - root.cellWidth))
            width: root.cardWidth
            height: root.cellHeight - root.gap
            title: cell.modelData.name
            chosen: root.worn === cell.modelData.id
            restGlyph: preset.chosen ? "check" : ""
            naming: root.naming === cell.modelData.id
            Accessible.name: Translation.tr("Wear %1").arg(cell.modelData.name)
            Accessible.onPressAction: DesktopPresets.wear(cell.modelData.id)
            onClicked: DesktopPresets.wear(cell.modelData.id)
            onNamed: name => { root.naming = ""; DesktopPresets.rename(cell.modelData.id, name) }
            onNamingLeft: root.naming = ""
            tooled: cell.own
            tools: [
                IrisIconButton {
                    implicitWidth: Math.round(28 * root.d)
                    implicitHeight: implicitWidth
                    materialIcon: "edit"
                    iconSize: Math.round(16 * root.d)
                    Accessible.name: Translation.tr("Rename")
                    tooltip: Accessible.name
                    onClicked: root.naming = cell.modelData.id
                },
                IrisIconButton {
                    implicitWidth: Math.round(28 * root.d)
                    implicitHeight: implicitWidth
                    materialIcon: "delete"
                    iconSize: Math.round(16 * root.d)
                    Accessible.name: Translation.tr("Remove %1").arg(cell.modelData.name)
                    tooltip: Accessible.name
                    onClicked: DesktopPresets.remove(cell.modelData.id)
                }
            ]

            Repeater {
                model: DesktopPresets.placesOn(cell.modelData.id, root.outputName)
                delegate: Item {
                    id: place
                    required property var modelData
                    readonly property string url: root.pictureOf ? root.pictureOf(place.modelData.key) : ""
                    readonly property real k: preset.artWidth / Math.max(1, root.screenWidth)
                    readonly property real share: place.modelData.size === "small" ? 0.75 : place.modelData.size === "large" ? 1.4 : 1
                    x: Math.round(place.modelData.x * preset.artWidth)
                    y: Math.round(place.modelData.y * preset.artHeight)
                    width: shot.painted ? Math.max(4, Math.round(shot.implicitWidth * place.k)) : Math.round(preset.artWidth * 0.12 * place.share)
                    height: shot.painted ? Math.max(4, Math.round(shot.implicitHeight * place.k)) : Math.round(preset.artHeight * 0.16 * place.share)
                    // Its own picture at the scale of the desktop; a plate while it has none.
                    Image {
                        id: shot
                        anchors.fill: parent
                        source: place.url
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
                    Rectangle {
                        anchors.fill: parent
                        visible: !shot.painted
                        radius: Math.round(3 * root.d) // iris-literal: a widget in miniature, at the preview's scale
                        color: IrisStyle.fill
                        border.width: 1
                        border.color: IrisStyle.hairline
                    }
                }
            }
        }
    }
}
