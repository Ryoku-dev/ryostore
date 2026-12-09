import QtQuick
import "../parts"
import "../lib/draw.js" as Draw

// The phone, over KDE Connect: battery, the other devices, what can be sent to
// it, its notifications, and the states without a phone.
PanelBody {
    id: root

    objectName: "panel-phone"
    title: root.look.tr("Phone")
    meta: "KDE Connect"
    width: 436
    spacing: 12
    topics: ["phonePanel"]

    readonly property var device: root.backend.phoneDevice
    readonly property bool near: root.device !== null && root.device.reachable
    readonly property var request: root.backend.phoneRequest
    readonly property var notes: root.near ? root.backend.phone.notifications : []
    property bool ringing: false

    Timer { id: ringTimer; interval: 3000; onTriggered: root.ringing = false }

    function act(id) {
        if (id === "ring") {
            root.backend.phoneRing();
            root.ringing = true;
            ringTimer.restart();
        } else if (id === "send") {
            // the panel holds the keyboard: close it so the chooser gets it
            const backend = root.backend;
            root.desk.controller.close();
            backend.phoneChooseFiles();
        } else if (id === "clipboard") {
            root.backend.phoneClipboard();
        } else {
            const backend = root.backend;
            root.desk.controller.close();
            backend.phoneBrowse();
        }
    }

    // ── someone asks to pair ────────────────────────────────────────────
    Column {
        visible: root.request !== null
        width: parent.width
        spacing: 10
        T {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            look: root.look
            text: root.request ? root.look.tr("%1 wants to pair", [root.request.name]) : ""
            font.pixelSize: 15
            font.weight: root.look.strongWeight
        }
        Row {
            spacing: 12
            Button {
                objectName: "pairReject"
                width: (root.width - 12) / 2
                look: root.look
                label: root.look.tr("Decline")
                onClicked: root.backend.phoneAnswer(root.request.id, false)
            }
            Button {
                objectName: "pairAccept"
                width: (root.width - 12) / 2
                look: root.look
                filled: true
                label: root.look.tr("Accept")
                onClicked: root.backend.phoneAnswer(root.request.id, true)
            }
        }
        Divider { look: root.look; width: parent.width }
    }

    // ── the device and its battery ──────────────────────────────────────
    Item {
        visible: root.device !== null
        width: parent.width
        height: 112

        Item {
            id: emblem
            width: 112
            height: 112
            Rectangle {
                visible: root.look.brutal
                anchors.centerIn: parent
                width: 94; height: 94; radius: 4
                color: root.look.alpha(root.look.accent, 0.16)
                border.width: 2
                border.color: root.near ? root.look.accent : root.look.faint
            }
            Mark {
                visible: root.look.galdr
                d: "M56 6L106 56L56 106L6 56Z"
                stroke: root.look.alpha(root.look.accent, root.near ? 0.6 : 0.2)
                line: 1.4
            }
            Mark {
                visible: root.look.ink
                d: Draw.enso(56, 56, 46, -95, root.near && root.device.charge >= 0
                    ? 40 + 300 * root.device.charge / 100 : 300, 8)
                fill: root.look.alpha(root.look.text, root.near ? 0.9 : 0.3)
            }
            Icon {
                anchors.centerIn: parent
                name: root.near ? "phone" : "phoneOff"
                size: 56
                weight: 1.1
                tone: root.near ? root.look.text : root.look.muted
            }
        }
        Column {
            anchors { left: emblem.right; leftMargin: 20; right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 6
            Title {
                objectName: "phoneName"
                width: parent.width
                elide: Text.ElideRight
                look: root.look
                text: root.device ? root.look.ink || root.look.galdr
                    ? root.look.caps(root.device.name) : root.device.name : ""
                font.pixelSize: root.look.galdr ? 26 : root.look.ink ? 18 : 21
                font.letterSpacing: root.look.ink ? 2.5 : 0
            }
            Meta {
                width: parent.width
                look: root.look
                label: !root.near ? root.look.tr("Out of reach")
                    : root.look.tr("Connected") + (root.device.address ? " · " + root.device.address : "")
            }
            Row {
                visible: root.near && root.device.charge >= 0
                spacing: 10
                Title {
                    id: percent
                    objectName: "phoneCharge"
                    look: root.look
                    text: root.near ? root.device.charge + "%" : ""
                    font.pixelSize: 26
                }
                Meta {
                    anchors.baseline: percent.baseline
                    visible: root.near && root.device.charging
                    look: root.look
                    label: root.look.tr("Charging")
                }
            }
            Progress {
                visible: root.near && root.device.charge >= 0
                width: parent.width
                look: root.look
                value: root.near ? Math.max(0, root.device.charge) / 100 : 0
            }
        }
    }

    // ── the other paired devices ────────────────────────────────────────
    Flow {
        visible: root.backend.phoneDevices.length > 1
        width: parent.width
        spacing: 8
        Repeater {
            model: root.backend.phoneDevices
            delegate: Button {
                required property var modelData
                objectName: "device-" + modelData.id
                height: 28
                look: root.look
                label: modelData.name
                filled: root.device !== null && root.device.id === modelData.id
                opacity: modelData.reachable || filled ? 1 : 0.5
                onClicked: root.backend.phoneSelect(modelData.id)
            }
        }
    }

    // ── what can be done ────────────────────────────────────────────────
    Row {
        visible: root.near
        spacing: 12
        Repeater {
            model: [
                { id: "ring", icon: "ring", label: root.look.tr("Ring") },
                { id: "send", icon: "send", label: root.look.tr("Send") },
                { id: "clipboard", icon: "clipboard", label: root.look.tr("Clipboard") },
                { id: "files", icon: "folder", label: root.look.tr("Files") }
            ]
            delegate: Item {
                id: tile
                required property var modelData
                readonly property bool busy: tile.modelData.id === "ring" && root.ringing
                objectName: "phone-" + tile.modelData.id
                width: (root.width - 36) / 4
                height: 80
                scale: area.pressed ? 0.95 : 1
                Behavior on scale { NumberAnimation { duration: root.look.hoverMs } }
                Plate {
                    anchors.fill: parent
                    radius: root.look.ink ? 14 : root.look.radius
                    chamfer: root.look.chamfer
                    property color tint: area.containsMouse || tile.busy ? root.look.hoverFill
                        : root.look.alpha(root.look.raised, 0.7)
                    Behavior on tint {
                        enabled: root.look.fadeMs > 0
                        ColorAnimation { duration: root.look.fadeMs; easing.type: root.look.ease }
                    }
                    fill: tint
                    stroke: root.look.brutal || root.look.galdr ? root.look.accent : root.look.text
                    line: area.containsMouse || tile.busy ? 1.5 : 0
                }
                // ringing: the style's rings spreading from the icon
                Repeater {
                    model: tile.busy && root.look.enterMs > 0 ? 3 : 0
                    delegate: Item {
                        id: wave
                        required property int index
                        property real t: 0
                        x: tile.width / 2
                        y: 30
                        SequentialAnimation on t {
                            running: true
                            PauseAnimation { duration: wave.index * 250 }
                            NumberAnimation { from: 0; to: 1; duration: 900; loops: 3 }
                        }
                        Rectangle {
                            visible: !root.look.ink
                            anchors.centerIn: parent
                            width: 20 + 50 * wave.t; height: width
                            rotation: root.look.galdr ? 45 : 0
                            antialiasing: true
                            color: "transparent"
                            border.width: 2
                            border.color: root.look.alpha(root.look.accent, wave.t > 0 ? 1 - wave.t : 0)
                        }
                        Mark {
                            visible: root.look.ink
                            d: root.look.ink ? Draw.enso(0, 0, 10 + 25 * wave.t, 40 * wave.index, 320, 3) : ""
                            fill: root.look.alpha(root.look.text, wave.t > 0 ? 0.7 * (1 - wave.t) : 0)
                        }
                    }
                }
                Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 18
                    name: tile.modelData.icon
                    size: 24
                    tone: root.look.text
                }
                T {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 12 }
                    width: Math.min(implicitWidth, tile.width - 8)
                    look: root.look
                    text: tile.modelData.label
                    font.pixelSize: 12
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.act(tile.modelData.id)
                }
            }
        }
    }

    Item {
        objectName: "dropZone"
        visible: root.near
        width: parent.width
        height: 46
        Plate {
            anchors.fill: parent
            radius: root.look.ink ? 23 : root.look.radius
            chamfer: root.look.chamfer
            fill: drop.containsDrag ? root.look.hoverFill : "transparent"
            stroke: drop.containsDrag ? root.look.accent : root.look.lineStrong
            line: drop.containsDrag ? 2 : 1
        }
        Meta {
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width - 24)
            look: root.look
            label: root.backend.phoneSent === "" ? root.look.tr("Drop a file here to send it")
                : /^\d+$/.test(root.backend.phoneSent) ? root.look.tr("Sending %1 files", [root.backend.phoneSent])
                : root.look.tr("Sending %1", [root.backend.phoneSent])
        }
        DropArea {
            id: drop
            anchors.fill: parent
            onDropped: event => {
                if (!event.hasUrls)
                    return;
                root.backend.phoneShare(event.urls.map(u => String(u)));
                event.accept();
            }
        }
    }

    // ── its notifications ───────────────────────────────────────────────
    Item {
        visible: root.notes.length > 0
        width: parent.width
        height: 16
        Meta {
            anchors.verticalCenter: parent.verticalCenter
            look: root.look
            label: root.look.tr("On the phone") + " · " + root.notes.length
            color: root.look.text
        }
        Meta {
            id: clear
            objectName: "phoneClear"
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            look: root.look
            label: root.look.tr("Clear all")
            color: root.look.accentText
            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: root.backend.phoneClearAll()
            }
        }
    }
    ListView {
        visible: root.notes.length > 0
        width: parent.width
        height: Math.max(0, Math.min(count, 3) * 52 - 6)
        spacing: 6
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.notes
        delegate: Item {
            id: note
            required property var modelData
            objectName: "phoneNote-" + note.modelData.id
            width: ListView.view.width
            height: 46
            Plate {
                anchors.fill: parent
                radius: root.look.ink ? 12 : root.look.radius
                chamfer: root.look.chamfer
                fill: root.look.alpha(root.look.raised, 0.7)
            }
            Rectangle { visible: root.look.brutal; width: 4; height: parent.height; color: root.look.accent }
            Mark {
                visible: !root.look.brutal
                d: root.look.galdr ? "M16 17L22 23L16 29L10 23Z" : Draw.blob(16, 23, 5, note.modelData.id.length, 0.4)
                fill: root.look.mark
            }
            Column {
                anchors {
                    left: parent.left; leftMargin: 32
                    right: remove.left; rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                T {
                    width: parent.width
                    look: root.look
                    text: note.modelData.app || note.modelData.title
                    font.weight: root.look.strongWeight
                }
                T {
                    width: parent.width
                    look: root.look
                    text: [note.modelData.app ? note.modelData.title : "", note.modelData.text]
                        .filter(t => t !== "").join(": ").replace(/\n/g, " ")
                    color: root.look.muted
                    font.pixelSize: 11
                }
            }
            T {
                id: remove
                objectName: "phoneDrop-" + note.modelData.id
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                visible: note.modelData.dismissable
                look: root.look
                text: "✕"
                color: root.look.muted
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -10
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.backend.phoneDismiss(note.modelData.id)
                }
            }
        }
    }

    // ── nothing in reach ────────────────────────────────────────────────
    T {
        visible: !root.near
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        look: root.look
        text: !root.backend.phone.available ? root.look.tr("KDE Connect is not running")
            : root.device === null ? root.look.tr("No paired device")
            : root.look.tr("Open KDE Connect on the phone")
        color: root.look.muted
    }
    Button {
        objectName: "phoneSearch"
        visible: !root.near
        width: parent.width
        look: root.look
        filled: true
        label: root.look.tr("Search")
        onClicked: root.backend.phoneSearch()
    }

    Divider { look: root.look; width: parent.width }
    Row {
        spacing: 12
        Button {
            objectName: "phonePing"
            width: (root.width - 12) / 2
            look: root.look
            label: root.look.tr("Send ping")
            opacity: root.near ? 1 : 0.4
            enabled: root.near
            onClicked: root.backend.phonePing()
        }
        Button {
            objectName: "phoneApp"
            width: (root.width - 12) / 2
            look: root.look
            label: root.look.tr("Open the phone app")
            onClicked: {
                const backend = root.backend;
                root.desk.controller.close();
                backend.phoneApp();
            }
        }
    }
}
