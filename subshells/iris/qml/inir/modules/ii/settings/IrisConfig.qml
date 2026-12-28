import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.ii.kit

ContentPage {
    id: root
    settingsPageIndex: 28
    settingsPageName: "Shima"
    property string activeSection: "design"
    readonly property bool familyActive: (Config.options?.panelFamily ?? "ii") === "iris"
    // User modules live on the Island's Desktop page. They are stored in the
    // established module lists; any list counts as "on".
    readonly property var slotOptions: [
        { displayName: Translation.tr("Off"), value: "off" },
        { displayName: Translation.tr("On the Island"), value: "right" }
    ]

    function listFor(slot: string): var {
        if (slot === "left") return Config.options?.iris?.bar?.leftModules ?? []
        if (slot === "center") return Config.options?.iris?.bar?.centerModules ?? []
        if (slot === "right") return Config.options?.iris?.bar?.rightModules ?? []
        return []
    }
    function slotFor(moduleId: string): string {
        for (const slot of ["left", "center", "right"]) {
            if (root.listFor(slot).includes(moduleId)) return slot
        }
        return "off"
    }
    function onIsland(moduleId: string): bool { return root.slotFor(moduleId) !== "off" }
    function setModuleSlot(moduleId: string, slot: string): void {
        const left = [...root.listFor("left")].filter(id => id !== moduleId)
        const center = [...root.listFor("center")].filter(id => id !== moduleId)
        const right = [...root.listFor("right")].filter(id => id !== moduleId)
        const target = slot === "left" ? left : slot === "center" ? center : right
        if (slot !== "off") target.push(moduleId)
        Config.setNestedValues({
            "iris.bar.leftModules": left,
            "iris.bar.centerModules": center,
            "iris.bar.rightModules": right
        })
    }
    function canMoveModule(moduleId: string, delta: int): bool {
        const slot = root.slotFor(moduleId)
        if (slot === "off") return false
        const list = root.listFor(slot)
        const index = list.indexOf(moduleId)
        const target = index + delta
        return index >= 0 && target >= 0 && target < list.length
    }
    function moveModule(moduleId: string, delta: int): void {
        const slot = root.slotFor(moduleId)
        if (slot === "off") return
        const list = [...root.listFor(slot)]
        const index = list.indexOf(moduleId)
        const target = index + delta
        if (index < 0 || target < 0 || target >= list.length) return
        const moved = list[index]
        list.splice(index, 1)
        list.splice(target, 0, moved)
        Config.setNestedValue("iris.bar." + slot + "Modules", list)
    }

    SettingsTaskNavigator {
        icon: "visibility"
        title: "Shima"
        description: Translation.tr("Shima's Island family: a living Island, Dock, Spotlight, side panels and desktop widgets.")
        summary: Translation.tr("Design · Island · modules · surfaces")
        currentValue: root.activeSection
        onSelected: value => root.activeSection = value
        options: [
            { displayName: Translation.tr("Design"), icon: "palette", value: "design" },
            { displayName: Translation.tr("Island"), icon: "toolbar", value: "bar" },
            { displayName: Translation.tr("Modules"), icon: "extension", value: "modules" },
            { displayName: Translation.tr("Surfaces"), icon: "web_asset", value: "surfaces" },
            { displayName: Translation.tr("Side panels"), icon: "dock_to_right", value: "sidebars" }
        ]
    }

    SettingsTaskLoader {
        requested: root.activeSection === "design"
        sourceComponent: Component {
            SettingsCardSection {
                settingsTaskSection: "design"
                expanded: true
                icon: "visibility"
                title: Translation.tr("Shima family")
                SettingsGroup {
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Appearance.sizes.spacingMedium
                        MaterialSymbol {
                            text: "visibility"
                            iconSize: Appearance.font.pixelSize.huge
                            color: Appearance.colors.colPrimary
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            StyledText {
                                text: root.familyActive ? Translation.tr("Shima is active") : Translation.tr("Shima is ready")
                                font.weight: Font.DemiBold
                            }
                            StyledText {
                                Layout.fillWidth: true
                                text: Translation.tr("Island chrome stays lightweight; Dock and desktop widgets can be enabled independently.")
                                color: Appearance.colors.colSubtext
                                font.pixelSize: Appearance.font.pixelSize.smaller
                                wrapMode: Text.WordWrap
                            }
                        }
                        RippleButton {
                            visible: !root.familyActive
                            implicitWidth: 116
                            implicitHeight: 38
                            buttonRadius: Appearance.rounding.small
                            colBackground: Appearance.colors.colPrimaryContainer
                            colBackgroundHover: Appearance.colors.colPrimaryContainerHover
                            colRipple: Appearance.colors.colPrimaryContainerActive
                            onClicked: ShellExec.ipc("panelFamily", "set", ["iris"])
                            StyledText {
                                anchors.centerIn: parent
                                text: Translation.tr("Activate")
                                color: Appearance.colors.colOnPrimaryContainer
                                font.weight: Font.Bold
                            }
                        }
                    }
                }
            }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "design"
        sourceComponent: Component {
            SettingsCardSection {
                settingsTaskSection: "design"
                expanded: true
                icon: "design_services"
                title: Translation.tr("Visual system")
                SettingsGroup {
                    ConfigRow {
                        uniform: true
                        ConfigSpinBox {
                            setting: "iris.appearance.density"
                            icon: "density_medium"
                            text: Translation.tr("Density (%)")
                            value: Math.round((Config.options?.iris?.appearance?.density ?? 1.0) * 100)
                            from: 80
                            to: 135
                            stepSize: 5
                            onValueModified: Config.setNestedValue("iris.appearance.density", value / 100)
                        }
                    }
                    SettingsSwitch {
                        setting: "iris.appearance.motion"
                        buttonIcon: "animation"
                        text: Translation.tr("Motion")
                        checked: Config.options?.iris?.appearance?.motion ?? true
                        onCheckedChanged: Config.setNestedValue("iris.appearance.motion", checked)
                    }
                }
            }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "bar"
        sourceComponent: Component {
            SettingsCardSection {
                settingsTaskSection: "bar"
                expanded: true
                icon: "toolbar"
                title: Translation.tr("Island geometry")
                SettingsGroup {
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Appearance.sizes.spacingMedium
                        StyledText {
                            Layout.fillWidth: true
                            text: Translation.tr("Position")
                        }
                        SettingResetMark { setting: "iris.bar.position" }
                        StyledComboBox {
                            Layout.preferredWidth: 150
                            model: [
                                { displayName: Translation.tr("Top"), value: "top" },
                                { displayName: Translation.tr("Bottom"), value: "bottom" }
                            ]
                            textRole: "displayName"
                            currentIndex: String(Config.options?.iris?.bar?.position ?? "top") === "bottom" ? 1 : 0
                            onActivated: index => Config.setNestedValue("iris.bar.position", model[index].value)
                        }
                    }
                    ConfigRow {
                        uniform: true
                        ConfigSpinBox {
                            setting: "iris.bar.height"
                            icon: "height"
                            text: Translation.tr("Height")
                            unit: "px"
                            value: Config.options?.iris?.bar?.height ?? 42
                            from: 32
                            to: 64
                            onValueModified: Config.setNestedValue("iris.bar.height", value)
                        }
                        ConfigSpinBox {
                            setting: "iris.bar.margin"
                            icon: "space_bar"
                            text: Translation.tr("Screen gap")
                            unit: "px"
                            value: Config.options?.iris?.bar?.margin ?? 8
                            from: 0
                            to: 24
                            onValueModified: Config.setNestedValue("iris.bar.margin", value)
                        }
                    }
                    SettingsSwitch {
                        setting: "iris.bar.autoHide"
                        buttonIcon: "visibility_off"
                        text: Translation.tr("Automatically hide")
                        checked: Config.options?.iris?.bar?.autoHide ?? false
                        onCheckedChanged: Config.setNestedValue("iris.bar.autoHide", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.bar.reserveSpace"
                        buttonIcon: "view_compact"
                        text: Translation.tr("Reserve workspace space")
                        visible: !(Config.options?.iris?.bar?.autoHide ?? false)
                        checked: Config.options?.iris?.bar?.reserveSpace ?? true
                        onCheckedChanged: Config.setNestedValue("iris.bar.reserveSpace", checked)
                    }
                }
            }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "modules"
        sourceComponent: Component {
            SettingsCardSection {
                settingsTaskSection: "modules"
                expanded: false
                icon: "extension"
                title: Translation.tr("Island modules")
                SettingsGroup {
                    StyledText {
                        Layout.fillWidth: true
                        text: Translation.tr("Custom widgets can expose a compact Shima component; enabled ones appear on the Island's Desktop page, in this order.")
                        color: Appearance.colors.colSubtext
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        wrapMode: Text.WordWrap
                    }
                    Repeater {
                        model: CustomWidgets.ready
                            ? CustomWidgets.widgets.filter(widget => String(widget.faces?.iris?.path ?? "").length > 0)
                            : []
                        RowLayout {
                            required property var modelData
                            readonly property string moduleId: "custom:" + modelData.id
                            Layout.fillWidth: true
                            spacing: Appearance.sizes.spacingMedium
                            SmartAppIcon {
                                icon: modelData.icon || "extension"
                                iconSize: Appearance.font.pixelSize.larger
                                monochrome: true
                                color: Appearance.colors.colPrimary
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                StyledText { text: modelData.name; font.weight: Font.DemiBold }
                                StyledText {
                                    text: modelData.description
                                    color: Appearance.colors.colSubtext
                                    font.pixelSize: Appearance.font.pixelSize.smallest
                                    elide: Text.ElideRight
                                }
                            }
                            StyledComboBox {
                                Layout.preferredWidth: 140
                                model: root.slotOptions
                                textRole: "displayName"
                                currentIndex: root.onIsland(parent.moduleId) ? 1 : 0
                                onActivated: index => root.setModuleSlot(parent.moduleId, model[index].value)
                            }
                            IconToolbarButton {
                                visible: root.slotFor(parent.moduleId) !== "off"
                                enabled: root.canMoveModule(parent.moduleId, -1)
                                implicitWidth: 30
                                implicitHeight: 30
                                iconSize: 17
                                text: "arrow_back"
                                onClicked: root.moveModule(parent.moduleId, -1)
                                StyledToolTip { text: Translation.tr("Move earlier") }
                            }
                            IconToolbarButton {
                                visible: root.slotFor(parent.moduleId) !== "off"
                                enabled: root.canMoveModule(parent.moduleId, 1)
                                implicitWidth: 30
                                implicitHeight: 30
                                iconSize: 17
                                text: "arrow_forward"
                                onClicked: root.moveModule(parent.moduleId, 1)
                                StyledToolTip { text: Translation.tr("Move later") }
                            }
                        }
                    }
                    StyledText {
                        Layout.fillWidth: true
                        visible: CustomWidgets.ready
                            && CustomWidgets.widgets.filter(widget => String(widget.faces?.iris?.path ?? "").length > 0).length === 0
                        text: Translation.tr("No custom Shima modules installed.") // Ryoku
                        color: Appearance.colors.colSubtext
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "surfaces"
        sourceComponent: Component {
            SettingsCardSection {
                settingsTaskSection: "surfaces"
                expanded: true
                icon: "toggle_on"
                title: Translation.tr("On-demand surfaces")

                SettingsGroup {
                    SettingsSwitch {
                        setting: "iris.modules.desktopWidgets"
                        buttonIcon: "widgets"
                        text: Translation.tr("Desktop widgets")
                        checked: Config.options?.iris?.modules?.desktopWidgets ?? true
                        onCheckedChanged: Config.setNestedValue("iris.modules.desktopWidgets", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.dock.enable"
                        buttonIcon: "dock_to_bottom"
                        text: Translation.tr("Dock")
                        checked: Config.options?.iris?.dock?.enable ?? true
                        onCheckedChanged: Config.setNestedValue("iris.dock.enable", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.dock.autoHide"
                        buttonIcon: "visibility"
                        text: Translation.tr("Automatically hide dock")
                        checked: Config.options?.iris?.dock?.autoHide ?? true
                        onCheckedChanged: Config.setNestedValue("iris.dock.autoHide", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.dock.blur"
                        buttonIcon: "blur_on"
                        text: Translation.tr("Dock blur")
                        checked: Config.options?.iris?.dock?.blur ?? false
                        onCheckedChanged: Config.setNestedValue("iris.dock.blur", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.dock.magnification"
                        buttonIcon: "zoom_in"
                        text: Translation.tr("Magnify icons on hover")
                        checked: Config.options?.iris?.dock?.magnification ?? true
                        onCheckedChanged: Config.setNestedValue("iris.dock.magnification", checked)
                    }
                    ConfigSpinBox {
                        setting: "iris.dock.iconSize"
                        icon: "photo_size_select_small"
                        text: Translation.tr("Dock icon size")
                        unit: "px"
                        value: Config.options?.iris?.dock?.iconSize ?? 40
                        from: 28
                        to: 64
                        stepSize: 2
                        onValueModified: Config.setNestedValue("iris.dock.iconSize", value)
                    }
                    SettingsSwitch {
                        setting: "iris.modules.palette"
                        buttonIcon: "search"
                        text: Translation.tr("Palette")
                        checked: Config.options?.iris?.modules?.palette ?? true
                        onCheckedChanged: Config.setNestedValue("iris.modules.palette", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.modules.controlCenter"
                        buttonIcon: "tune"
                        text: Translation.tr("Control center")
                        checked: Config.options?.iris?.modules?.controlCenter ?? true
                        onCheckedChanged: Config.setNestedValue("iris.modules.controlCenter", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.modules.notificationPopup"
                        buttonIcon: "notifications"
                        text: Translation.tr("Notification popups")
                        checked: Config.options?.iris?.modules?.notificationPopup ?? true
                        onCheckedChanged: Config.setNestedValue("iris.modules.notificationPopup", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.modules.osd"
                        buttonIcon: "monitoring"
                        text: Translation.tr("OSD")
                        checked: Config.options?.iris?.modules?.osd ?? true
                        onCheckedChanged: Config.setNestedValue("iris.modules.osd", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.modules.sessionScreen"
                        buttonIcon: "power_settings_new"
                        text: Translation.tr("Session screen")
                        checked: Config.options?.iris?.modules?.sessionScreen ?? true
                        onCheckedChanged: Config.setNestedValue("iris.modules.sessionScreen", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.modules.lock"
                        buttonIcon: "lock"
                        text: Translation.tr("Lock screen")
                        checked: Config.options?.iris?.modules?.lock ?? true
                        onCheckedChanged: Config.setNestedValue("iris.modules.lock", checked)
                    }
                    SettingsSwitch {
                        setting: "iris.modules.polkit"
                        buttonIcon: "admin_panel_settings"
                        text: Translation.tr("Polkit authentication")
                        checked: Config.options?.iris?.modules?.polkit ?? true
                        onCheckedChanged: Config.setNestedValue("iris.modules.polkit", checked)
                    }
                }
            }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "surfaces"
        sourceComponent: Component {
            SettingsCardSection {
                settingsTaskSection: "surfaces"
                expanded: false
                icon: "aspect_ratio"
                title: Translation.tr("Surface sizing")

                SettingsGroup {
                    ConfigSpinBox {
                        setting: "iris.palette.width"
                        icon: "search"
                        text: Translation.tr("Palette width")
                        unit: "px"
                        value: Config.options?.iris?.palette?.width ?? 640
                        from: 420
                        to: 900
                        stepSize: 10
                        onValueModified: Config.setNestedValue("iris.palette.width", value)
                    }
                    ConfigSpinBox {
                        setting: "iris.palette.maxResults"
                        icon: "format_list_numbered"
                        text: Translation.tr("Palette results")
                        value: Config.options?.iris?.palette?.maxResults ?? 8
                        from: 3
                        to: 14
                        onValueModified: Config.setNestedValue("iris.palette.maxResults", value)
                    }
                    SettingsSwitch {
                        setting: "iris.palette.showHints"
                        buttonIcon: "keyboard"
                        text: Translation.tr("Palette shortcut hints")
                        checked: Config.options?.iris?.palette?.showHints ?? true
                        onCheckedChanged: Config.setNestedValue("iris.palette.showHints", checked)
                    }
                    ConfigRow {
                        uniform: true
                        ConfigSpinBox {
                            setting: "iris.controlCenter.width"
                            icon: "tune"
                            text: Translation.tr("Control width")
                            unit: "px"
                            value: Config.options?.iris?.controlCenter?.width ?? 360
                            from: 300
                            to: 540
                            stepSize: 10
                            onValueModified: Config.setNestedValue("iris.controlCenter.width", value)
                        }
                        ConfigSpinBox {
                            setting: "iris.notifications.width"
                            icon: "notifications"
                            text: Translation.tr("Notification width")
                            unit: "px"
                            value: Config.options?.iris?.notifications?.width ?? 380
                            from: 300
                            to: 560
                            stepSize: 10
                            onValueModified: Config.setNestedValue("iris.notifications.width", value)
                        }
                    }
                    ConfigSpinBox {
                        setting: "iris.osd.width"
                        icon: "monitoring"
                        text: Translation.tr("OSD width")
                        unit: "px"
                        value: Config.options?.iris?.osd?.width ?? 320
                        from: 260
                        to: 520
                        stepSize: 10
                        onValueModified: Config.setNestedValue("iris.osd.width", value)
                    }
                }
            }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "sidebars"
        sourceComponent: Component {
            ColumnLayout {
                Repeater {
                    model: ["left", "right"]
                    SettingsCardSection {
                        id: sideSection
                        required property string modelData
                        readonly property string path: "iris.sidebars." + modelData
                        readonly property var options: Config.options?.iris?.sidebars?.[modelData] ?? ({})
                        Layout.fillWidth: true
                        settingsTaskSection: "sidebars"
                        expanded: true
                        icon: modelData === "left" ? "dock_to_left" : "dock_to_right"
                        title: modelData === "left" ? Translation.tr("Focus · left") : Translation.tr("Today · right")
                        SettingsGroup {
                            SettingsSwitch {
                                setting: sideSection.path + ".enable"
                                text: Translation.tr("Enable panel")
                                checked: sideSection.options.enable ?? true
                                onCheckedChanged: Config.setNestedValue(sideSection.path + ".enable", checked)
                            }
                            ConfigSpinBox {
                                setting: sideSection.path + ".width"
                                text: Translation.tr("Width")
                                unit: "px"
                                value: sideSection.options.width ?? 380
                                from: 300; to: 600; stepSize: 10
                                onValueModified: Config.setNestedValue(sideSection.path + ".width", value)
                            }
                            ConfigSpinBox {
                                setting: sideSection.path + ".height"
                                text: Translation.tr("Height (%)")
                                value: sideSection.options.height ?? 88
                                from: 45; to: 100
                                onValueModified: Config.setNestedValue(sideSection.path + ".height", value)
                            }
                            RowLayout {
                                StyledText { Layout.fillWidth: true; text: Translation.tr("Alignment") }
                                StyledComboBox {
                                    setting: sideSection.path + ".alignment"
                                    model: [{displayName: Translation.tr("Top"), value:"top"}, {displayName: Translation.tr("Center"), value:"center"}, {displayName: Translation.tr("Bottom"), value:"bottom"}]
                                    textRole: "displayName"
                                    currentIndex: Math.max(0, model.findIndex(item => item.value === (sideSection.options.alignment ?? "center")))
                                    onActivated: index => Config.setNestedValue(sideSection.path + ".alignment", model[index].value)
                                }
                            }
                            SettingsSwitch {
                                setting: sideSection.path + ".notch"
                                text: Translation.tr("Attach to the screen edge")
                                checked: sideSection.options.notch ?? false
                                onCheckedChanged: Config.setNestedValue(sideSection.path + ".notch", checked)
                            }
                            SettingsSwitch {
                                setting: sideSection.path + ".hoverReveal"
                                text: Translation.tr("Reveal on hover")
                                checked: sideSection.options.hoverReveal ?? false
                                onCheckedChanged: Config.setNestedValue(sideSection.path + ".hoverReveal", checked)
                            }
                            SettingsSwitch {
                                setting: sideSection.path + ".pinned"
                                text: Translation.tr("Keep open")
                                checked: sideSection.options.pinned ?? false
                                onCheckedChanged: Config.setNestedValue(sideSection.path + ".pinned", checked)
                            }
                            StyledText {
                                Layout.fillWidth: true
                                text: Translation.tr("Use Customize in each panel to choose and reorder its sections.")
                                wrapMode: Text.WordWrap
                                color: Appearance.colors.colSubtext
                            }
                            RippleButton {
                                enabled: root.familyActive && (sideSection.options.enable ?? true)
                                text: Translation.tr("Open and customize")
                                onClicked: {
                                    GlobalStates.settingsOverlayOpen = false
                                    if (sideSection.modelData === "left") GlobalStates.openSidebarLeft("")
                                    else GlobalStates.openSidebarRight("")
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
