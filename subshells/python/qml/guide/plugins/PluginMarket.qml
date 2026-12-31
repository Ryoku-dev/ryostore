pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../"
import "../../reusables"

// Ryoku: upstream browses its list on its website and installs through a URL handler,
// which would change the system outside python. The same list is browsed here.
ColumnLayout {
    id: market

    required property var rootObj
    property var entries: []
    property string state: "loading"
    property string query: ""
    signal closed()

    readonly property var shown: {
        let q = query.trim().toLowerCase();
        return entries.filter(e => q === "" || [e.id, e.name, e.description, e.repo].concat(e.authors || [], e.tags || []).join("\n").toLowerCase().indexOf(q) >= 0);
    }

    function load() {
        state = "loading";
        PluginManager.marketplace(list => {
            market.entries = list || [];
            market.state = list ? "ready" : "failed";
        });
    }

    onVisibleChanged: if (visible) load()

    RowLayout {
        Layout.fillWidth: true
        spacing: market.rootObj.s(8)

        Text {
            Layout.fillWidth: true
            text: market.state === "loading" ? "Reading Serpantinum's plugin list..."
                : market.state === "failed" ? "The plugin list could not be read."
                : market.shown.length + (market.shown.length === 1 ? " plugin" : " plugins") + " on Serpantinum's list"
            color: ThemeBackend.text
            font.family: ThemeBackend.fontFamily
            font.pixelSize: market.rootObj.s(13)
            font.bold: true
        }

        ClickButton {
            visible: market.state === "failed"
            implicitHeight: market.rootObj.s(30)
            horizontalPadding: market.rootObj.s(12)
            buttonText: "Try again"
            textFontSize: market.rootObj.s(11)
            accentColor: ThemeBackend.surface1
            textColor: ThemeBackend.text
            cornerRadius: ThemeBackend.borderRadius
            onClicked: market.load()
        }

        ClickButton {
            implicitHeight: market.rootObj.s(30)
            horizontalPadding: market.rootObj.s(12)
            buttonText: "Back to installed"
            textFontSize: market.rootObj.s(11)
            accentColor: ThemeBackend.surface1
            textColor: ThemeBackend.text
            cornerRadius: ThemeBackend.borderRadius
            onClicked: market.closed()
        }
    }

    Text {
        Layout.fillWidth: true
        text: "These plugins are made by others and not checked by Ryoku. A plugin runs with your rights and can reach your files and the network. Nothing is installed until you say so."
        wrapMode: Text.WordWrap
        color: ThemeBackend.peach
        font.family: ThemeBackend.fontFamily
        font.pixelSize: market.rootObj.s(11)
    }

    Input {
        Layout.fillWidth: true
        implicitHeight: market.rootObj.s(32)
        text: market.query
        leadingIcon: "󰍉"
        showClearButton: true
        placeholderText: "Search plugins"
        baseColor: ThemeBackend.surface0
        accentColor: ThemeBackend.mauve
        textColor: ThemeBackend.text
        subTextColor: ThemeBackend.subtext0
        borderColor: Qt.alpha(ThemeBackend.surface2, 0.5)
        cornerRadius: ThemeBackend.borderRadius
        fontPixelSize: market.rootObj.s(11)
        onTextEdited: function(newText) { market.query = newText; }
        onCleared: market.query = ""
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: market.rootObj.s(6)
        boundsBehavior: Flickable.StopAtBounds
        model: market.shown

        delegate: Rectangle {
            id: row
            required property var modelData
            readonly property bool have: PluginManager.plugins.some(p => p.id === modelData.id)

            width: list.width
            implicitHeight: body.implicitHeight + market.rootObj.s(20)
            radius: ThemeBackend.borderRadius
            color: Qt.alpha(ThemeBackend.surface0, 0.5)

            RowLayout {
                id: body
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: market.rootObj.s(10)
                spacing: market.rootObj.s(8)

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: market.rootObj.s(2)

                    Text {
                        Layout.fillWidth: true
                        textFormat: Text.PlainText
                        text: row.modelData.name + "  •  " + (row.modelData.authors || []).join(", ") + "  •  v" + row.modelData.version
                        elide: Text.ElideRight
                        color: ThemeBackend.text
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: market.rootObj.s(12)
                        font.bold: true
                    }

                    Text {
                        Layout.fillWidth: true
                        textFormat: Text.PlainText
                        text: row.modelData.description || ""
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        color: ThemeBackend.subtext0
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: market.rootObj.s(11)
                    }
                }

                ClickButton {
                    implicitHeight: market.rootObj.s(30)
                    horizontalPadding: market.rootObj.s(10)
                    buttonText: "Source"
                    textFontSize: market.rootObj.s(11)
                    accentColor: ThemeBackend.surface1
                    textColor: ThemeBackend.text
                    cornerRadius: ThemeBackend.borderRadius
                    onClicked: Qt.openUrlExternally("https://github.com/" + row.modelData.repo + "/tree/" + row.modelData.commit)
                }

                ClickButton {
                    implicitHeight: market.rootObj.s(30)
                    horizontalPadding: market.rootObj.s(12)
                    enabled: !row.have && !PluginManager.busy
                    opacity: enabled ? 1.0 : 0.5
                    buttonText: row.have ? "Installed" : "Install"
                    textFontSize: market.rootObj.s(11)
                    accentColor: ThemeBackend.mauve
                    textColor: ThemeBackend.crust
                    cornerRadius: ThemeBackend.borderRadius
                    onClicked: PluginInstaller.open(row.modelData.id)
                }
            }
        }
    }
}
