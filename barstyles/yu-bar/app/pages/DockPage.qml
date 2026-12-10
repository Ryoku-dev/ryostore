import QtQuick
import "../parts"
import "../dockparts" as YuDock

// Dock: a preview of this style's dock and its switches.
Item {
    id: page

    property var look
    property var panel

    readonly property var value: page.panel.dock

    implicitHeight: options.y + options.height + 24

    PageHeader {
        width: parent.width
        look: page.look
        title: page.look.t("Dock")
        subtitle: page.look.t("These options apply only to the %1 style.", [page.look.style.name])
        resettable: true
        onReset: page.panel.resetDock()
    }

    Heading { y: 157; look: page.look; text: page.look.t("Preview") }

    // The dock's own sizes, colours and decorations, at its reference size, with
    // blank squares for the apps.
    YuDock.Look {
        id: dockLook
        style: page.look.style
        edge: "bottom"
        floating: page.value.floating
        sideDecor: page.value.decor
        launcherButton: page.value.launcherButton
        wantedSize: 44
        room: 4000
        appCount: 5
    }

    Card {
        y: 188
        width: parent.width
        height: 221
        look: page.look

        Plate {
            id: screen
            anchors.fill: parent
            anchors.margins: 16
            look: page.look
            corner: page.look.cardRadius
            fill: page.look.mix(page.look.surface, page.look.muted, 0.22)

            // flush with the bottom edge, or floating off it
            Row {
                objectName: "dock-preview"
                anchors.horizontalCenter: parent.horizontalCenter
                y: screen.height - height - (page.value.floating ? 24 : 0)
                spacing: dockLook.pillGap

                Behavior on y { NumberAnimation { duration: page.look.hoverMs } }

                Item {
                    id: plank
                    objectName: "dock-preview-plank"
                    readonly property real appsAt: dockLook.lead + dockLook.buttonSpace

                    width: appsAt + dockLook.appCount * dockLook.slot + dockLook.tail
                    height: dockLook.depth

                    YuDock.PlankSkin {
                        objectName: "dock-preview-skin"
                        anchors.fill: parent
                        look: dockLook
                        edge: "bottom"
                        seed: 7
                    }
                    Loader {
                        active: page.value.launcherButton
                        x: dockLook.lead
                        sourceComponent: YuDock.LauncherButton {
                            objectName: "dock-preview-button"
                            // drawn only: the preview opens nothing
                            enabled: false
                            look: dockLook
                            edge: "bottom"
                        }
                    }
                    Repeater {
                        model: dockLook.appCount
                        Item {
                            required property int index
                            x: plank.appsAt + index * dockLook.slot
                            width: dockLook.slot
                            height: plank.height
                            Plate {
                                x: Math.round((parent.width - width) / 2)
                                y: dockLook.pad + dockLook.px(4)
                                width: dockLook.iconSize - 2 * dockLook.px(4)
                                height: width
                                look: page.look
                                corner: page.look.ink ? width / 2 : page.look.style.radiusSmall
                                facet: 9
                                fill: page.look.mix(dockLook.surface, page.look.text, 0.2)
                            }
                            // the first app is the one in use
                            Rectangle {
                                visible: parent.index === 0
                                x: Math.round((parent.width - width) / 2)
                                y: parent.height - (dockLook.ink ? 7 : height)
                                width: dockLook.ink ? 6 : Math.round(dockLook.iconSize * 0.76)
                                height: dockLook.ink ? 5 : 3
                                radius: dockLook.ink ? 2.5 : 0
                                color: dockLook.accent
                            }
                        }
                    }
                }
                Item {
                    objectName: "dock-preview-music"
                    visible: page.value.media
                    width: 201
                    height: dockLook.depth

                    YuDock.Slab {
                        anchors.fill: parent
                        look: dockLook
                        edge: "bottom"
                        floating: dockLook.floating
                        alongX: true
                    }
                    Plate {
                        x: 16
                        y: dockLook.pad
                        width: dockLook.iconSize; height: width
                        look: page.look
                        corner: Math.min(8, page.look.cardRadius)
                        facet: 0
                        fill: page.look.mix(dockLook.surface, page.look.text, 0.2)
                    }
                    Column {
                        x: 72
                        y: dockLook.pad + Math.round((dockLook.iconSize - height) / 2)
                        width: parent.width - x - 14
                        spacing: 3
                        Label { width: parent.width; elide: Text.ElideRight; look: page.look; text: page.look.t("Track name"); font.pixelSize: 12 }
                        Label { width: parent.width; elide: Text.ElideRight; look: page.look; text: page.look.t("Artist"); color: page.look.muted; font.pixelSize: 10 }
                    }
                }
            }
        }
    }

    Heading { y: 429; look: page.look; text: page.look.t("Appearance and content") }

    Card {
        id: options
        y: 460
        width: parent.width
        height: grid.height + 8
        look: page.look

        Column {
            id: grid
            y: 4
            width: parent.width
            Repeater {
                model: [
                    { key: "floating", title: page.look.t("Floating dock"), hint: page.look.t("Detached from the screen edge") },
                    { key: "media", title: page.look.t("Show music"), hint: page.look.t("A pill beside the dock") },
                    { key: "decor", title: page.look.t("Side decorations"), hint: page.look.t("Style ornaments at the ends") },
                    { key: "launcherButton", title: page.look.t("Launcher button"), hint: page.look.t("Opens your app launcher from the dock") }
                ]
                OptionRow {
                    required property var modelData
                    required property int index
                    width: parent.width
                    height: 61
                    margin: 24
                    look: page.look
                    title: modelData.title
                    hint: modelData.hint
                    divided: index < 3
                    checked: page.value[modelData.key] === true
                    control.objectName: "dock-" + modelData.key
                    onToggled: value => page.panel.setDock(modelData.key, value)
                }
            }
        }
    }
}
