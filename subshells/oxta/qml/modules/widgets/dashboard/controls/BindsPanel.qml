pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../../theme"
import "../../../components"
import "../../../services"
import "../../../../config"
import "../../../../config/KeybindActions.js" as KeybindActions

Item {
    id: root

    property int maxContentWidth: 480
    readonly property int contentWidth: Math.min(width, maxContentWidth)
    readonly property real sideMargin: (width - contentWidth) / 2

    // Ryoku: shortcuts are Ryoku's. The catalogue rows (`ryoku-hub keybinds`)
    // take the place of Ambxst's own bind table, one category tag per catalogue
    // section, and custom binds are desktop.keybinds entries. The adapter reads
    // both when this panel is shown; nothing runs while it is closed. Moving a
    // shortcut needs no unbind step (upstream unbound through axctl): the
    // provider re-renders every bind from the store.
    CompositorKeybinds {
        id: keybindStore
        active: root.visible
        onCategoriesChanged: {
            if (root.currentCategory === "" && keybindStore.categories.length > 0)
                root.currentCategory = "ryoku:" + keybindStore.categories[0].name;
        }
    }

    // Current category being viewed: "ryoku:<catalogue section>" or "custom"
    property string currentCategory: ""

    // Edit mode state
    property bool editMode: false
    property int editingIndex: -1
    property var editingBind: null
    property bool isEditingAmbxst: false
    property bool isCreatingNew: false

    // Edit form state - new format with keys[] and actions[]
    property string editName: ""
    property var editKeys: []  // Array of { modifiers: [], key: "" }
    property var editActions: []  // Array of { id: "", args: {}, layouts: [] }
    property int currentKeyPage: 0  // Current key page index
    property int currentActionPage: 0  // Current action page index

    // Current key being edited (derived from editKeys[currentKeyPage])
    property var editModifiers: editKeys.length > currentKeyPage ? (editKeys[currentKeyPage].modifiers || []) : []
    property string editKey: editKeys.length > currentKeyPage ? (editKeys[currentKeyPage].key || "") : ""

    // Current action being edited (derived from editActions[currentActionPage])
    property string editActionId: editActions.length > currentActionPage ? (editActions[currentActionPage].id || "") : ""
    property var editActionArgs: editActions.length > currentActionPage ? (editActions[currentActionPage].args || {}) : ({})
    property var editLayouts: editActions.length > currentActionPage ? (editActions[currentActionPage].layouts || []) : []
    readonly property var actionOptions: {
        const options = KeybindActions.getActionOptions();
        if (editActionId === "legacy.dispatcher") {
            return options.concat([{ id: "legacy.dispatcher", label: I18n.t("binds.legacy_dispatcher"), category: "Advanced" }]);
        }
        return options;
    }
    readonly property var editActionFields: KeybindActions.getActionFields(editActionId)

    readonly property var availableModifiers: ["SUPER", "SHIFT", "CTRL", "ALT"]
    // Ryoku: no layout list. A desktop store entry is not tied to a tiling
    // layout, so a per-layout action has nowhere to be written.

    // Ryoku: a catalogue shortcut standing for ten chords ("SUPER + {n}") keeps
    // its {n} key; only its modifiers move.
    readonly property bool editingFamily: root.isEditingAmbxst && root.editingBind !== null && String(root.editingBind.bind.default || "").indexOf("{n}") !== -1

    // Ryoku: Save is offered once every key is set and the action has something
    // to run, since a store entry with neither would bind nothing.
    readonly property bool editValid: {
        if (root.editKeys.length === 0)
            return false;
        for (let i = 0; i < root.editKeys.length; i++) {
            if (String(root.editKeys[i].key || "").trim() === "")
                return false;
        }
        if (root.isEditingAmbxst)
            return true;
        return root.editActions.length > 0 && KeybindActions.toStoreEntry(root.editActions[0]) !== null;
    }

    // Helper to update current key in editKeys array
    function updateCurrentKey(modifiers, key) {
        if (editKeys.length <= currentKeyPage)
            return;
        let newKeys = [];
        for (let i = 0; i < editKeys.length; i++) {
            if (i === currentKeyPage) {
                newKeys.push({
                    "modifiers": modifiers,
                    "key": key
                });
            } else {
                newKeys.push(editKeys[i]);
            }
        }
        editKeys = newKeys;
    }

    // Helper to update current action in editActions array
    function updateCurrentAction(actionId, args, layouts) {
        if (editActions.length <= currentActionPage)
            return;
        let newActions = [];
        for (let i = 0; i < editActions.length; i++) {
            if (i === currentActionPage) {
                newActions.push({
                    "id": actionId,
                    "args": args,
                    "layouts": layouts
                });
            } else {
                newActions.push(editActions[i]);
            }
        }
        editActions = newActions;
    }

    function updateCurrentActionArg(key, value) {
        if (editActions.length <= currentActionPage)
            return;
        const current = editActions[currentActionPage] || {};
        let nextArgs = {};
        const currentArgs = current.args || {};
        for (const k in currentArgs) {
            nextArgs[k] = currentArgs[k];
        }
        nextArgs[key] = value;
        updateCurrentAction(current.id || "", nextArgs, current.layouts || []);
    }

    function setCurrentAction(actionId) {
        const current = editActions.length > currentActionPage ? editActions[currentActionPage] : {};
        updateCurrentAction(actionId, KeybindActions.defaultArgs(actionId), current.layouts || []);
    }

    function getActionIndex(actionId) {
        for (let i = 0; i < actionOptions.length; i++) {
            if (actionOptions[i].id === actionId)
                return i;
        }
        return -1;
    }

    function getActionLabel(actionId) {
        for (let i = 0; i < actionOptions.length; i++) {
            if (actionOptions[i].id === actionId)
                return actionOptions[i].label;
        }
        return "";
    }

    // Add a new key page
    function addKeyPage() {
        let newKeys = editKeys.slice();
        newKeys.push({
            "modifiers": ["SUPER"],
            "key": ""
        });
        editKeys = newKeys;
        currentKeyPage = newKeys.length - 1;
    }

    // Remove current key page
    function removeKeyPage() {
        if (editKeys.length <= 1)
            return;
        let newKeys = [];
        for (let i = 0; i < editKeys.length; i++) {
            if (i !== currentKeyPage) {
                newKeys.push(editKeys[i]);
            }
        }
        editKeys = newKeys;
        if (currentKeyPage >= newKeys.length) {
            currentKeyPage = newKeys.length - 1;
        }
    }


    function openEditDialog(bind, index, isAmbxst) {
        root.editingIndex = index;
        root.editingBind = bind;
        root.isEditingAmbxst = isAmbxst;

        // Initialize edit form state
        if (isAmbxst) {
            // Ryoku: a catalogue shortcut is one chord over a fixed behaviour,
            // so only its key combination is edited.
            root.editName = "";
            root.editKeys = [keybindStore.parseChord(bind.bind.chord)];
            root.editActions = [];
        } else {
            root.editName = bind.name || "";
            root.editKeys = JSON.parse(JSON.stringify(bind.keys || []));
            // Ryoku: one action per bind; a store entry carries one action.
            const first = (bind.actions || []).length > 0 ? bind.actions[0] : null;
            const fixed = KeybindActions.ensureAction(first) || {
                "id": "command.run",
                "args": KeybindActions.defaultArgs("command.run")
            };
            fixed.layouts = [];
            root.editActions = [fixed];
        }

        // Reset pager positions
        root.currentKeyPage = 0;
        root.currentActionPage = 0;

        // Reset edit flickable scroll position
        editFlickable.contentY = 0;

        root.editMode = true;
    }

    function closeEditDialog() {
        root.editMode = false;
        root.isCreatingNew = false;
        root.currentKeyPage = 0;
        root.currentActionPage = 0;
    }

    function hasModifier(mod) {
        const currentMods = root.editKeys.length > root.currentKeyPage ? (root.editKeys[root.currentKeyPage].modifiers || []) : [];
        return currentMods.indexOf(mod) !== -1;
    }

    function toggleModifier(mod) {
        if (root.editKeys.length <= root.currentKeyPage)
            return;

        let currentMods = root.editKeys[root.currentKeyPage].modifiers || [];
        let newMods = [];
        let found = false;
        for (let i = 0; i < currentMods.length; i++) {
            if (currentMods[i] === mod) {
                found = true;
            } else {
                newMods.push(currentMods[i]);
            }
        }
        if (!found) {
            newMods.push(mod);
        }
        updateCurrentKey(newMods, root.editKeys[root.currentKeyPage].key || "");
    }

    function saveEdit() {
        if (!root.editValid)
            return;
        if (root.isEditingAmbxst) {
            // Ryoku: move the catalogue shortcut (set-rebind over its default).
            const row = root.editingBind.bind;
            keybindStore.rebind(row.default, keybindStore.chordOf(root.editKeys[0]));
        } else {
            const customBinds = keybindStore.custom;
            const edited = {
                "name": root.editName,
                "keys": root.editKeys,
                "actions": [root.editActions[0]],
                "enabled": true,
                "release": false,
                "group": ""
            };
            let newBinds = customBinds.slice();
            if (root.isCreatingNew) {
                newBinds.push(edited);
            } else if (customBinds[root.editingIndex]) {
                const old = customBinds[root.editingIndex];
                edited.enabled = old.enabled !== false;
                edited.release = old.release === true;
                edited.group = old.group || "";
                newBinds[root.editingIndex] = edited;
            }
            keybindStore.setCustom(newBinds);
        }

        root.editMode = false;
        root.isCreatingNew = false;
        root.currentKeyPage = 0;
        root.currentActionPage = 0;
    }

    // Ryoku: put a catalogue shortcut back on its shipped chord.
    function resetAmbxstBind() {
        if (!root.isEditingAmbxst || !root.editingBind)
            return;
        keybindStore.rebind(root.editingBind.bind.default, "");
        root.closeEditDialog();
    }

    readonly property var categories: keybindStore.categories.map(c => ({
                id: "ryoku:" + c.name,
                label: c.name,
                icon: Icons.widgets
            })).concat([
        {
            id: "custom",
            label: I18n.t("binds.custom"),
            icon: Icons.gear
        }
    ])

    function formatModifiers(modifiers) {
        if (!modifiers || modifiers.length === 0)
            return "";
        return modifiers.join(" + ");
    }

    function formatSingleKey(keyObj) {
        const mods = formatModifiers(keyObj.modifiers);
        return mods ? mods + " + " + keyObj.key : keyObj.key;
    }

    function formatKeybind(bind) {
        // Check if new format with keys[]
        if (bind.keys && bind.keys.length > 0) {
            let formatted = [];
            for (let i = 0; i < bind.keys.length; i++) {
                formatted.push(formatSingleKey(bind.keys[i]));
            }
            return formatted.join(", ");
        }
        // Old format fallback
        const mods = formatModifiers(bind.modifiers);
        return mods ? mods + " + " + bind.key : bind.key;
    }

    // Ryoku: the shortcuts of the selected catalogue section. A locked or fixed
    // shortcut is listed read-only; one the running compositor cannot perform
    // says why.
    function getAmbxstBinds() {
        if (!root.currentCategory.startsWith("ryoku:"))
            return [];
        const name = root.currentCategory.substring(6);
        const section = keybindStore.categories.find(c => c.name === name);
        if (!section)
            return [];
        return section.binds.map(row => ({
                    category: section.name,
                    name: row.label,
                    subtitle: row.unhonored || row.hint || "",
                    editable: row.rebindable === true && row.locked !== true,
                    disabled: row.disabled === true,
                    bind: row
                }));
    }

    // Get custom binds
    function getCustomBinds() {
        return keybindStore.custom;
    }

    // Ryoku: switching a custom bind off parks it (see CompositorKeybinds).
    function setCustomEnabled(index, enabled) {
        const customBinds = keybindStore.custom;
        if (!customBinds[index])
            return;
        let newBinds = customBinds.slice();
        newBinds[index] = Object.assign({}, customBinds[index], {
            "enabled": enabled
        });
        keybindStore.setCustom(newBinds);
    }

    // Add a new custom bind
    function addNewBind() {
            const newBind = {
                "name": "",
                "keys": [
                    {
                        "modifiers": ["SUPER"],
                        "key": ""
                    }
                ],
                "actions": [
                    {
                        "id": "command.run",
                        "args": KeybindActions.defaultArgs("command.run"),
                        "layouts": []
                    }
                ],
                "enabled": true
            };

        // Switch to custom category
        root.currentCategory = "custom";

        // Scroll to bottom after a brief delay to let the UI update
        scrollToBottomTimer.start();

        // Open edit dialog for the new bind (mark as creating new)
        root.isCreatingNew = true;
        root.openEditDialog(newBind, -1, false);
    }

    // Delete a custom bind
    function deleteBind(index) {
        const customBinds = keybindStore.custom;
        if (index < 0 || index >= customBinds.length)
            return;

        let newBinds = [];
        for (let i = 0; i < customBinds.length; i++) {
            if (i !== index) {
                newBinds.push(customBinds[i]);
            }
        }
        keybindStore.setCustom(newBinds);
        root.editMode = false;
    }

    Timer {
        id: scrollToBottomTimer
        interval: 50
        onTriggered: {
            mainFlickable.contentY = mainFlickable.contentHeight - mainFlickable.height;
        }
    }

    // Fixed header area (titlebar + category selector)
    ColumnLayout {
        id: fixedHeader
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 8
        z: 10

        // Horizontal slide + fade animation
        opacity: root.editMode ? 0 : 1
        transform: Translate {
            x: root.editMode ? -30 : 0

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

        // Header
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: titlebar.height

            PanelTitlebar {
                id: titlebar
                width: root.contentWidth
                anchors.horizontalCenter: parent.horizontalCenter
                title: I18n.t("settings.binds")
                statusText: ""

                actions: [
                    {
                        icon: Icons.plus,
                        tooltip: I18n.t("binds.add_keybind"),
                        onClicked: function () {
                            root.addNewBind();
                        }
                    },
                    {
                        icon: Icons.sync,
                        tooltip: I18n.t("binds.reload_binds"),
                        onClicked: function () {
                            keybindStore.reload();
                        }
                    }
                ]
            }
        }

        // Category selector
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: categoryRow.height

            // Ryoku: Flow rather than Row, so Ryoku's catalogue sections wrap.
            Flow {
                id: categoryRow
                width: root.contentWidth
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4

                Repeater {
                    model: root.categories

                    delegate: StyledRect {
                        id: categoryTag
                        required property var modelData
                        required property int index

                        property bool isSelected: root.currentCategory === modelData.id
                        property bool isHovered: false

                        variant: isSelected ? "primary" : (isHovered ? "focus" : "common")
                        enableShadow: true
                        width: categoryContent.width + 32
                        height: 36
                        radius: Styling.radius(-2)

                        Row {
                            id: categoryContent
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                text: categoryTag.modelData.icon
                                font.family: Icons.font
                                font.pixelSize: 14
                                color: categoryTag.item
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: categoryTag.modelData.label
                                font.family: Config.theme.font
                                font.pixelSize: Styling.fontSize(0)
                                font.weight: categoryTag.isSelected ? Font.Bold : Font.Normal
                                color: categoryTag.item
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: categoryTag.isHovered = true
                            onExited: categoryTag.isHovered = false
                            onClicked: root.currentCategory = categoryTag.modelData.id
                        }
                    }
                }
            }
        }
    }

    // Scrollable content area
    Flickable {
        id: mainFlickable
        anchors.top: fixedHeader.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.topMargin: 8
        contentHeight: contentColumn.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: !root.editMode

        // Horizontal slide + fade animation
        opacity: root.editMode ? 0 : 1
        transform: Translate {
            x: root.editMode ? -30 : 0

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

        // Content area
        ColumnLayout {
            id: contentColumn
            width: root.contentWidth
            x: root.sideMargin
            spacing: 4

            // Ambxst binds view
            Repeater {
                id: ambxstRepeater
                model: root.currentCategory.startsWith("ryoku:") ? root.getAmbxstBinds() : []

                delegate: BindItem {
                    required property var modelData
                    required property int index

                    Layout.fillWidth: true
                    bindName: modelData.name
                    keybindText: String(modelData.bind.chord || "").replace("{n}", "1 … 0")
                    dispatcher: modelData.subtitle
                    argument: ""
                    isAmbxst: true
                    isEnabled: !modelData.disabled
                    editable: modelData.editable

                    onEditRequested: {
                        root.openEditDialog(modelData, index, true);
                    }
                }
            }

            // Custom binds view
            Repeater {
                id: customRepeater
                model: root.currentCategory === "custom" ? root.getCustomBinds() : []

                delegate: BindItem {
                    required property var modelData
                    required property int index

                    Layout.fillWidth: true
                    customName: modelData.name || ""
                    bindName: firstDispatcher
                    keybindText: root.formatKeybind(modelData)
                    dispatcher: firstDispatcher
                    argument: firstArgument
                    isEnabled: modelData.enabled !== false
                    isAmbxst: false

                    onToggleEnabled: root.setCustomEnabled(index, !isEnabled)

                    onEditRequested: {
                        root.openEditDialog(modelData, index, false);
                    }
                }
            }

            // Empty state
            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 20
                visible: (root.currentCategory.startsWith("ryoku:") && ambxstRepeater.count === 0) || (root.currentCategory === "custom" && customRepeater.count === 0)
                text: root.currentCategory.startsWith("ryoku:") ? "No Ryoku shortcuts here" : "No custom binds configured"
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(0)
                color: Colors.overSurfaceVariant
            }
        }
    }

    // Edit view (shown when editMode is true) - slides in from right
    Item {
        id: editContainer
        anchors.fill: parent
        clip: true
        z: 100  // Ensure it's above everything else

        // Horizontal slide + fade animation (enters from right)
        opacity: root.editMode ? 1 : 0
        visible: opacity > 0
        transform: Translate {
            x: root.editMode ? 0 : 30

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

        // Block interaction with elements behind when active
        MouseArea {
            anchors.fill: parent
            enabled: root.editMode
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
            propagateComposedEvents: false
            onPressed: event => event.accepted = true
            onReleased: event => event.accepted = true
            onClicked: event => event.accepted = true
            onWheel: event => event.accepted = true
        }

        Flickable {
            id: editFlickable
            anchors.fill: parent
            contentHeight: editContent.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: editContent
                width: editFlickable.width
                spacing: 8

                // Header with back button
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: editTitlebar.height

                    RowLayout {
                        id: editTitlebar
                        width: root.contentWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 8

                        // Back button
                        StyledRect {
                            id: backButton
                            variant: backButtonArea.containsMouse ? "focus" : "common"
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 36
                            radius: Styling.radius(-2)

                            Text {
                                anchors.centerIn: parent
                                text: Icons.caretLeft
                                font.family: Icons.font
                                font.pixelSize: 16
                                color: backButton.item
                            }

                            MouseArea {
                                id: backButtonArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.closeEditDialog()
                            }
                        }

                        // Title
                        Text {
                            text: root.isCreatingNew ? "New Keybind" : "Edit Keybind"
                            font.family: Config.theme.font
                            font.pixelSize: Styling.fontSize(0)
                            font.weight: Font.Medium
                            color: Colors.overBackground
                            Layout.fillWidth: true
                        }

                        // Delete button (only for existing custom binds)
                        StyledRect {
                            id: deleteButton
                            visible: !root.isEditingAmbxst && !root.isCreatingNew
                            variant: deleteButtonArea.containsMouse ? "focus" : "common"
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 36
                            radius: Styling.radius(-2)

                            Text {
                                anchors.centerIn: parent
                                text: Icons.trash
                                font.family: Icons.font
                                font.pixelSize: 16
                                color: Colors.error
                            }

                            MouseArea {
                                id: deleteButtonArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.deleteBind(root.editingIndex)
                            }

                            StyledToolTip {
                                visible: deleteButtonArea.containsMouse
                                tooltipText: I18n.t("binds.delete_keybind")
                            }
                        }

                        // Reset button (only for Ambxst binds)
                        StyledRect {
                            id: resetButton
                            visible: root.isEditingAmbxst
                            variant: resetButtonArea.pressed ? "primary" : (resetButtonArea.containsMouse ? "focus" : "common")
                            Layout.preferredWidth: resetButtonContent.width + 24
                            Layout.preferredHeight: 36
                            radius: Styling.radius(-2)

                            Row {
                                id: resetButtonContent
                                anchors.centerIn: parent
                                spacing: 6

                                Text {
                                    text: Icons.arrowCounterClockwise
                                    font.family: Icons.font
                                    font.pixelSize: 14
                                    color: Styling.srItem(resetButton.variant)
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text: I18n.t("common.reset_default")
                                    font.family: Config.theme.font
                                    font.pixelSize: Styling.fontSize(0)
                                    font.weight: Font.Medium
                                    color: Styling.srItem(resetButton.variant)
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: resetButtonArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.resetAmbxstBind()
                            }
                        }

                        // Save button
                        StyledRect {
                            id: saveButton
                            enabled: root.editValid
                            opacity: enabled ? 1 : 0.5
                            variant: saveButtonArea.containsMouse ? "primaryfocus" : "primary"
                            Layout.preferredWidth: saveButtonContent.width + 24
                            Layout.preferredHeight: 36
                            radius: Styling.radius(-2)

                            Row {
                                id: saveButtonContent
                                anchors.centerIn: parent
                                spacing: 6

                                Text {
                                    text: Icons.accept
                                    font.family: Icons.font
                                    font.pixelSize: 14
                                    color: saveButton.item
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text: I18n.t("common.save")
                                    font.family: Config.theme.font
                                    font.pixelSize: Styling.fontSize(0)
                                    font.weight: Font.Medium
                                    color: saveButton.item
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: saveButtonArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.saveEdit()
                            }
                        }
                    }
                }

                // Edit form content
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: formColumn.implicitHeight

                    ColumnLayout {
                        id: formColumn
                        width: root.contentWidth
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 16

                        // Custom name input (only for custom binds)
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            visible: !root.isEditingAmbxst

                            Text {
                                text: I18n.t("binds.name_optional")
                                font.family: Config.theme.font
                                font.pixelSize: Styling.fontSize(-1)
                                font.weight: Font.Medium
                                color: Colors.overSurfaceVariant
                            }

                            StyledRect {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                variant: nameInput.activeFocus ? "focus" : "common"
                                radius: Styling.radius(-2)

                                TextInput {
                                    id: nameInput
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    text: root.editName
                                    font.family: Config.theme.font
                                    font.pixelSize: Styling.fontSize(0)
                                    color: Colors.overBackground
                                    verticalAlignment: Text.AlignVCenter
                                    selectByMouse: true
                                    onTextChanged: {
                                        if (root.editName !== text) {
                                            root.editName = text
                                        }
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: !nameInput.text && !nameInput.activeFocus
                                        text: I18n.t("binds.keybind_name_placeholder")
                                        font: nameInput.font
                                        color: Colors.overSurfaceVariant
                                    }
                                }
                            }
                        }

                        // Bind name/info (for ambxst binds only)
                        Text {
                            visible: root.isEditingAmbxst && root.editingBind !== null
                            text: root.editingBind ? (root.editingBind.name || "") : ""
                            font.family: Config.theme.font
                            font.pixelSize: Styling.fontSize(1)
                            font.weight: Font.Medium
                            color: Colors.overBackground
                        }

                        // Preview at top - shows all keys for current bind
                        StyledRect {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 56
                            variant: "common"
                            radius: Styling.radius(-2)

                            Text {
                                anchors.centerIn: parent
                                text: {
                                    if (root.editKeys.length === 0)
                                        return "?";
                                    let formatted = [];
                                    for (let i = 0; i < root.editKeys.length; i++) {
                                        const k = root.editKeys[i];
                                        const mods = root.formatModifiers(k.modifiers);
                                        const key = k.key || "?";
                                        formatted.push(mods ? mods + " + " + key : key);
                                    }
                                    return formatted.join(", ");
                                }
                                font.family: Config.theme.font
                                font.pixelSize: Styling.fontSize(root.editKeys.length > 2 ? 0 : 2)
                                font.weight: Font.Bold
                                color: Styling.srItem("overprimary")
                                elide: Text.ElideRight
                                width: parent.width - 24
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }

                        // =====================
                        // KEYS SECTION
                        // =====================
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            // Keys section header with pager controls
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    text: I18n.t("binds.key_combination")
                                    font.family: Config.theme.font
                                    font.pixelSize: Styling.fontSize(-1)
                                    font.weight: Font.Medium
                                    color: Colors.overSurfaceVariant
                                    Layout.fillWidth: true
                                }

                                // Page indicator
                                Text {
                                    visible: root.editKeys.length > 1
                                    text: (root.currentKeyPage + 1) + " / " + root.editKeys.length
                                    font.family: Config.theme.font
                                    font.pixelSize: Styling.fontSize(-1)
                                    color: Colors.overSurfaceVariant
                                }

                                // Remove key button
                                StyledRect {
                                    id: removeKeyBtn
                                    visible: root.editKeys.length > 1 && !root.isEditingAmbxst
                                    variant: removeKeyBtnArea.containsMouse ? "focus" : "common"
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28
                                    radius: Styling.radius(-4)

                                    Text {
                                        anchors.centerIn: parent
                                        text: Icons.trash
                                        font.family: Icons.font
                                        font.pixelSize: 12
                                        color: Colors.error
                                    }

                                    MouseArea {
                                        id: removeKeyBtnArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.removeKeyPage()
                                    }

                                    StyledToolTip {
                                        visible: removeKeyBtnArea.containsMouse
                                        tooltipText: "Remove this key"
                                    }
                                }

                                // Previous key button
                                StyledRect {
                                    id: prevKeyBtn
                                    visible: root.editKeys.length > 1
                                    variant: prevKeyBtnArea.containsMouse ? "focus" : "common"
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28
                                    radius: Styling.radius(-4)
                                    opacity: root.currentKeyPage > 0 ? 1 : 0.3

                                    Text {
                                        anchors.centerIn: parent
                                        text: Icons.caretLeft
                                        font.family: Icons.font
                                        font.pixelSize: 12
                                        color: prevKeyBtn.item
                                    }

                                    MouseArea {
                                        id: prevKeyBtnArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: root.currentKeyPage > 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        onClicked: {
                                            if (root.currentKeyPage > 0) {
                                                root.currentKeyPage--;
                                            }
                                        }
                                    }
                                }

                                // Next key button
                                StyledRect {
                                    id: nextKeyBtn
                                    visible: root.editKeys.length > 1
                                    variant: nextKeyBtnArea.containsMouse ? "focus" : "common"
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28
                                    radius: Styling.radius(-4)
                                    opacity: root.currentKeyPage < root.editKeys.length - 1 ? 1 : 0.3

                                    Text {
                                        anchors.centerIn: parent
                                        text: Icons.caretRight
                                        font.family: Icons.font
                                        font.pixelSize: 12
                                        color: nextKeyBtn.item
                                    }

                                    MouseArea {
                                        id: nextKeyBtnArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: root.currentKeyPage < root.editKeys.length - 1 ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        onClicked: {
                                            if (root.currentKeyPage < root.editKeys.length - 1) {
                                                root.currentKeyPage++;
                                            }
                                        }
                                    }
                                }

                                // Add key button
                                StyledRect {
                                    id: addKeyBtn
                                    visible: !root.isEditingAmbxst
                                    variant: addKeyBtnArea.containsMouse ? "primaryfocus" : "primary"
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28
                                    radius: Styling.radius(-4)

                                    Text {
                                        anchors.centerIn: parent
                                        text: Icons.plus
                                        font.family: Icons.font
                                        font.pixelSize: 12
                                        color: addKeyBtn.item
                                    }

                                    MouseArea {
                                        id: addKeyBtnArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.addKeyPage()
                                    }

                                    StyledToolTip {
                                        visible: addKeyBtnArea.containsMouse
                                        tooltipText: I18n.t("binds.add_key")
                                    }
                                }
                            }

                            // Modifiers
                            Flow {
                                Layout.fillWidth: true
                                spacing: 8

                                Repeater {
                                    model: root.availableModifiers

                                    delegate: StyledRect {
                                        id: modTag
                                        required property string modelData
                                        required property int index

                                        property bool isSelected: root.hasModifier(modelData)
                                        property bool isHovered: false

                                        variant: isSelected ? "primary" : (isHovered ? "focus" : "common")
                                        width: modLabel.width + 32
                                        height: 40
                                        radius: Styling.radius(-2)

                                        Text {
                                            id: modLabel
                                            anchors.centerIn: parent
                                            text: modTag.modelData
                                            font.family: Config.theme.font
                                            font.pixelSize: Styling.fontSize(0)
                                            font.weight: modTag.isSelected ? Font.Bold : Font.Normal
                                            color: modTag.item
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onEntered: modTag.isHovered = true
                                            onExited: modTag.isHovered = false
                                            onClicked: root.toggleModifier(modTag.modelData)
                                        }
                                    }
                                }
                            }

                            // Key input
                            StyledRect {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                variant: keyInput.activeFocus ? "focus" : "common"
                                radius: Styling.radius(-2)

                                TextInput {
                                    id: keyInput
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    text: root.editKey
                                    font.family: Config.theme.font
                                    font.pixelSize: Styling.fontSize(0)
                                    color: Colors.overBackground
                                    verticalAlignment: Text.AlignVCenter
                                    selectByMouse: true
                                    // Ryoku: a "1 … 0" shortcut keeps its {n} key.
                                    readOnly: root.editingFamily
                                    onTextChanged: {
                                        if (root.editKeys.length > root.currentKeyPage) {
                                            const currentKey = root.editKeys[root.currentKeyPage];
                                            const keyVal = currentKey.key || "";
                                            if (keyVal !== text) {
                                                root.updateCurrentKey(currentKey.modifiers || [], text);
                                            }
                                        }
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: !keyInput.text && !keyInput.activeFocus
                                        text: I18n.t("binds.key_placeholder")
                                        font: keyInput.font
                                        color: Colors.overSurfaceVariant
                                    }
                                }
                            }
                        }

                        // =====================
                        // ACTIONS SECTION (custom binds & flags for ambxst)
                        // =====================
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            // Ryoku: a catalogue shortcut's behaviour is Ryoku's own,
                            // so only custom binds pick an action.
                            visible: !root.isEditingAmbxst

                            // Actions section header with pager controls
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    text: I18n.t("binds.action")
                                    font.family: Config.theme.font
                                    font.pixelSize: Styling.fontSize(-1)
                                    font.weight: Font.Medium
                                    color: Colors.overSurfaceVariant
                                    Layout.fillWidth: true
                                }

                                // Ryoku: no action pager. A desktop store entry holds
                                // one action per chord (niri binds one per chord too),
                                // so a bind runs one action.
                            }

                            Text {
                                text: I18n.t("binds.action")
                                font.family: Config.theme.font
                                font.pixelSize: Styling.fontSize(-1)
                                font.weight: Font.Medium
                                color: Colors.overSurfaceVariant
                            }

                            StyledRect {
                                id: actionDropdown
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                variant: actionDropdownArea.containsMouse ? "focus" : "common"
                                radius: Styling.radius(-2)

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 8

                                    Text {
                                        text: root.getActionLabel(root.editActionId)
                                        font.family: Config.theme.font
                                        font.pixelSize: Styling.fontSize(0)
                                        color: Colors.overBackground
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                        verticalAlignment: Text.AlignVCenter
                                    }

                                    Text {
                                        text: Icons.caretDown
                                        font.family: Icons.font
                                        font.pixelSize: 14
                                        color: Colors.overSurfaceVariant
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }

                                MouseArea {
                                    id: actionDropdownArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const pos = actionDropdown.mapToItem(root, 0, actionDropdown.height);
                                        actionPopup.x = Math.max(0, Math.min(pos.x, root.width - actionPopup.implicitWidth - 16));
                                        actionPopup.y = Math.max(0, Math.min(pos.y, root.height - actionPopup.implicitHeight - 16));
                                        actionPopup.open();
                                    }
                                }
                            }

                            Popup {
                                id: actionPopup
                                parent: root
                                modal: false
                                focus: true
                                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
                                implicitWidth: actionDropdown.width
                                padding: 8
                                implicitHeight: Math.min(actionList.implicitHeight + padding * 2, 280)

                                background: StyledRect {
                                    variant: "popup"
                                    radius: Styling.radius(-2)
                                }

                                ScrollView {
                                    anchors.fill: parent
                                    contentWidth: availableWidth
                                    clip: true

                                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                                    ColumnLayout {
                                        id: actionList
                                        width: parent.width
                                        spacing: 4

                                        Repeater {
                                            model: root.actionOptions

                                            delegate: ActionMenuItem {
                                                required property string id
                                                required property string label
                                                required property string category

                                                actionLabel: label
                                                actionCategory: category
                                                onSelected: {
                                                    root.setCurrentAction(id);
                                                    actionPopup.close();
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Repeater {
                                model: root.editActionFields

                                delegate: ColumnLayout {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Text {
                                        text: modelData.label
                                        font.family: Config.theme.font
                                        font.pixelSize: Styling.fontSize(-1)
                                        font.weight: Font.Medium
                                        color: Colors.overSurfaceVariant
                                    }

                                    StyledRect {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 44
                                        variant: fieldInput.activeFocus ? "focus" : "common"
                                        radius: Styling.radius(-2)

                                        TextInput {
                                            id: fieldInput
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            text: root.editActionArgs[modelData.key] !== undefined ? root.editActionArgs[modelData.key].toString() : ""
                                            font.family: Config.theme.font
                                            font.pixelSize: Styling.fontSize(0)
                                            color: Colors.overBackground
                                            verticalAlignment: Text.AlignVCenter
                                            selectByMouse: true
                                            onTextChanged: {
                                                root.updateCurrentActionArg(modelData.key, text);
                                            }

                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                visible: !fieldInput.text && !fieldInput.activeFocus
                                                text: modelData.placeholder
                                                font: fieldInput.font
                                                color: Colors.overSurfaceVariant
                                            }
                                        }
                                    }
                                }
                            }

                            // Ryoku: no layout selector. A desktop store entry is not
                            // tied to a tiling layout.
                        }
                    }
                }
            }
        }
    }

    component ActionMenuItem: StyledRect {
        id: actionItem
        required property string actionLabel
        required property string actionCategory
        signal selected

        property bool isHovered: false

        Layout.fillWidth: true
        Layout.preferredHeight: 36
        radius: Styling.radius(-4)
        variant: isHovered ? "focus" : "common"

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8

            Text {
                text: actionItem.actionLabel
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(0)
                color: Colors.overBackground
                Layout.fillWidth: true
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                text: actionItem.actionCategory
                font.family: Config.theme.font
                font.pixelSize: Styling.fontSize(-2)
                color: Colors.overSurfaceVariant
                verticalAlignment: Text.AlignVCenter
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: actionItem.isHovered = true
            onExited: actionItem.isHovered = false
            onClicked: actionItem.selected()
        }
    }

    // BindItem component
    component BindItem: StyledRect {
        id: bindItem

        property string customName: ""  // User-friendly name, if set shows only this
        property string bindName: ""
        property string keybindText: ""
        property string dispatcher: ""
        property string argument: ""
        property bool isEnabled: true
        property bool isAmbxst: true
        property bool isHovered: false
        property bool editable: true  // Ryoku: false for a locked or fixed Ryoku shortcut

        // Crawler properties
        property string label: displayName
        property string keywords: keybindText + " " + dispatcher + " " + argument + " bind shortcut"

        // Computed display values
        readonly property bool hasCustomName: customName !== ""
        readonly property string displayName: hasCustomName ? customName : bindName
        readonly property string displaySubtitle: hasCustomName ? "" : (argument || dispatcher)

        signal editRequested
        signal toggleEnabled

        variant: isHovered ? "focus" : "common"
        height: 56
        radius: Styling.radius(-2)
        enableShadow: true
        opacity: isEnabled ? 1 : 0.5

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            anchors.topMargin: 8
            anchors.bottomMargin: 8
            spacing: 12

            // Checkbox for custom binds (styled like OLED Mode)
            Item {
                id: checkboxItem
                visible: !bindItem.isAmbxst
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32

                Item {
                    anchors.fill: parent

                    Rectangle {
                        anchors.fill: parent
                        radius: Styling.radius(-4)
                        color: Colors.background
                        visible: !bindItem.isEnabled
                    }

                    StyledRect {
                        variant: "primary"
                        anchors.fill: parent
                        radius: Styling.radius(-4)
                        visible: bindItem.isEnabled
                        opacity: bindItem.isEnabled ? 1.0 : 0.0

                        Behavior on opacity {
                            enabled: Config.animDuration > 0
                            NumberAnimation {
                                duration: Config.animDuration / 2
                                easing.type: Easing.OutQuart
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: Icons.accept
                            color: Styling.srItem("primary")
                            font.family: Icons.font
                            font.pixelSize: 16
                            scale: bindItem.isEnabled ? 1.0 : 0.0

                            Behavior on scale {
                                enabled: Config.animDuration > 0
                                NumberAnimation {
                                    duration: Config.animDuration / 2
                                    easing.type: Easing.OutBack
                                    easing.overshoot: 1.5
                                }
                            }
                        }
                    }
                }
            }

            // Info column - what the bind does
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: bindItem.displayName
                    font.family: Config.theme.font
                    font.pixelSize: Styling.fontSize(0)
                    font.weight: Font.Medium
                    color: bindItem.item
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: bindItem.displaySubtitle
                        font.family: Config.theme.font
                        font.pixelSize: Styling.fontSize(-2)
                        color: Colors.overSurfaceVariant
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                        visible: text !== ""
                    }

                    // Ryoku: no layout badges; binds are not tied to a layout.
                }
            }

            // Keybind display at the end
            StyledRect {
                variant: "internalbg"
                Layout.preferredWidth: keybindLabel.width + 24
                Layout.preferredHeight: 28
                radius: Styling.radius(-4)

                Text {
                    id: keybindLabel
                    anchors.centerIn: parent
                    text: bindItem.keybindText
                    font.family: Config.theme.font
                    font.pixelSize: Styling.fontSize(-1)
                    font.weight: Font.Medium
                    color: Styling.srItem("overprimary")
                }
            }
        }

        // Click anywhere to edit (but not on checkbox)
        MouseArea {
            id: editClickArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: bindItem.editable ? Qt.PointingHandCursor : Qt.ArrowCursor
            onEntered: bindItem.isHovered = true
            onExited: bindItem.isHovered = false
            onClicked: {
                if (bindItem.editable)
                    bindItem.editRequested();
            }
        }

        // Checkbox MouseArea needs to be on top
        MouseArea {
            id: checkboxClickArea
            visible: !bindItem.isAmbxst
            x: 12
            y: (parent.height - 32) / 2
            width: 32
            height: 32
            z: 1
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onEntered: bindItem.isHovered = true
            onExited: bindItem.isHovered = false
            onClicked: mouse => {
                bindItem.toggleEnabled();
                mouse.accepted = true;
            }
        }
    }
}
