import QtQuick

// The plugin's two mirrored sides of bars, easing towards `values` on each advance(seconds).
Item {
    id: root

    property var values: []
    property color primaryColor
    property color secondaryColor
    property real rounding: 0
    property real spacing: 0
    property real centerGap: 0.2
    property int animationDuration: 200
    readonly property bool settled: _settled

    property bool _settled: true
    property var _shown: []
    readonly property real _side: width * (1 - centerGap) / 2
    readonly property real _slot: _side / Math.max(1, _shown.length)

    function advance(dt: real): void {
        if (_settled || !_shown.length)
            return;
        const alpha = 1 - Math.exp(-dt * 3000 / animationDuration);
        let settled = true;
        _shown = _shown.map((v, i) => {
            const diff = values[i] - v;
            if (Math.abs(diff) <= 0.001)
                return values[i];
            settled = false;
            return v + diff * alpha;
        });
        _settled = settled;
    }

    onValuesChanged: {
        if (_shown.length !== values.length)
            _shown = Array.from(values, (_, i) => _shown[i] ?? 0);
        _settled = false;
    }

    Repeater {
        model: root._shown.length * 2

        Rectangle {
            required property int index
            readonly property bool rightSide: index >= root._shown.length
            readonly property int slot: index % Math.max(1, root._shown.length)
            readonly property real value: Math.max(0, Math.min(1, root._shown[rightSide ? slot : root._shown.length - slot - 1] ?? 0))

            x: slot * root._slot + (rightSide ? root.width - root._side : 0)
            anchors.bottom: parent.bottom
            width: Math.max(0, root._slot - root.spacing)
            height: value * root.height * 0.4
            visible: height > 0
            topLeftRadius: Math.min(root.rounding, width / 2, height)
            topRightRadius: topLeftRadius

            // One gradient spans the tallest bar; a shorter one starts further down it.
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: root._mix(1 - value)
                }
                GradientStop {
                    position: 1
                    color: root.secondaryColor
                }
            }
        }
    }

    function _mix(t: real): color {
        const a = primaryColor, b = secondaryColor;
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t);
    }
}
