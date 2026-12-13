import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../"
import "../../reusables"
import "../../reusables/guide"
import "../../reusables/canvas"
import "../../widgets"

DisplayWidgetsState {
    id: displayWidgetsRoot

    GuideScrollView {
        id: widgetsScroll
        rootObj: displayWidgetsRoot.rootObj

        SettingsRow {
            rootObj: displayWidgetsRoot.rootObj
            settingId: "widgets_hide_bar"
            icon: "󰘓"
            title: I18n.t("guide.display.widgets.hide_bar.title", "Hide the bar in the redactor")
            description: I18n.t("guide.display.widgets.hide_bar.desc", "Automatically hide the bar when editing widgets in redactor mode")
            searchKeywords: "widgets redactor hide bar panel"

            Toggle {
                id: hideBarToggle
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                checked: displayWidgetsRoot.currentHideBarInRedactor
                accentColor: ThemeBackend.mauve
                baseColor: ThemeBackend.surface1
                handleColor: ThemeBackend.crust
                handleOffColor: ThemeBackend.text
                onToggled: function(val) {
                    displayWidgetsRoot.updateWidgetsSetting("hideBarInRedactor", val);
                }
            }
        }

        SettingsRow {
            rootObj: displayWidgetsRoot.rootObj
            settingId: "widgets_show_distances"
            icon: "󰑭"
            title: I18n.t("guide.display.widgets.show_distances.title", "Show distances")
            // Ryoku: the redactor is Ryoku's Stage Editor; this row is its measuring grid.
            description: I18n.t("guide.display.widgets.show_distances.ryoku_desc", "Show the measuring grid while moving widgets in the Stage Editor and snap them to it")
            searchKeywords: "widgets redactor distances spacing gaps measurements"

            Toggle {
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                checked: displayWidgetsRoot.currentShowDistances
                accentColor: ThemeBackend.mauve
                baseColor: ThemeBackend.surface1
                handleColor: ThemeBackend.crust
                handleOffColor: ThemeBackend.text
                onToggled: function(val) {
                    displayWidgetsRoot.updateWidgetsSetting("showDistances", val);
                }
            }
        }

        // Ryoku: Ryoku's desktop owns right-click (Edit desktop, Change wallpaper,
        // Settings) and takes no rows from a store item, so Serpantinum's
        // desktop-menu actions it lacks live here.
        SettingsRow {
            rootObj: displayWidgetsRoot.rootObj
            settingId: "widgets_desktop_menu"
            icon: "󰒓"
            title: I18n.t("guide.display.widgets.desktop_menu.title", "Desktop menu")
            description: I18n.t("guide.display.widgets.desktop_menu.desc", "Shuffle the wallpaper, toggle night light, reload the shell or lock the screen")
            searchKeywords: "desktop menu right click shuffle wallpaper night light reload lock theme"

            Row {
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                spacing: displayWidgetsRoot.rootObj.s(4)

                IconButton {
                    size: displayWidgetsRoot.rootObj.s(32)
                    cornerRadius: ThemeBackend.borderRadius
                    accentColor: ThemeBackend.mauve
                    textColor: ThemeBackend.crust
                    buttonIcon: "󰒝"
                    iconFontSize: displayWidgetsRoot.rootObj.s(16)
                    onClicked: displayWidgetsRoot.shuffleWallpaper(displayWidgetsRoot.pickerMonitor)
                }

                IconButton {
                    size: displayWidgetsRoot.rootObj.s(32)
                    cornerRadius: ThemeBackend.borderRadius
                    accentColor: Gamma.anyEnabled ? ThemeBackend.peach : ThemeBackend.surface0
                    textColor: Gamma.anyEnabled ? ThemeBackend.crust : ThemeBackend.text
                    buttonIcon: "󰖔"
                    iconOffsetY: -1
                    iconFontSize: displayWidgetsRoot.rootObj.s(16)
                    onClicked: displayWidgetsRoot.toggleNightLight()
                }

                IconButton {
                    size: displayWidgetsRoot.rootObj.s(32)
                    cornerRadius: ThemeBackend.borderRadius
                    accentColor: ThemeBackend.surface0
                    textColor: ThemeBackend.text
                    buttonIcon: "󰑐"
                    iconFontSize: displayWidgetsRoot.rootObj.s(16)
                    onClicked: displayWidgetsRoot.reloadShell()
                }

                IconButton {
                    size: displayWidgetsRoot.rootObj.s(32)
                    cornerRadius: ThemeBackend.borderRadius
                    accentColor: ThemeBackend.surface0
                    textColor: ThemeBackend.text
                    buttonIcon: ""
                    iconFontSize: displayWidgetsRoot.rootObj.s(16)
                    onClicked: displayWidgetsRoot.lockScreen()
                }

                ClickButton {
                    implicitHeight: displayWidgetsRoot.rootObj.s(32)
                    cornerRadius: ThemeBackend.borderRadius
                    horizontalPadding: displayWidgetsRoot.rootObj.s(10)
                    buttonIcon: "󰸉"
                    iconFontSize: displayWidgetsRoot.rootObj.s(14)
                    textFontSize: displayWidgetsRoot.rootObj.s(12)
                    buttonText: I18n.t("guide.theme.wallpaper.select_wallpaper", "Select wallpaper")
                    accentColor: ThemeBackend.surface0
                    textColor: ThemeBackend.text
                    onClicked: displayWidgetsRoot.selectWallpaper(displayWidgetsRoot.pickerMonitor)
                }

                ClickButton {
                    implicitHeight: displayWidgetsRoot.rootObj.s(32)
                    cornerRadius: ThemeBackend.borderRadius
                    horizontalPadding: displayWidgetsRoot.rootObj.s(10)
                    buttonIcon: "󰏘"
                    iconFontSize: displayWidgetsRoot.rootObj.s(14)
                    textFontSize: displayWidgetsRoot.rootObj.s(12)
                    buttonText: I18n.t("guide.tabs.theme", "Theme")
                    accentColor: ThemeBackend.surface0
                    textColor: ThemeBackend.text
                    onClicked: displayWidgetsRoot.openThemeTab()
                }
            }
        }

        Repeater {
            model: displayWidgetsRoot.monitorsList
            delegate: WidgetMonitorCard { tab: displayWidgetsRoot }
        }

        // Ryoku: room for the widget picker docked over the bottom of the tab.
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: widgetPicker.height + displayWidgetsRoot.rootObj.s(24)
        }
    }

    // Ryoku: the redactor's bottom toolbar (WidgetPicker + its actions), docked
    // in this tab. Picking a widget adds that Python face to the chosen output
    // in Ryoku's widgets.json; the canvas itself is Ryoku's Stage Editor.
    QtObject {
        id: pickerSeam

        function addWidget(typeKey) {
            let t = WidgetRegistry.types[typeKey];
            if (!t) return;
            let picker = WidgetRegistry.pickerFor(typeKey);
            if (picker || t.requiresFilePicker) {
                imagePickerHost.open(typeKey, "", "", false);
                return;
            }
            WidgetSync.addWidget(displayWidgetsRoot.pickerMonitor, "", typeKey, NaN, NaN, NaN, NaN, 1.0, "", 0, WidgetRegistry.defaultVariant(typeKey));
        }
    }

    WidgetPicker {
        id: widgetPicker
        anchors.bottom: parent.bottom
        anchors.bottomMargin: displayWidgetsRoot.rootObj.s(16)
        anchors.horizontalCenter: parent.horizontalCenter
        z: 100
        maxWidth: displayWidgetsRoot.width - displayWidgetsRoot.rootObj.s(32)
        redactor: pickerSeam
        restoreLastSection: false
        digitShortcutsAlways: false
        visible: displayWidgetsRoot.visible

        // Ryoku: which output the picked widget lands on (more than one screen).
        ClickButton {
            visible: displayWidgetsRoot.monitorsList.length > 1
            Layout.alignment: Qt.AlignVCenter
            maxWidth: widgetPicker.s(160)
            implicitHeight: widgetPicker.controlHeight
            horizontalPadding: widgetPicker.s(12)
            cornerRadius: ThemeBackend.borderRadius
            buttonIcon: "󰍹"
            iconFontSize: widgetPicker.s(14)
            buttonText: displayWidgetsRoot.pickerMonitor
            textFontSize: widgetPicker.s(12)
            accentColor: ThemeBackend.surface0
            textColor: ThemeBackend.text
            onClicked: {
                let list = displayWidgetsRoot.monitorsList;
                let i = list.findIndex(m => m.name === displayWidgetsRoot.pickerMonitor);
                displayWidgetsRoot.pickerMonitor = list[(i + 1) % list.length].name;
            }
        }

        IconButton {
            size: widgetPicker.controlHeight
            cornerRadius: ThemeBackend.borderRadius
            buttonIcon: "󰕰"
            iconFontSize: widgetPicker.s(16)
            accentColor: displayWidgetsRoot.currentShowDistances ? ThemeBackend.mauve : ThemeBackend.surface0
            textColor: displayWidgetsRoot.currentShowDistances ? ThemeBackend.crust : ThemeBackend.text
            Layout.alignment: Qt.AlignVCenter
            onClicked: displayWidgetsRoot.updateWidgetsSetting("showDistances", !displayWidgetsRoot.currentShowDistances)
        }

        IconButton {
            size: widgetPicker.controlHeight
            cornerRadius: ThemeBackend.borderRadius
            buttonIcon: "󰑐"
            iconFontSize: widgetPicker.s(16)
            accentColor: ThemeBackend.surface0
            textColor: ThemeBackend.text
            Layout.alignment: Qt.AlignVCenter
            visible: (displayWidgetsRoot.monitorWidgetsMap[displayWidgetsRoot.pickerMonitor] || []).length > 0
            onClicked: WidgetSync.clearWidgets(displayWidgetsRoot.pickerMonitor)
        }

        ClickButton {
            Layout.alignment: Qt.AlignVCenter
            maxWidth: widgetPicker.s(160)
            implicitHeight: widgetPicker.controlHeight
            horizontalPadding: widgetPicker.s(14)
            cornerRadius: ThemeBackend.borderRadius
            buttonText: I18n.t("guide.display.widgets.open", "Open redactor")
            textFontSize: widgetPicker.s(12)
            accentColor: ThemeBackend.mauve
            textColor: ThemeBackend.crust
            onClicked: displayWidgetsRoot.openRedactor(displayWidgetsRoot.pickerMonitor)
        }
    }

    RedactorImagePickerHost {
        id: imagePickerHost
        rootObj: displayWidgetsRoot.rootObj
        onImagePicked: function(targetType, targetId, filePath, fileName) {
            if (targetId !== "") {
                WidgetSync.setImagePath(displayWidgetsRoot.pickerMonitor, targetId, filePath);
            } else {
                WidgetSync.addWidget(displayWidgetsRoot.pickerMonitor, "", targetType, NaN, NaN, NaN, NaN, 1.0, filePath, 0, WidgetRegistry.defaultVariant(targetType));
            }
        }
    }
}
