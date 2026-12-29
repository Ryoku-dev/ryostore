import QtQuick

// A section header: a dark strip with a small gold diamond, a muted-gold
// label and a rule that runs to the edge, or up to a gold action on the
// right ("Mixer ›"). With its panel it rises into place, the diamond turns
// in and the rule draws out from the label, `order` stagger steps late.
Item {
    id: root

    property string text: ""
    property string kana: ""
    property string action: ""
    property int order: 0

    signal actionClicked

    implicitHeight: 22

    function play() {
        if (Theme.k <= 0)
            return;
        strip.opacity = 0.002;
        strip.y = 6;
        gem.rotation = -135;
        rule.scale = 0;
        intro.restart();
    }

    Component.onCompleted: root.play()

    Connections {
        target: ShellState
        function onPanelEpochChanged() {
            root.play();
        }
    }

    Item {
        id: strip
        width: root.width
        height: root.height

        // The strip fades out along the rule, so the scene shows through.
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: Theme.alpha(Theme.strip, 0.85)
                }
                GradientStop {
                    position: 0.75
                    color: Theme.alpha(Theme.strip, 0)
                }
            }
        }
        // A point of light runs along the rule every few seconds.
        Rectangle {
            readonly property real u: pulse.on ? AmbientClock.flashAt(pulse.t, 6.5, 1.6, (root.order * 0.377 + 0.11) % 1) : -1
            visible: u >= 0
            x: rule.x + rule.width * u - width
            anchors.verticalCenter: parent.verticalCenter
            width: 46
            height: 1
            opacity: Math.sin(Math.max(0, u) * Math.PI)
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 1
                    color: Theme.select
                }
            }
        }
        Pulse {
            id: pulse
            anchors.fill: parent
        }
        Rectangle {
            id: gem
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 5
            height: 5
            rotation: 45
            antialiasing: true
            color: Theme.gold
        }
        Row {
            id: labels
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: root.text
                color: Theme.gold
                weight: Font.Medium
                font.pixelSize: 12
                font.letterSpacing: 0.4
            }
            Txt {
                visible: root.kana !== "" && Theme.cjk
                anchors.verticalCenter: parent.verticalCenter
                text: root.kana
                color: Theme.alpha(Theme.gold, 0.6)
                font.pixelSize: 11
            }
        }
        Rule {
            id: rule
            x: labels.x + labels.implicitWidth + 12
            width: Math.max(0, (act.visible ? act.x - 10 : root.width - 8) - x)
            anchors.verticalCenter: parent.verticalCenter
            transformOrigin: Item.Left
            color: Theme.alpha(Theme.gold, 0.28)
            dotStart: false
        }

        Item {
            id: act
            visible: root.action !== ""
            anchors.right: parent.right
            anchors.rightMargin: 6
            width: actRow.implicitWidth + 6
            height: parent.height
            activeFocusOnTab: visible
            Accessible.role: Accessible.Button
            Accessible.name: root.action
            Keys.onReturnPressed: root.actionClicked()
            Keys.onSpacePressed: root.actionClicked()

            Row {
                id: actRow
                anchors.centerIn: parent
                spacing: 3

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.action
                    color: actMouse.containsMouse || act.activeFocus ? Theme.select : Theme.gold
                    weight: Font.Medium
                    font.pixelSize: 12
                }
                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronRight"
                    size: 12
                    stroke: 1.8
                    color: actMouse.containsMouse || act.activeFocus ? Theme.select : Theme.gold
                    transform: Translate {
                        x: actMouse.containsMouse ? 2 : 0

                        Behavior on x {
                            NumberAnimation {
                                duration: Theme.t200
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }
            MouseArea {
                id: actMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.actionClicked()
            }
        }
    }

    SequentialAnimation {
        id: intro

        PauseAnimation {
            duration: Theme.entrance(root.order)
        }
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                target: strip
                from: 0.002
                to: 1
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "y"
                target: strip
                from: 6
                to: 0
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "rotation"
                target: gem
                from: -135
                to: 45
                duration: Math.max(1, Theme.t500)
                easing.type: Easing.OutCubic
            }
            SequentialAnimation {
                PauseAnimation {
                    duration: Theme.t100
                }
                NumberAnimation {
                    property: "scale"
                    target: rule
                    from: 0
                    to: 1
                    duration: Math.max(1, Theme.t500)
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
