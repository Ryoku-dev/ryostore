import QtQuick
import "../common"
import "../lock"

// The lock screen's face, asked by SDDM instead of the session: the same
// picture, with what only a sign-in needs under it: which desktop to start,
// who signs in when there is more than one, restart and shut down.
FocusScope {
    id: root

    property bool clock24h: true
    onClock24hChanged: Settings.o.clock24 = root.clock24h

    property int session: Math.max(0, sessionModel.lastIndex)
    property int person: Math.max(0, userModel.lastIndex)
    readonly property var who: people.count > 0 ? people.objectAt(Math.min(root.person, people.count - 1)) : null
    readonly property string desktop: desktops.count > 0 ? desktops.objectAt(Math.min(root.session, desktops.count - 1))?.label ?? "" : ""
    readonly property real k: face.k

    // A name not in the list has to be typed.
    readonly property bool partial: userModel.containsAllUsers === false || people.count === 0
    signal other

    focus: true
    onPersonChanged: face.clear()
    Component.onCompleted: Settings.o.clock24 = root.clock24h

    Instantiator {
        id: people
        model: userModel
        delegate: QtObject {
            required property var model
            readonly property string login: model.name ?? ""
            readonly property string label: model.realName || model.name || ""
        }
    }
    Instantiator {
        id: desktops
        model: sessionModel
        delegate: QtObject {
            required property var model
            readonly property string label: model.name ?? ""
        }
    }

    LockFace {
        id: face
        anchors.fill: parent
        focus: true
        // The name chosen in SparkFrost is that of the one who made this.
        user: Look.name !== "" && people.count < 2 ? Look.name : root.who?.label ?? userModel.lastUser
        onBegan: if (face.phase === "failed")
            face.phase = "idle"
        onEntered: password => {
            face.phase = "busy";
            sddm.login(root.who?.login || userModel.lastUser, password, root.session);
        }
    }
    Binding {
        target: Settings.o
        property: "mine"
        value: people.count < 2
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            face.message = I18n.t("lockWrong");
            face.phase = "failed";
        }
        function onLoginSucceeded() {
            face.phase = "ok";
        }
    }
    // No answer at all: it may be asked again.
    Timer {
        interval: 45000
        running: face.phase === "busy"
        onTriggered: face.phase = "idle"
    }

    component Way: Item {
        id: way
        property string text: ""
        property string icon: ""
        property bool still: false
        signal picked
        width: Math.max(150, words.implicitWidth + (way.icon !== "" ? 60 : 36))
        height: 40
        activeFocusOnTab: !way.still
        Accessible.role: Accessible.Button
        Accessible.name: way.text
        Keys.onReturnPressed: way.picked()
        Keys.onEnterPressed: way.picked()
        Keys.onSpacePressed: way.picked()

        Rectangle {
            anchors.fill: parent
            color: Theme.alpha(Theme.deepest, over.containsMouse && !way.still ? 0.86 : 0.66)
            border.width: 1
            border.color: Theme.alpha(way.activeFocus || over.containsMouse && !way.still ? Theme.select : Theme.khaki, way.activeFocus ? 0.9 : 0.35)
        }
        Row {
            anchors.centerIn: parent
            spacing: 10
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: way.icon !== ""
                name: way.icon
                size: 17
                color: words.color
            }
            Txt {
                id: words
                anchors.verticalCenter: parent.verticalCenter
                text: way.text
                font.pixelSize: 14
                color: over.containsMouse && !way.still ? Theme.select : Theme.text2
            }
        }
        MouseArea {
            id: over
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: way.still ? Qt.ArrowCursor : Qt.PointingHandCursor
            onClicked: {
                if (way.still)
                    return;
                way.picked();
                face.forceActiveFocus();
            }
        }
    }
    Row {
        id: ways
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 46 * root.k
        scale: root.k
        transformOrigin: Item.Bottom
        spacing: 14
        opacity: face.phase === "ok" ? 0 : 1

        Way {
            id: again
            width: 170
            visible: sddm.canReboot
            icon: "reboot"
            text: I18n.t("reboot")
            onPicked: sddm.reboot()
        }
        Way {
            visible: people.count > 1
            text: root.who?.label ?? ""
            onPicked: root.person = (root.person + 1) % people.count
        }
        Way {
            visible: root.partial
            text: I18n.t("lockOther")
            onPicked: root.other()
        }
        Way {
            visible: root.desktop !== ""
            still: desktops.count < 2
            text: root.desktop
            onPicked: root.session = (root.session + 1) % desktops.count
        }
        Way {
            id: off
            width: 170
            visible: sddm.canPowerOff
            icon: "power"
            text: I18n.t("shutdown")
            onPicked: sddm.powerOff()
        }
    }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: ways.top
        anchors.bottomMargin: 14 * root.k
        visible: keyboard.capsLock
        text: "Caps Lock"
        font.pixelSize: 14 * root.k
        color: Theme.warning
    }
}
