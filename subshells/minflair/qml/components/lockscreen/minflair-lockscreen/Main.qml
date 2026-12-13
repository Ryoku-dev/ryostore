// Minflair Lock: the item's lockscreen contribution. Ryoku's lock process loads
// it once inside each WlSessionLockSurface with `screen` and `lock`; PAM, the
// session lock and unlocking stay Ryoku's. It draws upstream's scene from
// Modules/LockScreen/LockScreen.qml (Background, ClockGroup, AuthBox) and signs
// in only through lock.authenticate(); upstream's WlSessionLock owner and its
// auth.py IPC controller are not used.
import QtQuick
import QtQuick.Layouts
import "../../../Core"
import "../../../Modules/LockScreen/Components"

FocusScope {
    id: root

    property var screen: null
    property var lock: null
    property string typedPassword: ""
    property bool authFailed: false
    property bool ready: false
    readonly property string lockState: root.lock ? root.lock.state : "idle"
    readonly property bool unlocking: root.lockState === "ok"

    focus: true
    Component.onCompleted: ready = true
    onLockStateChanged: {
        if (root.lockState === "failed")
            root.authFailed = true;
        else if (root.lockState === "busy" || root.lockState === "ok")
            root.authFailed = false;
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.bg
    }

    Background {
        id: bgRect

        anchors.fill: parent
        opacity: root.ready ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Constants.animExpressive
                easing.type: Easing.OutCubic
            }

        }

    }

    Item {
        id: mainContent

        anchors.fill: parent
        opacity: root.ready && !root.unlocking ? 1 : 0
        transform: [
            Translate {
                y: !root.ready ? 20 : (root.unlocking ? -40 : 0)

                Behavior on y {
                    NumberAnimation {
                        duration: Constants.animExpressive
                        easing.type: Easing.OutCubic
                    }

                }

            },
            Scale {
                origin.x: mainContent.width / 2
                origin.y: mainContent.height / 2
                xScale: !root.ready ? 0.98 : (root.unlocking ? 1.02 : 1)
                yScale: xScale

                Behavior on xScale {
                    NumberAnimation {
                        duration: Constants.animExpressive
                        easing.type: Easing.OutCubic
                    }

                }

            }
        ]

        ColumnLayout {
            id: centerGroup

            anchors.centerIn: parent
            anchors.verticalCenterOffset: -Constants.sizeLg
            spacing: Constants.size2Xl
            width: Math.min(parent.width - 48, 480)

            ClockGroup {
                id: clockGroup

                Layout.alignment: Qt.AlignHCenter
                opacity: root.ready ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Constants.animExpressive
                        easing.type: Easing.OutCubic
                    }

                }

                transform: Translate {
                    y: root.ready ? 0 : -20

                    Behavior on y {
                        NumberAnimation {
                            duration: Math.round(Constants.animExpressive * 1.1)
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.08
                        }

                    }

                }

            }

            AuthBox {
                id: authBox

                Layout.alignment: Qt.AlignHCenter
                opacity: root.ready ? 1 : 0
                backgroundItem: bgRect
                typedPassword: root.typedPassword
                authFailed: root.authFailed
                authenticating: root.lockState === "busy" || root.unlocking
                locked: !root.unlocking
                onPasswordChanged: (text) => {
                    root.typedPassword = text;
                    if (text.length > 0)
                        root.authFailed = false;

                }
                onSubmitPassword: (pwd) => {
                    if (root.lock)
                        root.lock.authenticate(pwd);

                }
                onClearRequested: () => {
                    root.typedPassword = "";
                    root.authFailed = false;
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: Constants.animSlow
                        easing.type: Easing.OutCubic
                    }

                }

                transform: Translate {
                    y: root.ready ? 0 : 24

                    Behavior on y {
                        NumberAnimation {
                            duration: Math.round(Constants.animExpressive * 1.1)
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.15
                        }

                    }

                }

            }

        }

        MouseArea {
            anchors.fill: parent
            z: -1
            onClicked: {
                root.typedPassword = "";
                root.authFailed = false;
                authBox.forceFocus();
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Constants.animNormal
                easing.type: Easing.OutCubic
            }

        }

    }

}
