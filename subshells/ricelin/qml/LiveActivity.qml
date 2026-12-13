import QtQuick
import "Singletons"

Item {
    id: root
    property real s: 1
    readonly property var sources: (Flags.liveOrder || []).filter(k => (Flags.liveOff || []).indexOf(k) < 0)
    readonly property var message: Notifs.popups.length > 0 ? Notifs.popups[0] : null
    readonly property string kind: {
        for (const k of sources) {
            if (k === "timer" && Countdown.active) return k;
            if (k === "recording" && ScreenRec.recording) return k;
            if (k === "message" && message && !Flags.dnd) return k;
            if (k === "music" && Players.active && Players.active.isPlaying && Players.active.trackTitle) return k;
        }
        return "";
    }
    readonly property bool shown: kind.length > 0
    implicitWidth: shown ? row.implicitWidth : 0
    implicitHeight: 20 * s
    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6 * root.s
        GlyphIcon {
            anchors.verticalCenter: parent.verticalCenter
            width: 14 * root.s; height: width
            name: root.kind === "timer" ? "stopwatch" : root.kind === "recording" ? "video" : root.kind === "message" ? "inbox" : "music"
            color: Theme.vermLit
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.kind === "timer" ? Countdown.label : root.kind === "recording" ? Countdown.fmt(ScreenRec.elapsedSec) : root.kind === "message" ? String(root.message?.summary || "") : String(Players.active?.trackTitle || "")
            width: Math.min(implicitWidth, 170 * root.s)
            elide: Text.ElideRight
            color: Theme.cream
            font.family: Theme.font
            font.pixelSize: 14 * root.s
            font.weight: Font.DemiBold
        }
    }
    MouseArea {
        anchors.fill: parent
        enabled: root.enabled && root.kind !== "timer"
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            let p = root.parent;
            while (p && typeof p.requestSurface !== "function") p = p.parent;
            if (p) p.requestSurface(root.kind === "recording" ? "recorder" : root.kind === "message" ? "link" : "media");
        }
    }
}
