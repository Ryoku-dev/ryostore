import QtQuick
import "../../../"
import "../../../reusables"

Item {
    id: el

    property string variant: "card"
    property var ctx: null

    readonly property bool plain: el.variant === "plain"
    readonly property bool christmasRunning: Festive.decorations && el.visible
    readonly property real cardCorner: Scaler.s(16)

    // Ryoku: the box is built once the host has handed over `ctx` (the layout
    // view sets it right after creating this element), so it knows whether it
    // sits in Ryoku's lock process before it touches the notification manager.
    property bool ctxSettled: false
    Component.onCompleted: Qt.callLater(function() { el.ctxSettled = true; })

    Loader {
        anchors.fill: parent
        active: el.ctxSettled
        sourceComponent: NotificationBox {
            hasShadow: !el.plain
            shadowColor: Qt.rgba(0, 0, 0, 0.14)
            baseColor: el.plain
                ? "transparent"
                : ThemeBackend.faded(Festive.decorations
                    ? Qt.tint(Qt.lighter(ThemeBackend.surface0, 1.28), Qt.rgba(Festive.green.r, Festive.green.g, Festive.green.b, 0.14))
                    : Qt.lighter(ThemeBackend.surface0, 1.28))
            standaloneBlur: el.ctx !== null && !el.plain
            blurScreen: el.ctx ? el.ctx.surface.screen : null
            borderWidth: el.plain ? 0 : 1
            borderColor: Festive.decorations
                ? Qt.rgba(Festive.gold.r, Festive.gold.g, Festive.gold.b, 0.14)
                : Qt.rgba(ThemeBackend.text.r, ThemeBackend.text.g, ThemeBackend.text.b, 0.06)
            cornerRadius: el.cardCorner
            cardRadius: Scaler.s(14)
            emptyGraphicSize: Math.min(Scaler.s(110), el.height * 0.4)
            rootContext: el.ctx
            // Ryoku: Ryoku's lock process (its lock object reaches ctx) has no
            // notification history: the server is the shell's, and a second
            // one would contest the D-Bus name.
            liveHistory: !(el.ctx && el.ctx.lockApi)
        }
    }

    Loader {
        active: Festive.decorations
        anchors.fill: parent
        z: 10
        sourceComponent: LockNotificationsChristmasDecor {
            plain: el.plain
            cornerRadius: el.cardCorner
            running: el.christmasRunning
        }
    }
}
