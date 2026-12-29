pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// One line of a song: its words light up one after another as it goes, and
// it drifts up and away when the next one comes.
Item {
    id: root

    property string text: ""
    property int size: 30
    property real most: 1200
    // How long it is sung, ms.
    property real span: 3000
    property bool halted: false

    readonly property var words: root.text.split(/\s+/).filter(w => w !== "")
    property real g: 0
    property real gone: 0

    width: flow.width
    height: flow.height
    opacity: Math.min(1, root.g * 8 + 0.01) * (1 - root.gone)
    transform: Translate {
        y: (1 - Math.min(1, root.g * 8)) * 16 - root.gone * 26
    }

    // Words come about three a second; a long pause after them is not theirs.
    Component.onCompleted: {
        if (Theme.k <= 0) {
            root.g = 1;
            return;
        }
        sing.duration = Math.max(350, Math.min(root.span > 0 ? root.span * 0.92 : 1e9, root.words.length * 420 + 300));
        sing.start();
    }
    onHaltedChanged: if (sing.running)
        sing.paused = root.halted
    NumberAnimation {
        id: sing
        target: root
        property: "g"
        from: 0
        to: 1
    }
    function leave() {
        if (Theme.k <= 0)
            return root.over();
        away.start();
    }
    signal over
    NumberAnimation {
        id: away
        target: root
        property: "gone"
        from: 0
        to: 1
        duration: Math.max(1, Math.round(380 * Theme.k))
        easing.type: Easing.InCubic
        onFinished: root.over()
    }

    TextMetrics {
        id: gap
        font.family: Theme.sans
        font.pixelSize: root.size
        text: " "
    }
    // Centred rows of words: measured first, so nothing moves as they light.
    Column {
        id: flow
        readonly property var rows: {
            const out = [[]];
            let w = 0;
            for (let i = 0; i < root.words.length; i++) {
                const one = measure.advanceWidth(root.words[i]);
                if (w > 0 && w + gap.advanceWidth + one > root.most) {
                    out.push([]);
                    w = 0;
                }
                out[out.length - 1].push({
                    word: root.words[i],
                    at: i
                });
                w += one + gap.advanceWidth;
            }
            return out;
        }
        FontMetrics {
            id: measure
            font.family: Theme.sans
            font.pixelSize: root.size
            font.weight: Font.DemiBold
        }
        Repeater {
            model: flow.rows
            delegate: Row {
                id: line
                required property var modelData
                anchors.horizontalCenter: parent?.horizontalCenter
                spacing: gap.advanceWidth
                Repeater {
                    model: line.modelData
                    delegate: Txt {
                        id: word
                        required property var modelData
                        readonly property real lit: Math.max(0, Math.min(1, root.g * (root.words.length + 0.6) - word.modelData.at))
                        text: word.modelData.word
                        elide: Text.ElideNone
                        font.pixelSize: root.size
                        weight: Font.DemiBold
                        style: Text.Outline
                        styleColor: Theme.alpha(Theme.deepest, 0.85)
                        color: Qt.tint(Theme.text2, Theme.alpha(Theme.select, word.lit))
                        opacity: 0.45 + 0.55 * word.lit
                        transform: Translate {
                            y: -3 * Math.sin(Math.PI * word.lit)
                        }
                    }
                }
            }
        }
    }
}
