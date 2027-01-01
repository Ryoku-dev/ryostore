import QtQuick
import "../common"
import "../services"

// The box that wanders over an engraved banner (or follows the pointer), with
// its tag above and the reading under it, as on Ryoku's pages; the engraving
// (engraving.frag) shows the picture's true colours inside it. Used by the
// Terminal's arch and by the banner on the desktop.
Item {
    id: root

    property bool on: true
    property bool play: true
    property real t: 0
    // Left out, so is its note.
    property string name: ""
    // Its size against the arch's.
    property real mag: 1
    // The portrait is at the top: the box keeps below it.
    property bool low: false
    readonly property vector4d box: Qt.vector4d(glass.x, glass.y, glass.width, glass.height)
    readonly property real cut: glass.cut
    readonly property real leg: glass.leg

    Item {
        id: glass
        // A new place every five seconds, reached in one; worked out from
        // the clock, so nothing animates in between.
        readonly property real leg: root.t / 5
        readonly property real k: {
            const u = Math.min(1, (glass.leg % 1) * 5);
            return u * u * (3 - 2 * u);
        }
        function spot(n, a) {
            const v = Math.sin((n + 1) * a) * 43758.5453;
            return v - Math.floor(v);
        }
        function between(a) {
            const n = Math.floor(glass.leg);
            return glass.spot(n - 1, a) + (glass.spot(n, a) - glass.spot(n - 1, a)) * glass.k;
        }
        readonly property bool held: look.hovered
        // The plate is cut anew every time it comes into view; then the
        // box opens.
        property real cut: 1
        readonly property bool seen: root.on && root.play && root.visible
        readonly property real wide: Math.max(0, Math.min(1, (glass.cut - 0.8) * 5))
        onSeenChanged: {
            if (!glass.seen || Theme.k <= 0)
                return;
            glass.cut = 0;
            cutting.restart();
        }
        NumberAnimation {
            id: cutting
            target: glass
            property: "cut"
            to: 1
            duration: Math.max(1, 1900 * Theme.k)
            easing.type: Easing.InOutSine
        }
        // What the box reads out: who, and how the machine is.
        // On the desktop it stands in every picture of your screen: no ID.
        readonly property var notes: (root.name !== "" ? [[root.name, "ID " + Profile.id]] : []).concat([[I18n.t("uptime"), Sys.formatUptime(Sys.uptime)], [I18n.t("cpu"), Math.round(Sys.cpu * 100) + "%"], [I18n.t("ram"), Sys.formatBytes(Sys.memUsed, true)]])
        readonly property var note: glass.notes[Math.abs(Math.floor(glass.leg)) % glass.notes.length]
        width: Math.round((46 + 26 * glass.between(3.17)) * root.mag * glass.wide)
        height: Math.round((40 + 30 * glass.between(7.71)) * root.mag * glass.wide)
        x: Math.round(Math.max(4, Math.min(root.width - width - 4, glass.held ? look.point.position.x - width / 2 : 8 + (root.width - width - 16) * glass.between(12.9898))))
        y: Math.round(Math.max(4 + 12 * root.mag, Math.min(root.height - height - 4 - (root.mag > 1 ? 12 * root.mag : 0), glass.held ? look.point.position.y - height / 2 : (root.low ? 0.36 * root.height : 14) + (root.height * 0.60 - height) * glass.between(78.233))))

        // Its tag above and the reading under it, as on Ryoku's pages.
        Rectangle {
            visible: root.on && glass.wide > 0.98
            y: -height
            width: Math.min(tag.implicitWidth + 6, root.width - glass.x - 4)
            height: Math.round(11 * root.mag)
            color: "#CDC4BA"
            Txt {
                id: tag
                x: 3
                width: parent.width - 6
                anchors.verticalCenter: parent.verticalCenter
                text: glass.note[0]
                mono: true
                font.pixelSize: Math.round(8 * root.mag)
                weight: Font.DemiBold
                color: "#050505"
                elide: Text.ElideRight
            }
        }
        Rectangle {
            visible: root.on && glass.wide > 0.98
            y: glass.height
            width: Math.min(reading.implicitWidth + 6, root.width - glass.x - 4)
            height: Math.round(11 * root.mag)
            color: "#000000"
            Txt {
                id: reading
                x: 3
                width: parent.width - 6
                anchors.verticalCenter: parent.verticalCenter
                text: glass.note[1]
                mono: true
                font.pixelSize: Math.round(8 * root.mag)
                color: "#CDC4BA"
                elide: Text.ElideRight
            }
        }
    }
    HoverHandler {
        id: look
        enabled: root.on
    }
}
