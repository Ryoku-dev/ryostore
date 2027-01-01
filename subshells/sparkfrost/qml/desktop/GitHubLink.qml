import QtQuick
import "../common"
import "../services"

// Linking a GitHub account: press, take the code, give it to GitHub's page;
// the card fills by itself. The gh program does it (GitHub.connect).
Column {
    id: root

    // In Settings the words are already beside it.
    property bool bare: false
    readonly property string at: GitHub.link
    spacing: 8

    Txt {
        id: big
        visible: root.at === "code"
        anchors.horizontalCenter: parent.horizontalCenter
        text: Privacy.on ? Privacy.dots : GitHub.code
        font.pixelSize: 30
        font.letterSpacing: 4
        weight: Font.DemiBold
        color: Theme.select
        Accessible.name: big.text
    }
    Txt {
        visible: text !== ""
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        font.pixelSize: 13
        color: Theme.text2
        text: root.at === "code" ? I18n.t("ghCodeDo") : root.at === "asking" ? I18n.t("ghAsking") : root.at === "failed" ? I18n.t("ghFailed") : root.at === "missing" ? I18n.t("ghMissing") : root.bare ? "" : I18n.t("ghNobody")
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8
        Btn {
            visible: root.at === "code"
            ends: false
            primary: true
            text: I18n.t("ghEnter")
            onClicked: GitHub.enterCode()
        }
        Btn {
            visible: root.at === "" || root.at === "failed" || root.at === "missing"
            ends: false
            primary: true
            text: I18n.t(root.at === "" ? "ghConnect" : "ghTryAgain")
            onClicked: GitHub.connect()
        }
        Btn {
            visible: root.at === "" && !root.bare
            ends: false
            text: I18n.t("ghJustName")
            onClicked: ShellState.openSettings("desk", "secGit")
        }
        Btn {
            visible: root.at !== ""
            ends: false
            text: I18n.t("ghGiveUp")
            onClicked: GitHub.giveUp()
        }
    }
}
