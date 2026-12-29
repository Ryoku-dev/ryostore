pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 4
    pageTitle: Translation.tr("Themes")
    pageIcon: "dark-theme"
    pageDescription: Translation.tr("Choose a theme")

    GridLayout {
        Layout.fillWidth: true
        columns: width >= Lattice.s(490) ? 2 : 1
        columnSpacing: Lattice.space6
        rowSpacing: Lattice.space4

        WThemeTile {
            id: preview
            Layout.preferredWidth: Math.min(parent.width, Lattice.s(272))
            Layout.preferredHeight: Math.round(Layout.preferredWidth * 196 / 320)
            previewOnly: true
            preset: ThemePresets.getPreset(ThemeService.currentTheme) ?? ({})
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: Lattice.space3
            LText {
                Layout.fillWidth: true
                kind: "subtitle"
                text: preview.preset.name ?? Translation.tr("Auto")
                wrapMode: Text.Wrap
            }
            LText {
                Layout.fillWidth: true
                color: Lattice.textSecondary
                text: preview.preset.description ?? ""
                wrapMode: Text.Wrap
            }
            LButton {
                icon: "color"
                text: Translation.tr("Colors")
                onClicked: root.navigateRequested(24)
            }
        }
    }

    // Color Theme card
    WSettingsCard {
        id: colorThemeCard
        title: Translation.tr("Color Theme")
        icon: "dark-theme"

        property string searchQuery: ""
        property int selectedTab: Persistent.states?.settings?.themeTab ?? 0  // 0=All, 1=Dark, 2=Light
        onSelectedTabChanged: if (Persistent.ready && Persistent.states?.settings)
            Persistent.states.settings.themeTab = selectedTab
        property string selectedTag: Persistent.states?.settings?.themeTag ?? ""
        onSelectedTagChanged: if (Persistent.ready && Persistent.states?.settings)
            Persistent.states.settings.themeTag = selectedTag

        function isDarkTheme(preset) {
            if (preset.id === "auto" || preset.id === "custom")
                return true;
            if (!preset.colors)
                return true;
            const bg = preset.colors.m3background ?? "#000";
            const r = parseInt(bg.slice(1, 3), 16) / 255;
            const g = parseInt(bg.slice(3, 5), 16) / 255;
            const b = parseInt(bg.slice(5, 7), 16) / 255;
            return (0.299 * r + 0.587 * g + 0.114 * b) < 0.5;
        }

        function toggleTag(tagId) {
            selectedTag = (selectedTag === tagId) ? "" : tagId;
        }

        readonly property var filteredPresets: {
            let result = [];
            for (let i = 0; i < ThemePresets.presets.length; i++) {
                const preset = ThemePresets.presets[i];
                if (selectedTab === 1 && !isDarkTheme(preset))
                    continue;
                if (selectedTab === 2 && isDarkTheme(preset))
                    continue;
                if (selectedTag.length > 0) {
                    const presetTags = preset.tags ?? [];
                    if (!presetTags.includes(selectedTag))
                        continue;
                }
                if (searchQuery.length > 0) {
                    const query = searchQuery.toLowerCase();
                    const name = (preset.name ?? "").toLowerCase();
                    const desc = (preset.description ?? "").toLowerCase();
                    if (!name.includes(query) && !desc.includes(query))
                        continue;
                }
                result.push(preset);
            }
            return result;
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Lattice.space4
            GridLayout {
                Layout.fillWidth: true
                columns: width >= Lattice.s(460) ? 2 : 1
                columnSpacing: Lattice.space4
                rowSpacing: Lattice.space3
                LField {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    placeholder: Translation.tr("Search themes...")
                    clearable: true
                    value: colorThemeCard.searchQuery
                    onEdited: value => colorThemeCard.searchQuery = value
                }
                LSegmented {
                    accessibleName: Translation.tr("Mode")
                    current: colorThemeCard.selectedTab
                    options: [{ value: 0, label: "All" }, { value: 1, label: "Dark" }, { value: 2, label: "Light" }]
                    onPicked: value => colorThemeCard.selectedTab = value
                }
            }
            Flow {
                Layout.fillWidth: true
                spacing: Lattice.space2
                Repeater {
                    model: ThemePresets.availableTags.filter(tag => tag.id !== "dark" && tag.id !== "light")
                    LButton {
                        required property var modelData
                        text: modelData.name
                        checkable: true
                        checked: colorThemeCard.selectedTag === modelData.id
                        onClicked: colorThemeCard.toggleTag(modelData.id)
                    }
                }
                LButton {
                    visible: colorThemeCard.selectedTag.length > 0
                    kind: "subtle"
                    icon: "dismiss"
                    tip: Translation.tr("Clear")
                    onClicked: colorThemeCard.selectedTag = ""
                }
            }
        }
        // Every theme as the desktop it makes, whole: the search and filters above narrow it, the page scrolls.
        Grid {
            id: themeGrid
            Layout.fillWidth: true
            visible: colorThemeCard.filteredPresets.length > 0
            columns: Math.max(1, Math.floor((width + columnSpacing) / (Lattice.s(208) + columnSpacing)))
            columnSpacing: Lattice.space3
            rowSpacing: Lattice.space3
            Repeater {
                model: colorThemeCard.filteredPresets
                WThemeTile {
                    required property var modelData
                    preset: modelData
                    // Never below zero: a grid with no room left would answer its own cells for ever.
                    width: Math.max(0, Math.floor((themeGrid.width - themeGrid.columnSpacing * (themeGrid.columns - 1)) / themeGrid.columns))
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.topMargin: Lattice.space7
            Layout.bottomMargin: Lattice.space7
            visible: colorThemeCard.filteredPresets.length === 0
            spacing: Lattice.space3
            LIcon {
                Layout.alignment: Qt.AlignHCenter
                name: "search"
                size: Lattice.s(32)
                color: Lattice.textTertiary
            }
            LText {
                Layout.alignment: Qt.AlignHCenter
                text: Voice.miss(Translation.tr("No themes found"), colorThemeCard.searchQuery)
                kind: "caption"
                color: Lattice.textSecondary
            }
        }
    }

    WSettingsCard {
        title: Translation.tr("Theme schedule")
        icon: "schedule"

        WSettingsSwitch {
            setting: "appearance.themeSchedule.enabled" // Ryoku: see WSettingsRow
            label: Translation.tr("On a schedule")
            icon: "dark-theme"
            checked: Config.options?.appearance?.themeSchedule?.enabled ?? false
            onToggled: checked => Config.setNestedValue("appearance.themeSchedule.enabled", checked)
        }

        WSettingsTextField {
            setting: "appearance.themeSchedule.dayStart" // Ryoku: see WSettingsRow
            visible: Config.options?.appearance?.themeSchedule?.enabled ?? false
            label: Translation.tr("Day starts")
            icon: "weather-sunny"
            placeholderText: "06:00"
            text: Config.options?.appearance?.themeSchedule?.dayStart ?? "06:00"
            onEditingFinished: newText => { if (/^([01]?\d|2[0-3]):[0-5]\d$/.test(newText.trim())) Config.setNestedValue("appearance.themeSchedule.dayStart", newText.trim().padStart(5, "0")) }
        }

        WSettingsTextField {
            setting: "appearance.themeSchedule.nightStart" // Ryoku: see WSettingsRow
            visible: Config.options?.appearance?.themeSchedule?.enabled ?? false
            label: Translation.tr("Night starts")
            icon: "weather-moon"
            placeholderText: "18:00"
            text: Config.options?.appearance?.themeSchedule?.nightStart ?? "18:00"
            onEditingFinished: newText => { if (/^([01]?\d|2[0-3]):[0-5]\d$/.test(newText.trim())) Config.setNestedValue("appearance.themeSchedule.nightStart", newText.trim().padStart(5, "0")) }
        }
    }
}
