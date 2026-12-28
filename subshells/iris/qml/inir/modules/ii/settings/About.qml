import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.modules.common.functions
import inir.services
import inir.host

ContentPage {
    settingsPageIndex: 13
    settingsPageName: Translation.tr("About")

    SettingsCardSection {
        expanded: true
        icon: "computer"
        title: Translation.tr("System")

        SettingsGroup {
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 20
                Layout.topMargin: 10
                Layout.bottomMargin: 10

                Item {
                    width: 64
                    height: 64

                    Image {
                        id: distroIconImage

                        anchors.fill: parent
                        sourceSize.width: 64
                        sourceSize.height: 64
                        source: Host.shellPath(`assets/icons/${SystemInfo.distroIcon}.svg`)
                        fillMode: Image.PreserveAspectFit
                        visible: false
                    }

                    MultiEffect {
                        anchors.fill: distroIconImage
                        source: distroIconImage
                        colorization: 1
                        colorizationColor: Appearance.colors.colPrimary
                        visible: distroIconImage.status === Image.Ready
                    }

                    MaterialSymbol {
                        anchors.centerIn: parent
                        visible: distroIconImage.status !== Image.Ready
                        text: "computer"
                        iconSize: 64
                        color: Appearance.colors.colPrimary
                    }

                }

                ColumnLayout {
                    Layout.alignment: Qt.AlignVCenter

                    StyledText {
                        text: SystemInfo.distroName || "Linux"
                        font.pixelSize: Appearance.font.pixelSize.title
                    }

                    StyledText {
                        visible: SystemInfo.homeUrl && SystemInfo.homeUrl.length > 0
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colPrimary
                        text: SystemInfo.homeUrl ? `<a href="${SystemInfo.homeUrl}">${SystemInfo.homeUrl}</a>` : ""
                        linkColor: Appearance.colors.colPrimary
                        textFormat: Text.StyledText
                        onLinkActivated: (link) => {
                            return Qt.openUrlExternally(link);
                        }

                        PointingHandLinkHover {
                        }

                    }

                }

            }

            Flow {
                Layout.fillWidth: true
                spacing: 5

                RippleButtonWithIcon {
                    visible: SystemInfo.documentationUrl && SystemInfo.documentationUrl.length > 0
                    materialIcon: "auto_stories"
                    mainText: Translation.tr("Documentation")
                    onClicked: Qt.openUrlExternally(SystemInfo.documentationUrl)
                }

                RippleButtonWithIcon {
                    visible: SystemInfo.supportUrl && SystemInfo.supportUrl.length > 0
                    materialIcon: "support"
                    mainText: Translation.tr("Help & Support")
                    onClicked: Qt.openUrlExternally(SystemInfo.supportUrl)
                }

                RippleButtonWithIcon {
                    visible: SystemInfo.bugReportUrl && SystemInfo.bugReportUrl.length > 0
                    materialIcon: "bug_report"
                    mainText: Translation.tr("Report a Bug")
                    onClicked: Qt.openUrlExternally(SystemInfo.bugReportUrl)
                }

            }

        }

    }

    SettingsCardSection {
        expanded: false
        icon: "deployed_code"
        title: "Shima"

        SettingsGroup {
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 20
                Layout.topMargin: 10
                Layout.bottomMargin: 10

                Rectangle {
                    width: 68
                    height: 68
                    radius: Appearance.rounding.normal
                    color: Appearance.colors.colLayer2

                    InirMark {
                        anchors.centerIn: parent
                        implicitSize: 40
                        ink: Appearance.colors.colOnLayer2
                        accent: Appearance.colors.colPrimary
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: _avatarFx.restart()
                    }

                    Text {
                        id: _avatarFxLabel
                        text: "\ud83e\udec3\ud83c\udffb"
                        font.pixelSize: Appearance.font.pixelSize.hugeass
                        anchors.centerIn: parent
                        visible: false
                        z: 10

                        SequentialAnimation {
                            id: _avatarFx
                            PropertyAction { target: _avatarFxLabel; property: "visible"; value: true }
                            PropertyAction { target: _avatarFxLabel; property: "scale"; value: 0 }
                            PropertyAction { target: _avatarFxLabel; property: "opacity"; value: 1 }
                            NumberAnimation { target: _avatarFxLabel; property: "scale"; to: 1.5; duration: 300; easing.type: Easing.OutBack }
                            NumberAnimation { target: _avatarFxLabel; property: "scale"; to: 1.0; duration: 200 }
                            PauseAnimation { duration: 800 }
                            ParallelAnimation {
                                NumberAnimation { target: _avatarFxLabel; property: "opacity"; to: 0; duration: 400 }
                                NumberAnimation { target: _avatarFxLabel; property: "scale"; to: 2.0; duration: 400 }
                            }
                            PropertyAction { target: _avatarFxLabel; property: "visible"; value: false }
                        }
                    }

                }

                ColumnLayout {
                    Layout.alignment: Qt.AlignVCenter

                    StyledText {
                        text: "Shima"
                        font.pixelSize: Appearance.font.pixelSize.title
                    }

                    RowLayout {
                        spacing: 6

                        StyledText {
                            text: "Ryoku " + ShellUpdates.localVersion
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: Appearance.colors.colSubtext
                        }

                        Rectangle {
                            visible: ShellUpdates.currentBranch.length > 0
                            implicitWidth: branchLabel.implicitWidth + 12
                            implicitHeight: branchLabel.implicitHeight + 4
                            radius: Appearance.rounding.small
                            color: ShellUpdates.isNonMainBranch
                                ? ColorUtils.transparentize(Appearance.colors.colTertiary, 0.8)
                                : ColorUtils.transparentize(Appearance.colors.colSubtext, 0.85)

                            StyledText {
                                id: branchLabel
                                anchors.centerIn: parent
                                text: ShellUpdates.currentBranch
                                font {
                                    pixelSize: Appearance.font.pixelSize.smallest
                                    family: Appearance.font.family.monospace
                                }
                                color: ShellUpdates.isNonMainBranch
                                    ? Appearance.colors.colTertiary
                                    : Appearance.colors.colSubtext
                            }
                        }
                    }

                    StyledText {
                        text: '<a href="https://github.com/snowarch/inir">' + Translation.tr("Based on iNiR by snowarch (https://github.com/snowarch/inir)") + '</a>'
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colPrimary
                        linkColor: Appearance.colors.colPrimary
                        textFormat: Text.StyledText
                        onLinkActivated: (link) => {
                            return Qt.openUrlExternally(link);
                        }

                        PointingHandLinkHover {
                        }

                    }

                }

            }

            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("iNiR is free and open source. If it is part of your day, sponsoring it helps it keep improving.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.small
                wrapMode: Text.WordWrap
            }

            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 10
                spacing: 5

                RippleButtonWithIcon {
                    materialIcon: "volunteer_activism"
                    mainText: Translation.tr("Support iNiR")
                    onClicked: Qt.openUrlExternally("https://github.com/sponsors/snowarch")
                }

                RippleButtonWithIcon {
                    materialIcon: "auto_stories"
                    mainText: Translation.tr("Documentation")
                    onClicked: Qt.openUrlExternally("https://inir.space/docs/")
                }

                RippleButtonWithIcon {
                    materialIcon: "bug_report"
                    mainText: Translation.tr("Issues")
                    onClicked: Qt.openUrlExternally("https://github.com/Ryoku-dev/ryostore/issues") // Ryoku: the port's own reports
                }

            }

        }

    }

    SettingsCardSection {
        expanded: false
        icon: "favorite"
        title: Translation.tr("Based on")

        SettingsGroup {
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 20
                Layout.topMargin: 10
                Layout.bottomMargin: 10

                Item {
                    width: 64
                    height: 64

                    Image {
                        id: end4Icon

                        anchors.fill: parent
                        sourceSize.width: 64
                        sourceSize.height: 64
                        source: Host.shellPath("assets/icons/illogical-impulse.svg")
                        fillMode: Image.PreserveAspectFit
                        visible: status === Image.Ready
                    }

                    MaterialSymbol {
                        anchors.centerIn: parent
                        visible: end4Icon.status !== Image.Ready
                        text: "favorite"
                        iconSize: 64
                        color: Appearance.colors.colPrimary
                    }

                }

                ColumnLayout {
                    Layout.alignment: Qt.AlignVCenter

                    StyledText {
                        text: "illogical-impulse"
                        font.pixelSize: Appearance.font.pixelSize.title
                    }

                    StyledText {
                        text: '<a href="https://github.com/end-4/dots-hyprland">https://github.com/end-4/dots-hyprland</a>'
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colPrimary
                        linkColor: Appearance.colors.colPrimary
                        textFormat: Text.StyledText
                        onLinkActivated: (link) => {
                            return Qt.openUrlExternally(link);
                        }

                        PointingHandLinkHover {
                        }

                    }

                }

            }

            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("This project is a fork of end-4's illogical-impulse, adapted for the Niri compositor.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.small
                wrapMode: Text.WordWrap
            }

        }

    }

}
