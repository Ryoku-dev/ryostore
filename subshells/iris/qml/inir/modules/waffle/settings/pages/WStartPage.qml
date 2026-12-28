pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 32
    pageTitle: Translation.tr("Start")
    pageIcon: "start-here"
    pageDescription: Translation.tr("Layout, columns, labels and size")

    WSettingsCard {
        title: Translation.tr("Start Menu")
        icon: "start-here"

        WSettingsRow {
            visible: !(Config.options?.enabledPanels ?? []).includes("wStartMenu")
            label: Translation.tr("Module currently disabled")
            icon: "info"
            description: Translation.tr("Enable Start Menu in Modules to show it on the desktop.")
        }

        WSettingsDropdown {
            label: Translation.tr("Size preset")
            icon: "options"
            description: Translation.tr("Choose the start menu size")
            currentValue: Config.options?.waffles?.startMenu?.sizePreset ?? "normal"
            options: [
                { value: "mini", displayName: Translation.tr("Mini") },
                { value: "compact", displayName: Translation.tr("Compact") },
                { value: "normal", displayName: Translation.tr("Normal") },
                { value: "large", displayName: Translation.tr("Large") },
                { value: "wide", displayName: Translation.tr("Wide") }
            ]
            onSelected: newValue => Config.setNestedValue("waffles.startMenu.sizePreset", newValue)
        }

        WSettingsDropdown {
            label: Translation.tr("Layout")
            icon: "apps"
            currentValue: Config.options?.waffles?.startMenu?.layout ?? "balanced"
            options: [
                { value: "balanced", displayName: Translation.tr("Balanced") },
                { value: "pinned", displayName: Translation.tr("Pinned only") },
                { value: "apps", displayName: Translation.tr("All apps") }
            ]
            onSelected: value => Config.setNestedValue("waffles.startMenu.layout", value)
        }

        WSettingsSpinBox {
            label: Translation.tr("Columns")
            icon: "grid"
            from: 3; to: 8; stepSize: 1
            value: Config.options?.waffles?.startMenu?.columns ?? 6
            onValueChanged: Config.setNestedValue("waffles.startMenu.columns", value)
        }

        WSettingsSwitch {
            label: Translation.tr("Show labels")
            icon: "text-font"
            checked: Config.options?.waffles?.startMenu?.showLabels ?? true
            onToggled: value => Config.setNestedValue("waffles.startMenu.showLabels", value)
        }

        WSettingsSpinBox {
            label: Translation.tr("Text scale")
            icon: "auto"
            description: Translation.tr("Scale text in the start menu")
            suffix: "%"
            from: 80; to: 150; stepSize: 5
            value: Math.round((Config.options?.waffles?.startMenu?.scale ?? 1.0) * 100)
            onValueChanged: Config.setNestedValue("waffles.startMenu.scale", value / 100.0)
        }
    }

    WSettingsCard {
        title: Translation.tr("Search")
        icon: "search"

        WSettingsDropdown {
            label: Translation.tr("Search the web with")
            icon: "globe-search"
            currentValue: Config.options?.search?.engineBaseUrl ?? "https://www.google.com/search?q="
            options: [
                { value: "https://www.google.com/search?q=", displayName: "Google" },
                { value: "https://duckduckgo.com/?q=", displayName: "DuckDuckGo" },
                { value: "https://search.brave.com/search?q=", displayName: "Brave" },
                { value: "https://www.bing.com/search?q=", displayName: "Bing" },
                { value: "https://www.startpage.com/do/search?q=", displayName: "Startpage" }
            ]
            onSelected: newValue => Config.setNestedValue("search.engineBaseUrl", newValue)
        }

        WSettingsSwitch {
            label: Translation.tr("Forgive typos")
            icon: "text-font"
            checked: Config.options?.search?.sloppy ?? false
            onToggled: checked => Config.setNestedValue("search.sloppy", checked)
        }
    }

    WSettingsCard {
        title: Translation.tr("Search prefixes")
        icon: "keyboard"

        WSettingsTextField {
            label: Translation.tr("Apps only")
            icon: "apps"
            placeholderText: ">"
            text: Config.options?.search?.prefix?.app ?? ">"
            onTextEdited: newText => Config.setNestedValue("search.prefix.app", newText)
        }

        WSettingsTextField {
            label: Translation.tr("Actions")
            icon: "flash-on"
            placeholderText: "/"
            text: Config.options?.search?.prefix?.action ?? "/"
            onTextEdited: newText => Config.setNestedValue("search.prefix.action", newText)
        }

        WSettingsTextField {
            label: Translation.tr("Clipboard")
            icon: "image-copy"
            placeholderText: ";"
            text: Config.options?.search?.prefix?.clipboard ?? ";"
            onTextEdited: newText => Config.setNestedValue("search.prefix.clipboard", newText)
        }

        WSettingsTextField {
            label: Translation.tr("Emoji")
            icon: "emoji-add"
            placeholderText: ":"
            text: Config.options?.search?.prefix?.emojis ?? ":"
            onTextEdited: newText => Config.setNestedValue("search.prefix.emojis", newText)
        }

        WSettingsTextField {
            label: Translation.tr("Calculator")
            icon: "add"
            placeholderText: "="
            text: Config.options?.search?.prefix?.math ?? "="
            onTextEdited: newText => Config.setNestedValue("search.prefix.math", newText)
        }

        WSettingsTextField {
            label: Translation.tr("Command")
            icon: "terminal"
            placeholderText: "$"
            text: Config.options?.search?.prefix?.shellCommand ?? "$"
            onTextEdited: newText => Config.setNestedValue("search.prefix.shellCommand", newText)
        }

        WSettingsTextField {
            label: Translation.tr("Web")
            icon: "globe-search"
            placeholderText: "?"
            text: Config.options?.search?.prefix?.webSearch ?? "?"
            onTextEdited: newText => Config.setNestedValue("search.prefix.webSearch", newText)
        }
    }
}
