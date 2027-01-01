import QtQuick
import "../common"

// An hour or a minute, large: the wheel, the arrows, a drag up or down and the
// keyboard turn it.
Item {
    id: root

    property int value: 0
    property int count: 24
    property string label: ""
    signal turned(int value)

    function by(n) {
        root.turned(((root.value + n) % root.count + root.count) % root.count);
    }
    implicitWidth: 74
    implicitHeight: 104
    activeFocusOnTab: true
    Accessible.role: Accessible.SpinBox
    Accessible.name: root.label + " " + root.value
    property string typed: ""
    Keys.onPressed: event => {
        const d = event.text;
        if (event.key === Qt.Key_Up)
            root.by(1);
        else if (event.key === Qt.Key_Down)
            root.by(-1);
        else if (/^[0-9]$/.test(d)) {
            const n = Number(root.typed + d);
            root.typed = n < root.count && root.typed.length < 2 ? root.typed + d : d;
            root.turned(Number(root.typed));
            forget.restart();
        } else
            return;
        event.accepted = true;
    }
    Timer {
        id: forget
        interval: 1200
        onTriggered: root.typed = ""
    }

    component Near: Txt {
        property int off: 0
        width: root.width
        height: 26
        horizontalAlignment: Text.AlignHCenter
        text: String(((root.value + off) % root.count + root.count) % root.count).padStart(2, "0")
        font.pixelSize: 15
        color: spot.containsMouse ? Theme.text2 : Theme.text3
    }
    Near {
        off: 1
    }
    Near {
        y: root.height - height
        off: -1
    }
    Rectangle {
        y: 26
        width: parent.width
        height: 52
        radius: Theme.rBtn
        color: Theme.alpha(Theme.deepest, 0.5)
        border.width: root.activeFocus ? 2 : 1
        border.color: root.activeFocus ? Theme.accent : spot.containsMouse ? Theme.gold : Theme.hairline
    }
    Txt {
        y: 26
        width: parent.width
        height: 52
        horizontalAlignment: Text.AlignHCenter
        text: String(root.value).padStart(2, "0")
        font.pixelSize: 34
        weight: Font.DemiBold
        color: Theme.text1
    }
    Notches {
        id: notches
    }
    MouseArea {
        id: spot
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        property real from: 0
        property bool pulled: false
        onPressed: m => {
            root.forceActiveFocus();
            spot.from = m.y;
            spot.pulled = false;
        }
        onPositionChanged: m => {
            const n = Math.trunc((m.y - spot.from) / 16);
            if (!spot.pressed || n === 0)
                return;
            spot.from += n * 16;
            spot.pulled = true;
            root.by(n);
        }
        onClicked: m => {
            if (!spot.pulled && m.y < 26)
                root.by(1);
            else if (!spot.pulled && m.y > 78)
                root.by(-1);
        }
        onWheel: w => {
            w.accepted = true;
            const n = notches.take(w);
            if (n !== 0)
                root.by(n);
        }
    }
}
