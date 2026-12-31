pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Controls
import inir.modules.common
import inir.modules.common.widgets
import inir.services
import inir.services.network
import inir.modules.common.pill

/**
 * The login of a WPA2/WPA3-Enterprise network under its row: who you are, and the
 * rest behind More options. The access point's own form holds what is typed, so a
 * rescan loses nothing.
 */
Column {
    id: root

    property real s: 1
    required property WifiAccessPoint network
    readonly property WifiSignIn form: root.network ? root.network.signIn : null

    leftPadding: 10 * root.s
    rightPadding: 10 * root.s
    bottomPadding: 6 * root.s
    spacing: 2 * root.s

    readonly property real lane: root.width - root.leftPadding - root.rightPadding

    function submit() {
        Network.signIn(root.network);
    }

    Keys.onEscapePressed: Network.cancelWifi(root.network)

    component Word: Item {
        id: word
        property string text: ""
        property bool lit: false
        signal clicked()
        width: wordLabel.implicitWidth
        height: 26 * root.s
        opacity: word.enabled ? 1 : 0.45
        activeFocusOnTab: word.enabled
        Keys.onReturnPressed: word.clicked()
        Keys.onSpacePressed: word.clicked()
        Accessible.role: Accessible.Button
        Accessible.name: word.text

        Text {
            id: wordLabel
            anchors.verticalCenter: parent.verticalCenter
            text: word.text
            color: word.lit ? PillTheme.vermLit : wordArea.containsMouse || word.activeFocus ? PillTheme.cream : PillTheme.subtle
            font.family: PillTheme.font
            font.pixelSize: 11.5 * root.s
            font.weight: word.lit ? Font.DemiBold : Font.Medium
            font.underline: word.activeFocus
        }

        MouseArea {
            id: wordArea
            anchors.fill: parent
            anchors.margins: -4 * root.s
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: word.clicked()
        }
    }

    component Entry: Column {
        id: entry
        required property var modelData
        readonly property string kind: entry.modelData.kind
        width: root.lane
        visible: entry.modelData.shown

        // The options appear between the fields and the keys: go on from the last field.
        Connections {
            target: root.form
            function onMoreChanged() {
                if (root.form && entry.modelData === root.form.first)
                    field.take();
            }
        }

        Item {
            visible: entry.kind !== "choice"
            width: parent.width
            height: 30 * root.s

            TextField {
                cursorDelegate: TextCursor {}
                id: field
                QQC.ContextMenu.menu: null
                QQC.ContextMenu.onRequested: position => TextEditMenu.open(field, position)
                anchors.left: parent.left
                anchors.right: browse.visible ? browse.left : parent.right
                anchors.rightMargin: browse.visible ? 8 * root.s : 0
                anchors.verticalCenter: parent.verticalCenter
                background: null
                padding: 0
                color: PillTheme.cream
                font.family: PillTheme.font
                font.pixelSize: 11.5 * root.s
                echoMode: entry.kind === "secret" ? TextInput.Password : TextInput.Normal
                text: entry.modelData.value
                placeholderText: entry.modelData.placeholder
                placeholderTextColor: PillTheme.faint
                selectByMouse: true
                selectionColor: PillTheme.verm
                onTextEdited: entry.modelData.value = text
                onAccepted: root.submit()
                Component.onCompleted: if (root.form && entry.modelData === root.form.first) Qt.callLater(field.take)
                function take() {
                    field.forceActiveFocus();
                    field.selectAll();
                }
            }

            GlyphIcon {
                id: browse
                visible: entry.kind === "file"
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 14 * root.s
                height: 14 * root.s
                name: "folder"
                color: browseArea.containsMouse || browse.activeFocus ? PillTheme.cream : PillTheme.vermLit
                stroke: 1.8
                activeFocusOnTab: visible
                Keys.onReturnPressed: Network.chooseSignInFile(entry.modelData)
                Keys.onSpacePressed: Network.chooseSignInFile(entry.modelData)
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Choose a certificate")

                MouseArea {
                    id: browseArea
                    anchors.fill: parent
                    anchors.margins: -6 * root.s
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Network.chooseSignInFile(entry.modelData)
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: field.activeFocus ? PillTheme.vermDim : PillTheme.hair
            }
        }

        Text {
            visible: entry.kind === "choice"
            topPadding: 6 * root.s
            text: entry.modelData.label
            color: PillTheme.faint
            font.family: PillTheme.font
            font.pixelSize: 10.5 * root.s
            font.weight: Font.Medium
        }

        SettingsSeg {
            visible: entry.kind === "choice"
            s: root.s
            flushLeft: true
            options: entry.modelData.options
            value: entry.modelData.value
            onPicked: value => entry.modelData.value = value
            activeFocusOnTab: true
            function step(by) {
                const next = options[options.findIndex(option => option.value === value) + by];
                if (next)
                    picked(next.value);
            }
            Keys.onLeftPressed: step(-1)
            Keys.onRightPressed: step(1)
        }
    }

    Text {
        visible: text.length > 0
        width: root.lane
        wrapMode: Text.Wrap
        text: root.form ? root.form.error : ""
        color: PillTheme.vermLit
        font.family: PillTheme.font
        font.pixelSize: 10.5 * root.s
    }

    Repeater {
        model: root.form ? root.form.basics : []
        Entry {}
    }

    Repeater {
        model: root.form && root.form.more ? root.form.extras : []
        Entry {}
    }

    Item {
        width: root.lane
        height: 30 * root.s

        Word {
            visible: root.form !== null && !root.form.more
            anchors.verticalCenter: parent.verticalCenter
            text: Translation.tr("More options")
            onClicked: root.form.more = true
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 16 * root.s

            Word {
                text: Translation.tr("Cancel")
                onClicked: Network.cancelWifi(root.network)
            }

            Word {
                text: Translation.tr("Connect")
                lit: true
                enabled: root.form !== null && root.form.ready
                onClicked: root.submit()
            }
        }
    }
}
