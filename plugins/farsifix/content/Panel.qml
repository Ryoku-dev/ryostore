import QtQuick
import QtQuick.Controls
import Ryoku.PluginKit
import Ryoku.PluginKit.Singletons

Item {
    id: root

    property var pluginApi
    property string density: "full"
    property real s: 1
    property real widthBudget: 390
    property bool active: false

    property int tabIndex: 0 // 0 = Fixer, 1 = Rules & Settings
    property string newAppLayout: "en"
    property string newAppMode: "init"

    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property string layout: service ? service.layout : "EN"
    readonly property string keymap: service ? service.keymap : "English (US)"
    readonly property bool layoutAlert: service ? service.layoutAlert : true
    readonly property string defaultLayout: service ? service.defaultLayout : "en"
    readonly property var rules: service ? (service.rules || []) : []
    readonly property var openApps: service ? (service.openApps || []) : []
    readonly property real uiRadius: (service ? service.cornerRadius : 8) * root.s
    readonly property real btnRadius: Math.min(root.uiRadius, 8 * root.s)
    readonly property string clipSource: service ? service.clipSource : ""
    readonly property string clipConverted: service ? service.clipConverted : ""
    readonly property bool isFarsi: layout === "FA"
    readonly property bool canConvert: clipSource.length > 0 && clipConverted !== clipSource

    onActiveChanged: if (active && service) service.refreshPanel()

    implicitWidth: root.widthBudget
    implicitHeight: col.implicitHeight + 24 * root.s

    Column {
        id: col
        x: 12 * root.s
        y: 12 * root.s
        width: root.width - 24 * root.s
        spacing: 10 * root.s

        MicroLabel {
            label: "KEYBOARD · FIXER · RULES"
            s: root.s
        }

        // Header
        Row {
            width: parent.width
            spacing: 8 * root.s

            Column {
                width: parent.width - badge.width - 8 * root.s
                spacing: 2 * root.s

                Text {
                    width: parent.width
                    text: "Farsi Fixer"
                    color: Theme.bright
                    font.family: Theme.display
                    font.pixelSize: 17 * root.s
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: root.keymap
                    color: Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 11.5 * root.s
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: badge
                anchors.verticalCenter: parent.verticalCenter
                width: badgeLabel.implicitWidth + 16 * root.s
                height: badgeLabel.implicitHeight + 8 * root.s
                radius: root.btnRadius
                color: root.isFarsi ? Theme.accent : Theme.tileBg
                border.width: 1
                border.color: root.isFarsi ? Theme.accent : Theme.border

                Text {
                    id: badgeLabel
                    anchors.centerIn: parent
                    text: root.layout
                    color: root.isFarsi ? Theme.cardBot : Theme.bright
                    font.family: Theme.mono
                    font.pixelSize: 11.5 * root.s
                    font.weight: Font.Bold
                }
            }
        }

        // Tab Switcher
        Row {
            width: parent.width
            spacing: 6 * root.s

            Rectangle {
                width: (parent.width - 6 * root.s) / 2
                height: 28 * root.s
                radius: root.btnRadius
                color: root.tabIndex === 0 ? Theme.frameBg : Theme.tileBg
                border.width: 1
                border.color: root.tabIndex === 0 ? Theme.accent : Theme.hair
                Behavior on color { ColorAnimation { duration: Motion.fast } }

                Text {
                    anchors.centerIn: parent
                    text: "Fixer & Input"
                    color: root.tabIndex === 0 ? Theme.accent : Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 11.5 * root.s
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.tabIndex = 0
                }
            }

            Rectangle {
                width: (parent.width - 6 * root.s) / 2
                height: 28 * root.s
                radius: root.btnRadius
                color: root.tabIndex === 1 ? Theme.frameBg : Theme.tileBg
                border.width: 1
                border.color: root.tabIndex === 1 ? Theme.accent : Theme.hair
                Behavior on color { ColorAnimation { duration: Motion.fast } }

                Text {
                    anchors.centerIn: parent
                    text: "Defaults & Apps"
                    color: root.tabIndex === 1 ? Theme.accent : Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 11.5 * root.s
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.tabIndex = 1;
                        if (root.service)
                            root.service.refreshPanel();
                    }
                }
            }
        }

        // ── TAB 0: FIXER & INPUT ─────────────────────────────────────────────
        Column {
            visible: root.tabIndex === 0
            width: parent.width
            spacing: 10 * root.s

            Rectangle {
                width: parent.width
                height: inputCol.implicitHeight + 22 * root.s
                radius: root.uiRadius
                border.width: 1
                border.color: Theme.border
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.panelTop }
                    GradientStop { position: 1.0; color: Theme.panelBot }
                }

                Column {
                    id: inputCol
                    anchors.fill: parent
                    anchors.margins: 11 * root.s
                    spacing: 9 * root.s

                    Text {
                        text: "ACTIVE KEYBOARD (MANUAL)"
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 9.5 * root.s
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.4 * root.s
                    }

                    Row {
                        width: parent.width
                        spacing: 8 * root.s

                        Rectangle {
                            width: (parent.width - 8 * root.s) / 2
                            height: 32 * root.s
                            radius: root.btnRadius
                            color: !root.isFarsi ? Theme.accent : Theme.tileBg
                            border.width: 1
                            border.color: !root.isFarsi ? Theme.accent : Theme.border
                            Behavior on color { ColorAnimation { duration: Motion.fast } }

                            Text {
                                anchors.centerIn: parent
                                text: "EN · English"
                                color: !root.isFarsi ? Theme.cardBot : Theme.bright
                                font.family: Theme.font
                                font.pixelSize: 11.5 * root.s
                                font.weight: Font.DemiBold
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: if (root.service) root.service.setLanguage("en")
                            }
                        }

                        Rectangle {
                            width: (parent.width - 8 * root.s) / 2
                            height: 32 * root.s
                            radius: root.btnRadius
                            color: root.isFarsi ? Theme.accent : Theme.tileBg
                            border.width: 1
                            border.color: root.isFarsi ? Theme.accent : Theme.border
                            Behavior on color { ColorAnimation { duration: Motion.fast } }

                            Text {
                                anchors.centerIn: parent
                                text: "FA · فارسی"
                                color: root.isFarsi ? Theme.cardBot : Theme.bright
                                font.family: Theme.font
                                font.pixelSize: 11.5 * root.s
                                font.weight: Font.DemiBold
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: if (root.service) root.service.setLanguage("fa")
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: clipCol.implicitHeight + 22 * root.s
                radius: root.uiRadius
                border.width: 1
                border.color: Theme.border
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.panelTop }
                    GradientStop { position: 1.0; color: Theme.panelBot }
                }

                Column {
                    id: clipCol
                    anchors.fill: parent
                    anchors.margins: 11 * root.s
                    spacing: 9 * root.s

                    Text {
                        text: "CLIPBOARD CONVERTER (AUTO-DETECT)"
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 9.5 * root.s
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.4 * root.s
                    }

                    Rectangle {
                        width: parent.width
                        height: previewCol.implicitHeight + 14 * root.s
                        radius: root.btnRadius
                        color: Theme.tileBg
                        border.width: 1
                        border.color: Theme.hair

                        Column {
                            id: previewCol
                            x: 9 * root.s
                            y: 7 * root.s
                            width: parent.width - 18 * root.s
                            spacing: 4 * root.s

                            Text {
                                width: parent.width
                                text: root.clipSource.length > 0 ? root.clipSource : "Clipboard is empty"
                                color: Theme.dim
                                font.family: Theme.mono
                                font.pixelSize: 11 * root.s
                                elide: Text.ElideRight
                            }

                            Text {
                                width: parent.width
                                visible: root.canConvert
                                text: "\u2192 " + root.clipConverted
                                color: Theme.bright
                                font.family: Theme.font
                                font.pixelSize: 13 * root.s
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 32 * root.s
                        radius: root.btnRadius
                        opacity: root.canConvert ? 1.0 : 0.45
                        color: fixArea.pressed ? Theme.vermDeep : (fixArea.containsMouse ? Theme.frameBg : Theme.tileBg)
                        border.width: 1
                        border.color: root.canConvert ? Theme.accent : Theme.border
                        Behavior on color { ColorAnimation { duration: Motion.fast } }

                        Text {
                            anchors.centerIn: parent
                            text: "Convert, Copy & Switch Layout"
                            color: Theme.bright
                            font.family: Theme.font
                            font.pixelSize: 11.5 * root.s
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            id: fixArea
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: root.canConvert
                            cursorShape: root.canConvert ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: if (root.service) root.service.fixClipboard()
                        }
                    }
                }
            }

            Text {
                width: parent.width
                text: "Shortcut: select text, then press Super+Shift+K to convert, replace, and switch layout."
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 11 * root.s
                wrapMode: Text.WordWrap
            }
        }

        // ── TAB 1: DEFAULTS & PER-APP RULES ──────────────────────────────────
        Column {
            visible: root.tabIndex === 1
            width: parent.width
            spacing: 10 * root.s

            // Global settings card
            Rectangle {
                width: parent.width
                height: globalCol.implicitHeight + 22 * root.s
                radius: root.uiRadius
                border.width: 1
                border.color: Theme.border
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.panelTop }
                    GradientStop { position: 1.0; color: Theme.panelBot }
                }

                Column {
                    id: globalCol
                    anchors.fill: parent
                    anchors.margins: 11 * root.s
                    spacing: 8 * root.s

                    Text {
                        text: "GENERAL DEFAULTS"
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 9.5 * root.s
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.4 * root.s
                    }

                    // Default language for new windows
                    Row {
                        width: parent.width
                        spacing: 8 * root.s

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - defSeg.width - 8 * root.s
                            text: "Default for new windows"
                            color: Theme.bright
                            font.family: Theme.font
                            font.pixelSize: 11.5 * root.s
                            elide: Text.ElideRight
                        }

                        Row {
                            id: defSeg
                            spacing: 4 * root.s

                            Rectangle {
                                width: 38 * root.s
                                height: 24 * root.s
                                radius: Math.max(4 * root.s, root.btnRadius - 2 * root.s)
                                color: root.defaultLayout === "en" ? Theme.accent : Theme.tileBg
                                border.width: 1
                                border.color: root.defaultLayout === "en" ? Theme.accent : Theme.border

                                Text {
                                    anchors.centerIn: parent
                                    text: "EN"
                                    color: root.defaultLayout === "en" ? Theme.cardBot : Theme.dim
                                    font.family: Theme.mono
                                    font.pixelSize: 10.5 * root.s
                                    font.weight: Font.Bold
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: if (root.service) root.service.setDefaultLayout("en")
                                }
                            }

                            Rectangle {
                                width: 38 * root.s
                                height: 24 * root.s
                                radius: Math.max(4 * root.s, root.btnRadius - 2 * root.s)
                                color: root.defaultLayout === "fa" ? Theme.accent : Theme.tileBg
                                border.width: 1
                                border.color: root.defaultLayout === "fa" ? Theme.accent : Theme.border

                                Text {
                                    anchors.centerIn: parent
                                    text: "FA"
                                    color: root.defaultLayout === "fa" ? Theme.cardBot : Theme.dim
                                    font.family: Theme.mono
                                    font.pixelSize: 10.5 * root.s
                                    font.weight: Font.Bold
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: if (root.service) root.service.setDefaultLayout("fa")
                                }
                            }
                        }
                    }

                    // Manual switch alert toggle
                    Rectangle {
                        width: parent.width
                        height: 30 * root.s
                        radius: root.btnRadius
                        color: alertArea.containsMouse ? Theme.frameBg : Theme.tileBg
                        border.width: 1
                        border.color: Theme.hair
                        Behavior on color { ColorAnimation { duration: Motion.fast } }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 10 * root.s
                            anchors.rightMargin: 10 * root.s

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - alertPill.width
                                text: "Farsi Fixer Manual Alert"
                                color: Theme.bright
                                font.family: Theme.font
                                font.pixelSize: 11.5 * root.s
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                id: alertPill
                                anchors.verticalCenter: parent.verticalCenter
                                width: alertState.implicitWidth + 14 * root.s
                                height: 20 * root.s
                                radius: Math.max(4 * root.s, root.btnRadius - 2 * root.s)
                                color: root.layoutAlert ? Theme.accent : "transparent"
                                border.width: 1
                                border.color: root.layoutAlert ? Theme.accent : Theme.border

                                Text {
                                    id: alertState
                                    anchors.centerIn: parent
                                    text: root.layoutAlert ? "ON" : "OFF"
                                    color: root.layoutAlert ? Theme.cardBot : Theme.dim
                                    font.family: Theme.mono
                                    font.pixelSize: 10 * root.s
                                    font.weight: Font.Bold
                                }
                            }
                        }

                        MouseArea {
                            id: alertArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (root.service) root.service.toggleAlert()
                        }
                    }
                }
            }

            // Per-app rules card
            Rectangle {
                width: parent.width
                height: appsCol.implicitHeight + 22 * root.s
                radius: root.uiRadius
                border.width: 1
                border.color: Theme.border
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.panelTop }
                    GradientStop { position: 1.0; color: Theme.panelBot }
                }

                Column {
                    id: appsCol
                    anchors.fill: parent
                    anchors.margins: 11 * root.s
                    spacing: 8 * root.s

                    Text {
                        text: "PER-APP KEYBOARD LAYOUT"
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 9.5 * root.s
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.4 * root.s
                    }

                    // Quick-pick currently open apps
                    Flow {
                        visible: root.openApps.length > 0
                        width: parent.width
                        spacing: 5 * root.s

                        Repeater {
                            model: root.openApps

                            delegate: Rectangle {
                                required property var modelData
                                width: openTxt.implicitWidth + 12 * root.s
                                height: 22 * root.s
                                radius: Math.max(4 * root.s, root.btnRadius - 2 * root.s)
                                color: modelData.configured ? Theme.frameBg : Theme.tileBg
                                border.width: 1
                                border.color: modelData.configured ? Theme.accent : Theme.hair

                                Text {
                                    id: openTxt
                                    anchors.centerIn: parent
                                    text: (modelData.configured ? "" : "+ ") + modelData.class
                                    color: modelData.configured ? Theme.accent : Theme.dim
                                    font.family: Theme.mono
                                    font.pixelSize: 10 * root.s
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        classInput.text = modelData.class;
                                    }
                                }
                            }
                        }
                    }

                    // Add rule bar
                    Row {
                        width: parent.width
                        spacing: 5 * root.s

                        Rectangle {
                            width: parent.width - addLangBtn.width - addModeBtn.width - addBtn.width - 15 * root.s
                            height: 28 * root.s
                            radius: root.btnRadius
                            color: Theme.tileBg
                            border.width: 1
                            border.color: classInput.activeFocus ? Theme.accent : Theme.border

                            TextInput {
                                id: classInput
                                anchors.fill: parent
                                anchors.leftMargin: 8 * root.s
                                anchors.rightMargin: 8 * root.s
                                verticalAlignment: TextInput.AlignVCenter
                                color: Theme.bright
                                font.family: Theme.mono
                                font.pixelSize: 11 * root.s
                                clip: true
                                onAccepted: {
                                    if (root.service && text.trim().length > 0) {
                                        root.service.setRule(text, root.newAppLayout, root.newAppMode);
                                        text = "";
                                    }
                                }

                                Text {
                                    anchors.fill: parent
                                    verticalAlignment: Text.AlignVCenter
                                    visible: classInput.text.length === 0
                                    text: "app class..."
                                    color: Theme.dim
                                    font: classInput.font
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        Rectangle {
                            id: addLangBtn
                            width: 34 * root.s
                            height: 28 * root.s
                            radius: root.btnRadius
                            color: root.newAppLayout === "fa" ? Theme.accent : Theme.tileBg
                            border.width: 1
                            border.color: root.newAppLayout === "fa" ? Theme.accent : Theme.border

                            Text {
                                anchors.centerIn: parent
                                text: root.newAppLayout.toUpperCase()
                                color: root.newAppLayout === "fa" ? Theme.cardBot : Theme.bright
                                font.family: Theme.mono
                                font.pixelSize: 10.5 * root.s
                                font.weight: Font.Bold
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.newAppLayout = (root.newAppLayout === "en" ? "fa" : "en")
                            }
                        }

                        Rectangle {
                            id: addModeBtn
                            width: 44 * root.s
                            height: 28 * root.s
                            radius: root.btnRadius
                            color: root.newAppMode === "lock" ? Theme.frameBg : Theme.tileBg
                            border.width: 1
                            border.color: root.newAppMode === "lock" ? Theme.accent : Theme.border

                            Text {
                                anchors.centerIn: parent
                                text: root.newAppMode === "lock" ? "Lock" : "Init"
                                color: root.newAppMode === "lock" ? Theme.accent : Theme.dim
                                font.family: Theme.mono
                                font.pixelSize: 10 * root.s
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.newAppMode = (root.newAppMode === "lock" ? "init" : "lock")
                            }
                        }

                        Rectangle {
                            id: addBtn
                            width: 44 * root.s
                            height: 28 * root.s
                            radius: root.btnRadius
                            color: Theme.accent
                            opacity: classInput.text.trim().length > 0 ? 1.0 : 0.45

                            Text {
                                anchors.centerIn: parent
                                text: "Add"
                                color: Theme.cardBot
                                font.family: Theme.font
                                font.pixelSize: 11 * root.s
                                font.weight: Font.Bold
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (root.service && classInput.text.trim().length > 0) {
                                        root.service.setRule(classInput.text, root.newAppLayout, root.newAppMode);
                                        classInput.text = "";
                                    }
                                }
                            }
                        }
                    }

                    // Existing rules list (scrollable if many)
                    ScrollView {
                        width: parent.width
                        height: Math.min(180 * root.s, Math.max(36 * root.s, rulesListCol.implicitHeight))
                        clip: true

                        Column {
                            id: rulesListCol
                            width: parent.width
                            spacing: 5 * root.s

                            Repeater {
                                model: root.rules

                                delegate: Rectangle {
                                    required property var modelData
                                    width: rulesListCol.width
                                    height: 28 * root.s
                                    radius: root.btnRadius
                                    color: Theme.tileBg
                                    border.width: 1
                                    border.color: Theme.hair

                                    Row {
                                        anchors.fill: parent
                                        anchors.leftMargin: 8 * root.s
                                        anchors.rightMargin: 6 * root.s
                                        spacing: 5 * root.s

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: parent.width - rLang.width - rMode.width - rDel.width - 15 * root.s
                                            text: modelData.class
                                            color: Theme.bright
                                            font.family: Theme.mono
                                            font.pixelSize: 10.5 * root.s
                                            elide: Text.ElideRight
                                        }

                                        Rectangle {
                                            id: rLang
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 30 * root.s
                                            height: 20 * root.s
                                            radius: Math.max(3 * root.s, root.btnRadius - 3 * root.s)
                                            color: modelData.layout === "fa" ? Theme.accent : "transparent"
                                            border.width: 1
                                            border.color: modelData.layout === "fa" ? Theme.accent : Theme.border

                                            Text {
                                                anchors.centerIn: parent
                                                text: String(modelData.layout || "en").toUpperCase()
                                                color: modelData.layout === "fa" ? Theme.cardBot : Theme.bright
                                                font.family: Theme.mono
                                                font.pixelSize: 9.5 * root.s
                                                font.weight: Font.Bold
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: if (root.service) root.service.setRule(modelData.class, modelData.layout === "fa" ? "en" : "fa", modelData.mode)
                                            }
                                        }

                                        Rectangle {
                                            id: rMode
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 38 * root.s
                                            height: 20 * root.s
                                            radius: Math.max(3 * root.s, root.btnRadius - 3 * root.s)
                                            color: modelData.mode === "lock" ? Theme.frameBg : "transparent"
                                            border.width: 1
                                            border.color: modelData.mode === "lock" ? Theme.accent : Theme.hair

                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.mode === "lock" ? "Lock" : "Init"
                                                color: modelData.mode === "lock" ? Theme.accent : Theme.dim
                                                font.family: Theme.mono
                                                font.pixelSize: 9.5 * root.s
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: if (root.service) root.service.setRule(modelData.class, modelData.layout, modelData.mode === "lock" ? "init" : "lock")
                                            }
                                        }

                                        Rectangle {
                                            id: rDel
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 20 * root.s
                                            height: 20 * root.s
                                            radius: Math.max(3 * root.s, root.btnRadius - 3 * root.s)
                                            color: "transparent"

                                            Text {
                                                anchors.centerIn: parent
                                                text: "\u00D7"
                                                color: Theme.dim
                                                font.family: Theme.mono
                                                font.pixelSize: 13 * root.s
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: if (root.service) root.service.deleteRule(modelData.class)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        width: parent.width
                        text: "Sets which keyboard layout an app uses (Init: at launch, Lock: always on focus). Text fixer always auto-detects."
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 10 * root.s
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
