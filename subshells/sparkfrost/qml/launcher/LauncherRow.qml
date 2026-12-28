pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../services/AppSearch.js" as Find

// One line of the launcher's list: a heading, a row of tiles or covers, or a
// result. `line` is what LauncherPlate.build() made; `plate` picks and opens.
Item {
    id: root

    property var line: null
    property int at: 0
    property var plate: null
    readonly property string kind: root.line?.kind ?? ""
    readonly property bool current: root.plate.row === root.at

    // ── Heading
    Loader {
        anchors.fill: parent
        active: root.kind === "head"
        sourceComponent: PlateHead {
            text: String(root.line?.text ?? "")
        }
    }

    // ── Tiles and covers
    Loader {
        anchors.fill: parent
        active: root.kind === "tiles" || root.kind === "covers"
        sourceComponent: Item {
            Repeater {
                model: root.line?.items?.length ?? 0
                delegate: Item {
                    id: cell
                    required property int index
                    readonly property var item: root.line?.items?.[cell.index] ?? null
                    readonly property bool picked: root.current && root.plate.col === cell.index
                    width: root.width / (root.line?.per ?? 1)
                    height: root.height
                    // A shelf that is not full stands in the middle.
                    x: (cell.index + (root.line?.shelf ? ((root.line.per ?? 1) - root.line.items.length) / 2 : 0)) * width

                    Loader {
                        anchors.fill: parent
                        active: root.kind === "tiles"
                        sourceComponent: Tile {
                            item: cell.item
                            picked: cell.picked
                        }
                    }
                    Loader {
                        anchors.fill: parent
                        active: root.kind === "covers"
                        sourceComponent: GameCover {
                            item: cell.item
                            picked: cell.picked
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        // Moving picks; a list that scrolls under a still pointer does not.
                        onPositionChanged: mouse => root.plate.point(root.at, cell.index, mapToItem(null, mouse.x, mouse.y))
                        onClicked: mouse => root.plate.press(root.at, cell.index, mouse.button)
                    }
                }
            }
        }
    }

    // ── A result
    Loader {
        anchors.fill: parent
        active: root.kind === "item"
        sourceComponent: Item {
            id: result
            readonly property var item: root.line?.items?.[0] ?? null
            readonly property int running: result.item?.kind === "window" ? 0 : Apps.windowsOf(result.item).length
            readonly property bool big: result.item?.kind === "sum"

            Txt {
                x: 10
                width: 22
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignRight
                text: String(root.line?.n ?? 0).padStart(2, "0")
                mono: true
                font.pixelSize: 11
                color: root.current ? Theme.accent : Theme.text3
            }
            AppIcon {
                x: 44
                anchors.verticalCenter: parent.verticalCenter
                item: result.item
                size: 34
                lit: root.current
                clip: true
                scale: root.current ? 1.1 : 1
                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutBack
                    }
                }
            }
            Column {
                x: 92 + (root.current ? 4 : 0)
                anchors.verticalCenter: parent.verticalCenter
                width: tail.x - x - 12
                spacing: 1

                Behavior on x {
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutCubic
                    }
                }
                Txt {
                    width: parent.width
                    textFormat: Text.StyledText
                    text: Find.marked(result.item?.title ?? "", result.item?.marks, String(Theme.accent))
                    font.pixelSize: result.big ? 20 : 15
                    weight: result.big ? Font.DemiBold : Font.Medium
                    color: root.current ? Theme.select : Theme.text1
                }
                Txt {
                    width: parent.width
                    visible: text !== ""
                    text: result.item?.sub ?? ""
                    font.pixelSize: 12
                    color: Theme.text3
                }
            }
            Row {
                id: tail
                x: parent.width - width - 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3
                    Repeater {
                        model: Math.min(4, result.running)
                        delegate: Rectangle {
                            width: 5
                            height: 5
                            rotation: 45
                            antialiasing: true
                            color: Theme.accent
                        }
                    }
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.plate.armed !== "" && root.plate.armed === result.item?.id ? I18n.t("confirm") : I18n.t("lnKind_" + (result.item?.kind ?? "app"))
                    font.pixelSize: 11
                    color: root.plate.armed !== "" && root.plate.armed === result.item?.id ? Theme.warning : Theme.text3
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.current
                    width: key.implicitWidth + 12
                    height: 20
                    color: "transparent"
                    border.width: 1
                    border.color: Theme.alpha(Theme.khaki, 0.8)
                    Txt {
                        id: key
                        anchors.centerIn: parent
                        text: "Enter"
                        mono: true
                        font.pixelSize: 10
                        color: Theme.select
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: mouse => root.plate.point(root.at, 0, mapToItem(null, mouse.x, mouse.y))
                onClicked: mouse => root.plate.press(root.at, 0, mouse.button)
            }
        }
    }
}
