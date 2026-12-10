import QtQuick
import "../parts"

// Notificações: how the card looks in this style, and a real test.
Item {
    id: page

    property var look
    property var panel

    implicitHeight: 738

    // what the test button sends, with the two actions a real app would offer
    readonly property var sample: ({
        id: 1, appName: "Yu Settings", appIcon: "preferences-desktop-theme", desktopEntry: "", image: "",
        summary: page.look.t("Test notification"), body: page.look.t("Current style: %1", [page.look.style.name]), urgency: 1,
        actions: [{ identifier: "open", text: page.look.t("Open") }, { identifier: "later", text: page.look.t("Dismiss") }]
    })
    onSampleChanged: if (real.item) real.item.notif = page.sample
    readonly property string sampleTime: page.look.t("now")
    onSampleTimeChanged: if (real.item) real.item.previewTime = page.sampleTime

    PageHeader {
        width: parent.width
        look: page.look
        title: page.look.t("Notifications")
        subtitle: page.look.t("The card follows the %1 style.", [page.look.style.name])
    }

    Heading { y: 157; look: page.look; text: page.look.t("Preview") }

    Card {
        y: 188
        width: parent.width
        height: 301
        look: page.look

        Plate {
            anchors.fill: parent
            anchors.margins: 16
            look: page.look
            // stands in for the desktop, so the borderless card reads against it
            fill: page.look.mix(page.look.surface, page.look.muted, 0.45)

            // the real card, so the preview cannot drift from what pops up
            Loader {
                id: real
                objectName: "notify-preview"
                anchors.centerIn: parent
                width: 400

                Component.onCompleted: setSource(Qt.resolvedUrl("../preview/modules/notifications/NotificationCard.qml"), {
                    preview: true,
                    previewTime: page.sampleTime,
                    compact: true,
                    // opened out, so the action buttons show
                    expanded: true,
                    lifespanMs: 9000,
                    notif: page.sample
                })
            }
            // drawn only: nothing in the preview can be clicked
            MouseArea {
                anchors.fill: real
                cursorShape: Qt.ArrowCursor
            }
            Label {
                anchors.centerIn: parent
                visible: real.status === Loader.Error
                look: page.look
                color: page.look.muted
                text: page.look.t("Preview unavailable. Run app/install-app.sh.")
                font.pixelSize: 13
            }
        }
    }

    Card {
        y: 512
        width: parent.width
        height: 76
        look: page.look

        Column {
            x: 24
            width: send.x - 40
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Label { look: page.look; text: page.look.t("See the card on screen"); width: parent.width; elide: Text.ElideRight; font.pixelSize: 15 }
            Label {
                look: page.look
                text: page.look.t("Sends a notification in the current style.")
                width: parent.width
                elide: Text.ElideRight
                color: page.look.muted
                font.pixelSize: 12
            }
        }
        PushButton {
            id: send
            objectName: "send-test"
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            width: 244
            look: page.look
            text: page.look.t("Send test notification")
            primary: true
            armed: !page.panel.notifyBusy
            onAct: page.panel.sendTestNotification()
        }
    }

    // ── the volume and brightness pill (the yu-osd design) ──────────────
    Heading { y: 636; look: page.look; text: page.look.t("Volume and brightness pill") }
    Choice {
        y: 668
        width: parent.width
        look: page.look
        prefix: "osd-"
        options: [
            { key: "bottom", label: page.look.t("Lying, at the bottom") },
            { key: "side", label: page.look.t("Standing, at the right side") }
        ]
        current: page.panel.osd.position
        onChose: key => page.panel.setOsd("position", key)
    }
}
