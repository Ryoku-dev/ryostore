import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "../../theme"
import "../../components"
import "../../services"
import "../../../config"

Item {
    id: root

    property int maxContentWidth: 480
    readonly property int contentWidth: Math.min(width, maxContentWidth)
    readonly property real sideMargin: Math.max(0, (width - contentWidth) / 2)

    // Ryoku: keys and providers are Rashin's (Ai talks to rashind). The panel
    // holds Rashin's connection only while it shows, not while Settings'
    // search indexes it headless.
    property bool holdingRashin: false
    readonly property bool showsRashin: visible
    onShowsRashinChanged: {
        if (showsRashin && !holdingRashin) {
            holdingRashin = true;
            Ai.hold();
        } else if (!showsRashin && holdingRashin) {
            holdingRashin = false;
            Ai.release();
        }
    }
    Component.onCompleted: {
        if (showsRashin) {
            holdingRashin = true;
            Ai.hold();
        }
    }
    Component.onDestruction: {
        if (holdingRashin)
            Ai.release();
    }

    // Upstream's provider names, as Rashin calls them; local Ollama is
    // Rashin's keyless "ollama-local".
    function rashinProvider(name) {
        if (name === "gemini")
            return "google";
        if (name === "ollama")
            return "ollama-local";
        return name;
    }

    Flickable {
        anchors.fill: parent
        contentHeight: contentColumn.implicitHeight + 40
        clip: true
        bottomMargin: 40

        ColumnLayout {
            id: contentColumn
            width: root.contentWidth
            x: root.sideMargin
            y: 20
            spacing: 24

            Text {
                text: I18n.t("ai.panel_title")
                font.family: Config.theme.font
                font.pixelSize: 24
                font.weight: Font.Bold
                color: Colors.overSurface
                Layout.fillWidth: true
                Layout.bottomMargin: 8
            }

            // Ryoku: where the keys go, and Rashin's state when it can't take them.
            StyledRect {
                Layout.fillWidth: true
                variant: "surface"
                radius: Styling.radius(8)
                implicitHeight: rashinCol.implicitHeight + 32

                ColumnLayout {
                    id: rashinCol
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    Text {
                        Layout.fillWidth: true
                        text: Ai.ready ? "The assistant runs on Rashin: keys saved here go to Rashin's providers." : Ai.statusText
                        wrapMode: Text.Wrap
                        font.family: Config.theme.font
                        font.pixelSize: 14
                        color: Colors.overSurface
                    }

                    Button {
                        id: openRashinButton
                        Layout.alignment: Qt.AlignRight
                        // when Rashin is up, the custom provider card below opens it
                        visible: !Ai.ready
                        text: Ai.openRashinLabel
                        hoverEnabled: true
                        leftPadding: 6
                        rightPadding: 6
                        topPadding: 4
                        bottomPadding: 4
                        onClicked: Ai.openRashin()
                        background: StyledRect {
                            variant: openRashinButton.down ? "overprimary" : (openRashinButton.hovered ? "primaryfocus" : "primary")
                            radius: Styling.radius(4)
                        }
                        contentItem: Text {
                            text: openRashinButton.text
                            color: Colors.overPrimary
                            font.family: Config.theme.font
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            // Providers
            Repeater {
                // Ryoku: no "minimax" row, Rashin has no MiniMax provider to hold its key.
                model: ["gemini", "openai", "anthropic", "mistral", "groq", "ollama"]
                delegate: StyledRect {
                    required property string modelData
                    readonly property string providerId: root.rashinProvider(modelData)
                    readonly property bool configured: Ai.hasKey(providerId)
                    // a row Rashin can't take right now does nothing, so it shows disabled
                    enabled: Ai.ready && Ai.providerKnown(providerId)
                    Layout.fillWidth: true
                    variant: "surface"
                    radius: Styling.radius(8)
                    
                    // We need a wrapper to give it a height based on content
                    implicitHeight: providerCol.implicitHeight + 32

                    ColumnLayout {
                        id: providerCol
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: modelData.charAt(0).toUpperCase() + modelData.slice(1)
                                font.family: Config.theme.font
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                color: Colors.overSurface
                                Layout.fillWidth: true
                            }
                            Text {
                                text: configured ? I18n.t("binds.key_configured") : I18n.t("binds.not_configured")
                                font.family: Config.theme.font
                                font.pixelSize: 12
                                color: configured ? Colors.success : Colors.outline
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            TextField {
                                visible: modelData !== "ollama"
                                id: keyInput
                                Layout.fillWidth: true
                                placeholderText: I18n.t("ai.enter_api_key")
                                echoMode: TextInput.Password
                                font.family: Config.theme.font
                                color: Colors.overSurface
                                padding: 6
                                
                                background: StyledRect {
                                    variant: "internalbg"
                                    radius: Styling.radius(4)
                                    border.width: keyInput.activeFocus ? 2 : 0
                                    border.color: Styling.srItem("primary")
                                    anchors.fill: parent
                                    anchors.leftMargin: -parent.padding
                                    anchors.rightMargin: -parent.padding
                                    anchors.topMargin: -parent.padding
                                    anchors.bottomMargin: -parent.padding
                                }
                            }
                            Button {
                                id: saveButton
                                text: modelData === "ollama" ? (configured ? "Configured" : "Enable") : I18n.t("common.save")
                                visible: modelData === "ollama" ? !configured : true
                                hoverEnabled: true
                                leftPadding: 6
                                rightPadding: 6
                                topPadding: 4
                                bottomPadding: 4
                                onClicked: {
                                    if (modelData === "ollama") {
                                        Ai.enableProvider(providerId, true)
                                    } else if (keyInput.text !== "") {
                                        Ai.setKey(providerId, keyInput.text)
                                        keyInput.text = ""
                                    }
                                }
                                background: StyledRect {
                                    variant: saveButton.down ? "overprimary" : (saveButton.hovered ? "primaryfocus" : "primary")
                                    radius: Styling.radius(4)
                                }
                                contentItem: Item {
                                    implicitWidth: saveButtonLabel.implicitWidth + saveButton.leftPadding + saveButton.rightPadding
                                    implicitHeight: saveButtonLabel.implicitHeight + saveButton.topPadding + saveButton.bottomPadding

                                    Text {
                                        id: saveButtonLabel
                                        text: saveButton.text
                                        color: Colors.overPrimary
                                        font.family: Config.theme.font
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        anchors.fill: parent
                                        anchors.leftMargin: saveButton.leftPadding
                                        anchors.rightMargin: saveButton.rightPadding
                                        anchors.topMargin: saveButton.topPadding
                                        anchors.bottomMargin: saveButton.bottomPadding
                                    }
                                }
                            }
                            Button {
                                id: clearButton
                                visible: configured
                                text: modelData === "ollama" ? "Disable" : I18n.t("common.clear")
                                leftPadding: 6
                                rightPadding: 6
                                topPadding: 4
                                bottomPadding: 4
                                onClicked: modelData === "ollama" ? Ai.enableProvider(providerId, false) : Ai.deleteKey(providerId)
                                background: StyledRect {
                                    variant: "error"
                                    radius: Styling.radius(4)
                                }
                                contentItem: Item {
                                    implicitWidth: clearButtonLabel.implicitWidth + clearButton.leftPadding + clearButton.rightPadding
                                    implicitHeight: clearButtonLabel.implicitHeight + clearButton.topPadding + clearButton.bottomPadding

                                    Text {
                                        id: clearButtonLabel
                                        text: clearButton.text
                                        color: Colors.overError
                                        font.family: Config.theme.font
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        anchors.fill: parent
                                        anchors.leftMargin: clearButton.leftPadding
                                        anchors.rightMargin: clearButton.rightPadding
                                        anchors.topMargin: clearButton.topPadding
                                        anchors.bottomMargin: clearButton.bottomPadding
                                    }
                                }
                            }
                        }
                    }
                }
            }
            
            // Custom Provider
            Text {
                text: I18n.t("ai.custom_provider")
                font.family: Config.theme.font
                font.pixelSize: 20
                font.weight: Font.Bold
                color: Colors.overSurface
                Layout.fillWidth: true
                Layout.topMargin: 16
                Layout.bottomMargin: 8
            }
            
            StyledRect {
                Layout.fillWidth: true
                variant: "surface"
                radius: Styling.radius(8)
                implicitHeight: customCol.implicitHeight + 32

                ColumnLayout {
                    id: customCol
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    // Ryoku: upstream's custom provider key, endpoint and cURL
                    // template are not carried. Rashin's router sends every
                    // request: OpenAI-compatible servers and their keys are
                    // added in Rashin, and a cURL template would run an
                    // arbitrary shell command for each message.
                    Text {
                        Layout.fillWidth: true
                        text: "Add an OpenAI-compatible server, or a key for any other provider, in Rashin's settings."
                        wrapMode: Text.Wrap
                        font.family: Config.theme.font
                        font.pixelSize: 14
                        color: Colors.overSurface
                    }

                    Button {
                        id: customOpenButton
                        Layout.alignment: Qt.AlignRight
                        text: Ai.openRashinLabel
                        hoverEnabled: true
                        leftPadding: 6
                        rightPadding: 6
                        topPadding: 4
                        bottomPadding: 4
                        onClicked: Ai.openRashin()
                        background: StyledRect {
                            variant: customOpenButton.down ? "overprimary" : (customOpenButton.hovered ? "primaryfocus" : "primary")
                            radius: Styling.radius(4)
                        }
                        contentItem: Text {
                            text: customOpenButton.text
                            color: Colors.overPrimary
                            font.family: Config.theme.font
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }
}
