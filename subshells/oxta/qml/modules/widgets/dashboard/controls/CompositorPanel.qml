pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import "../../../theme"
import "../../../components"
import "../../../globals"
import "../../../services"
import "../../../../config"

Item {
    id: root

    property int maxContentWidth: 480
    readonly property int contentWidth: Math.min(width, maxContentWidth)
    readonly property real sideMargin: (width - contentWidth) / 2

    property string currentSection: ""

    // Ryoku: the compositor is driven from Ryoku's desktop store, not Ambxst's
    // axctl. The adapter reads the store when this panel is shown and saves the
    // edited leaves back (`ryoku-hub desktop save`); a row is shown only when the
    // running compositor reads its store field, so no row edits an ignored value.
    CompositorConfig {
        id: compositorStore
        active: root.visible
    }

    readonly property string compositorName: compositorStore.provider !== "" ? compositorStore.provider.charAt(0).toUpperCase() + compositorStore.provider.slice(1) : I18n.t("settings.compositor")

    component SectionButton: StyledRect {
        id: sectionBtn
        required property string text
        required property string sectionId

        property bool isHovered: false

        variant: isHovered ? "focus" : "pane"
        Layout.fillWidth: true
        Layout.preferredHeight: 56
        radius: Styling.radius(0)

        RowLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 16

            Text {
                text: sectionBtn.text
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(0)
                font.bold: true
                color: Colors.overBackground
                Layout.fillWidth: true
            }

            Text {
                text: Icons.caretRight
                font.family: Icons.font
                font.pixelSize: 20
                color: Colors.overSurfaceVariant
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: sectionBtn.isHovered = true
            onExited: sectionBtn.isHovered = false
            onClicked: root.currentSection = sectionBtn.sectionId
        }
    }

    // Available color names for color picker
    readonly property var colorNames: Colors.availableColorNames

    // Color picker state
    property bool colorPickerActive: false
    property var colorPickerColorNames: []
    property string colorPickerCurrentColor: ""
    property string colorPickerDialogTitle: ""
    property var colorPickerCallback: null

    function openColorPicker(colorNames, currentColor, dialogTitle, callback) {
        // Ensure colorNames is a valid array for QML
        colorPickerColorNames = colorNames;
        // Ensure currentColor is a string
        colorPickerCurrentColor = currentColor.toString();
        // Ensure dialogTitle is a string
        colorPickerDialogTitle = dialogTitle ? dialogTitle.toString() : "";
        colorPickerCallback = callback;
        colorPickerActive = true;
    }

    function closeColorPicker() {
        colorPickerActive = false;
        colorPickerCallback = null;
    }

    function handleColorSelected(color) {
        if (colorPickerCallback) {
            colorPickerCallback(color);
        }
        colorPickerCurrentColor = color;
    }

    // Inline component for toggle rows
    component ToggleRow: RowLayout {
        id: toggleRowRoot
        property string label: ""
        property bool checked: false
        signal toggled(bool value)

        // Track if we're updating from external binding
        property bool _updating: false

        onCheckedChanged: {
            if (!_updating && toggleSwitch.checked !== checked) {
                _updating = true;
                toggleSwitch.checked = checked;
                _updating = false;
            }
        }

        Layout.fillWidth: true
        spacing: 8

        Text {
            text: toggleRowRoot.label
            font.family: Config.theme.font
            font.pixelSize: Styling.fontSize(0)
            color: Colors.overBackground
            Layout.fillWidth: true
        }

        Switch {
            id: toggleSwitch
            checked: toggleRowRoot.checked

            onCheckedChanged: {
                if (!toggleRowRoot._updating && checked !== toggleRowRoot.checked) {
                    toggleRowRoot.toggled(checked);
                }
            }

            indicator: Rectangle {
                implicitWidth: 40
                implicitHeight: 20
                x: toggleSwitch.leftPadding
                y: parent.height / 2 - height / 2
                radius: height / 2
                color: toggleSwitch.checked ? Styling.srItem("overprimary") : Colors.surfaceBright
                border.color: toggleSwitch.checked ? Styling.srItem("overprimary") : Colors.outline

                Behavior on color {
                    enabled: Config.animDuration > 0
                    ColorAnimation {
                        duration: Config.animDuration / 2
                    }
                }

                Rectangle {
                    x: toggleSwitch.checked ? parent.width - width - 2 : 2
                    y: 2
                    width: parent.height - 4
                    height: width
                    radius: width / 2
                    color: toggleSwitch.checked ? Colors.background : Colors.overSurfaceVariant

                    Behavior on x {
                        enabled: Config.animDuration > 0
                        NumberAnimation {
                            duration: Config.animDuration / 2
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
            background: null
        }
    }

    // Inline component for number input rows
    component NumberInputRow: RowLayout {
        id: numberInputRowRoot
        property string label: ""
        property int value: 0
        property int minValue: 0
        property int maxValue: 100
        property string suffix: ""
        signal valueEdited(int newValue)

        Layout.fillWidth: true
        spacing: 8
        opacity: enabled ? 1.0 : 0.5

        Text {
            text: numberInputRowRoot.label
            font.family: Config.theme.font
            font.pixelSize: Styling.fontSize(0)
            color: Colors.overBackground
            Layout.fillWidth: true
        }

        StyledRect {
            variant: "common"
            Layout.preferredWidth: 60
            Layout.preferredHeight: 32
            radius: Styling.radius(-2)

            TextInput {
                id: numberTextInput
                anchors.fill: parent
                anchors.margins: 8
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(0)
                color: Colors.overBackground
                selectByMouse: true
                clip: true
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                validator: IntValidator {
                    bottom: numberInputRowRoot.minValue
                    top: numberInputRowRoot.maxValue
                }

                // Sync text when external value changes
                readonly property int configValue: numberInputRowRoot.value
                onConfigValueChanged: {
                    if (!activeFocus && text !== configValue.toString()) {
                        text = configValue.toString();
                    }
                }
                Component.onCompleted: text = configValue.toString()

                onEditingFinished: {
                    let newVal = parseInt(text);
                    if (!isNaN(newVal)) {
                        newVal = Math.max(numberInputRowRoot.minValue, Math.min(numberInputRowRoot.maxValue, newVal));
                        numberInputRowRoot.valueEdited(newVal);
                    }
                }
            }
        }

        Text {
            text: numberInputRowRoot.suffix
            font.family: Config.theme.font
            font.pixelSize: Styling.fontSize(0)
            color: Colors.overSurfaceVariant
            visible: suffix !== ""
        }
    }

    // Inline component for decimal input rows
    component DecimalInputRow: RowLayout {
        id: decimalInputRowRoot
        property string label: ""
        property real value: 0.0
        property real minValue: 0.0
        property real maxValue: 1.0
        property string suffix: ""
        signal valueEdited(real newValue)

        Layout.fillWidth: true
        spacing: 8
        opacity: enabled ? 1.0 : 0.5

        Text {
            text: decimalInputRowRoot.label
            font.family: Config.theme.font
            font.pixelSize: Styling.fontSize(0)
            color: Colors.overBackground
            Layout.fillWidth: true
        }

        StyledRect {
            variant: "common"
            Layout.preferredWidth: 60
            Layout.preferredHeight: 32
            radius: Styling.radius(-2)

            TextInput {
                id: decimalTextInput
                anchors.fill: parent
                anchors.margins: 8
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(0)
                color: Colors.overBackground
                selectByMouse: true
                clip: true
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                validator: DoubleValidator {
                    bottom: decimalInputRowRoot.minValue
                    top: decimalInputRowRoot.maxValue
                    decimals: 2
                }

                // Sync text when external value changes
                readonly property real configValue: decimalInputRowRoot.value
                onConfigValueChanged: {
                    if (!activeFocus) {
                        // Check if roughly equal to avoid formatting loops
                        if (Math.abs(parseFloat(text) - configValue) > 0.001 || text === "")
                            text = configValue.toFixed(1); // Default format
                    }
                }
                Component.onCompleted: text = configValue.toFixed(1)

                onEditingFinished: {
                    let newVal = parseFloat(text);
                    if (!isNaN(newVal)) {
                        newVal = Math.max(decimalInputRowRoot.minValue, Math.min(decimalInputRowRoot.maxValue, newVal));
                        decimalInputRowRoot.valueEdited(newVal);
                    }
                }
            }
        }

        Text {
            text: decimalInputRowRoot.suffix
            font.family: Config.theme.font
            font.pixelSize: Styling.fontSize(0)
            color: Colors.overSurfaceVariant
            visible: suffix !== ""
        }
    }

    // Inline component for Border Gradients (Multi-color list)
    component BorderGradientRow: ColumnLayout {
        id: gradientRow
        property string label: ""
        property var colors: []
        property string dialogTitle: ""
        property bool enabled: true
        signal colorsEdited(var newColors)

        spacing: 8
        Layout.fillWidth: true
        opacity: enabled ? 1.0 : 0.5

        // Header
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: gradientRow.label
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(0)
                color: Colors.overBackground
                Layout.fillWidth: true
            }
            Text {
                text: I18n.t("compositor.right_click_remove")
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(-2)
                color: Colors.overSurfaceVariant
                visible: gradientRow.colors.length > 1
            }
        }

        // Color List
        Flow {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                id: colorsRepeater
                model: gradientRow.colors
                delegate: MouseArea {
                    width: 32
                    height: 32
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton

                    required property int index
                    required property var modelData

                    // Swatch
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: Config.resolveColor(parent.modelData)
                        border.width: 2
                        border.color: parent.containsMouse ? Styling.srItem("overprimary") : Colors.outline

                        // Inner check for visual depth
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width - 4
                            height: width
                            radius: width / 2
                            color: "transparent"
                            border.width: 1
                            border.color: Colors.surface
                            opacity: 0.3
                        }
                    }

                    // Tooltip
                    StyledToolTip {
                        text: parent.modelData.toString()
                        visible: parent.containsMouse && !contextMenu.visible
                    }

                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            // Remove color (if more than 1)
                            if (gradientRow.colors.length > 1) {
                                let newColors = [...gradientRow.colors];
                                newColors.splice(index, 1);
                                gradientRow.colorsEdited(newColors);
                            }
                        } else {
                            // Edit color
                            root.openColorPicker(root.colorNames, modelData, gradientRow.dialogTitle, function (selectedColor) {
                                let newColors = [...gradientRow.colors];
                                newColors[index] = selectedColor;
                                gradientRow.colorsEdited(newColors);
                            });
                        }
                    }
                }
            }
            // Ryoku: no "add colour" button. The desktop store holds one active and
            // one inactive border colour, so a gradient would not reach the
            // compositor; a list carried over from Ambxst can still be trimmed.
        }
    }

    // Inline component for Compositor Tabs
    component CompositorTabButton: StyledRect {
        id: tabBtn
        property string label: ""
        property string icon: ""
        property string image: ""
        property bool isSelected: false
        signal clicked

        variant: isSelected ? "primary" : (hoverHandler.hovered ? "focus" : "common")
        Layout.preferredWidth: 140
        Layout.preferredHeight: 36
        radius: isSelected ? Styling.radius(0) / 2 : Styling.radius(0)
        enableShadow: true

        HoverHandler {
            id: hoverHandler
        }
        TapHandler {
            onTapped: tabBtn.clicked()
        }

        RowLayout {
            anchors.centerIn: parent
            spacing: 8

            // Image Icon (with effect)
            Image {
                mipmap: true
                visible: tabBtn.image !== ""
                source: tabBtn.image
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                sourceSize: Qt.size(32, 32)
                fillMode: Image.PreserveAspectFit
                smooth: true

                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: tabBtn.item
                }
            }

            // Font Icon
            Text {
                visible: tabBtn.icon !== "" && tabBtn.image === ""
                text: tabBtn.icon
                font.family: Icons.font
                font.pixelSize: 14
                color: tabBtn.item
            }

            // Label
            Text {
                text: tabBtn.label
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(0)
                font.bold: true
                color: tabBtn.item
            }
        }
    }

    // Main content
    Flickable {
        id: mainFlickable
        anchors.fill: parent
        contentHeight: mainColumn.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: !root.colorPickerActive

        // Horizontal slide + fade animation
        opacity: root.colorPickerActive ? 0 : 1
        transform: Translate {
            x: root.colorPickerActive ? -30 : 0

            Behavior on x {
                enabled: Config.animDuration > 0
                NumberAnimation {
                    duration: Config.animDuration / 2
                    easing.type: Easing.OutQuart
                }
            }
        }

        Behavior on opacity {
            enabled: Config.animDuration > 0
            NumberAnimation {
                duration: Config.animDuration / 2
                easing.type: Easing.OutQuart
            }
        }

        ColumnLayout {
            id: mainColumn
            width: mainFlickable.width
            spacing: 8

            // Header wrapper
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: titlebar.height

                PanelTitlebar {
                    id: titlebar
                    width: root.contentWidth
                    anchors.horizontalCenter: parent.horizontalCenter
                    title: root.currentSection === "" ? I18n.t("settings.compositor") : I18n.t("compositor." + root.currentSection)
                    statusText: GlobalStates.compositorHasChanges ? "Unsaved changes" : ""
                    statusColor: Colors.error

                    actions: {
                        let baseActions = [
                            {
                                icon: Icons.arrowCounterClockwise,
                                tooltip: I18n.t("compositor.discard"),
                                enabled: GlobalStates.compositorHasChanges,
                                onClicked: function () {
                                    GlobalStates.discardCompositorChanges();
                                }
                            },
                            {
                                icon: Icons.disk,
                                tooltip: I18n.t("compositor.apply"),
                                enabled: GlobalStates.compositorHasChanges,
                                onClicked: function () {
                                    GlobalStates.applyCompositorChanges();
                                }
                            }
                        ];

                        if (root.currentSection !== "") {
                            return [
                                {
                                    icon: Icons.arrowLeft,
                                    tooltip: I18n.t("compositor.back"),
                                    onClicked: function () {
                                        root.currentSection = "";
                                    }
                                }
                            ].concat(baseActions);
                        }

                        return baseActions;
                    }
                }
            }

            // Tabs Switch
            Item {
                visible: root.currentSection === ""
                Layout.fillWidth: true
                Layout.preferredHeight: 40

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    CompositorTabButton {
                        // Ryoku: the running compositor's name, not Ambxst's
                        // Hyprland-only tab (its logo is not shipped).
                        label: root.compositorName
                        icon: Icons.layout
                        isSelected: stackLayout.currentIndex === 0
                        onClicked: stackLayout.currentIndex = 0
                    }

                    CompositorTabButton {
                        // Ryoku: upstream's "Coming soon" tab stood for other
                        // compositors. Ryoku chooses the compositor in its own
                        // Settings, so this opens that page.
                        label: I18n.t("settings.compositor.window_manager")
                        icon: Icons.arrowSquareOut
                        isSelected: false
                        onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "window-manager"])
                    }
                }
            }

            // Stack for content
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: stackLayout.height

                StackLayout {
                    id: stackLayout
                    width: root.contentWidth
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: compositorPage.implicitHeight
                    currentIndex: 0

                    // ═══════════════════════════════════════════════════════════════
                    // COMPOSITOR TAB
                    // ═══════════════════════════════════════════════════════════════
                    ColumnLayout {
                        id: compositorPage
                        Layout.fillWidth: true
                        // Ryoku: edits wait until the desktop store has been read.
                        enabled: compositorStore.loaded
                        spacing: 16

                        // Menu Section
                        ColumnLayout {
                            visible: root.currentSection === ""
                            Layout.fillWidth: true
                            spacing: 8

                            SectionButton {
                                text: I18n.t("compositor.general")
                                sectionId: "general"
                            }
                            SectionButton {
                                text: I18n.t("compositor.colors")
                                sectionId: "colors"
                                visible: compositorStore.honoursKey("activeBorderColor")
                            }
                            SectionButton {
                                text: I18n.t("compositor.shadows")
                                sectionId: "shadows"
                                visible: compositorStore.honoursKey("shadowEnabled")
                            }
                            SectionButton {
                                text: I18n.t("compositor.blur")
                                sectionId: "blur"
                                visible: compositorStore.honoursKey("blurEnabled")
                            }
                        }

                        // General Section
                        ColumnLayout {
                            visible: root.currentSection === "general"
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: I18n.t("compositor.general")
                                font.family: Config.theme.font
                                font.pixelSize: Styling.fontSize(-1)
                                font.weight: Font.Medium
                                color: Colors.overSurfaceVariant
                                Layout.bottomMargin: -4
                            }

                            ToggleRow {
                                label: I18n.t("compositor.sync_border_size")
                                visible: compositorStore.honoursKey("syncBorderWidth")
                                checked: Config.compositor.syncBorderWidth ?? false
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.syncBorderWidth = value;
                                }
                            }

                            NumberInputRow {
                                label: I18n.t("settings.compositor.border_size")
                                visible: compositorStore.honoursKey("borderSize")
                                value: Config.compositor.borderSize ?? 2
                                minValue: 0
                                maxValue: 999
                                suffix: "px"
                                enabled: !Config.compositor.syncBorderWidth
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.borderSize = newValue;
                                }
                            }

                            ToggleRow {
                                label: I18n.t("compositor.sync_rounding")
                                visible: compositorStore.honoursKey("syncRoundness")
                                checked: Config.compositor.syncRoundness ?? true
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.syncRoundness = value;
                                }
                            }

                            NumberInputRow {
                                label: I18n.t("compositor.rounding")
                                visible: compositorStore.honoursKey("rounding")
                                value: Config.compositor.rounding ?? 16
                                minValue: 0
                                maxValue: 999
                                suffix: "px"
                                enabled: !Config.compositor.syncRoundness
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.rounding = newValue;
                                }
                            }

                            NumberInputRow {
                                label: I18n.t("compositor.gaps_in")
                                visible: compositorStore.honoursKey("gapsIn")
                                value: Config.compositor.gapsIn ?? 5
                                minValue: 0
                                maxValue: 50
                                suffix: "px"
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.gapsIn = newValue;
                                }
                            }

                            NumberInputRow {
                                label: I18n.t("compositor.gaps_out")
                                visible: compositorStore.honoursKey("gapsOut")
                                value: Config.compositor.gapsOut ?? 10
                                minValue: 0
                                maxValue: 50
                                suffix: "px"
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.gapsOut = newValue;
                                }
                            }

                            // Ryoku: no border angle rows. The desktop store has no
                            // border gradient, so there is no angle to set.
                        }

                        Separator {
                            Layout.fillWidth: true
                            visible: false
                        }

                        // Colors Section
                        ColumnLayout {
                            visible: root.currentSection === "colors"
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: I18n.t("compositor.colors")
                                font.family: Config.theme.font
                                font.pixelSize: Styling.fontSize(-1)
                                font.weight: Font.Medium
                                color: Colors.overSurfaceVariant
                                Layout.bottomMargin: -4
                            }

                            ToggleRow {
                                label: I18n.t("compositor.sync_border_color")
                                visible: compositorStore.honoursKey("syncBorderColor")
                                checked: Config.compositor.syncBorderColor ?? false
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.syncBorderColor = value;
                                }
                            }

                            // Active Border Color
                            BorderGradientRow {
                                label: I18n.t("compositor.active_border")
                                visible: compositorStore.honoursKey("activeBorderColor")
                                colors: Config.compositor.activeBorderColor || ["primary"]
                                dialogTitle: "Edit Active Border Color"
                                enabled: !Config.compositor.syncBorderColor
                                onColorsEdited: newColors => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.activeBorderColor = newColors;
                                }
                            }

                            // Inactive Border Color
                            BorderGradientRow {
                                label: I18n.t("compositor.inactive_border")
                                visible: compositorStore.honoursKey("inactiveBorderColor")
                                colors: Config.compositor.inactiveBorderColor || ["surface"]
                                dialogTitle: "Edit Inactive Border Color"
                                onColorsEdited: newColors => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.inactiveBorderColor = newColors;
                                }
                            }
                        }

                        Separator {
                            Layout.fillWidth: true
                            visible: false
                        }

                        // Shadows Section
                        ColumnLayout {
                            visible: root.currentSection === "shadows"
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: I18n.t("compositor.shadows")
                                font.family: Config.theme.font
                                font.pixelSize: Styling.fontSize(-1)
                                font.weight: Font.Medium
                                color: Colors.overSurfaceVariant
                                Layout.bottomMargin: -4
                            }

                            ToggleRow {
                                label: I18n.t("settings.compositor.shadows_enabled")
                                visible: compositorStore.honoursKey("shadowEnabled")
                                checked: Config.compositor.shadowEnabled ?? true
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.shadowEnabled = value;
                                }
                            }

                            ToggleRow {
                                label: I18n.t("settings.compositor.sync_shadow_color")
                                visible: compositorStore.honoursKey("syncShadowColor")
                                checked: Config.compositor.syncShadowColor ?? false
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.syncShadowColor = value;
                                }
                            }

                            ToggleRow {
                                label: I18n.t("settings.compositor.sync_shadow_opacity")
                                // Ryoku: opacity rides in the store's shadow colour
                                // as #RRGGBBAA, which only niri's renderer reads.
                                visible: compositorStore.shadowAlpha && compositorStore.honoursKey("syncShadowOpacity")
                                checked: Config.compositor.syncShadowOpacity ?? false
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.syncShadowOpacity = value;
                                }
                            }

                            NumberInputRow {
                                label: I18n.t("settings.compositor.shadow_range")
                                visible: compositorStore.honoursKey("shadowRange")
                                value: Config.compositor.shadowRange ?? 4
                                minValue: 0
                                maxValue: 100
                                suffix: "px"
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.shadowRange = newValue;
                                }
                            }

                            NumberInputRow {
                                label: I18n.t("compositor.offset_x")
                                visible: compositorStore.honoursKey("shadowOffset")
                                value: parseInt((Config.compositor.shadowOffset ?? "0 0").split(" ")[0]) || 0
                                minValue: -50
                                maxValue: 50
                                suffix: "px"
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    let parts = (Config.compositor.shadowOffset ?? "0 0").split(" ");
                                    let y = parts.length > 1 ? parts[1] : "0";
                                    Config.compositor.shadowOffset = newValue + " " + y;
                                }
                            }

                            NumberInputRow {
                                label: I18n.t("compositor.offset_y")
                                visible: compositorStore.honoursKey("shadowOffset")
                                value: parseInt((Config.compositor.shadowOffset ?? "0 0").split(" ")[1]) || 0
                                minValue: -50
                                maxValue: 50
                                suffix: "px"
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    let parts = (Config.compositor.shadowOffset ?? "0 0").split(" ");
                                    let x = parts.length > 0 ? parts[0] : "0";
                                    Config.compositor.shadowOffset = x + " " + newValue;
                                }
                            }

                            NumberInputRow {
                                label: I18n.t("settings.compositor.shadow_power")
                                visible: compositorStore.honoursKey("shadowRenderPower")
                                value: Config.compositor.shadowRenderPower ?? 3
                                minValue: 1
                                maxValue: 4
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.shadowRenderPower = newValue;
                                }
                            }

                            DecimalInputRow {
                                label: I18n.t("settings.compositor.shadow_scale")
                                visible: compositorStore.honoursKey("shadowScale")
                                value: Config.compositor.shadowScale ?? 1.0
                                minValue: 0.0
                                maxValue: 1.0
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.shadowScale = newValue;
                                }
                            }

                            DecimalInputRow {
                                label: I18n.t("compositor.opacity")
                                visible: compositorStore.shadowAlpha && compositorStore.honoursKey("shadowOpacity")
                                value: Config.compositor.shadowOpacity ?? 0.5
                                minValue: 0.0
                                maxValue: 1.0
                                enabled: !Config.compositor.syncShadowOpacity
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.shadowOpacity = newValue;
                                }
                            }

                            ToggleRow {
                                label: I18n.t("compositor.sharp")
                                visible: compositorStore.honoursKey("shadowSharp")
                                checked: Config.compositor.shadowSharp ?? false
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.shadowSharp = value;
                                }
                            }

                            // Ryoku: no "ignore window" row. Hyprland 0.56 removed
                            // shadow:ignore_window and upstream no longer sent it.
                        }

                        Separator {
                            Layout.fillWidth: true
                            visible: false
                        }

                        // Blur Section
                        ColumnLayout {
                            visible: root.currentSection === "blur"
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: I18n.t("compositor.blur")
                                font.family: Config.theme.font
                                font.pixelSize: Styling.fontSize(-1)
                                font.weight: Font.Medium
                                color: Colors.overSurfaceVariant
                                Layout.bottomMargin: -4
                            }

                            ToggleRow {
                                label: I18n.t("settings.compositor.blur_enabled")
                                visible: compositorStore.honoursKey("blurEnabled")
                                checked: Config.compositor.blurEnabled ?? true
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.blurEnabled = value;
                                }
                            }

                            NumberInputRow {
                                label: I18n.t("settings.compositor.blur_size")
                                visible: compositorStore.honoursKey("blurSize")
                                value: Config.compositor.blurSize ?? 8
                                minValue: 0
                                maxValue: 20
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.blurSize = newValue;
                                }
                            }

                            NumberInputRow {
                                label: I18n.t("settings.compositor.blur_passes")
                                visible: compositorStore.honoursKey("blurPasses")
                                value: Config.compositor.blurPasses ?? 1
                                minValue: 0
                                maxValue: 4
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.blurPasses = newValue;
                                }
                            }

                            ToggleRow {
                                label: I18n.t("settings.compositor.blur_xray")
                                visible: compositorStore.honoursKey("blurXray")
                                checked: Config.compositor.blurXray ?? false
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.blurXray = value;
                                }
                            }

                            ToggleRow {
                                label: I18n.t("settings.compositor.blur_new_optimizations")
                                visible: compositorStore.honoursKey("blurNewOptimizations")
                                checked: Config.compositor.blurNewOptimizations ?? true
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.blurNewOptimizations = value;
                                }
                            }

                            ToggleRow {
                                label: I18n.t("settings.compositor.blur_ignore_opacity")
                                visible: compositorStore.honoursKey("blurIgnoreOpacity")
                                checked: Config.compositor.blurIgnoreOpacity ?? true
                                onToggled: value => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.blurIgnoreOpacity = value;
                                }
                            }

                            // Ryoku: no explicit ignore-alpha rows. Upstream wrote
                            // them as blur layer rules for its own layer surfaces;
                            // Ryoku's shell owns its layer rules and the desktop
                            // store has no field for them.

                            DecimalInputRow {
                                label: I18n.t("settings.compositor.blur_noise")
                                visible: compositorStore.honoursKey("blurNoise")
                                value: Config.compositor.blurNoise ?? 0.01
                                minValue: 0.0
                                maxValue: 1.0
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.blurNoise = newValue;
                                }
                            }

                            DecimalInputRow {
                                label: I18n.t("settings.compositor.blur_contrast")
                                visible: compositorStore.honoursKey("blurContrast")
                                value: Config.compositor.blurContrast ?? 0.89
                                minValue: 0.0
                                maxValue: 2.0
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.blurContrast = newValue;
                                }
                            }

                            DecimalInputRow {
                                label: I18n.t("settings.compositor.blur_brightness")
                                visible: compositorStore.honoursKey("blurBrightness")
                                value: Config.compositor.blurBrightness ?? 0.81
                                minValue: 0.0
                                maxValue: 2.0
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.blurBrightness = newValue;
                                }
                            }

                            DecimalInputRow {
                                label: I18n.t("settings.compositor.blur_vibrancy")
                                visible: compositorStore.honoursKey("blurVibrancy")
                                value: Config.compositor.blurVibrancy ?? 0.17
                                minValue: 0.0
                                maxValue: 1.0
                                onValueEdited: newValue => {
                                    GlobalStates.markCompositorChanged();
                                    Config.compositor.blurVibrancy = newValue;
                                }
                            }
                        }

                        // Bottom Padding
                        Item {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 16
                        }
                    }
                }
            }
        }
    }

    // Color picker view (shown when colorPickerActive)
    Item {
        id: colorPickerContainer
        anchors.fill: parent
        clip: true

        // Horizontal slide + fade animation (enters from right)
        opacity: root.colorPickerActive ? 1 : 0
        transform: Translate {
            x: root.colorPickerActive ? 0 : 30

            Behavior on x {
                enabled: Config.animDuration > 0
                NumberAnimation {
                    duration: Config.animDuration / 2
                    easing.type: Easing.OutQuart
                }
            }
        }

        Behavior on opacity {
            enabled: Config.animDuration > 0
            NumberAnimation {
                duration: Config.animDuration / 2
                easing.type: Easing.OutQuart
            }
        }

        // Prevent interaction when hidden
        enabled: root.colorPickerActive

        // Block interaction with elements behind when active
        MouseArea {
            anchors.fill: parent
            enabled: root.colorPickerActive
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
            onPressed: event => event.accepted = true
            onReleased: event => event.accepted = true
            onWheel: event => event.accepted = true
        }

        ColorPickerView {
            id: colorPickerContent
            anchors.fill: parent
            anchors.leftMargin: root.sideMargin
            anchors.rightMargin: root.sideMargin
            colorNames: root.colorPickerColorNames
            currentColor: root.colorPickerCurrentColor
            dialogTitle: root.colorPickerDialogTitle

            onColorSelected: color => root.handleColorSelected(color)
            onClosed: root.closeColorPicker()
        }
    }
}
