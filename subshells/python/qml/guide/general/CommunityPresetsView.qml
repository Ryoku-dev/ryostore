import QtQuick
import QtQuick.Layouts
import "../../"
import "../../reusables"
import "../../reusables/guide"

ColumnLayout {
    id: view
    required property var tab
    readonly property var rootObj: tab.rootObj

    readonly property bool active: tab.visible && visible
    readonly property int gridColumns: Math.min(2, Math.max(1, Math.floor(width / rootObj.s(260))))
    readonly property real tileWidth: Math.max(0, (width - rootObj.s(24) - rootObj.s(8) * (gridColumns - 1)) / gridColumns)

    Layout.fillWidth: true
    spacing: rootObj.s(8)

    function installedPreset(doc) {
        return Object.assign({ community: true }, doc);
    }

    readonly property var sortedInstalled: CommunityPresets.installed.slice().sort((x, y) => {
        let sx = CommunityPresets.starred[x.id] ? 0 : 1;
        let sy = CommunityPresets.starred[y.id] ? 0 : 1;
        return (sx - sy) || String(x.name || x.id).localeCompare(String(y.name || y.id));
    })

    onActiveChanged: {
        if (view.active) CommunityPresets.reloadInstalled();
    }

    Component.onCompleted: {
        if (view.active) CommunityPresets.reloadInstalled();
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: installedCol.implicitHeight + rootObj.s(24)
        radius: ThemeBackend.borderRadius
        color: installedGlass.active ? "transparent" : Qt.alpha(ThemeBackend.surface0, 0.4)

        GlassFill {
            id: installedGlass
            anchors.fill: parent
            radius: parent.radius
            tintColor: Qt.alpha(ThemeBackend.surface0, 0.4)
            tintAmount: 0.25
        }

        ColumnLayout {
            id: installedCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: rootObj.s(12)
            spacing: rootObj.s(10)

            RowLayout {
                Layout.fillWidth: true
                spacing: rootObj.s(8)

                Text {
                    Layout.fillWidth: true
                    text: I18n.t("guide.general.presets.community.installed", "Installed")
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: rootObj.s(14)
                    font.bold: true
                    color: ThemeBackend.text
                }

                ClickButton {
                    visible: CommunityPresets.installed.length > 0
                    implicitHeight: rootObj.s(28)
                    buttonText: I18n.t("guide.general.presets.community.browse_button", "Browse presets")
                    buttonIcon: "󰏌"
                    accentColor: ThemeBackend.surface1
                    textColor: ThemeBackend.text
                    cornerRadius: Math.min(ThemeBackend.borderRadius, rootObj.s(8))
                    horizontalPadding: rootObj.s(10)
                    iconFontSize: rootObj.s(13)
                    textFontSize: rootObj.s(11)
                    onTriggered: Qt.openUrlExternally(CommunityPresets.browseUrl)
                }
            }

            Grid {
                Layout.fillWidth: true
                columns: view.gridColumns
                rowSpacing: rootObj.s(8)
                columnSpacing: rootObj.s(8)
                visible: CommunityPresets.installed.length > 0

                Repeater {
                    model: view.sortedInstalled
                    delegate: CommunityPresetCard {
                        required property var modelData
                        rootObj: view.rootObj
                        tileWidth: view.tileWidth
                        title: modelData.name || modelData.id
                        subtitle: modelData.source === "file" ? I18n.t("guide.general.presets.community.from_file", "From a file") : (modelData.author ? I18n.t("guide.general.presets.community.by", { author: modelData.author.login }) : "")
                        previewSource: CommunityPresets.previewFile(modelData.id)
                        showStar: true
                        starred: CommunityPresets.starred[modelData.id] === true
                        onStarClicked: CommunityPresets.toggleStar(modelData.id)
                        onClicked: view.tab.requestApply(view.installedPreset(modelData))
                        dotColors: ["text", "blue", "mauve", "peach", "green", "red"].map(k => (modelData.palette && modelData.palette[k]) ? modelData.palette[k] : ThemeBackend[k])

                        DeleteButton {
                            size: rootObj.s(26)
                            accentColor: ThemeBackend.surface1
                            cornerRadius: Math.min(ThemeBackend.borderRadius, rootObj.s(8))
                            iconFontSize: rootObj.s(13)
                            onClicked: CommunityPresets.remove(modelData.id)
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: CommunityPresets.installed.length === 0
                spacing: rootObj.s(8)

                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: I18n.t("guide.general.presets.community.installed_empty", "No community presets installed yet")
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: rootObj.s(12)
                    color: ThemeBackend.subtext0
                }

                ClickButton {
                    Layout.alignment: Qt.AlignHCenter
                    implicitHeight: rootObj.s(30)
                    buttonText: I18n.t("guide.general.presets.community.browse_button", "Browse presets")
                    buttonIcon: "󰏌"
                    accentColor: ThemeBackend.mauve
                    textColor: ThemeBackend.crust
                    cornerRadius: Math.min(ThemeBackend.borderRadius, rootObj.s(8))
                    horizontalPadding: rootObj.s(14)
                    iconFontSize: rootObj.s(13)
                    textFontSize: rootObj.s(12)
                    onTriggered: Qt.openUrlExternally(CommunityPresets.browseUrl)
                }
            }
        }
    }

    // Ryoku: upstream installs a preset when the website hands its serpantinum:// link,
    // or a shared .serp.zip, to the URL handler it registers with the desktop. Ryoku does
    // not register handlers outside its own space, so the link or file is opened here.
    SettingsRow {
        rootObj: view.rootObj
        settingId: "presets_community_link"
        icon: "󰌹"
        title: I18n.t("guide.general.presets.community.link.title", "Open a preset link or file")
        description: I18n.t("guide.general.presets.community.link.desc", "Paste a preset's install link from the website, or pick a .serp.zip file someone shared")
        searchKeywords: "presets preset community link url install open file serp zip share"

        Input {
            id: linkInput
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: rootObj.s(200)
            Layout.preferredHeight: rootObj.s(32)
            placeholderText: I18n.t("guide.general.presets.community.link.placeholder", "Preset link")
            baseColor: ThemeBackend.surface0
            accentColor: ThemeBackend.mauve
            textColor: ThemeBackend.text
            subTextColor: ThemeBackend.subtext0
            borderColor: Qt.alpha(ThemeBackend.surface2, 0.6)
            cornerRadius: ThemeBackend.borderRadius
            fontPixelSize: rootObj.s(11)
            onAccepted: view.openLink()
        }

        ClickButton {
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: rootObj.s(32)
            buttonText: I18n.t("guide.general.presets.community.link.open", "Open")
            buttonIcon: "󰌹"
            accentColor: ThemeBackend.mauve
            textColor: ThemeBackend.crust
            cornerRadius: ThemeBackend.borderRadius
            horizontalPadding: rootObj.s(12)
            iconFontSize: rootObj.s(14)
            textFontSize: rootObj.s(12)
            onTriggered: view.openLink()
        }

        ClickButton {
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: rootObj.s(32)
            buttonText: I18n.t("guide.general.presets.community.link.file", "Choose file")
            buttonIcon: "󰋺"
            accentColor: ThemeBackend.surface0
            textColor: ThemeBackend.text
            cornerRadius: ThemeBackend.borderRadius
            horizontalPadding: rootObj.s(12)
            iconFontSize: rootObj.s(14)
            textFontSize: rootObj.s(12)
            onTriggered: view.tab.openPresetFile()
        }
    }

    function openLink() {
        if (CommunityPresets.openLink(linkInput.text)) linkInput.text = "";
        else linkInput.triggerShake();
    }
}
