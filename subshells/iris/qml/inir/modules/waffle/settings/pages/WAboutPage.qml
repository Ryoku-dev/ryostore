pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir.host
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 10
    pageTitle: Translation.tr("About")
    pageIcon: "info"
    pageDescription: Translation.tr("Project information and links")
    
    Item {
        Layout.fillWidth: true
        implicitHeight: hero.implicitHeight
        readonly property Component mark: Component { InirMark { ink: "white"; accent: "white" } } // literal: the mask's coverage

        WHero {
            id: hero
            width: parent.width
            height: implicitHeight
            title: "Shima"
            facts: Translation.tr("Quickshell desktop shell for Ryoku")
            art: mascot.active ? null : parent.mark

            LText {
                Layout.fillWidth: true
                text: [ShellUpdates.localVersion ? "Ryoku " + ShellUpdates.localVersion : "",
                    CompositorService.isNiri ? "Niri" : CompositorService.isHyprland ? "Hyprland" : "",
                    "Qt 6"].filter(fact => fact.length > 0).join(" · ")
                kind: "caption"
                color: Lattice.textTertiary
            }
        }
        MascotImage {
            id: mascot
            anchors { right: parent.right; rightMargin: Lattice.space8; verticalCenter: parent.verticalCenter }
            width: Math.min(Lattice.s(180), hero.height)
            height: width
            surface: "about"
            pose: "about-confident"
        }
    }

    // Links
    WSettingsCard {
        title: Translation.tr("Links")
        icon: "open"
        
        WSettingsButton {
            label: Translation.tr("Support iNiR")
            description: Translation.tr("iNiR is free and open source. If it is part of your day, sponsoring it helps it keep improving.")
            icon: "heart"
            buttonText: Translation.tr("Open")
            onButtonClicked: Qt.openUrlExternally("https://github.com/sponsors/snowarch")
        }

        WSettingsButton {
            label: Translation.tr("GitHub Repository")
            description: Translation.tr("Based on iNiR by snowarch (https://github.com/snowarch/inir)")
            icon: "globe-search"
            buttonText: Translation.tr("Open")
            onButtonClicked: Qt.openUrlExternally("https://github.com/snowarch/inir")
        }

        WSettingsButton {
            label: Translation.tr("Documentation")
            description: "inir.space/docs"
            icon: "library"
            buttonText: Translation.tr("Open")
            onButtonClicked: Qt.openUrlExternally("https://inir.space/docs/")
        }
        
        WSettingsButton {
            label: Translation.tr("Quickshell Documentation")
            description: "quickshell.outfoxxed.me"
            icon: "globe-search"
            buttonText: Translation.tr("Open")
            onButtonClicked: Qt.openUrlExternally("https://quickshell.outfoxxed.me")
        }
    }
    
    // Credits
    WSettingsCard {
        title: Translation.tr("Credits")
        icon: "people"
        
        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 0
            Layout.rightMargin: 0
            Layout.bottomMargin: 6
            spacing: 12
            
            WText {
                Layout.fillWidth: true
                text: Translation.tr("Special thanks to the Quickshell and Niri communities.")
                wrapMode: Text.WordWrap
                font.pixelSize: Looks.font.pixelSize.normal
                color: Looks.colors.subfg
                lineHeight: 1.3
            }
        }
    }
    
    // System Info
    WSettingsCard {
        title: Translation.tr("System Info")
        icon: "info"
        
        WSettingsRow {
            label: Translation.tr("Config path")
            description: FileUtils.trimFileProtocol(Config.shellConfigPath)
            icon: "settings"
        }
        
        WSettingsRow {
            label: Translation.tr("Shell path")
            description: Host.shellPath("")
            icon: "folder"
        }
        
        WSettingsRow {
            label: Translation.tr("Panel family")
            description: Config.options?.panelFamily === "waffle" ? "Waffle (Windows 11)"
                : Config.options?.panelFamily === "iris" ? "Shima" : "ii (Material)"
            icon: "app-generic"
        }
    }
}
