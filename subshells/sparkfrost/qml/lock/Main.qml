import QtQuick
import "../common"

// SparkFrost's lock screen inside Ryoku's own lock (Ryoku Settings → Lock
// screen). Ryoku holds the screen and checks the password; this draws and
// passes on what was typed. Should it fail to load, Ryoku shows its own.
Item {
    id: root

    property var screen: null
    property var lock: null
    // "" is the edition chosen in the settings.
    property string edition: ""
    Component.onCompleted: if (root.edition !== "")
        Theme.only = root.edition
    // It has its field from the start; Ryoku gives it the keyboard.
    readonly property bool lockReady: true

    LockFace {
        id: face
        anchors.fill: parent
        focus: true
        user: root.lock?.user ?? ""
        phase: root.lock?.state ?? "idle"
        message: {
            const m = String(root.lock?.message ?? "");
            return m === "Wrong password" ? I18n.t("lockWrong") : m;
        }
        onEntered: password => root.lock?.authenticate(password)
        onBegan: shell.say("near")
        onPhaseChanged: if (face.phase === "ok")
            shell.say("ok")
    }
    Handover {
        id: shell
    }
}
