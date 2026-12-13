import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets

// One CHROMA toast (upstream NotificationCentre.qml's toast-rail delegate,
// aethctl/chroma-shell ac23177): the 112 px card on backgroundAlt with the
// urgency accent edge and border, the icon block with its initial fallback,
// app name, CRITICAL / LIVE tag, summary, two body lines and the × button. It
// grows open over 180 ms and fades in over 140 ms, as upstream's did.
//
// What changed for Ryoku:
// - Upstream ran its own NotificationServer, rail window and per-toast timer.
//   Ryoku keeps the server, the column and the timing; this is the card alone,
//   drawn from the Quickshell Notification it is handed
//   (components/notification/chroma-toast places it).
// - The × asks the owner to dismiss (closeClicked) instead of calling
//   dismiss() itself, so Ryoku's Notifs does it.
// - With Ryoku's "show images" off the icon block keeps upstream's initial
//   fallback instead of the notification's image or app icon.
// - The face follows shell.fontFamily (Ryoku style uses the desktop font).
Rectangle {
    id: toast

    required property var shell
    property var notification: null
    property bool showImages: true

    signal closeClicked()

    property bool showing: false

    function accentFor(notification) {
        if (!notification) {
            return shell.uiPalette[6]
        }

        if (notification.urgency === NotificationUrgency.Critical) {
            return shell.uiPalette[0]
        }

        if (notification.urgency === NotificationUrgency.Low) {
            return shell.uiPalette[4]
        }

        return shell.uiPalette[6]
    }

    function iconFor(notification) {
        if (!notification || !toast.showImages) {
            return ""
        }

        var source = notification.image || notification.appIcon || ""

        if (source === "") {
            return ""
        }

        if (
            source.indexOf("file:") === 0
            || source.indexOf("image:") === 0
            || source.indexOf("/") === 0
        ) {
            return source
        }

        return Quickshell.iconPath(source, true)
    }

    width: 420
    height: showing ? 112 : 0
    visible: showing
    opacity: showing ? 1 : 0

    color: shell.backgroundAlt
    radius: shell.panelRadius
    border.width: shell.borderWidth
    border.color: toast.accentFor(toast.notification)
    clip: true

    Behavior on height {
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: 140
        }
    }

    Rectangle {
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
        }

        width: 7
        color: toast.accentFor(toast.notification)
    }

    RowLayout {
        anchors {
            fill: parent
            leftMargin: 18
            rightMargin: 12
            topMargin: 12
            bottomMargin: 12
        }

        spacing: 12

        Rectangle {
            Layout.preferredWidth: 54
            Layout.preferredHeight: 54
            color: shell.surface
            radius: shell.controlRadius
            clip: true

            IconImage {
                id: toastIcon

                anchors.centerIn: parent
                implicitSize: 34
                source: toast.iconFor(toast.notification)
                asynchronous: true
                mipmap: true
            }

            Text {
                anchors.centerIn: parent
                visible:
                    toastIcon.source == ""
                    || toastIcon.status === Image.Error
                text: ((toast.notification && toast.notification.appName) || "N")
                    .charAt(0)
                    .toUpperCase()
                color: toast.accentFor(toast.notification)
                font.family: shell.fontFamily
                font.pixelSize: Math.round(22 * shell.fontScale)
                font.weight: Font.Black
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 3

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: (toast.notification && toast.notification.appName)
                        || "SYSTEM EVENT"
                    color: toast.accentFor(toast.notification)
                    font.family: shell.fontFamily
                    font.pixelSize: Math.round(8 * shell.fontScale)
                    font.weight: Font.Black
                    font.letterSpacing: 1.5
                    elide: Text.ElideRight
                }

                Text {
                    text: toast.notification
                        && toast.notification.urgency === NotificationUrgency.Critical
                        ? "CRITICAL"
                        : "LIVE"
                    color: shell.muted
                    font.family: shell.fontFamily
                    font.pixelSize: Math.round(7 * shell.fontScale)
                    font.weight: Font.Bold
                    font.letterSpacing: 1
                }
            }

            Text {
                Layout.fillWidth: true
                text: (toast.notification && toast.notification.summary)
                    || "UNTITLED NOTIFICATION"
                color: shell.textStrong
                font.family: shell.fontFamily
                font.pixelSize: Math.round(12 * shell.fontScale)
                font.weight: Font.Black
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                Layout.fillHeight: true
                text: (toast.notification && toast.notification.body) || ""
                textFormat: Text.PlainText
                color: shell.muted
                font.family: shell.fontFamily
                font.pixelSize: Math.round(9 * shell.fontScale)
                font.weight: Font.Medium
                wrapMode: Text.Wrap
                elide: Text.ElideRight
                maximumLineCount: 2
            }
        }

        Rectangle {
            Layout.preferredWidth: 32
            Layout.preferredHeight: 32
            Layout.alignment: Qt.AlignTop
            color: closeToastMouse.containsMouse
                ? shell.uiPalette[0]
                : shell.surfaceAlt
            radius: shell.controlRadius

            Text {
                anchors.centerIn: parent
                text: "×"
                color: closeToastMouse.containsMouse
                    ? shell.ink
                    : shell.text
                font.pixelSize: Math.round(18 * shell.fontScale)
                font.weight: Font.Black
            }

            MouseArea {
                id: closeToastMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: {
                    toast.showing = false
                    toast.closeClicked()
                }
            }
        }
    }
}
