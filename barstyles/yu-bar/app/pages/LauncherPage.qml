import QtQuick
import QtQuick.Effects
import "../parts"
import "../summary.js" as Summary
import "../launcherlib/config.js" as Config

// Launcher: this style's options for the app launcher.
Item {
    id: page

    property var look
    property var panel

    readonly property var value: page.panel.launcher
    readonly property real leftWidth: Math.round((page.width - 24) * 0.505)
    readonly property real rightX: page.leftWidth + 24
    readonly property real rightWidth: page.width - page.rightX

    implicitHeight: 700

    function set(key, value) { page.panel.setLauncher(key, value); }

    PageHeader {
        width: parent.width
        look: page.look
        title: page.look.t("Launcher")
        subtitle: page.look.t("These options apply only to the %1 style.", [page.look.style.name])
        resettable: true
        onReset: page.panel.resetLauncher()
    }

    // ── layout ──────────────────────────────────────────────────────────
    Heading { y: 157; look: page.look; text: page.look.t("Layout") }

    // one block of a layout drawing
    component Block: Rectangle {
        radius: page.look.galdr ? 0 : page.look.ink ? 4 : 2
        color: page.look.tile
    }

    component LayoutCard: Pressable {
        id: choice

        property string mode
        property string text
        readonly property bool chosen: page.value.mode === choice.mode

        objectName: "mode-" + choice.mode
        width: (page.leftWidth - 16) / 2
        height: 141
        look: page.look
        onAct: page.set("mode", choice.mode)

        Card {
            anchors.fill: parent
            look: page.look
            stroke: choice.chosen ? (page.look.ink ? page.look.text : page.look.accent) : page.look.line
            line: choice.chosen ? 2 : page.look.galdr ? 1 : 0
        }
        Plate {
            x: 24; y: 15
            width: parent.width - 48
            height: 88
            look: page.look
            corner: Math.min(8, page.look.cardRadius)
            facet: 8
            fill: page.look.surface

            // a drawing of the layout, 154 x 88
            Item {
                width: 154; height: 88
                anchors.centerIn: parent

                Item {
                    visible: choice.mode === "centered"
                    anchors.fill: parent
                    Plate {
                        x: 30; y: 16
                        width: 94; height: 56
                        look: page.look
                        corner: 8
                        facet: 6
                        fill: page.look.card
                        stroke: page.look.lineStrong
                        line: 1
                    }
                    Block { x: 31; y: 17; width: 30; height: 54 }
                    Repeater {
                        model: 3
                        Block {
                            required property int index
                            x: 68; y: 26 + index * 14
                            width: 48; height: 7
                            color: index === 0 ? page.look.accent : page.look.tile
                        }
                    }
                }
                Item {
                    visible: choice.mode === "fullscreen"
                    anchors.fill: parent
                    Block { x: 38; y: 8; width: 66; height: 8 }
                    Repeater {
                        model: 12
                        Block {
                            required property int index
                            x: 12 + (index % 4) * 24
                            y: 24 + Math.floor(index / 4) * 20
                            width: 18; height: 14
                            color: index === 0 ? page.look.accent : page.look.tile
                        }
                    }
                    Block { x: 112; y: 24; width: 32; height: 54 }
                }
            }
        }
        Label {
            y: 111
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            look: page.look
            text: choice.text
            color: choice.chosen ? page.look.text : page.look.muted
            font.pixelSize: 12
        }
    }

    Row {
        y: 188
        spacing: 16
        LayoutCard { mode: "centered"; text: page.look.t("Centred") }
        LayoutCard { mode: "fullscreen"; text: page.look.t("Fullscreen") }
    }

    // ── decoration image ────────────────────────────────────────────────
    Heading { x: page.rightX; y: 157; look: page.look; text: page.look.t("Decoration image") }

    Card {
        x: page.rightX; y: 188
        width: page.rightWidth
        height: 141
        look: page.look

        Item {
            id: thumb
            x: 16; y: 16
            width: 108; height: 108
            readonly property bool shown: picture.status === Image.Ready

            Plate {
                id: shape
                anchors.fill: parent
                look: page.look
                corner: Math.min(12, page.look.cardRadius)
                facet: 8
                fill: page.look.tile
                // also the mask of the picture
                layer.enabled: true
            }
            // the empty frame: a sun over two hills
            Item {
                anchors.fill: parent
                visible: !thumb.shown
                Rectangle { x: 71; y: 15; width: 22; height: 22; radius: 11; color: page.look.alpha(page.look.accent, 0.75) }
                Plate {
                    anchors.fill: parent
                    look: page.look
                    facet: 0
                    corner: 0
                    fill: "transparent"
                    Icon {
                        width: 108; height: 108
                        d: "M6 101 L38 55 L62 83 L74 69 L102 101 Z"
                        fill: page.look.muted
                        line: 0
                    }
                }
            }
            Image {
                id: picture
                anchors.fill: parent
                source: Config.picture(page.value.image, Qt.resolvedUrl(
                    "../launcherassets/hero-" + page.panel.styleId + ".webp"))
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(216, 216)
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                objectName: "thumbnail"
                anchors.fill: parent
                visible: thumb.shown
                source: picture
                maskEnabled: true
                maskSource: shape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
        }
        Item {
            anchors.left: thumb.right
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            height: parent.height

            Label {
                objectName: "image-name"
                y: 29
                width: parent.width
                elide: Text.ElideMiddle
                look: page.look
                text: page.value.image === "" ? page.look.t("Style's own image")
                    : page.value.image === "none" ? page.look.t("No image") : Summary.fileName(page.value.image)
            }
            Label {
                y: 52
                width: parent.width
                elide: Text.ElideRight
                look: page.look
                text: picture.status === Image.Error || (page.value.image !== "" && page.value.image !== "none"
                        && Config.imageUrl(page.value.image) === "")
                    ? page.look.t("Could not open this image.") : page.look.t("Shown behind the clock and weather.")
                color: page.look.muted
                font.pixelSize: 12
            }
            Row {
                id: imageButtons
                y: 86
                width: parent.width
                spacing: 8
                PushButton {
                    objectName: "image-choose"
                    width: (imageButtons.width - 16) / 3
                    look: page.look
                    text: page.look.t("Choose")
                    primary: true
                    onAct: page.panel.pickImage()
                }
                PushButton {
                    objectName: "image-original"
                    width: (imageButtons.width - 16) / 3
                    look: page.look
                    text: page.look.t("Original")
                    armed: page.value.image !== ""
                    onAct: page.set("image", "")
                }
                PushButton {
                    objectName: "image-remove"
                    width: (imageButtons.width - 16) / 3
                    look: page.look
                    text: page.look.t("Remove")
                    armed: page.value.image !== "none"
                    onAct: page.set("image", "none")
                }
            }
        }
    }

    // ── what to show ────────────────────────────────────────────────────
    Heading { y: 349; look: page.look; text: page.look.t("What to show") }

    Card {
        y: 380
        width: page.leftWidth
        height: 297
        look: page.look

        Column {
            y: 3
            width: parent.width
            Repeater {
                model: [
                    { key: "hero", title: page.look.t("Image, clock and weather"), hint: page.look.t("Card at the top of the column") },
                    { key: "media", title: page.look.t("Music playing"), hint: page.look.t("With previous, pause and next") },
                    { key: "bluetooth", title: page.look.t("Bluetooth device"), hint: page.look.t("Name, active audio and battery") },
                    { key: "files", title: page.look.t("Search files"), hint: page.look.t("In your home folder") },
                    { key: "decor", title: page.look.t("Style decorations"), hint: page.look.t("Seals, runes and washes") }
                ]
                OptionRow {
                    required property var modelData
                    required property int index
                    width: parent.width
                    look: page.look
                    title: modelData.title
                    hint: modelData.hint
                    divided: index < 4
                    checked: page.value[modelData.key] === true
                    control.objectName: "show-" + modelData.key
                    onToggled: value => page.set(modelData.key, value)
                }
            }
        }
    }

    // ── icon size ───────────────────────────────────────────────────────
    Heading { x: page.rightX; y: 349; look: page.look; text: page.look.t("Icon size") }

    Card {
        x: page.rightX; y: 380
        width: page.rightWidth
        height: 157
        look: page.look

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 26
            height: 48
            spacing: 52
            Repeater {
                model: [{ key: "tiny", size: 22 }, { key: "small", size: 32 }, { key: "medium", size: 46 }]
                Plate {
                    required property var modelData
                    anchors.verticalCenter: parent.verticalCenter
                    width: modelData.size
                    height: modelData.size
                    look: page.look
                    corner: page.look.ink ? height / 2 : page.look.style.radiusSmall
                    facet: Math.round(height * 0.25)
                    fill: page.value.iconSize === modelData.key ? page.look.accent : page.look.tile
                }
            }
        }
        Choice {
            x: 16; y: 96
            width: parent.width - 32
            look: page.look
            prefix: "size-"
            options: [{ key: "tiny", label: page.look.t("Very small") }, { key: "small", label: page.look.t("Small") },
                { key: "medium", label: page.look.t("Medium") }]
            current: page.value.iconSize
            onChose: key => page.set("iconSize", key)
        }
    }

    // ── web search ──────────────────────────────────────────────────────
    Heading { x: page.rightX; y: 553; look: page.look; text: page.look.t("Web search") }

    Card {
        x: page.rightX; y: 584
        width: page.rightWidth
        height: 93
        look: page.look
        Choice {
            x: 16; y: 26
            width: parent.width - 32
            look: page.look
            prefix: "engine-"
            options: [{ key: "duckduckgo", label: "DuckDuckGo" }, { key: "google", label: "Google" }]
            current: page.value.engine
            onChose: key => page.set("engine", key)
        }
    }
}
