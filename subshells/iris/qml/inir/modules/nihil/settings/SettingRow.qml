pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.nihil.style
import inir.modules.shared.background.widgets
import inir.host

// One option: its name on the left and the control its kind asks for on the right. While it differs from how NiHiL came,
// a key brings the original value back.
Item {
    id: root

    required property var option
    required property var host

    // A compositor row reads and writes the compositor's own setting, for Niri and Umbriel alike: its spec comes with the
    // row (a whole group) or is found by the row's `comp` and `key`.
    readonly property var spec: root.option.spec
        ?? (root.option.type === "compositor" ? CompositorSettingRows.rows.find(row => row.comp === root.option.comp && row.key === root.option.key) ?? null : null)
    readonly property var widgetSpec: root.option.widgetSpec ?? null
    readonly property bool base: root.option.base === true
    // The control this row draws: switch, level, choice, text, screens or action.
    readonly property string kind: root.spec ? (root.spec.kind === "range" ? "level" : root.spec.kind) : root.option.type === "range" ? "level" : root.option.type
    // A spec's words come translated from the base; NiHiL's own are translated here.
    readonly property bool login: root.option.key === "lock.loginScreen"
    readonly property bool missingLogin: (root.login || root.option.key === "lock.loginStyle") && !MaterialThemeLoader.loginScreenInstalled
    readonly property string label: root.spec && !root.option.label ? String(root.spec.label)
        : Translation.tr(root.option.label) + (root.login ? " · SDDM" : "")
    readonly property string note: root.missingLogin ? Translation.tr("Not installed yet: run Shima's setup and choose Extras, Install ii-pixel-sddm.")
        : root.spec && !root.option.label ? String(root.spec.description ?? "") : Translation.tr(root.widgetSpec?.picks ? DesktopWidgetOptions.captionOf(root.widgetSpec) : root.option.note ?? "")
    // A fraction of the compositor's is shown as a percentage.
    readonly property real factor: root.widgetSpec ? Number(root.widgetSpec.scale ?? 1) : root.spec ? Number(root.spec.scale ?? (Number(root.spec.step ?? 1) < 1 ? 100 : 1)) : 1
    readonly property real from: root.widgetSpec?.min ?? root.spec?.min ?? root.option.from ?? 0
    readonly property real to: root.widgetSpec?.max ?? root.spec?.max ?? root.option.to ?? 1
    readonly property real step: root.widgetSpec ? Number(root.widgetSpec.step ?? 1) : root.spec ? Number(root.spec.step ?? 1) : root.option.step ?? 1
    readonly property var choices: {
        if (!["choice", "pieces"].includes(root.kind)) return []
        if (root.widgetSpec) {
            const spec = root.widgetSpec
            return (spec.choicesFrom ? DesktopWidgetOptions.choicesFor(spec.choicesFrom) : spec.choices ?? []).map(pick => ({ value: pick.value, label: Translation.tr(String(pick.label)) }))
        }
        const spec = root.spec
        if (spec) {
            CompositorConfig.revision
            const own = (spec.choices ?? []).length > 0
            const found = own ? spec.choices : spec.comp === "display" ? CompositorConfig.displayChoices(spec.key)
                : spec.choicesFrom === "cursors" ? CompositorConfig.cursorThemes.map(name => ({ label: name.replace(/[_-]/g, " "), value: name }))
                : CompositorConfig.choicesFor(spec)
            return found.map(pick => ({ value: pick.value, label: own ? String(pick.label) : Translation.tr(String(pick.label)) }))
        }
        switch (root.option.source) {
        case "languages":
            return [{ value: "auto", label: Translation.tr("Same as the system") }]
                .concat(Translation.allAvailableLanguages.map(code => ({ value: code, label: Translation.languageDisplayName(code) })))
        case "iconThemes":
            IconThemeService.ensureInitialized()
            return [{ value: "", label: Translation.tr("Same as the system") }]
                .concat(IconThemeService.availableThemes.map(name => ({ value: String(name), label: String(name).replace(/[_-]/g, " ") })))
        case "screens":
            return [{ value: "", label: Translation.tr("Automatic") }].concat(Quickshell.screens.map(screen => ({ value: screen.name, label: screen.name })))
        case "soundEvents":
            return Audio.eventPackChoices(root.option.soundEvent)
        // A recording takes a system sound from an output's monitor.
        case "soundOutputs":
            return [{ value: "", label: Translation.tr("Default output") }]
                .concat(Audio.outputDevices.map(node => ({ value: node.name + ".monitor", label: Audio.friendlyDeviceName(node) })))
        case "microphones":
            return [{ value: "", label: Translation.tr("Default microphone") }]
                .concat(Audio.inputDevices.map(node => ({ value: String(node.name), label: Audio.friendlyDeviceName(node) })))
        case "videoCodecs":
            Qt.callLater(RecorderStatus.requestRecordingCapabilities)
            return [{ value: "auto", label: Translation.tr("Auto") }]
                .concat(RecorderStatus.recordingVideoCodecs.map(codec => ({ value: codec, label: ({ h264: "H.264", hevc: "H.265 / HEVC", av1: "AV1" })[codec] ?? codec })))
        case "dates":
            return root.option.options.map(option => ({ value: option.value, label: DateTime.said(option.value) }))
        case "soundPacks":
            return Audio.packChoices.map(pack => ({ value: pack, label: Audio.packLabel(pack) }))
        case "families":
            return Plugins.families.map(id => ({ value: id, label: String(Plugins.manifests[id]?.name ?? id) }))
        }
        return root.option.options.map(option => ({ value: option.value, label: Translation.tr(option.label) }))
    }

    readonly property var keys: root.option.keys ?? null
    readonly property var value: {
        if (root.keys) return root.keys.map(key => root.host.read(key))
        if (root.widgetSpec) {
            Config.revision
            const spec = root.widgetSpec
            const value = spec.widget ? DesktopWidgetOptions.read(spec) : Config.getNestedValue(spec.path ?? "", spec.fallback)
            return spec.invert ? !Boolean(value) : value
        }
        if (root.spec) { CompositorConfig.revision; return CompositorConfig.value(root.spec) }
        // A figure never written is an empty field, not a nought.
        if (root.option.numeric) return Number(Config.getNestedValue(root.option.key, 0)) || ""
        if (root.base) return root.host.plain(Config.getNestedValue(root.option.key, root.option.fallback))
        return root.host.read(root.option.key)
    }
    readonly property var factoryValue: root.keys ? root.keys.map(key => root.host.factory(key)) : root.widgetSpec ? (root.widgetSpec.invert ? !Boolean(root.widgetSpec.fallback) : root.widgetSpec.fallback) : root.spec ? (CompositorConfig.factory(root.spec) ?? root.spec.fallback)
        : root.base ? root.option.fallback : root.host.factory(root.option.key)
    // A screen's own mode has no factory value to go back to.
    readonly property bool changed: root.kind !== "action" && root.kind !== "screens" && root.option.key !== "panelFamily" && root.spec?.comp !== "display"
        && root.factoryValue !== undefined && JSON.stringify(root.value) !== JSON.stringify(root.factoryValue)
    // A look drawn as what it gives (`draw` names the drawing), across the row.
    readonly property bool drawn: root.kind === "choice" && Boolean(root.option.draw)
    readonly property bool isFit: root.option.fit !== undefined && root.value === root.option.fit

    function write(value: var): void {
        if (root.keys) {
            const updates = {}
            root.keys.forEach((key, at) => updates[key] = value[at])
            root.host.writeAll(updates)
        } else if (root.widgetSpec) {
            const spec = root.widgetSpec
            const next = spec.invert ? !Boolean(value) : value
            if (spec.widget) DesktopWidgetOptions.write(spec, next)
            else Config.setNestedValue(spec.path, next)
        } else if (root.spec) {
            if (String(value) !== String(root.value)) CompositorConfig.set(root.spec, value)
        } else if (root.option.key === "panelFamily") {
            // A family switch goes through the shell's transition, never a bare config write.
            Quickshell.execDetached([Host.shellPath("scripts/inir"), "panelFamily", "set", String(value)])
        } else if (root.option.soundEvent) {
            Audio.chooseEventPack(root.option.soundEvent, String(value))
        } else if (root.option.key === "sounds.pack") {
            Audio.choosePack(String(value))
        } else if (root.option.key === "screenRecord.qualityPreset") {
            RecorderStatus.applyQualityPreset(String(value))
        } else if (root.option.key === "screenRecord.audioMode") {
            RecorderStatus.setConfiguredAudioMode(String(value))
        } else if (root.option.key === "screenRecord.systemAudioSource") {
            RecorderStatus.setConfiguredSystemAudioSource(value)
        } else if (root.option.key === "screenRecord.microphoneSource") {
            RecorderStatus.setConfiguredMicrophoneSource(value)
        } else if (root.base) {
            Config.setNestedValue(root.option.key, root.option.numeric ? Number(value) || 0 : value)
        } else {
            root.host.write(root.option.key, value)
        }
    }

    function stepped(value: real): real {
        return Number((Math.round(value / root.step) * root.step).toFixed(3))
    }

    function figure(value: real): string {
        // Automatic: the key beside the slider already says so.
        if (root.isFit)
            return ""
        if (root.widgetSpec) {
            const spec = root.widgetSpec
            if (spec.zeroLabel && value === 0) return Translation.tr(spec.zeroLabel)
            if (spec.lowLabel && value <= root.from) return Translation.tr(spec.lowLabel)
            return String(Number((value * root.factor).toFixed(2))) + String(spec.unit ?? "")
        }
        if (root.spec)
            return root.factor === 100 ? Math.round(value * 100) + "%" : String(Math.round(value * root.factor * 100) / 100) + String(root.spec.unit ?? "")
        switch (root.option.unit) {
        case "percent": return Math.round(value * 100) + "%"
        case "share": return Math.round(value) + "%"
        case "px": return Math.round(value) + " px"
        case "ms": return Math.round(value) + " ms"
        case "s": return Math.round(value / 1000) + " s"
        case "min": return Math.round(value) + " min"
        case "K": case "fps": return Math.round(value) + " " + root.option.unit
        case "days": return Translation.tr("%1 days").arg(Math.round(value))
        case "times": return value.toFixed(2) + "x"
        default: return String(Math.round(value * 100) / 100)
        }
    }

    // A control wider than the room beside its name (three long choices) goes under the name, across the row.
    readonly property bool stacked: control.item !== null && (root.drawn || root.kind === "pieces" || root.kind === "arrange" || (root.kind === "choice" || root.kind === "level" || root.kind === "text")
        && labelMetrics.advanceWidth + NihilStyle.s(52) + control.item.implicitWidth > root.width)
    TextMetrics {
        id: labelMetrics
        font: labelText.font
        text: root.label
    }
    readonly property real pad: NihilStyle.s(13)

    implicitHeight: root.stacked
        ? words.implicitHeight + control.height + root.pad * 2 + NihilStyle.s(10)
        : Math.max(NihilStyle.s(56), words.implicitHeight + root.pad * 2, control.height + root.pad * 2)

    // Changed from how NiHiL came: a small dot of the accent at the row's edge.
    Rectangle {
        visible: root.changed
        x: -NihilStyle.s(11)
        y: Math.round(words.y + labelText.height / 2 - height / 2)
        width: NihilStyle.s(5)
        height: width
        radius: width / 2
        color: NihilStyle.accent
    }

    Column {
        id: words
        x: 0
        y: root.stacked ? root.pad : Math.round((root.height - implicitHeight) / 2)
        width: Math.max(0, (root.stacked ? root.width : control.x) - (root.changed ? undo.width : 0) - NihilStyle.s(18))

        spacing: NihilStyle.s(4)

        NText {
            id: labelText
            width: parent.width
            text: root.label
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            font.pixelSize: NihilStyle.s(15)
            font.weight: Font.Medium
            color: root.changed ? NihilStyle.accent : NihilStyle.text
        }
        NText {
            width: parent.width
            visible: root.note.length > 0
            text: root.note
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            font.pixelSize: NihilStyle.textSmall
            color: NihilStyle.textSecondary
        }
    }

    NButton {
        id: undo
        x: root.stacked ? root.width - width : control.x - width - NihilStyle.s(6)
        y: root.stacked ? Math.round(words.y + labelText.height / 2 - height / 2) : Math.round((root.height - height) / 2)
        width: NihilStyle.s(28)
        height: NihilStyle.s(28)
        icon: "undo"
        iconSize: NihilStyle.s(15)
        opacity: root.changed ? 1 : 0
        enabled: root.changed && !root.missingLogin
        Accessible.name: Translation.tr("Restore the original value")
        onClicked: root.write(root.factoryValue)
    }

    Loader {
        id: control
        enabled: !root.missingLogin
        opacity: enabled ? 1 : 0.5
        x: root.stacked ? 0 : Math.round(root.width - width)
        y: root.stacked ? words.y + words.height + NihilStyle.s(10) : Math.round((root.height - height) / 2)
        width: root.stacked ? root.width : (item?.implicitWidth ?? 0)
        height: item?.implicitHeight ?? 0
        sourceComponent: root.drawn ? drawnControl : ({ switch: switchControl, level: levelControl, screens: screensControl, text: textControl,
                            action: actionControl, pieces: piecesControl, color: colorControl, arrange: arrangeControl })[root.kind] ?? (root.choices.length <= 3 ? segmentControl : menuControl)
    }

    Component {
        id: arrangeControl
        BarArrangement {
            host: root.host
        }
    }

    Component {
        id: colorControl
        NButton {
            implicitWidth: NihilStyle.s(126)
            Accessible.name: root.label
            onClicked: root.host.pickAccent()
            Row {
                anchors.centerIn: parent
                spacing: NihilStyle.s(8)
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: NihilStyle.s(18)
                    height: width
                    radius: width / 2
                    color: NihilStyle.customAccent
                    border.width: 1
                    border.color: NihilStyle.border
                }
                NText { anchors.verticalCenter: parent.verticalCenter; text: String(NihilStyle.customAccent).toUpperCase() }
            }
        }
    }

    Component {
        id: switchControl

        NSwitch {
            on: root.value === true
            name: root.label
            onToggled: root.write(root.value !== true)
        }
    }

    Component {
        id: drawnControl

        DrawnChoices {
            art: root.option.draw
            options: root.choices
            current: root.value
            accessibleName: root.label
            onPicked: value => root.write(value)
        }
    }

    Component {
        id: segmentControl

        NSegmented {
            options: root.choices
            current: root.choices.find(option => String(option.value) === String(root.value))?.value ?? root.value
            accessibleName: root.label
            onPicked: value => root.write(value)
        }
    }

    Component {
        id: menuControl

        // A pick of many: what is chosen, and a chevron after it that says a list opens.
        NButton {
            id: opener
            readonly property var chosen: root.choices.find(option => String(option.value) === String(root.value))
            implicitWidth: Math.ceil(Math.min(NihilStyle.s(260), picked.implicitWidth + NihilStyle.s(30)))
            Accessible.name: root.label
            onClicked: root.host.openMenu(root, opener)
            Row {
                id: picked
                x: Math.round((opener.width - width) / 2)
                y: Math.round((opener.height - height) / 2)
                spacing: NihilStyle.s(6)
                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    // Whole pixels: the chevron after it lands on the grid.
                    width: Math.ceil(Math.min(implicitWidth, NihilStyle.s(208)))
                    text: opener.chosen?.label ?? String(root.value ?? "")
                    elide: Text.ElideRight
                }
                NIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "expand_more"
                    size: NihilStyle.s(16)
                    color: NihilStyle.textSecondary
                }
            }
        }
    }

    Component {
        id: levelControl

        Row {
            spacing: NihilStyle.s(10)

            NButton {
                visible: root.option.fit !== undefined
                anchors.verticalCenter: parent.verticalCenter
                label: Translation.tr(root.option.fitLabel ?? "")
                highlighted: root.isFit
                onClicked: root.write(root.isFit ? root.host.levelStart(root.option) : root.option.fit)
            }
            NSlider {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(NihilStyle.s(70), Math.min(NihilStyle.s(220), root.width - NihilStyle.s(90)))
                height: NihilStyle.s(20)
                enabled: !root.isFit
                opacity: root.isFit ? 0.4 : 1
                from: root.from
                to: root.to
                stepSize: root.step
                value: root.isFit ? root.from : Number(root.value)
                name: root.label
                // The compositor rewrites its file on each change: it takes the value where the drag ends.
                onMoved: value => { if (!root.spec && !root.widgetSpec) root.write(root.stepped(value)) }
                onSeekRequested: value => { if (root.spec || root.widgetSpec) root.write(root.stepped(value)) }
            }
            NText {
                anchors.verticalCenter: parent.verticalCenter
                width: NihilStyle.s(52)
                horizontalAlignment: Text.AlignRight
                text: root.figure(Number(root.value))
                figures: true
                color: NihilStyle.accent
                font.weight: Font.DemiBold
            }
        }
    }

    Component {
        id: screensControl

        Row {
            spacing: NihilStyle.s(4)

            Repeater {
                model: Quickshell.screens

                delegate: NButton {
                    id: screenKey
                    required property var modelData
                    readonly property var chosen: Array.from(root.value ?? [])
                    label: screenKey.modelData.name
                    highlighted: screenKey.chosen.includes(screenKey.modelData.name)
                    onClicked: root.write(screenKey.highlighted
                        ? screenKey.chosen.filter(name => name !== screenKey.modelData.name)
                        : [...screenKey.chosen, screenKey.modelData.name])
                }
            }
        }
    }

    Component {
        id: textControl

        NField {
            width: Math.min(NihilStyle.s(230), root.width)
            value: String(root.value ?? "")
            placeholder: root.widgetSpec?.placeholder ?? root.option.placeholder ?? ""
            accepts: root.option.numeric ? text => Number.isFinite(Number(text.trim())) : root.spec?.accepts ?? null
            onCommitted: text => root.write(text.trim())
        }
    }

    Component {
        id: piecesControl
        Column {
            id: pieces
            width: root.width
            spacing: NihilStyle.s(6)
            readonly property var selected: Array.from(root.value ?? [])
            QtObject {
                id: cityPicker
                readonly property var choices: root.choices.filter(choice => !pieces.selected.includes(choice.value))
                readonly property string value: ""
                function write(value: var): void {
                    if (pieces.selected.length < 4 && !pieces.selected.includes(value)) root.write(pieces.selected.concat([value]))
                }
            }
            Repeater {
                model: pieces.selected
                delegate: NButton {
                    required property var modelData
                    width: pieces.width
                    label: root.choices.find(choice => choice.value === modelData)?.label ?? String(modelData)
                    icon: "remove"
                    onClicked: root.write(pieces.selected.filter(value => value !== modelData))
                }
            }
            NButton {
                id: addCity
                width: parent.width
                icon: "add"
                label: Translation.tr("Add")
                enabled: pieces.selected.length < 4
                opacity: enabled ? 1 : 0.4
                onClicked: root.host.openMenu(cityPicker, addCity)
            }
        }
    }
    Component {
        id: actionControl

        NButton {
            label: root.option.raw === true ? root.option.button : Translation.tr(root.widgetSpec?.button ?? root.option.button ?? "")
            onClicked: {
                if (root.option.run) root.option.run()
                else if (root.widgetSpec?.label === "Edit desktop widgets") root.host.editWidgets()
                else if (root.widgetSpec) root.widgetSpec.run?.()
                else root.host.act(root.option.act)
            }
        }
    }
}
