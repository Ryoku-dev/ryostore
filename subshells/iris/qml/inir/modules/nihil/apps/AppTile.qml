pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.nihil.style
import inir.modules.nihil.state

// One place in the grid: an app, or a folder showing what it holds. The place lights from below under the pointer or the keys.
// A press and a drag carries the tile; `dropped` says where it landed.
MouseArea {
    id: root

    required property var item
    property real iconSize: NihilStyle.s(64)
    property bool selected: false

    readonly property var options: Config.options?.nihil?.apps ?? ({})
    readonly property var folderOptions: Config.options?.nihil?.folders ?? ({})
    readonly property bool isFolder: root.item.kind === "folder"
    readonly property string names: root.options.names ?? "ellipsized"
    readonly property bool highlighted: root.selected || (root.containsMouse && NihilState.pointerArmed)
    readonly property bool showName: root.names !== "hidden" || root.highlighted
    readonly property bool wholeName: root.names === "expanded" || (root.names === "ellipsized" && root.highlighted)
    // The lines the grid keeps for the name (NihilStyle.appCellHeight); a whole name that needs more grows the plate.
    readonly property int keptLines: root.names === "hidden" ? 0 : root.names === "expanded" ? 3 : 2

    // 2x2 always; 3x3 once a folder holds at least five (3) or nine (4) apps.
    readonly property int previewSide: {
        const grid = root.folderOptions.previewGrid ?? 2
        const held = root.item.apps?.length ?? 0
        return (grid === 3 && held >= 5) || (grid === 4 && held >= 9) ? 3 : 2
    }

    signal activated()
    signal openFolder()
    signal menuAsked(real x, real y)
    signal dragStarted()
    signal dropped(real sceneX, real sceneY)
    signal previewUsed(var app)
    // The pointer moved onto the tile: it takes the keys' choice.
    signal pointed()

    enabled: root.item.kind !== "gap"
    opacity: root.item.kind === "gap" ? 0 : 1
    z: root.drag.active ? 10 : plate.grown ? 5 : 0
    hoverEnabled: true
    cursorShape: NihilState.pointerArmed ? Qt.PointingHandCursor : Qt.BlankCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    preventStealing: root.drag.active
    drag.target: root.isFolder ? null : carried
    drag.threshold: NihilStyle.s(12)

    onPositionChanged: mouse => { if (NihilState.pointerMoved(root, mouse.x, mouse.y)) root.pointed() }
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton)
            root.menuAsked(mouse.x, mouse.y)
        else if (root.isFolder)
            root.openFolder()
        else
            root.activated()
    }
    onReleased: {
        if (!drag.active)
            return
        const at = carried.mapToItem(null, carried.width / 2, carried.height / 2)
        carried.x = 0
        carried.y = 0
        root.dropped(at.x, at.y)
    }
    drag.onActiveChanged: if (drag.active) root.dragStarted()

    Item {
        id: carried
        width: root.width
        height: root.height
        z: root.drag.active ? 10 : 0
        scale: root.drag.active ? 1.08 : 1
        Behavior on scale { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }

        // Lit, the plate holds the whole name. Where it reaches past its place it covers the next row, so it is solid there.
        Rectangle {
            id: plate
            readonly property bool grown: root.highlighted && height > parent.height + 0.5
            width: parent.width
            height: Math.max(parent.height, content.y + content.height + NihilStyle.s(6))
            radius: NihilStyle.r(22)
            color: plate.grown ? Qt.tint(NihilStyle.menuBackground, NihilStyle.fillHover) : NihilStyle.fillHover
            opacity: root.highlighted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
        }

        Column {
            id: content
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: NihilStyle.s(8)
            width: parent.width - NihilStyle.s(8)
            spacing: NihilStyle.s(6)

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: root.iconSize
                height: root.iconSize

                NAppIcon {
                    anchors.centerIn: parent
                    visible: !root.isFolder
                    appId: root.isFolder ? "" : (root.item.icon || root.item.id)
                    size: root.iconSize
                }

                Rectangle {
                    anchors.fill: parent
                    visible: root.isFolder
                    radius: NihilStyle.radiusCard
                    color: NihilStyle.fill
                    border.width: 1
                    border.color: NihilStyle.border

                    Grid {
                        anchors.centerIn: parent
                        columns: root.previewSide
                        spacing: NihilStyle.s(3)

                        Repeater {
                            model: root.isFolder ? root.item.apps.slice(0, root.previewSide * root.previewSide) : []
                            delegate: NAppIcon {
                                id: preview
                                required property var modelData
                                appId: preview.modelData.icon || preview.modelData.id
                                size: (root.iconSize - NihilStyle.s(14)) / root.previewSide

                                // With active previews each icon opens its own app.
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: root.folderOptions.activePreview ?? false
                                    cursorShape: NihilState.pointerArmed ? Qt.PointingHandCursor : Qt.BlankCursor
                                    onClicked: root.previewUsed(preview.modelData)
                                }
                            }
                        }
                    }
                }


                Rectangle {
                    visible: (root.options.packageBadge ?? true) && (root.item.package ?? "").length > 0
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    width: NihilStyle.s(18)
                    height: width
                    radius: width / 2
                    color: NihilStyle.surface
                    border.width: 1
                    border.color: NihilStyle.border

                    NText {
                        anchors.centerIn: parent
                        text: String(root.item.package ?? "").slice(0, 1).toUpperCase()
                        font.pixelSize: NihilStyle.textCaption
                        font.weight: Font.DemiBold
                        color: NihilStyle.textSecondary
                    }
                }
            }

            Item {
                width: parent.width
                height: Math.max(name.implicitHeight, root.keptLines * NihilStyle.bodyLine)
                visible: root.showName

                NText {
                    id: name
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: root.item.name ?? ""
                    elide: Text.ElideRight
                    wrapMode: Text.Wrap
                    maximumLineCount: root.wholeName ? 3 : Math.max(1, root.keptLines)
                    font.pixelSize: root.iconSize < NihilStyle.s(56) ? NihilStyle.textSmall : NihilStyle.textBody
                    font.weight: Font.Normal
                    color: root.highlighted ? NihilStyle.text : Qt.alpha(NihilStyle.text, 0.78)
                }
            }
        }
    }
}
