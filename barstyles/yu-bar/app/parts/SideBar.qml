import QtQuick

// The left menu: brand, the style being edited (the primary choice) and the
// pages.
Rectangle {
    id: root

    property var look
    property var panel

    property bool picking: false

    color: look.sidebar

    Rectangle {
        anchors.right: parent.right
        width: 1
        height: parent.height
        color: root.look.line
    }

    component Group: Meta {
        x: 28
        look: root.look
    }

    component NavItem: Pressable {
        id: item

        property string page
        property string text
        property string icon
        readonly property bool active: root.panel.page === item.page
        readonly property color ink: !item.active ? root.look.muted
            : root.look.brutal ? root.look.accentInk
            : root.look.galdr ? root.look.accentText : root.look.text

        objectName: "nav-" + item.page
        x: 16
        width: root.width - 32
        height: 40
        look: root.look
        ringRadius: root.look.controlRadius(height)
        ringCut: 0
        onAct: root.panel.page = item.page

        // the chosen page's plate is the cursor below, which travels
        Rectangle {
            anchors.fill: parent
            radius: root.look.galdr ? 0 : root.look.controlRadius(height)
            color: root.look.alpha(root.look.text, item.hovered && !item.active ? 0.06 : 0)
            Behavior on color {
                enabled: !root.look.brutal
                ColorAnimation { duration: root.look.hoverMs }
            }
        }
        Icon {
            x: 17
            anchors.verticalCenter: parent.verticalCenter
            name: item.icon
            stroke: item.ink
        }
        Text {
            x: 46
            anchors.verticalCenter: parent.verticalCenter
            text: root.look.galdr ? root.look.caps(item.text) : item.text
            width: Math.min(implicitWidth, item.width - x - 14)
            elide: Text.ElideRight
            textFormat: Text.PlainText
            color: item.ink
            Behavior on color {
                enabled: !root.look.brutal && root.look.lively
                ColorAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
            }
            renderType: root.look.headRender
            font.family: root.look.galdr ? root.look.display : root.look.family
            font.weight: root.look.galdr ? Font.DemiBold : item.active ? root.look.strongWeight : root.look.bodyWeight
            font.pixelSize: root.look.galdr ? 17 : 13
            font.letterSpacing: root.look.galdr ? 0.6 : 0
        }
    }

    // scrolls when the window is shorter than the menu
    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: width
        contentHeight: Math.max(height, 584)
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Item {
            width: flick.width
            height: flick.contentHeight

            // ── brand ───────────────────────────────────────────────────
            Plate {
                x: 19; y: 21
                width: 36; height: 36
                visible: !root.look.ink
                look: root.look
                corner: 2
                facet: 7
                stroke: root.look.accent
                line: 1.5
            }
            Text {
                x: 19; y: 21
                width: 36; height: 36
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: root.look.glyphs.charAt(0)
                color: root.look.accentText
                font.family: root.look.galdr ? root.look.runes : root.look.serif
                font.weight: root.look.galdr ? Font.Normal : Font.Bold
                font.pixelSize: root.look.ink ? 32 : root.look.galdr ? 18 : 20
            }
            Text {
                x: root.look.ink ? 64 : 68
                y: 21
                height: 36
                verticalAlignment: Text.AlignVCenter
                text: root.look.brutal ? "Yu Settings" : "YU SETTINGS"
                color: root.look.text
                renderType: root.look.headRender
                font.family: root.look.display
                font.weight: root.look.headWeight
                font.pixelSize: root.look.galdr ? 27 : root.look.ink ? 17 : 20
                font.letterSpacing: root.look.ink ? 2.6 : 0
            }

            // ── the style being edited ──────────────────────────────────
            Pressable {
                id: selector
                objectName: "style-selector"
                x: 16; y: 75
                width: root.width - 32
                height: 84
                look: root.look
                ringRadius: root.look.cardRadius
                onAct: root.picking = !root.picking

                Plate {
                    anchors.fill: parent
                    look: root.look
                    facet: 12
                    fill: root.look.surface
                    stroke: root.look.ink ? root.look.lineStrong : root.look.alpha(root.look.accent, 0.65)
                    line: 1
                }
                Meta {
                    x: 16; y: 15
                    look: root.look
                    text: root.look.t("You are editing")
                    font.pixelSize: 9
                }
                Text {
                    x: 16; y: 28
                    width: parent.width - 72
                    height: 48
                    verticalAlignment: Text.AlignVCenter
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    fontSizeMode: Text.Fit
                    minimumPixelSize: 12
                    lineHeight: 0.95
                    text: root.look.brutal ? root.look.style.name : root.look.caps(root.look.style.name)
                    textFormat: Text.PlainText
                    color: root.look.text
                    renderType: root.look.headRender
                    font.family: root.look.display
                    font.weight: root.look.headWeight
                    font.pixelSize: root.look.galdr ? 31 : root.look.ink ? 22 : 16
                    font.letterSpacing: root.look.ink ? 4 : root.look.galdr ? 1 : 0
                }
                Icon {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    anchors.verticalCenter: parent.verticalCenter
                    stroke: root.look.muted
                    d: "M3 6 L9 0.5 L15 6 M3 12 L9 17.5 L15 12"
                }
            }

            Group { y: 186; text: root.look.t("General") }
            Group { y: 272; text: root.look.t("Components") }

            // the chosen page's plate: it travels to the next page chosen.
            // Brutalismo cuts to it, Galdr slides, Shizuka glides slowly.
            Item {
                id: cursor
                readonly property var spots: ({ estilo: 210, launcher: 296, dock: 344, notificacoes: 392, barra: 440 })
                readonly property bool known: cursor.spots[root.panel.page] !== undefined
                visible: cursor.known
                x: 16
                y: cursor.known ? cursor.spots[root.panel.page] : 210
                width: root.width - 32
                height: 40
                Behavior on y {
                    enabled: !root.look.brutal && root.look.lively
                    NumberAnimation { duration: root.look.moveMs + 60; easing.type: root.look.galdr ? Easing.OutCubic : Easing.InOutSine }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: root.look.galdr ? 0 : root.look.controlRadius(height)
                    color: root.look.brutal ? root.look.accent
                        : root.look.galdr ? root.look.mix(root.look.raised, root.look.text, 0.04) : root.look.surface
                }
                Rectangle {
                    visible: root.look.galdr
                    width: 3
                    height: parent.height
                    color: root.look.accent
                }
                Plate {
                    visible: root.look.galdr
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    width: 12; height: 12
                    look: root.look
                    facet: 12
                    cuts: [true, false, false, false]
                    fill: root.look.accent
                }
            }

            NavItem { y: 210; page: "estilo"; text: root.look.t("Style"); icon: "style" }
            NavItem { y: 296; page: "launcher"; text: root.look.t("Launcher"); icon: "launcher" }
            NavItem { y: 344; page: "dock"; text: root.look.t("Dock"); icon: "dock" }
            NavItem { y: 392; page: "notificacoes"; text: root.look.t("Notifications"); icon: "bell" }
            NavItem { y: 440; page: "barra"; text: root.look.t("Top bar"); icon: "bar" }

            // ── foot ────────────────────────────────────────────────────
            Item {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 80
                Divider { x: 20; width: parent.width - 40; look: root.look }
                Meta { x: 28; y: 22; look: root.look; text: root.look.t("About Yu Panda") }
                Meta { x: 28; y: 42; look: root.look; text: root.look.t("Local version"); font.pixelSize: 9 }
                Text {
                    visible: root.look.galdr
                    anchors.right: parent.right
                    anchors.rightMargin: 28
                    y: 30
                    text: root.look.glyphs.slice(1, 4)
                    color: root.look.muted
                    font.family: root.look.runes
                    font.pixelSize: 12
                }
            }

            // ── the list of styles, over the menu ───────────────────────
            MouseArea {
                visible: root.picking
                anchors.fill: parent
                onClicked: root.picking = false
            }
            Plate {
                visible: root.picking
                x: 16
                y: selector.y + selector.height + 6
                width: selector.width
                height: choices.height + 16
                look: root.look
                facet: 10
                fill: root.look.surface
                stroke: root.look.lineStrong
                line: 1
                MouseArea { anchors.fill: parent }
                Column {
                    id: choices
                    x: 8; y: 8
                    width: parent.width - 16
                    spacing: 6
                    Repeater {
                        model: root.panel.styleIds
                        PushButton {
                            required property string modelData
                            objectName: "pick-" + modelData
                            width: choices.width
                            look: root.look
                            text: root.panel.styleName(modelData)
                            primary: root.panel.styleId === modelData
                            armed: !root.panel.themeBusy
                            onAct: {
                                root.picking = false;
                                root.panel.chooseStyle(modelData);
                            }
                        }
                    }
                }
            }
        }
    }
    Keys.onEscapePressed: event => {
        event.accepted = root.picking;
        root.picking = false;
    }
}
