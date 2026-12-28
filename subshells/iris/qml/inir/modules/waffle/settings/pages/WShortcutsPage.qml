pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.models
import inir.modules.common.widgets
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 9
    pageTitle: Translation.tr("Shortcuts")
    pageIcon: "keyboard"
    pageDescription: Translation.tr("Keyboard shortcuts from Niri config")
    
    readonly property var keybinds: CompositorService.isNiri ? NiriKeybinds.keybinds : null
    readonly property var categories: keybinds?.children ?? []
    
    property var keySubstitutions: ({
        "Super": "󰖳", "Slash": "/", "Return": "↵", "Escape": "Esc",
        "Comma": ",", "Period": ".", "BracketLeft": "[", "BracketRight": "]",
        "Left": "←", "Right": "→", "Up": "↑", "Down": "↓",
        "Page_Up": "PgUp", "Page_Down": "PgDn", "Home": "Home", "End": "End"
    })
    
    // Status card
    WSettingsCard {
        visible: CompositorService.isNiri
        
        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            
            FluentIcon {
                icon: NiriKeybinds.loaded ? "checkmark" : "info"
                implicitSize: 20
                color: NiriKeybinds.loaded ? Looks.colors.accent : Looks.colors.subfg
            }
            
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                
                WText {
                    text: NiriKeybinds.loaded 
                        ? Translation.tr("Keybinds loaded from config")
                        : Translation.tr("Using default keybinds")
                    font.pixelSize: Looks.font.pixelSize.normal
                }
                
                WText {
                    visible: NiriKeybinds.loaded
                    text: NiriKeybinds.configPath
                    font.pixelSize: Looks.font.pixelSize.small
                    color: Looks.colors.subfg
                    elide: Text.ElideMiddle
                    Layout.fillWidth: true
                }
            }
        }
    }
    
    WSettingsInfoBar {
        visible: !CompositorService.isNiri
        severity: WSettingsInfoBar.Severity.Warning
        message: Translation.tr("Shortcuts are only available when running on Niri compositor.")
    }
    
    // Everything iNiR can be told, to try and to put on a key
    CommandSheet { id: sheet }
    readonly property var commands: sheet
    WSettingsCard {
        title: Translation.tr("Commands")
        WSettingsTextField {
            label: Translation.tr("What do you want to do?")
            icon: "search"
            searchKeywords: ["commands", "record", "ipc", "terminal", "actions", "comandos", "atajos"]
            onTextEdited: newText => sheet.query = newText
        }
    }
    Repeater {
        model: sheet.groups
        delegate: WSettingsCard {
            id: commandGroup
            required property var modelData
            title: commandGroup.modelData.name
            description: String(commandGroup.modelData.rows.length)
            collapsible: true
            expanded: sheet.query.trim().length > 0
            Repeater {
                model: commandGroup.expanded ? commandGroup.modelData.rows : []
                delegate: WCommandRow {
                    required property var modelData
                    command: modelData
                    sheet: root.commands
                    keySubstitutions: root.keySubstitutions
                }
            }
        }
    }

    // Categories
    Repeater {
        model: root.categories
        
        delegate: WSettingsCard {
            id: categoryCard
            required property var modelData
            required property int index
            
            readonly property var categoryKeybinds: modelData.children?.[0]?.keybinds ?? []
            
            title: root.displayCategoryName(modelData.name)
            icon: root.getCategoryIcon(modelData.name)
            
            // Register each keybind for search
            Repeater {
                model: categoryCard.categoryKeybinds
                
                delegate: WKeybindRow {
                    required property var modelData
                    required property int index
                    
                    Layout.fillWidth: true
                    mods: modelData.mods ?? []
                    keyName: modelData.key ?? ""
                    action: Translation.trLabel(modelData.comment ?? "")
                    keySubstitutions: root.keySubstitutions
                    
                    // Search registration
                    settingsPageIndex: root.settingsPageIndex
                    settingsPageName: root.pageTitle
                    settingsSection: root.displayCategoryName(categoryCard.modelData.name)
                }
            }
        }
    }

    function displayCategoryName(name: string): string {
        if (name === "ii Shell")
            return Translation.tr("Shima Shell")
        return Translation.tr(name)
    }
    
    function getCategoryIcon(name: string): string {
        const icons = {
            "System": "power",
            "ii Shell": "wand",
            "Window Switcher": "arrow-sync",
            "Screenshots": "screenshot",
            "Applications": "apps",
            "Window Management": "desktop",
            "Focus": "arrow-enter-left",
            "Move Windows": "arrow-right",
            "Workspaces": "apps",
            "Media": "speaker-2-filled",
            "Brightness": "weather-sunny",
            "Other": "options"
        }
        return icons[name] ?? "keyboard"
    }
}
