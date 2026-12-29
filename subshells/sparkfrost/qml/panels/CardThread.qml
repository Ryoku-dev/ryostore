pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "../common"
import "../services"

// Under Ryoku's card and what stands beside it, one thread from edge to
// edge with six even stars: the card's three doors, all of them Ryoku's
// (share, binder, Card Studio), then how the computer is doing (processor,
// memory, graphics card), each in a live ring. A click on those opens the
// panel with the rest. The graphics card is asked only while this is seen;
// one that sleeps when unused is left to sleep, and the last star is then
// the temperature.
Item {
    id: root

    implicitHeight: 66

    readonly property bool watching: root.visible && ShellState.panelOpen
    readonly property bool gpu: Gpu.available && !Gpu.dozes
    readonly property bool asking: root.watching && root.gpu
    onAskingChanged: Gpu.watch(root.asking)
    readonly property bool warm: root.watching && !root.gpu
    onWarmChanged: Thermals.watch(root.warm)
    Component.onDestruction: {
        if (root.asking)
            Gpu.watch(false);
        if (root.warm)
            Thermals.watch(false);
    }

    readonly property var nodes: [
        {
            icon: RyokuCard.share === "done" ? "check" : RyokuCard.share === "failed" ? "warning" : "arrowUpRight",
            text: I18n.t(RyokuCard.share === "done" ? "cardShared" : RyokuCard.share === "failed" ? "cardFailed" : "cardShare"),
            go: () => RyokuCard.copy()
        },
        {
            icon: "grid",
            text: I18n.t("cardBinder"),
            go: () => RyokuCard.binder()
        },
        {
            icon: "sliders",
            text: I18n.t("cardCustom"),
            go: () => RyokuCard.customise()
        },
        {
            icon: "cpu",
            panel: "thermals"
        },
        {
            icon: "memory",
            panel: "storage"
        },
        {
            icon: root.gpu ? "gpu" : "thermometer",
            panel: root.gpu ? "gpu" : "thermals"
        }
    ]
    function ratioOf(i) {
        if (i === 3)
            return Sys.cpu;
        if (i === 4)
            return Sys.memRatio;
        if (i === 5)
            return root.gpu ? Gpu.util : Thermals.barLimit > 0 ? Thermals.barValue / Thermals.barLimit : 0;
        return 0;
    }
    function textOf(i) {
        if (i === 5 && !root.gpu)
            return Thermals.barValue > 0 ? Math.round(Thermals.barValue) + "°" : "–";
        return I18n.t(["cpu", "ram", "gpu"][i - 3]) + " " + Math.round(root.ratioOf(i) * 100) + "%";
    }

    readonly property real cell: root.width / 6
    // It hangs a little between its ends, the same on both sides.
    function sag(x) {
        return 22 + 7 * Math.sin(x / root.width * Math.PI);
    }
    function strand(off) {
        const out = [];
        for (let i = 0; i <= 60; i++) {
            const x = root.width * i / 60;
            out.push(Qt.point(x, root.sag(x) + off * Math.cos((x / root.cell - 3) * Math.PI)));
        }
        return out;
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.alpha(Theme.text2, 0.55)
            strokeWidth: 1
            fillColor: "transparent"
            PathPolyline {
                path: root.strand(0)
            }
        }
        ShapePath {
            strokeColor: Theme.alpha(Theme.text2, 0.20)
            strokeWidth: 1
            fillColor: "transparent"
            PathPolyline {
                path: root.strand(5)
            }
        }
        ShapePath {
            strokeColor: Theme.alpha(Theme.gold, 0.18)
            strokeWidth: 1
            fillColor: "transparent"
            PathPolyline {
                path: root.strand(-5)
            }
        }
    }

    Repeater {
        model: 6

        delegate: Item {
            id: node
            required property int index
            readonly property bool live: node.index > 2
            readonly property string text: node.live ? root.textOf(node.index) : root.nodes[node.index].text
            readonly property bool hot: over.containsMouse || node.activeFocus
            x: node.index * root.cell
            width: root.cell
            height: root.height
            scale: over.pressed ? 0.95 : 1
            opacity: node.index === 0 && RyokuCard.share === "busy" ? 0.5 : 1
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: node.text
            Keys.onReturnPressed: node.go()
            Keys.onSpacePressed: node.go()
            function go() {
                const n = root.nodes[node.index];
                if (n.panel)
                    ShellState.toggle(n.panel, ShellState.panelScreen, -1);
                else
                    n.go();
            }
            Behavior on scale {
                NumberAnimation {
                    duration: Theme.t100
                }
            }

            Sigil {
                id: star
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.sag(node.x + node.width / 2) - radius
                radius: 15
                star: true
                icon: root.nodes[node.index].icon
                iconSize: 15
                hot: node.hot
            }
            // The reading, on the star's own ring.
            Shape {
                id: reading
                visible: node.live
                anchors.centerIn: star
                width: 34
                height: 34
                preferredRendererType: Shape.CurveRenderer
                readonly property real level: node.live ? Math.round(Math.max(0, Math.min(1, root.ratioOf(node.index))) * 50) / 50 : 0

                ShapePath {
                    strokeColor: node.hot ? Theme.select : Theme.gold
                    strokeWidth: 2
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: 17
                        centerY: 17
                        radiusX: 15
                        radiusY: 15
                        startAngle: -90
                        sweepAngle: Math.max(2, 359 * reading.level)
                    }
                }
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 49
                width: Math.min(implicitWidth, parent.width - 4)
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                text: node.text
                font.pixelSize: 12
                weight: Font.Medium
                color: node.hot ? Theme.select : Theme.text1
            }
            Ripple {
                id: ring
                size: 60
                color: Theme.khaki
            }
            MouseArea {
                id: over
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: m => {
                    ring.burst(m.x, m.y);
                    node.go();
                }
            }
        }
    }
}
