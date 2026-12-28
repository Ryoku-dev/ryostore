import QtQuick
import Quickshell.Io
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.ii.kit

ContentPage {
    id: root
    settingsPageIndex: 1
    settingsPageName: Translation.tr("System")
    property string activeSection: "audio"

    SettingsTaskNavigator {
        icon: "browse"
        title: Translation.tr("System")
        description: Translation.tr("System settings are grouped by the thing you are trying to change, so audio controls do not compete with language, input or safety policy.")
        summary: Translation.tr("Audio · power · locale · input · safety")
        currentValue: root.activeSection
        onSelected: value => root.activeSection = value
        searchAliases: ({
            "battery": "power",
            "language": "locale",
            "policies": "safety",
            "sounds": "audio",
            "time": "locale",
            "work safety": "safety",
            "lock screen": "safety",
            "login screen": "safety",
            "login style": "safety",
            "sddm": "safety"
        })
        options: [
            { displayName: Translation.tr("Audio"), icon: "volume_up", value: "audio" },
            { displayName: Translation.tr("Power"), icon: "battery_android_full", value: "power" },
            { displayName: Translation.tr("Locale"), icon: "language", value: "locale" },
            { displayName: Translation.tr("Input"), icon: "keyboard", value: "input" },
            { displayName: Translation.tr("Safety"), icon: "lock", value: "safety" }
        ]
    }

    Process {
        id: translationProc
        property string locale: ""
        command: [Directories.inir, "__gemini-translate", Directories.shellRootPath, translationProc.locale]
    }

    SettingsTaskLoader {
        requested: root.activeSection === "audio"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "audio"
        expanded: true
        icon: "volume_up"
        title: Translation.tr("Audio")

        SettingsGroup {
            SettingsSwitch {
                setting: "audio.protection.enable"
                buttonIcon: "hearing"
                text: Translation.tr("Earbang protection")
                checked: Config.options?.audio?.protection?.enable ?? false
                onCheckedChanged: {
                    Config.setNestedValue("audio.protection.enable", checked);
                }
                StyledToolTip {
                    text: Translation.tr("Prevents abrupt increments and restricts volume limit")
                }
            }

            SettingsDivider {}

            ConfigRow {
                enabled: Config.options?.audio?.protection?.enable ?? false
                ConfigSpinBox {
                    setting: "audio.protection.maxAllowedIncrease"
                    icon: "arrow_warm_up"
                    text: Translation.tr("Max allowed increase")
                    unit: "%"
                    value: Config.options?.audio?.protection?.maxAllowedIncrease ?? 0
                    from: 0
                    to: 100
                    stepSize: 2
                    onValueModified: {
                        Config.setNestedValue("audio.protection.maxAllowedIncrease", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Maximum volume increase per key press")
                    }
                }
                ConfigSpinBox {
                    setting: "audio.protection.maxAllowed"
                    icon: "vertical_align_top"
                    text: Translation.tr("Volume limit")
                    unit: "%"
                    value: Config.options?.audio?.protection?.maxAllowed ?? 0
                    from: 0
                    to: 154 // pavucontrol allows up to 153%
                    stepSize: 2
                    onValueModified: {
                        Config.setNestedValue("audio.protection.maxAllowed", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Maximum volume percentage (pavucontrol allows up to 153%)")
                    }
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "power"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "power"
        expanded: true
        icon: "battery_android_full"
        title: Translation.tr("Battery")

        SettingsGroup {
            ConfigRow {
                uniform: true
                ConfigSpinBox {
                    setting: "battery.low"
                    icon: "warning"
                    text: Translation.tr("Low warning")
                    unit: "%"
                    value: Config.options?.battery?.low ?? 0
                    from: 0
                    to: 100
                    stepSize: 5
                    onValueModified: {
                        Config.setNestedValue("battery.low", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Show warning notification when battery drops below this level")
                    }
                }
                ConfigSpinBox {
                    setting: "battery.critical"
                    icon: "dangerous"
                    text: Translation.tr("Critical warning")
                    unit: "%"
                    value: Config.options?.battery?.critical ?? 0
                    from: 0
                    to: 100
                    stepSize: 5
                    onValueModified: {
                        Config.setNestedValue("battery.critical", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Show critical warning when battery drops below this level")
                    }
                }
            }

            SettingsDivider {}

            ConfigRow {
                uniform: false
                Layout.fillWidth: false
                SettingsSwitch {
                    setting: "battery.automaticSuspend"
                    buttonIcon: "pause"
                    text: Translation.tr("Automatic suspend")
                    checked: Config.options?.battery?.automaticSuspend ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("battery.automaticSuspend", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Automatically suspends the system when battery is low")
                    }
                }
                ConfigSpinBox {
                    setting: "battery.suspend"
                    enabled: Config.options?.battery?.automaticSuspend ?? false
                    text: Translation.tr("at")
                    unit: "%"
                    value: Config.options?.battery?.suspend ?? 0
                    from: 0
                    to: 100
                    stepSize: 5
                    onValueModified: {
                        Config.setNestedValue("battery.suspend", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Percentage of battery to trigger suspend")
                    }
                }
            }

            SettingsDivider {}

            ConfigRow {
                uniform: true
                ConfigSpinBox {
                    setting: "battery.full"
                    icon: "charger"
                    text: Translation.tr("Full warning")
                    unit: "%"
                    value: Config.options?.battery?.full ?? 0
                    from: 0
                    to: 101
                    stepSize: 5
                    onValueModified: {
                        Config.setNestedValue("battery.full", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Notify when battery reaches this level while charging (101 = disabled)")
                    }
                }
            }

            SettingsDivider {}

            ConfigRow {
                enabled: Battery.chargeLimitSupported
                uniform: false
                Layout.fillWidth: false
                SettingsSwitch {
                    setting: "battery.chargeLimit.enable"
                    buttonIcon: "battery_saver"
                    text: Translation.tr("Charge limit")
                    checked: Config.options?.battery?.chargeLimit?.enable ?? false
                    autoToggle: false
                    onToggledByUser: checked => Config.setNestedValue("battery.chargeLimit.enable", checked)
                    StyledToolTip {
                        text: !Battery.chargeLimitSupported
                            ? Translation.tr("Not supported on this device")
                            : Battery.chargeLimitAdjustable
                                ? Translation.tr("Stop charging at a specific percentage to extend battery lifespan (requires polkit)")
                                : Translation.tr("Use your device's built-in battery conservation mode (requires polkit)")
                    }
                }
                ConfigSpinBox {
                    setting: "battery.chargeLimit.threshold"
                    property bool _ready: false
                    visible: Battery.chargeLimitAdjustable
                    enabled: (Config.options?.battery?.chargeLimit?.enable ?? false) && Battery.chargeLimitAdjustable
                    icon: "speed"
                    text: Translation.tr("at")
                    unit: "%"
                    value: Config.options?.battery?.chargeLimit?.threshold ?? 80
                    from: 20
                    to: 100
                    stepSize: 5
                    Component.onCompleted: _ready = true
                    onValueModified: {
                        if (_ready && value !== (Config.options?.battery?.chargeLimit?.threshold ?? 80))
                            Config.setNestedValue("battery.chargeLimit.threshold", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Maximum charge percentage")
                    }
                }
            }

            SettingsSwitch {
                setting: "powerProfiles.restoreOnStart"
                buttonIcon: "speed"
                text: Translation.tr("Keep the power profile after a restart")
                checked: Config.options?.powerProfiles?.restoreOnStart ?? true
                onCheckedChanged: Config.setNestedValue("powerProfiles.restoreOnStart", checked)
            }

            StyledText {
                visible: Battery.chargeLimitSupported
                Layout.leftMargin: 16
                text: Battery.chargeLimitActive
                    ? (Battery.currentChargeLimit > 0 && Battery.currentChargeLimit < 100
                        ? Translation.tr("Current limit: %1%").arg(Battery.currentChargeLimit)
                        : Translation.tr("Battery conservation mode active"))
                    : Translation.tr("No charge limit active")
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colSubtext
            }
        }
    }
        }
    }
    
    SettingsTaskLoader {
        requested: root.activeSection === "locale"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "locale"
        expanded: true
        icon: "language"
        title: Translation.tr("Language")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Interface Language")
                tooltip: Translation.tr("Select the language for the user interface.\n\"Auto\" will use your system's locale.")

                ConfigSelectionArray {
                    id: languageSelector
                    setting: "language.ui"
                    currentValue: Config.options?.language?.ui ?? "auto"
                    onSelected: newValue => {
                        Config.setNestedValue("language.ui", newValue);
                    }
                    options: [
                        {
                            displayName: Translation.tr("Auto (System)"),
                            value: "auto"
                        },
                        ...Translation.allAvailableLanguages.map(lang => {
                            return {
                                displayName: Translation.languageDisplayName(lang),
                                value: lang
                            };
                        })
                    ]
                }
            }

            SettingsDivider {}

            ContentSubsection {
                title: Translation.tr("Generate translation with Gemini")
                tooltip: Translation.tr("Needs a Gemini API key — type /key in the sidebar.")
                
                ConfigRow {
                    MaterialTextArea {
                        id: localeInput
                        Layout.fillWidth: true
                        placeholderText: Translation.tr("Locale code, e.g. fr_FR, de_DE, zh_CN...")
                        text: (Config.options?.language?.ui ?? "auto") === "auto" ? Qt.locale().name : (Config.options?.language?.ui ?? "auto")
                    }
                    RippleButtonWithIcon {
                        id: generateTranslationBtn
                        Layout.fillHeight: true
                        nerdIcon: ""
                        enabled: !translationProc.running || (translationProc.locale !== localeInput.text.trim())
                        mainText: enabled ? Translation.tr("Generate\nTypically takes 2 minutes") : Translation.tr("Generating...\nDon't close this window!")
                        onClicked: {
                            translationProc.locale = localeInput.text.trim();
                            translationProc.running = false;
                            translationProc.running = true;
                        }
                    }
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "safety" && !(Config.options?.material?.settingsUi?.easyMode ?? false)
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "safety"
        expanded: false
        icon: "rule"
        title: Translation.tr("Policies")

        SettingsGroup {
            ConfigRow {
                Layout.alignment: Qt.AlignTop
                
                ContentSubsection {
                    title: Translation.tr("AI")
                    tooltip: Translation.tr("Control AI features availability")
                    ConfigSelectionArray {
                        setting: "policies.ai"
                        currentValue: Config.options?.policies?.ai ?? 0
                        onSelected: newValue => {
                            Config.setNestedValue("policies.ai", newValue);
                        }
                        options: [
                            { displayName: Translation.tr("No"), icon: "close", value: 0 },
                            { displayName: Translation.tr("Yes"), icon: "check", value: 1 },
                            { displayName: Translation.tr("Local only"), icon: "sync_saved_locally", value: 2 }
                        ]
                    }
                }
                
                ContentSubsection {
                    title: Translation.tr("Weeb")
                    tooltip: Translation.tr("Control anime content visibility")
                    ConfigSelectionArray {
                        setting: "policies.weeb"
                        currentValue: Config.options?.policies?.weeb ?? 0
                        onSelected: newValue => {
                            Config.setNestedValue("policies.weeb", newValue);
                        }
                        options: [
                            { displayName: Translation.tr("No"), icon: "close", value: 0 },
                            { displayName: Translation.tr("Yes"), icon: "check", value: 1 },
                            { displayName: Translation.tr("Closet"), icon: "ev_shadow", value: 2 }
                        ]
                    }
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "audio"
        sourceComponent: Component {
    SettingsCardSection {
        id: soundsSection
        settingsTaskSection: "audio"
        expanded: false
        icon: "notification_sound"
        title: Translation.tr("Sounds")

        // One row per shell sound event (keys match the files of a sound pack)
        readonly property var soundEventRows: Audio.eventRows.map(event => ({ key: event.key, label: Translation.tr(event.label) }))

        SettingsGroup {
            StyledText {
                text: Translation.tr("Sound pack")
                font.pixelSize: Appearance.font.pixelSize.normal
                color: Appearance.colors.colOnLayer1
            }
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Add your own as a folder in ~/.local/share/inir/sounds, one file per event.")
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colSubtext
                wrapMode: Text.Wrap
            }
            ConfigSelectionArray {
                setting: "sounds.pack"
                readonly property var glyphs: ({ auto: "auto_mode", aurora: "auto_awesome", tactile: "touch_app", lounge: "weekend", orbit: "public", crystal: "diamond", arcade: "sports_esports" })
                currentValue: Audio.selectedPack
                onSelected: newValue => Audio.choosePack(newValue)
                options: Audio.packChoices.map(pack => ({ displayName: Audio.packLabel(pack), icon: glyphs[pack] ?? "folder_special", value: pack }))
            }
            RippleButtonWithIcon {
                Layout.fillWidth: true
                materialIcon: "play_arrow"
                mainText: Translation.tr("Preview") + " · " + Audio.packLabel(Audio.soundPack)
                onClicked: Audio.previewEvent("notification", Audio.soundPack)
            }
            ConfigRow {
                uniform: true
                SettingsSwitch {
                    setting: "sounds.session"
                    buttonIcon: "power_settings_new"
                    text: Translation.tr("Startup and lock")
                    checked: Config.options?.sounds?.session ?? false
                    onCheckedChanged: Config.setNestedValue("sounds.session", checked)
                    StyledToolTip {
                        text: Translation.tr("A chime when the desktop starts, locks and unlocks")
                    }
                }
                SettingsSwitch {
                    setting: "sounds.ui"
                    buttonIcon: "touch_app"
                    text: Translation.tr("Interface sounds")
                    checked: Config.options?.sounds?.ui ?? false
                    onCheckedChanged: Config.setNestedValue("sounds.ui", checked)
                    StyledToolTip {
                        text: Translation.tr("Soft sounds as panels open, toggles flip and you move through lists")
                    }
                }
            }
            RowLayout {
                visible: Config.options?.sounds?.ui ?? false
                Layout.fillWidth: true
                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Interface volume")
                    font.pixelSize: Appearance.font.pixelSize.normal
                    color: Appearance.colors.colOnLayer1
                }
                SettingResetMark { setting: "sounds.uiVolume" }
            }
            StyledSlider {
                visible: Config.options?.sounds?.ui ?? false
                Layout.fillWidth: true
                from: 0
                to: 1
                stepSize: 0.05
                value: Config.options?.sounds?.uiVolume ?? 0.6
                configuration: StyledSlider.Configuration.S
                settingsSearchLabel: Translation.tr("Interface volume")
                settingsSearchKeywords: ["sound", "volume", "interface", "click"]
                onPressedChanged: {
                    if (pressed) return
                    Config.setNestedValue("sounds.uiVolume", value)
                    Audio.previewEvent("toggleOn", "")
                }
                onMoved: if (!pressed) Config.setNestedValue("sounds.uiVolume", value)
            }
        }

        SettingsGroup {
            ConfigRow {
                uniform: true
                SettingsSwitch {
                    setting: "sounds.battery"
                    buttonIcon: "battery_android_full"
                    text: Translation.tr("Battery")
                    checked: Config.options?.sounds?.battery ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("sounds.battery", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Play sound for battery warnings")
                    }
                }
                SettingsSwitch {
                    setting: "sounds.timer"
                    buttonIcon: "hourglass_empty"
                    text: Translation.tr("Timer")
                    checked: Config.options?.sounds?.timer ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("sounds.timer", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Play sound when countdown timer ends")
                    }
                }
                SettingsSwitch {
                    setting: "sounds.pomodoro"
                    buttonIcon: "av_timer"
                    text: Translation.tr("Pomodoro")
                    checked: Config.options?.sounds?.pomodoro ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("sounds.pomodoro", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Play sound when pomodoro timer ends")
                    }
                }
                SettingsSwitch {
                    setting: "sounds.notifications"
                    buttonIcon: "notifications"
                    text: Translation.tr("Notifications")
                    checked: Config.options?.sounds?.notifications ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("sounds.notifications", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Play sound for incoming notifications")
                    }
                }
            }
        }

        SettingsGroup {
            RowLayout {
                Layout.fillWidth: true
                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Volume")
                    font.pixelSize: Appearance.font.pixelSize.normal
                    color: Appearance.colors.colOnLayer1
                }
                SettingResetMark { setting: "sounds.volume" }
            }
            StyledSlider {
                Layout.fillWidth: true
                from: 0
                to: 1
                stepSize: 0.05
                value: Config.options?.sounds?.volume ?? 0.5
                configuration: StyledSlider.Configuration.S
                settingsSearchLabel: Translation.tr("Sound volume")
                settingsSearchKeywords: ["sound", "volume", "audio", "event"]
                onPressedChanged: {
                    if (!pressed) Config.setNestedValue("sounds.volume", value)
                }
                onMoved: if (!pressed) Config.setNestedValue("sounds.volume", value)
            }
        }

        SettingsGroup {
            StyledText {
                text: Translation.tr("Event sounds")
                font.pixelSize: Appearance.font.pixelSize.normal
                color: Appearance.colors.colOnLayer1
            }
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Pick the sound each event plays: one from any sound pack, or any audio file")
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colSubtext
                wrapMode: Text.Wrap
            }
            Repeater {
                model: soundsSection.soundEventRows
                delegate: SoundPicker {
                    required property var modelData
                    Layout.fillWidth: true
                    label: modelData.label
                    eventId: modelData.key
                }
            }
        }
    }
        }
    }
    
    SettingsTaskLoader {
        requested: root.activeSection === "locale"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "locale"
        expanded: false
        icon: "nest_clock_farsight_analog"
        title: Translation.tr("Time")

        SettingsGroup {
            SettingsSwitch {
                setting: "time.secondPrecision"
                buttonIcon: "pace"
                text: Translation.tr("Second precision")
                checked: Config.options?.time?.secondPrecision ?? false
                onCheckedChanged: {
                    Config.setNestedValue("time.secondPrecision", checked);
                }
                StyledToolTip {
                    text: Translation.tr("Enable if you want clocks to show seconds accurately")
                }
            }

            SettingsDivider {}

            ContentSubsection {
                title: Translation.tr("Format")
                tooltip: Translation.tr("Choose between 12-hour and 24-hour clock formats")

                ConfigSelectionArray {
                    setting: "time.format"
                    currentValue: Config.options?.time?.format ?? "hh:mm"
                    onSelected: newValue => {
                        Config.setNestedValue("time.format", newValue);
                    }
                    options: [
                        {
                            displayName: Translation.tr("24h"),
                            value: "hh:mm"
                        },
                        {
                            displayName: Translation.tr("12h am/pm"),
                            value: "h:mm ap"
                        },
                        {
                            displayName: Translation.tr("12h AM/PM"),
                            value: "h:mm AP"
                        },
                    ]
                }
            }

            SettingsDivider {}

            ContentSubsection {
                title: Translation.tr("Date formats")
                tooltip: Translation.tr("Customize how dates are shown across the shell")

                ContentSubsectionLabel {
                    text: Translation.tr("Long date format")
                }

                MaterialTextField {
                    setting: "time.dateFormat"
                    Layout.fillWidth: true
                    placeholderText: Translation.tr("e.g. dddd, MMMM dd")
                    text: Config.options?.time?.dateFormat ?? "ddd, dd/MM"
                    onEditingFinished: Config.setNestedValue("time.dateFormat", text)
                }

                ContentSubsectionLabel {
                    text: Translation.tr("Short date format")
                }

                MaterialTextField {
                    setting: "time.shortDateFormat"
                    Layout.fillWidth: true
                    placeholderText: Translation.tr("e.g. dd/MM")
                    text: Config.options?.time?.shortDateFormat ?? "dd/MM"
                    onEditingFinished: Config.setNestedValue("time.shortDateFormat", text)
                }
            }

            SettingsDivider {}

            ContentSubsection {
                title: Translation.tr("Focus timer")
                ConfigSelectionArray {
                    setting: "time.pomodoro.focus"
                    currentValue: Config.options?.time?.pomodoro?.focus ?? 1500
                    onSelected: newValue => Config.setNestedValue("time.pomodoro.focus", newValue)
                    options: [
                        { displayName: Translation.tr("%1 min").arg(15), value: 900 },
                        { displayName: Translation.tr("%1 min").arg(20), value: 1200 },
                        { displayName: Translation.tr("%1 min").arg(25), value: 1500 },
                        { displayName: Translation.tr("%1 min").arg(30), value: 1800 },
                        { displayName: Translation.tr("%1 min").arg(45), value: 2700 },
                        { displayName: Translation.tr("%1 min").arg(50), value: 3000 },
                        { displayName: Translation.tr("%1 min").arg(60), value: 3600 },
                        { displayName: Translation.tr("%1 min").arg(90), value: 5400 }
                    ]
                }
            }

            ContentSubsection {
                title: Translation.tr("Break")
                ConfigSelectionArray {
                    setting: "time.pomodoro.breakTime"
                    currentValue: Config.options?.time?.pomodoro?.breakTime ?? 300
                    onSelected: newValue => Config.setNestedValue("time.pomodoro.breakTime", newValue)
                    options: [
                        { displayName: Translation.tr("%1 min").arg(3), value: 180 },
                        { displayName: Translation.tr("%1 min").arg(5), value: 300 },
                        { displayName: Translation.tr("%1 min").arg(10), value: 600 },
                        { displayName: Translation.tr("%1 min").arg(15), value: 900 }
                    ]
                }
            }

            ContentSubsection {
                title: Translation.tr("Long break")
                ConfigSelectionArray {
                    setting: "time.pomodoro.longBreak"
                    currentValue: Config.options?.time?.pomodoro?.longBreak ?? 900
                    onSelected: newValue => Config.setNestedValue("time.pomodoro.longBreak", newValue)
                    options: [
                        { displayName: Translation.tr("%1 min").arg(10), value: 600 },
                        { displayName: Translation.tr("%1 min").arg(15), value: 900 },
                        { displayName: Translation.tr("%1 min").arg(20), value: 1200 },
                        { displayName: Translation.tr("%1 min").arg(30), value: 1800 }
                    ]
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "input"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "input"
        expanded: true
        icon: "keyboard"
        title: Translation.tr("Keyboard")

        SettingsGroup {
            SettingsSwitch {
                setting: "keyboardIndicators.showPopup"
                buttonIcon: "keyboard"
                text: Translation.tr("Keyboard popups")
                checked: Config.options?.keyboardIndicators?.showPopup ?? true
                onCheckedChanged: Config.setNestedValue("keyboardIndicators.showPopup", checked)
                StyledToolTip {
                    text: Translation.tr("Show a popup when Caps Lock, Num Lock, or the keyboard layout changes")
                }
            }

            SettingsSwitch {
                setting: "keyboardIndicators.popup.layout"
                buttonIcon: "language"
                text: Translation.tr("Layout popup")
                checked: Config.options?.keyboardIndicators?.popup?.layout ?? true
                onCheckedChanged: Config.setNestedValue("keyboardIndicators.popup.layout", checked)
                StyledToolTip {
                    text: Translation.tr("Show a popup when the keyboard layout changes")
                }
            }

            SettingsSwitch {
                setting: "keyboardIndicators.popup.caps"
                buttonIcon: "keyboard_capslock"
                text: Translation.tr("Caps Lock popup")
                checked: Config.options?.keyboardIndicators?.popup?.caps ?? true
                onCheckedChanged: Config.setNestedValue("keyboardIndicators.popup.caps", checked)
                StyledToolTip {
                    text: Translation.tr("Show a popup when Caps Lock changes")
                }
            }

            SettingsSwitch {
                setting: "keyboardIndicators.popup.num"
                buttonIcon: "dialpad"
                text: Translation.tr("Num Lock popup")
                checked: Config.options?.keyboardIndicators?.popup?.num ?? false
                onCheckedChanged: Config.setNestedValue("keyboardIndicators.popup.num", checked)
                StyledToolTip {
                    text: Translation.tr("Show a popup when Num Lock changes")
                }
            }

            SettingsSwitch {
                setting: "keyboardIndicators.showPanel"
                buttonIcon: "dock_to_right"
                text: Translation.tr("Keyboard panel indicators")
                checked: Config.options?.keyboardIndicators?.showPanel ?? true
                onCheckedChanged: Config.setNestedValue("keyboardIndicators.showPanel", checked)
                StyledToolTip {
                    text: Translation.tr("Show layout and lock state indicators in the bar or taskbar")
                }
            }

            SettingsSwitch {
                setting: "keyboardIndicators.panel.layout"
                buttonIcon: "language"
                text: Translation.tr("Layout indicator")
                checked: Config.options?.keyboardIndicators?.panel?.layout ?? true
                onCheckedChanged: Config.setNestedValue("keyboardIndicators.panel.layout", checked)
                StyledToolTip {
                    text: Translation.tr("Show the current keyboard layout in the bar or taskbar")
                }
            }

            SettingsSwitch {
                setting: "keyboardIndicators.panel.caps"
                buttonIcon: "keyboard_capslock"
                text: Translation.tr("Caps Lock indicator")
                checked: Config.options?.keyboardIndicators?.panel?.caps ?? true
                onCheckedChanged: Config.setNestedValue("keyboardIndicators.panel.caps", checked)
                StyledToolTip {
                    text: Translation.tr("Show Caps Lock in the bar or taskbar")
                }
            }

            SettingsSwitch {
                setting: "keyboardIndicators.panel.num"
                buttonIcon: "dialpad"
                text: Translation.tr("Num Lock indicator")
                checked: Config.options?.keyboardIndicators?.panel?.num ?? false
                onCheckedChanged: Config.setNestedValue("keyboardIndicators.panel.num", checked)
                StyledToolTip {
                    text: Translation.tr("Show Num Lock in the bar or taskbar")
                }
            }

            SettingsSwitch {
                setting: "osk.pinnedOnStartup"
                buttonIcon: "keyboard_keys"
                text: Translation.tr("Keep the on-screen keyboard open")
                checked: Config.options?.osk?.pinnedOnStartup ?? false
                onCheckedChanged: Config.setNestedValue("osk.pinnedOnStartup", checked)
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "input" && !(Config.options?.material?.settingsUi?.easyMode ?? false)
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "input"
        expanded: false
        icon: "select_window"
        title: Translation.tr("Window Management")

        SettingsGroup {
            SettingsSwitch {
                setting: "closeConfirm.enabled"
                visible: CompositorService.isNiri
                buttonIcon: "help"
                text: Translation.tr("Confirm before closing windows")
                checked: Config.options?.closeConfirm?.enabled ?? false
                onCheckedChanged: {
                    Config.setNestedValue("closeConfirm.enabled", checked)
                }
                StyledToolTip {
                    text: Translation.tr("Show a confirmation dialog when pressing Super+Q")
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "safety" && !(Config.options?.material?.settingsUi?.easyMode ?? false)
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "safety"
        expanded: false
        icon: "work_alert"
        title: Translation.tr("Work safety")

        SettingsGroup {
            SettingsSwitch {
                setting: "workSafety.enable.clipboard"
                buttonIcon: "assignment"
                text: Translation.tr("Hide clipboard images copied from sussy sources")
                checked: Config.options?.workSafety?.enable?.clipboard ?? false
                onCheckedChanged: {
                    Config.setNestedValue("workSafety.enable.clipboard", checked);
                }
                StyledToolTip {
                    text: Translation.tr("Blur clipboard preview for images from anime/NSFW sites")
                }
            }

            SettingsDivider {}

            SettingsSwitch {
                setting: "workSafety.enable.wallpaper"
                buttonIcon: "wallpaper"
                text: Translation.tr("Hide sussy/anime wallpapers")
                checked: Config.options?.workSafety?.enable?.wallpaper ?? false
                onCheckedChanged: {
                    Config.setNestedValue("workSafety.enable.wallpaper", checked);
                }
                StyledToolTip {
                    text: Translation.tr("Replace anime wallpapers with a solid color when enabled")
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "locale"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "locale"
        expanded: false
        icon: "waving_hand"
        title: Translation.tr("Boot greeting")

        SettingsGroup {
            SettingsSwitch {
                setting: "bootGreeting.enable"
                buttonIcon: "waving_hand"
                text: Translation.tr("Show greeting on startup")
                checked: Config.options?.bootGreeting?.enable ?? true
                onCheckedChanged: {
                    Config.setNestedValue("bootGreeting.enable", checked);
                }
                StyledToolTip {
                    text: Translation.tr("Display a fullscreen welcome screen with clock and weather when the shell starts")
                }
            }

            RippleButtonWithIcon {
                materialIcon: "play_arrow"
                mainText: Translation.tr("Preview")
                onClicked: ShellExec.ipc("greeting", "show")
            }

            SettingsDivider {}

            ConfigSpinBox {
                setting: "bootGreeting.autoDismissDelay"
                enabled: Config.options?.bootGreeting?.enable ?? true
                icon: "timer"
                text: Translation.tr("Auto-dismiss delay (ms)")
                value: Config.options?.bootGreeting?.autoDismissDelay ?? 5000
                from: 2000
                to: 15000
                stepSize: 500
                onValueModified: {
                    Config.setNestedValue("bootGreeting.autoDismissDelay", value);
                }
                StyledToolTip {
                    text: Translation.tr("How long to show the greeting before it fades out automatically")
                }
            }

            SettingsDivider {}

            ConfigRow {
                uniform: true
                SettingsSwitch {
                    setting: "bootGreeting.showWeather"
                    enabled: Config.options?.bootGreeting?.enable ?? true
                    buttonIcon: "thermostat"
                    text: Translation.tr("Show weather")
                    checked: Config.options?.bootGreeting?.showWeather ?? true
                    onCheckedChanged: {
                        Config.setNestedValue("bootGreeting.showWeather", checked);
                    }
                }
                SettingsSwitch {
                    setting: "bootGreeting.showDate"
                    enabled: Config.options?.bootGreeting?.enable ?? true
                    buttonIcon: "calendar_today"
                    text: Translation.tr("Show date")
                    checked: Config.options?.bootGreeting?.showDate ?? true
                    onCheckedChanged: {
                        Config.setNestedValue("bootGreeting.showDate", checked);
                    }
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "safety"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "safety"
        expanded: true
        icon: "lock"
        title: Translation.tr("Lock screen")
        setting: "lock.loginScreen" // Ryoku: built by hand, Ryoku owns what it sets

        SettingsGroup {
            SettingsSwitch {
                setting: "lock.useHyprlock"
                visible: CompositorService.isHyprland
                buttonIcon: "water_drop"
                text: Translation.tr('Use Hyprlock (instead of Quickshell)')
                checked: Config.options?.lock?.useHyprlock ?? false
                onCheckedChanged: {
                    Config.setNestedValue("lock.useHyprlock", checked);
                }
                StyledToolTip {
                    text: Translation.tr("If you want to somehow use fingerprint unlock...")
                }
            }

            SettingsSwitch {
                setting: "lock.launchOnStartup"
                buttonIcon: "account_circle"
                text: Translation.tr('Launch on startup')
                checked: Config.options?.lock?.launchOnStartup ?? false
                onCheckedChanged: {
                    Config.setNestedValue("lock.launchOnStartup", checked);
                }
                StyledToolTip {
                    text: Translation.tr("Enable this if you want to use Quickshell as your lock screen provider")
                }
            }

            ContentSubsection {
                title: Translation.tr("Security")

                SettingsSwitch {
                    setting: "lock.security.requirePasswordToPower"
                    buttonIcon: "settings_power"
                    text: Translation.tr('Require password to power off/restart')
                    checked: Config.options?.lock?.security?.requirePasswordToPower ?? true
                    onCheckedChanged: {
                        Config.setNestedValue("lock.security.requirePasswordToPower", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Guards against accidents only — holding the power button still forces a shutdown.")
                    }
                }

                SettingsSwitch {
                    setting: "lock.security.unlockKeyring"
                    buttonIcon: "key_vertical"
                    text: Translation.tr('Also unlock keyring')
                    checked: Config.options?.lock?.security?.unlockKeyring ?? true
                    onCheckedChanged: {
                        Config.setNestedValue("lock.security.unlockKeyring", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Safe, and needed by your browser and the AI sidebar. Mostly for lock-on-startup setups.")
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Style: general")

                SettingsSwitch {
                    setting: "material.lock.notifications.enable"
                    buttonIcon: "notifications"
                    text: Translation.tr('Show notifications on lock screen')
                    checked: Config.options?.material?.lock?.notifications?.enable ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("material.lock.notifications.enable", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Display recent notifications on the lock screen clock view")
                    }
                }

                SettingsSwitch {
                    setting: "material.lock.notifications.showBody"
                    visible: Config.options?.material?.lock?.notifications?.enable ?? false
                    buttonIcon: "visibility"
                    text: Translation.tr('Show notification body text')
                    checked: Config.options?.material?.lock?.notifications?.showBody ?? true
                    onCheckedChanged: {
                        Config.setNestedValue("material.lock.notifications.showBody", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Display the message content of notifications. Disable for privacy.")
                    }
                }

                ConfigSpinBox {
                    setting: "material.lock.notifications.maxCount"
                    visible: Config.options?.material?.lock?.notifications?.enable ?? false
                    icon: "format_list_numbered"
                    text: Translation.tr("Max notifications shown")
                    value: Config.options?.material?.lock?.notifications?.maxCount ?? 3
                    from: 1
                    to: 10
                    stepSize: 1
                    onValueModified: {
                        Config.setNestedValue("material.lock.notifications.maxCount", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Maximum number of notifications to display on the lock screen")
                    }
                }
            }

            ContentSubsection {
                visible: Config.options?.material?.lock?.notifications?.enable ?? false
                title: Translation.tr("Notification position")
                tooltip: Translation.tr("Auto centres on Material, right-aligns on Waffle.")

                ConfigSelectionArray {
                    setting: "material.lock.notifications.position"
                    currentValue: Config.options?.material?.lock?.notifications?.position ?? "auto"
                    options: [
                        { displayName: Translation.tr("Auto"), value: "auto" },
                        { displayName: Translation.tr("Center"), value: "center" },
                        { displayName: Translation.tr("Left"), value: "left" },
                        { displayName: Translation.tr("Right"), value: "right" }
                    ]
                    onSelected: (newValue) => Config.setNestedValue("material.lock.notifications.position", newValue)
                }
            }

            ContentSubsection {
                title: Translation.tr("Clock style")
                tooltip: Translation.tr("Visual style for the lock screen clock")

                ConfigSelectionArray {
                    setting: "material.lock.clock.style"
                    currentValue: Config.options?.material?.lock?.clock?.style ?? "default"
                    options: [
                        { displayName: Translation.tr("Default"), value: "default" },
                        { displayName: Translation.tr("Minimal"), value: "minimal" },
                        { displayName: Translation.tr("Analog"), value: "analog" }
                    ]
                    onSelected: (newValue) => Config.setNestedValue("material.lock.clock.style", newValue)
                }
            }

            ContentSubsection {
                title: Translation.tr("Clock position")
                tooltip: Translation.tr("Where the clock appears on the lock screen")

                ConfigSelectionArray {
                    setting: "material.lock.clock.position"
                    currentValue: Config.options?.material?.lock?.clock?.position ?? "center"
                    options: [
                        { displayName: Translation.tr("Center"), value: "center" },
                        { displayName: Translation.tr("Top Left"), value: "topLeft" },
                        { displayName: Translation.tr("Bottom Left"), value: "bottomLeft" }
                    ]
                    onSelected: (newValue) => Config.setNestedValue("material.lock.clock.position", newValue)
                }
            }

            ContentSubsection {
                title: Translation.tr("Extras")

                SettingsSwitch {
                    setting: "material.lock.status.enable"
                    buttonIcon: "info"
                    text: Translation.tr('Show status indicators')
                    checked: Config.options?.material?.lock?.status?.enable ?? true
                    onCheckedChanged: {
                        Config.setNestedValue("material.lock.status.enable", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Show WiFi, Bluetooth, volume and battery indicators on the lock screen")
                    }
                }

                SettingsSwitch {
                    setting: "material.lock.dim.enable"
                    buttonIcon: "brightness_6"
                    text: Translation.tr('Dim wallpaper')
                    checked: Config.options?.material?.lock?.dim?.enable ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("material.lock.dim.enable", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Apply a dark overlay to the wallpaper for better contrast on the lock screen")
                    }
                }

                ConfigSpinBox {
                    setting: "material.lock.dim.opacity"
                    visible: Config.options?.material?.lock?.dim?.enable ?? false
                    text: Translation.tr("Dim amount")
                    unit: "%"
                    icon: "opacity"
                    value: Math.round((Config.options?.material?.lock?.dim?.opacity ?? 0.3) * 100)
                    from: 10
                    to: 80
                    stepSize: 5
                    onValueModified: Config.setNestedValue("material.lock.dim.opacity", value / 100)
                    StyledToolTip {
                        text: Translation.tr("How much to dim the wallpaper (percentage)")
                    }
                }

                SettingsSwitch {
                    setting: "material.lock.centerClock"
                    buttonIcon: "center_focus_weak"
                    text: Translation.tr('Center clock')
                    checked: Config.options?.material?.lock?.centerClock ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("material.lock.centerClock", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Align the lock screen clock to the center instead of following layout rules")
                    }
                }

                SettingsSwitch {
                    setting: "material.lock.showLockedText"
                    buttonIcon: "info"
                    text: Translation.tr('Show "Locked" text')
                    checked: Config.options?.material?.lock?.showLockedText ?? true
                    onCheckedChanged: {
                        Config.setNestedValue("material.lock.showLockedText", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Display a 'Locked' label on the lock screen")
                    }
                }

                SettingsSwitch {
                    setting: "material.lock.materialShapeChars"
                    buttonIcon: "shapes"
                    text: Translation.tr('Use varying shapes for password characters')
                    checked: Config.options?.material?.lock?.materialShapeChars ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("material.lock.materialShapeChars", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Show different geometric shapes instead of bullets for password input")
                    }
                }

                SettingsSwitch {
                    setting: "lock.enableAnimation"
                    buttonIcon: "play_circle"
                    text: Translation.tr("Animate video/GIF wallpapers")
                    checked: Config.options?.lock?.enableAnimation ?? false
                    onCheckedChanged: Config.setNestedValue("lock.enableAnimation", checked)
                    StyledToolTip {
                        text: Translation.tr("Animated wallpapers on the lock screen. Costs GPU and battery.")
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Widgets")

                SettingsSwitch {
                    setting: "material.lock.widgets.weather"
                    buttonIcon: "thermostat"
                    text: Translation.tr("Weather")
                    checked: Config.options?.material?.lock?.widgets?.weather ?? true
                    onCheckedChanged: Config.setNestedValue("material.lock.widgets.weather", checked)
                }

                SettingsSwitch {
                    setting: "material.lock.widgets.media"
                    buttonIcon: "music_note"
                    text: Translation.tr("Media player")
                    checked: Config.options?.material?.lock?.widgets?.media ?? true
                    onCheckedChanged: Config.setNestedValue("material.lock.widgets.media", checked)
                }

                SettingsSwitch {
                    setting: "material.lock.widgets.lyrics"
                    visible: Config.options?.material?.lock?.widgets?.media ?? true
                    buttonIcon: "lyrics"
                    text: Translation.tr("Synced lyrics")
                    checked: Config.options?.material?.lock?.widgets?.lyrics ?? false
                    onCheckedChanged: Config.setNestedValue("material.lock.widgets.lyrics", checked)
                    StyledToolTip {
                        text: Translation.tr("Under the player, once the song has them.")
                    }
                }

                SettingsSwitch {
                    setting: "material.lock.widgets.powerButtons"
                    buttonIcon: "power_settings_new"
                    text: Translation.tr("Power buttons")
                    checked: Config.options?.material?.lock?.widgets?.powerButtons ?? true
                    onCheckedChanged: Config.setNestedValue("material.lock.widgets.powerButtons", checked)
                }

                SettingsSwitch {
                    setting: "material.lock.widgets.hintText"
                    buttonIcon: "touch_app"
                    text: Translation.tr("Unlock hint text")
                    checked: Config.options?.material?.lock?.widgets?.hintText ?? true
                    onCheckedChanged: Config.setNestedValue("material.lock.widgets.hintText", checked)
                }
            }
            ContentSubsection {
                title: Translation.tr("Style: Blurred")

                SettingsSwitch {
                    setting: "material.lock.blur.enable"
                    buttonIcon: "blur_on"
                    text: Translation.tr('Enable blur')
                    checked: Config.options?.material?.lock?.blur?.enable ?? true
                    onCheckedChanged: {
                        Config.setNestedValue("material.lock.blur.enable", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Apply blur effect to the lock screen background")
                    }
                }

                ConfigSpinBox {
                    setting: "material.lock.blur.radius"
                    icon: "blur_linear"
                    text: Translation.tr("Blur radius")
                    unit: "px"
                    value: Config.options?.material?.lock?.blur?.radius ?? 100
                    from: 0
                    to: 200
                    stepSize: 10
                    onValueModified: {
                        Config.setNestedValue("material.lock.blur.radius", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Intensity of the blur effect")
                    }
                }

                ConfigSpinBox {
                    setting: "material.lock.blur.extraZoom"
                    icon: "loupe"
                    text: Translation.tr("Extra wallpaper zoom (%)")
                    value: (Config.options?.material?.lock?.blur?.extraZoom ?? 1.1) * 100
                    from: 1
                    to: 150
                    stepSize: 2
                    onValueModified: {
                        Config.setNestedValue("material.lock.blur.extraZoom", value / 100);
                    }
                    StyledToolTip {
                        text: Translation.tr("Zoom level for the background wallpaper when blur is enabled")
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Login screen") + " · SDDM"
                tooltip: Translation.tr("Where you sign in after starting the computer. Automatic wears the look of the family you use.")

                StyledText {
                    Layout.fillWidth: true
                    visible: !MaterialThemeLoader.loginScreenInstalled
                    wrapMode: Text.Wrap
                    color: Appearance.colors.colSubtext
                    text: Translation.tr("Not installed yet: run Shima's setup and choose Extras, Install ii-pixel-sddm.")
                }

                // Ryoku draws the login screen and keeps its editor.
                ConfigSelectionArray {
                    enabled: MaterialThemeLoader.loginScreenInstalled
                    setting: "lock.loginScreen"
                    currentValue: Config.options?.lock?.loginScreen ?? "auto"
                    options: [
                        { displayName: Translation.tr("Automatic"), icon: "auto_awesome", value: "auto" },
                        { displayName: Translation.tr("Classic"), icon: "lock", value: "classic" },
                        { displayName: Translation.tr("Shima"), icon: "blur_on", value: "iris" },
                        { displayName: Translation.tr("Waffle"), icon: "grid_view", value: "waffle" },
                        { displayName: Translation.tr("NiHiL"), icon: "blur_circular", value: "nihil" },
                        { displayName: "ANSi", icon: "terminal", value: "ansi" }
                    ]
                    onSelected: (newValue) => Config.setNestedValue("lock.loginScreen", newValue)
                }
            }

            ContentSubsection {
                readonly property string look: Config.options?.lock?.loginScreen ?? "auto"
                visible: MaterialThemeLoader.loginScreenInstalled
                    && (look === "iris" || (look === "auto" && (Config.options?.panelFamily ?? "ii") === "iris"))
                title: Translation.tr("Login style")
                tooltip: Translation.tr("Cover shows your picture sharp, Frame hangs it in a mat, Lens cuts the time out of it.")

                ConfigSelectionArray {
                    setting: "lock.loginStyle"
                    currentValue: Config.options?.lock?.loginStyle ?? "lens"
                    options: [
                        { displayName: Translation.tr("Cover"), icon: "image", value: "cover" },
                        { displayName: Translation.tr("Frame"), icon: "filter_frames", value: "frame" },
                        { displayName: Translation.tr("Lens"), icon: "lens_blur", value: "lens" }
                    ]
                    onSelected: (newValue) => Config.setNestedValue("lock.loginStyle", newValue)
                }
            }
        }
    }
        }
    }
}
