import QtQuick

// SparkFrost at the sign-in screen (SDDM). This file is kept plain on
// purpose: whatever goes wrong with the picture, it still asks for the
// password. The face itself is Door.qml; greeter/pack.py puts the two
// together with the lock screen's own files into a theme.
FocusScope {
    id: root

    width: 1920
    height: 1080
    focus: true

    // Set by Ryoku's sign-in host.
    property bool clock24h: true

    Rectangle {
        anchors.fill: parent
        color: "#050505"
    }
    Loader {
        id: face
        anchors.fill: parent
        focus: true
        source: "Door.qml"
        onLoaded: {
            face.item.clock24h = Qt.binding(() => root.clock24h);
            face.item.forceActiveFocus();
        }
        onStatusChanged: if (face.status === Loader.Error)
            face.source = "Plain.qml"
    }
    Connections {
        target: face.item
        ignoreUnknownSignals: true
        function onOther() {
            face.source = "Plain.qml";
        }
    }
    // Nobody to choose from: the one with a field for the name.
    Instantiator {
        id: listed
        model: userModel
        delegate: QtObject {}
    }
    Timer {
        interval: 700
        running: true
        onTriggered: if (listed.count === 0 && userModel.lastUser === "")
            face.source = "Plain.qml"
    }
}
