import QtQuick
import shell.services as Ryoku
import shell.barkit as Style

// One card. Its frame and band take the wallpaper's own colours; corners, type
// and the plates follow the desktop's style.
Item {
    id: root

    property var card: null
    property real unit: 1
    property bool front: false
    property bool inUse: false
    property string status: ""
    signal clicked()

    readonly property color lead: root.card?.colors[0] ?? Ryoku.Theme.surfaceContainerHigh
    readonly property color trim: Qt.hsla(Math.max(0, root.lead.hslHue), root.lead.hslSaturation, Math.max(0.68, root.lead.hslLightness), 1)
    readonly property color deep: Qt.hsla(Math.max(0, root.lead.hslHue), Math.min(0.6, root.lead.hslSaturation), 0.2, 1)
    readonly property string kindName: ({ image: "Image", scene: "Scene", video: "Video", wallhaven: "Wallhaven" })[root.card?.kind] ?? ""
    readonly property real corner: Ryoku.Theme.designRadius(12, Ryoku.Theme.cuts.mid) * root.unit

    width: 250 * root.unit
    height: root.width * 88 / 63

    Accessible.role: Accessible.Button
    Accessible.name: root.card ? root.card.name + (root.inUse ? ", in use" : "") : ""
    Accessible.onPressAction: root.clicked()

    component Ink: Text {
        color: "white"
        font.family: Ryoku.Theme.fontPrimary
        elide: Text.ElideRight
    }

    Style.StyleRect {
        anchors { fill: face; topMargin: 9 * root.unit; bottomMargin: -9 * root.unit; leftMargin: 5 * root.unit; rightMargin: -5 * root.unit }
        radius: root.corner
        color: Ryoku.Theme.shadow
        opacity: root.front ? 0.45 : 0.28
    }

    Style.StyleRect {
        id: face
        anchors.fill: parent
        radius: root.corner
        color: root.deep
        clipContent: true

        Image {
            anchors.fill: parent
            source: root.card?.thumb ?? ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.height: 640
        }

        Rectangle {
            width: parent.width
            height: parent.height * 0.2
            gradient: Gradient {
                GradientStop { position: 0; color: "#a0000000" }
                GradientStop { position: 1; color: "transparent" }
            }
        }
        Ink {
            x: 14 * root.unit
            y: 11 * root.unit
            text: root.kindName
            font { pixelSize: 13 * root.unit; bold: true }
        }
        Ink {
            anchors { right: parent.right; rightMargin: 14 * root.unit }
            y: 11 * root.unit
            visible: (root.card?.width ?? 0) > 0
            text: visible ? root.card.width + " × " + root.card.height : ""
            font.pixelSize: 13 * root.unit
        }

        // A light crosses the front card once, when it arrives.
        Rectangle {
            id: shine
            visible: sweep.running
            width: parent.width * 0.5
            height: parent.height * 2
            y: -parent.height * 0.5
            rotation: 22
            opacity: 0.3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 0.5; color: "white" }
                GradientStop { position: 1; color: "transparent" }
            }
            NumberAnimation on x {
                id: sweep
                running: false
                from: -face.width
                to: face.width * 1.6
                duration: 1100
                easing.type: Easing.InOutSine
            }
        }

        Rectangle {
            id: band
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 84 * root.unit
            color: root.deep
            Rectangle { width: parent.width; height: 2 * root.unit; color: root.trim }
            Ink {
                id: name
                x: 14 * root.unit
                y: 14 * root.unit
                width: parent.width - 28 * root.unit
                text: root.card?.name ?? ""
                font { pixelSize: 17 * root.unit; bold: true }
            }
            Ink {
                anchors { left: name.left; bottom: parent.bottom; bottomMargin: 13 * root.unit }
                color: root.trim
                text: root.inUse ? "On your desktop"
                    : root.status === "saving" ? "Saving…"
                    : root.status === "saved" ? "In your collection"
                    : String(root.lead).toUpperCase()
                font { pixelSize: 13 * root.unit; bold: root.inUse }
            }
            Row {
                anchors { right: name.right; bottom: parent.bottom; bottomMargin: 15 * root.unit }
                spacing: 4 * root.unit
                Repeater {
                    model: root.card?.colors.slice(0, 5) ?? []
                    Rectangle {
                        required property string modelData
                        width: 11 * root.unit
                        height: width
                        radius: width / 2
                        color: modelData
                        border { width: 1; color: "#70ffffff" }
                    }
                }
            }
        }
    }

    Style.StyleRect {
        anchors.fill: face
        radius: root.corner
        border.width: (root.front || root.inUse ? 3 : 2) * root.unit
        border.color: root.inUse ? "white" : root.front ? root.trim : root.deep
    }

    onFrontChanged: if (root.front && !Ryoku.Motion.reduce) sweep.restart()

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
