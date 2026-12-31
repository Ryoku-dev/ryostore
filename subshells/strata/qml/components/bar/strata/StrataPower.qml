import QtQuick
import shell.services as Ryoku

// Theme-harmonized Session & Power panel with 2-click confirmation on Reboot / Shut Down.
Column {
    id: pane
    required property var style
    property string output: ""
    property string armedId: ""
    signal closeTray()

    width: parent ? parent.width : 364
    spacing: 8

    opacity: 0
    property real enterOffset: 8
    transform: Translate {
        y: pane.enterOffset
        Behavior on y { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 200; easing.type: Easing.OutExpo } }
    }
    Behavior on opacity { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 180 } }
    Component.onCompleted: { opacity = 1; enterOffset = 0; }

    Item {
        width: parent.width; height: 22
        Text {
            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
            text: "Session & Power"
            color: pane.style.fg
            font { family: pane.style.fontSans; pixelSize: 15; weight: Font.Bold }
        }
        Text {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            text: pane.armedId ? "CONFIRM" : "READY"
            color: pane.armedId ? pane.style.error : pane.style.primary
            font { family: pane.style.fontMono; pixelSize: 9; weight: Font.Bold; letterSpacing: 0.9 }
        }
    }

    Repeater {
        model: [
            { id: "lock",     label: "Lock Screen", hint: "Immediate",   confirm: false },
            { id: "suspend",  label: "Suspend",     hint: "Sleep",       confirm: false },
            { id: "logout",   label: "Log Out",     hint: "End session", confirm: false },
            { id: "reboot",   label: "Reboot",      hint: "Restart PC",  confirm: true  },
            { id: "shutdown", label: "Shut Down",   hint: "Power off",   confirm: true  }
        ]

        Rectangle {
            id: pBtn
            required property var modelData
            readonly property bool armed: pane.armedId === modelData.id
            width: pane.width; height: 42; radius: pane.style.cardRadius
            color: armed
                ? Qt.alpha(pane.style.error, 0.22)
                : (pArea.containsMouse ? pane.style.accentWash(0.18) : pane.style.cardFill)
            border.width: armed ? 1 : pane.style.cardBorderWidth
            border.color: armed ? pane.style.error : (pArea.containsMouse ? Qt.alpha(pane.style.primary, 0.45) : pane.style.cardBorder)
            scale: pArea.pressed ? 0.97 : 1.0
            Behavior on color { enabled: !pane.style.reduceMotion; ColorAnimation { duration: 130 } }
            Behavior on scale { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 90 } }

            Row {
                anchors { left: parent.left; leftMargin: 13; verticalCenter: parent.verticalCenter }
                spacing: 8
                Rectangle {
                    width: 6; height: 6; radius: 3
                    anchors.verticalCenter: parent.verticalCenter
                    color: pBtn.armed ? pane.style.error : (pArea.containsMouse ? pane.style.primary : pane.style.wash(0.28))
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: pBtn.armed ? ("Confirm " + pBtn.modelData.label + "?") : pBtn.modelData.label
                    color: pBtn.armed ? pane.style.error : pane.style.fg
                    font { family: pane.style.fontSans; pixelSize: 13; weight: Font.DemiBold }
                }
            }

            Text {
                anchors { right: parent.right; rightMargin: 13; verticalCenter: parent.verticalCenter }
                text: pBtn.armed ? "Click again" : pBtn.modelData.hint
                color: pBtn.armed ? pane.style.error : pane.style.fgMuted
                font { family: pane.style.fontSans; pixelSize: 11 }
            }

            MouseArea {
                id: pArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: {
                    const act = pBtn.modelData.id;
                    if (pBtn.modelData.confirm && pane.armedId !== act) { pane.armedId = act; return; }
                    pane.closeTray();
                    if (act === "lock" || act === "suspend") {
                        if (Ryoku.SessionActions?.run) Ryoku.SessionActions.run(act);
                    } else {
                        if (Ryoku.ShellState?.askSessionAction) Ryoku.ShellState.askSessionAction(act, pane.output);
                        else if (Ryoku.SessionActions?.run) Ryoku.SessionActions.run(act);
                    }
                }
            }
        }
    }
}
