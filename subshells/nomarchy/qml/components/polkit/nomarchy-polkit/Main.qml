// Nomarchy is based on Omarchy by 37signals LLC and Omarchy contributors, MIT.
// Ryoku adapter: the card of Omarchy's polkit plugin as Ryoku's polkit component.
// Ryoku's daemon stays the agent and runs PAM; this draws the Polkit service's
// state and sends back the answer or the cancel. PolkitModel.js and requester.py
// beside it are Omarchy's, unchanged.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import nomarchy.Commons
import nomarchy.Commons as Commons
import nomarchy.Ui
import shell.services as Ryoku
import "PolkitModel.js" as PolkitModel

PanelWindow {
    id: root

    property string fontFamily: Style.font.menuFamily
    property color accent: Commons.Color.polkit.accent
    property color background: Commons.Color.polkit.background
    property color foreground: Commons.Color.polkit.text
    property color borderColor: Commons.Color.polkit.border
    property color borderError: Commons.Color.polkit.borderError
    readonly property var borderSpec: Border.surfaceSpec("polkit", root.wrong ? "border-error" : "border", root.wrong ? root.borderError : root.borderColor, Math.max(1, Style.space(2)), "border-alpha")
    readonly property int cornerRadius: Style.cornerRadius
    readonly property int fieldHeight: Math.max(Style.space(42), Style.spacing.controlHeight)
    readonly property bool wrong: errorTimer.running || Ryoku.Polkit.refused
    readonly property bool fingerprintMode: Ryoku.Polkit.fingerprint !== ""
    readonly property int cardHeight: root.fieldHeight + Style.spacing.panelPadding * 2
    readonly property int cardWidth: root.fingerprintMode ? root.cardHeight : Math.min(Style.space(312), Math.max(Style.space(260), root.width - Style.gapsOut * 2))
    // The coding agent a pkexec prompt comes from, whose mark takes the padlock's place.
    property var agent: null
    property int shakeOffset: 0
    readonly property string labelProgram: PolkitModel.singleLine(PolkitModel.promptProgram(Ryoku.Polkit.message))
    readonly property string label: {
        const text = PolkitModel.authorizationLabel(Ryoku.Polkit.message, I18n.t, root.agent ? root.agent.name : "");
        return text !== "" ? text : I18n.t("polkit.authenticationNeeded");
    }

    screen: Ryoku.ShellState.forActive()?.modelData ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "omarchy-polkit"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    function refocus() {
        if (root.fingerprintMode || Ryoku.Polkit.refused)
            keys.forceActiveFocus();
        else
            input.forceActiveFocus();
    }

    function submit() {
        if (Ryoku.Polkit.refused) {
            Ryoku.Polkit.cancel();
        } else if (!Ryoku.Polkit.busy && !root.fingerprintMode) {
            Ryoku.Polkit.submit(input.text);
            input.text = "";
        }
    }

    function fail() {
        input.text = "";
        errorTimer.restart();
        shake.restart();
    }

    // Who asked, looked up afresh for every prompt: the card stays up between two.
    function identify() {
        root.agent = null;
        requester.running = false;
        if (root.labelProgram !== "") {
            requester.command = ["python3", String(Qt.resolvedUrl("requester.py")).replace("file://", ""), root.labelProgram];
            requester.running = true;
        }
    }

    Component.onCompleted: {
        root.refocus();
        root.identify();
    }
    onLabelProgramChanged: root.identify()
    onFingerprintModeChanged: Qt.callLater(root.refocus)

    Connections {
        target: Ryoku.Polkit
        // The same program asked for by another caller changes no text.
        function onAskedChanged() { root.identify(); }
        function onRefreshed() {
            if (Ryoku.Polkit.error !== "")
                root.fail();
            Qt.callLater(root.refocus);
        }
    }

    Process {
        id: requester
        stdout: StdioCollector { onStreamFinished: root.agent = PolkitModel.parseRequester(text) }
    }

    Timer { id: errorTimer; interval: 1200 }

    SequentialAnimation {
        id: shake
        NumberAnimation { target: root; property: "shakeOffset"; to: -8; duration: Style.duration(35); easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "shakeOffset"; to: 8; duration: Style.duration(50); easing.type: Easing.InOutQuad }
        NumberAnimation { target: root; property: "shakeOffset"; to: 0; duration: Style.duration(55); easing.type: Easing.OutQuad }
    }

    Rectangle {
        anchors.fill: parent
        color: Commons.Color.polkit.scrim
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.refocus()
    }

    BorderSurface {
        id: card
        shadowSection: "polkit"
        width: root.cardWidth
        height: root.cardHeight
        radius: root.cornerRadius
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: root.shakeOffset
        color: root.background
        borderSpec: root.borderSpec
        texture: Border.texture("polkit")
        padding: Style.spacing.panelPadding

        MouseArea { anchors.fill: parent; onClicked: root.refocus() }

        Item {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: Ryoku.Polkit.cancel()
            Keys.onReturnPressed: root.submit()
            Keys.onEnterPressed: root.submit()
        }

        OpticalGlyph {
            anchors.centerIn: parent
            width: Math.round(root.fieldHeight * 0.7)
            height: width
            visible: root.fingerprintMode
            text: "\udb80\ude37"
            fontFamily: root.fontFamily
            fontSize: width
            color: Ryoku.Polkit.fingerprint === "fail" ? Commons.Color.polkit.textError : root.accent
        }

        Row {
            visible: !root.fingerprintMode
            anchors.fill: parent
            anchors.topMargin: card.contentTopInset
            anchors.rightMargin: card.contentRightInset
            anchors.bottomMargin: card.contentBottomInset
            anchors.leftMargin: card.contentLeftInset
            spacing: Style.space(14)

            Item {
                width: Style.space(26)
                height: root.fieldHeight

                Image {
                    id: mark
                    anchors.centerIn: parent
                    width: Style.font.iconLarge
                    height: width
                    source: !root.agent ? "" : Qt.resolvedUrl("../../../plugins/agents/assets/" + root.agent.mark
                        + (root.agent.light && Util.luminance(root.background) >= 0.5 ? "-light.svg" : ".svg"))
                    sourceSize: Qt.size(width * 2, height * 2)
                    fillMode: Image.PreserveAspectFit
                    visible: status === Image.Ready
                }

                Text {
                    anchors.fill: parent
                    visible: !mark.visible
                    text: "\uf023"
                    color: root.wrong ? Commons.Color.polkit.textError : root.accent
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.iconLarge
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Item {
                width: parent.width - Style.space(40)
                height: root.fieldHeight

                TextInput {
                    id: input
                    anchors.fill: parent
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    selectByMouse: true
                    selectionColor: Util.alpha(root.accent, 0.45)
                    selectedTextColor: root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.iconLarge
                    echoMode: Ryoku.Polkit.echo ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "\u2022"
                    color: root.wrong ? Commons.Color.polkit.textError : root.foreground
                    readOnly: Ryoku.Polkit.busy || Ryoku.Polkit.refused || errorTimer.running
                    onAccepted: root.submit()
                    Keys.onEscapePressed: Ryoku.Polkit.cancel()
                }

                Text {
                    textFormat: Text.PlainText
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.wrong ? I18n.t("polkit.wrong") : Ryoku.Polkit.busy ? I18n.t("polkit.checking") : I18n.t("polkit.enterPassword")
                    color: root.wrong ? Commons.Color.polkit.textError : root.foreground
                    opacity: root.wrong ? 1 : 0.36
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.iconLarge
                    elide: Text.ElideRight
                    visible: input.text.length === 0
                }
            }
        }
    }

    CornerRectangle {
        width: Math.min(Math.ceil(Math.max(lines.labelWidth, lines.programWidth)) + Style.space(24), Math.max(0, root.width - Style.gapsOut * 2))
        height: Math.max(Style.space(28), lines.implicitHeight + Style.space(root.labelProgram !== "" ? 16 : 10))
        anchors.horizontalCenter: card.horizontalCenter
        anchors.bottom: card.top
        anchors.bottomMargin: Style.space(10)
        radius: root.cornerRadius
        color: root.background
        clip: true

        Column {
            id: lines
            readonly property real labelWidth: heading.implicitWidth
            readonly property real programWidth: program.visible ? program.implicitWidth : 0
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Style.space(12)
            anchors.rightMargin: Style.space(12)
            spacing: Style.space(3)

            Text {
                id: heading
                textFormat: Text.PlainText
                width: parent.width
                maximumLineCount: 1
                text: root.label
                color: root.foreground
                font.family: root.fontFamily
                font.pixelSize: root.labelProgram !== "" ? Style.font.body : Style.font.bodySmall
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideMiddle
            }

            Text {
                id: program
                textFormat: Text.PlainText
                width: parent.width
                maximumLineCount: 1
                visible: text !== ""
                text: root.labelProgram
                color: root.foreground
                opacity: 0.6
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideMiddle
            }
        }
    }

    CornerRectangle {
        width: Math.ceil(cancelText.implicitWidth) + Style.space(24)
        height: Math.max(Style.space(28), Math.ceil(cancelText.implicitHeight) + Style.space(10))
        anchors.horizontalCenter: card.horizontalCenter
        anchors.top: card.bottom
        anchors.topMargin: Style.space(10)
        radius: root.cornerRadius
        color: cancelMouse.containsMouse ? Qt.tint(root.background, Style.hoverFillFor(root.foreground, root.accent)) : root.background

        Text {
            id: cancelText
            textFormat: Text.PlainText
            anchors.centerIn: parent
            text: I18n.t("common.cancel")
            color: root.foreground
            opacity: cancelMouse.containsMouse ? 1.0 : 0.72
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
        }

        MouseArea {
            id: cancelMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Ryoku.Polkit.cancel()
        }
    }
}
