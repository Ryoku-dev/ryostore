import QtQuick
import "../common"

// The hour of the desktop clock, figure by figure: only what changes turns
// (hourturn.frag). While `shown` is false there is nothing, and what comes
// after comes the same way.
Row {
    id: root

    property string text: ""
    property int big: 90
    property color color: "white"
    property bool shown: true
    // False: every change is there at once.
    property bool turns: true
    property real fine: 1
    readonly property bool able: root.turns && Theme.k > 0 && GraphicsInfo.api !== GraphicsInfo.Software

    Repeater {
        // Counted from the end, so 9:59 and 10:00 keep their minutes in place.
        model: 5
        delegate: Item {
            id: cell
            required property int index
            readonly property string want: root.text.charAt(root.text.length - 5 + cell.index)
            readonly property string show: root.shown ? cell.want : ""
            property string old: ""
            property string fresh: ""
            property real k: 1
            property bool ready: false

            width: measure.text === "" ? 0 : measure.implicitWidth
            height: measure.implicitHeight
            Txt {
                id: measure
                visible: false
                text: cell.want
                elide: Text.ElideNone
                font.pixelSize: root.big
                weight: Font.Light
            }

            Component.onCompleted: {
                cell.ready = true;
                cell.turn();
            }
            onShowChanged: if (cell.ready)
                cell.turn()
            function turn() {
                turning.stop();
                // The old and the new one are both known before it is drawn.
                cell.k = 1;
                cell.old = cell.fresh;
                cell.fresh = cell.show;
                if (!root.able || cell.old === cell.fresh)
                    return;
                cell.k = 0;
                wait.duration = Math.round((cell.old === "" ? cell.index : cell.fresh === "" ? 0 : 4 - cell.index) * 70 * Theme.k);
                run.duration = Math.max(1, Math.round((cell.fresh === "" ? 420 : 950) * Theme.k));
                turning.start();
            }
            SequentialAnimation {
                id: turning
                PauseAnimation {
                    id: wait
                }
                NumberAnimation {
                    id: run
                    target: cell
                    property: "k"
                    from: 0
                    to: 1
                }
            }

            component Figure: Item {
                property alias text: one.text
                width: cell.width
                height: cell.height
                Txt {
                    id: one
                    elide: Text.ElideNone
                    font.pixelSize: root.big
                    weight: Font.Light
                    color: root.color
                }
            }
            Figure {
                id: before
                visible: cell.k < 1
                text: cell.old
            }
            Figure {
                id: after
                text: cell.fresh
            }
            Loader {
                active: cell.k < 1
                sourceComponent: ShaderEffect {
                    id: change
                    readonly property real room: 22
                    x: -change.room
                    y: 0
                    width: cell.width + 2 * change.room
                    height: cell.height
                    component Kept: ShaderEffectSource {
                        visible: false
                        width: change.width
                        height: change.height
                        sourceRect: Qt.rect(-change.room, 0, change.width, change.height)
                        textureSize: Qt.size(Math.ceil(change.width * root.fine), Math.ceil(change.height * root.fine))
                        hideSource: true
                    }
                    Kept {
                        id: keptOld
                        sourceItem: before
                    }
                    Kept {
                        id: keptNew
                        sourceItem: after
                    }
                    readonly property vector2d size: Qt.vector2d(width, height)
                    readonly property real k: cell.k
                    readonly property real kind: Theme.ryoku ? 1 : 0
                    readonly property real seed: cell.index * 7.3
                    readonly property color accent: Theme.accentLit
                    readonly property Item was: keptOld
                    readonly property Item now: keptNew
                    fragmentShader: Qt.resolvedUrl("../shaders/hourturn.frag.qsb")
                }
            }
        }
    }
}
