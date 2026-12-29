import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../Core"
import "../../../Core/Components"
import "../../../Core/Services"
import "../Components"

AppContainer {
    id: root

    AppGroup {
        title: "Default Applications"
        icon: "star"

        ThemedSelect {
            id: playerSelect

            label: "Default Music Player"
            description: "Used by media widgets"
            model: MprisService.playerOptions
            currentIndex: Math.max(0, model.indexOf(SettingsService.musicPlayer))
            onActivated: (index) => {
                return MprisService.setDefaultPlayer(model[index]);
            }
            textMap: {
                const names = {
                };
                for (const id of model) names[id] = MprisService.getDisplayName(id)
                return names;
            }
            iconMap: {
                "spotify": "spotify",
                "youtube-music": "youtube",
                "mpd": "music",
                "kew": "music",
                "vlc": "music",
                "mpv": "music",
                "custom": "terminal"
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Constants.sizeMd
            visible: SettingsService.musicPlayer === "custom"

            ThemedTextField {
                Layout.fillWidth: true
                placeholderText: "Command to launch music player..."
                text: SettingsService.musicPlayerCommand
                onEditingFinished: {
                    SettingsService.musicPlayerCommand = text;
                }
            }

        }

        // Web search opens in the browser picked in Ryoku Settings.
        SettingRowTemplate {
            label: "Default Browser"
            description: "Used by launcher web search; set in Ryoku Settings"

            ThemedButton {
                text: "Open"
                onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "default-apps"])
            }

        }

    }

    AppGroup {
        title: "Launcher"
        icon: "rocket"

        SettingToggle {
            label: "Frequent apps first"
            description: "Show up to five frequently launched apps. Turning this off clears local counts."
            bindTarget: SettingsService
            bindProperty: "launcherFrequentApps"
        }

    }

    WeatherSettings {
    }

    AppGroup {
        title: "Quotes"
        icon: "quote"

        ThemedSelect {
            label: "Quote Category"
            description: "Used by quote widget"
            model: QuoteService.categories
            currentIndex: {
                let idx = model.indexOf(SettingsService.quoteCategory);
                return idx !== -1 ? idx : 0;
            }
            onActivated: (index) => {
                SettingsService.quoteCategory = model[index];
            }
        }

    }

    AppGroup {
        title: "GitHub Integration"
        icon: "github"
        showDividers: false

        ColumnLayout {
            Layout.fillWidth: true

            ThemedText {
                text: "GitHub Username"
            }

            ThemedTextField {
                Layout.fillWidth: true
                placeholderText: "octocat"
                text: SettingsService.githubUsername
                onEditingFinished: {
                    SettingsService.githubUsername = text;
                }
            }

        }

        ColumnLayout {
            Layout.fillWidth: true

            ThemedText {
                text: "GitHub Personal Access Token"
            }

            ThemedTextField {
                Layout.fillWidth: true
                placeholderText: "ghp_xxxxxxxxxxxxxxxxxxxx"
                isPassword: true
                text: SettingsService.githubToken
                onEditingFinished: {
                    SettingsService.githubToken = text;
                }
            }

        }

    }

}
