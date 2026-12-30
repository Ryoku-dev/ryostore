pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The programs that keep running in the background (the system tray), each
// with its icon and name. A click brings the program up, a right click or
// the chevron unfolds its own menu right here, a middle click sends its
// second action.
Column {
    id: root

    // The program whose menu is unfolded.
    property var menuOf: null

    spacing: Theme.s3

    function toggleMenu(item) {
        root.menuOf = root.menuOf === item ? null : item;
    }

    PanelHeader {
        width: parent.width
        title: I18n.t("tray")
        note: Tray.count > 0 ? String(Tray.count) : ""
    }

    Txt {
        visible: Tray.count === 0
        width: parent.width
        text: I18n.t("trayEmpty")
        color: Theme.text3
        font.pixelSize: Theme.fsBody
    }

    Column {
        visible: Tray.count > 0
        width: parent.width
        spacing: Theme.s2

        Repeater {
            model: Tray.items

            delegate: Column {
                id: app

                required property var modelData
                readonly property bool unfolded: root.menuOf === app.modelData
                readonly property bool calling: Tray.attentionOf(app.modelData) > 0

                width: root.width
                spacing: Theme.s1

                ListRow {
                    width: parent.width
                    implicitHeight: 48
                    selected: app.unfolded
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onClicked: {
                        if (app.modelData.onlyMenu && app.modelData.hasMenu) {
                            root.toggleMenu(app.modelData);
                            return;
                        }
                        const item = app.modelData;
                        ShellState.close();
                        item.activate();
                    }
                    onRightClicked: {
                        if (app.modelData.hasMenu)
                            root.toggleMenu(app.modelData);
                    }
                    onMiddleClicked: app.modelData.secondaryActivate()

                    // The program's icon; without one, its initial in a diamond.
                    Item {
                        id: glyph
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24
                        height: 24

                        Image {
                            id: picture

                            // Each place the icon may be, until one loads.
                            property int attempt: 0
                            readonly property var places: Tray.iconsOf(app.modelData)

                            anchors.fill: parent
                            source: picture.places[picture.attempt] ?? ""
                            sourceSize.width: 48
                            sourceSize.height: 48
                            asynchronous: true
                            smooth: true
                            mipmap: true
                            visible: status === Image.Ready
                            onPlacesChanged: picture.attempt = 0
                            onStatusChanged: {
                                if (status === Image.Error && picture.attempt < picture.places.length - 1)
                                    picture.attempt++;
                            }
                        }
                        Rectangle {
                            visible: picture.status !== Image.Ready
                            anchors.centerIn: parent
                            width: 17
                            height: 17
                            rotation: 45
                            antialiasing: true
                            color: Theme.alpha(Theme.lift, 0.9)
                            border.width: 1
                            border.color: Theme.alpha(Theme.khaki, 0.7)
                        }
                        Txt {
                            visible: picture.status !== Image.Ready
                            anchors.centerIn: parent
                            text: Tray.nameOf(app.modelData).charAt(0).toUpperCase()
                            weight: Font.DemiBold
                            font.pixelSize: 12
                            color: Theme.text1
                        }
                    }

                    Column {
                        anchors.left: glyph.right
                        anchors.leftMargin: Theme.s3
                        anchors.right: more.left
                        anchors.rightMargin: Theme.s2
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1

                        Txt {
                            width: parent.width
                            elide: Text.ElideRight
                            text: Tray.nameOf(app.modelData)
                            weight: Font.Medium
                            font.pixelSize: Theme.fsBody
                            color: app.unfolded ? Theme.select : Theme.text1
                        }
                        Txt {
                            visible: text !== ""
                            width: parent.width
                            elide: Text.ElideRight
                            text: app.calling ? I18n.t("trayAttention") : (Tray.idleOf(app.modelData) ? I18n.t("trayIdle") : "")
                            font.pixelSize: Theme.fsMeta
                            color: app.calling ? Theme.gold : Theme.text3
                        }
                    }

                    // A gold diamond while the program asks for attention.
                    Rectangle {
                        visible: app.calling
                        x: glyph.x + glyph.width - 4
                        y: glyph.y - 2
                        width: 7
                        height: 7
                        rotation: 45
                        antialiasing: true
                        color: Theme.gold
                    }

                    IconBtn {
                        id: more
                        visible: app.modelData.hasMenu
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 30
                        height: 30
                        icon: "chevronDown"
                        iconSize: 16
                        active: app.unfolded
                        label: I18n.t("trayMenu")
                        rotation: app.unfolded ? 180 : 0
                        onClicked: root.toggleMenu(app.modelData)

                        Behavior on rotation {
                            NumberAnimation {
                                duration: Theme.t200
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }

                Loader {
                    active: app.unfolded
                    visible: active
                    width: parent.width

                    sourceComponent: TrayMenu {
                        item: app.modelData
                        onDone: {
                            root.menuOf = null;
                            ShellState.close();
                        }
                    }
                }
            }
        }
    }

    Txt {
        visible: Tray.count > 0
        width: parent.width
        wrapMode: Text.WordWrap
        text: I18n.t("trayHint")
        color: Theme.text3
        font.pixelSize: Theme.fsMeta
    }
}
