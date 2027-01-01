import QtQuick
import "../common"
import "../services"

// A sound: one of the shell's or one of yours, heard with a press. A song or a
// video of your own is added from the computer and stays in the list; the bin
// takes the copy out again.
Column {
    id: root

    property string value: "auto"
    property string label: ""
    property int volume: 70
    property int rise: 0
    signal picked(string value)

    spacing: 4
    readonly property bool own: root.value.startsWith("own:")

    Row {
        anchors.right: parent.right
        spacing: 8

        Stepper {
            anchors.verticalCenter: parent.verticalCenter
            width: 220
            label: root.label
            options: Sounds.choices.map(c => ({
                        value: c,
                        label: Sounds.nameOf(c)
                    }))
            current: root.value
            onPicked: v => {
                root.picked(v);
                // Heard at once, where the last one was being heard.
                if (Sounds.trying !== "")
                    Sounds.attempt(v, root.volume, root.rise);
            }
        }
        IconBtn {
            anchors.verticalCenter: parent.verticalCenter
            enabled: root.value !== "none"
            opacity: enabled ? 1 : 0.4
            icon: Sounds.trying === root.value ? "pause" : "play"
            active: Sounds.trying === root.value
            label: I18n.t(Sounds.trying === root.value ? "alStop" : "alTry")
            onClicked: Sounds.attempt(root.value, root.volume, root.rise)
        }
        IconBtn {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.own
            icon: "trash"
            iconSize: 16
            label: I18n.t("alForget")
            onClicked: {
                const gone = root.value;
                root.picked("auto");
                Sounds.drop(gone);
            }
        }
        Btn {
            anchors.verticalCenter: parent.verticalCenter
            ends: false
            icon: "music"
            text: I18n.t("alOwn")
            onClicked: Sounds.add(v => root.picked(v))
        }
    }
    Txt {
        anchors.right: parent.right
        visible: Sounds.told !== ""
        text: I18n.t(({
                none: "alNoPicker",
                big: "alTooBig"
            })[Sounds.told] ?? "alNotKept")
        font.pixelSize: 13
        color: Theme.critical
    }
    Component.onDestruction: if (Sounds.trying !== "")
        Sounds.attempt("", 0, 0)
}
