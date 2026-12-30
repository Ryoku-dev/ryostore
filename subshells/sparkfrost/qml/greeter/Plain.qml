import QtQuick

// A name and a password, should the painted face not load.
FocusScope {
    id: root

    property bool clock24h: true
    focus: true

    Column {
        anchors.centerIn: parent
        spacing: 16

        TextInput {
            id: who
            width: 340
            horizontalAlignment: TextInput.AlignHCenter
            text: userModel.lastUser
            color: "#CDC4BA"
            font.pixelSize: 20
            KeyNavigation.tab: word
        }
        Rectangle {
            width: 340
            height: 48
            color: "#12110f"
            border.color: "#6E675F"
            TextInput {
                id: word
                anchors.fill: parent
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                focus: true
                echoMode: TextInput.Password
                color: "#E6DED4"
                font.pixelSize: 18
                KeyNavigation.tab: who
                onAccepted: sddm.login(who.text, word.text, Math.max(0, sessionModel.lastIndex))
            }
        }
        Text {
            id: said
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#fbb315"
            font.pixelSize: 15
        }
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            word.text = "";
            said.text = "✕";
            word.forceActiveFocus();
        }
    }
}
