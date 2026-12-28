import QtQuick
import Quickshell
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.shared.background.widgets
import inir.modules.ansi.style
import inir.modules.ansi.modules
import inir.host

// One option: what it is called, what it holds, what it may hold and how it is written, wherever it lives: ANSi's own
// config, the shell's, the compositor's, or a desktop widget's.
QtObject {
    id: root

    required property var row
    required property var host

    // A compositor row's spec comes with it (a whole group) or is found by its `comp` and `key`.
    readonly property var spec: root.row.spec ?? null
    readonly property var widgetSpec: root.row.widgetSpec ?? null
    readonly property bool base: root.row.base === true
    // The screen a widget's own row is for; none, and it is for all of them.
    readonly property string output: String(root.row.output ?? "")
    // "switch", "level", "choice", "text", "tone", "screens", "pieces" or "action".
    readonly property string kind: root.spec ? (root.spec.kind === "range" ? "level" : root.spec.kind) : root.row.type === "range" ? "level" : root.row.type
    readonly property bool login: root.row.key === "lock.loginScreen" || root.row.key === "lock.loginStyle"
    readonly property bool missing: root.login && !MaterialThemeLoader.loginScreenInstalled
    // The words of a compositor row come translated from the base.
    readonly property string label: root.row.live ? root.row.title : root.spec && !root.row.label ? String(root.spec.label) : Translation.tr(root.row.label ?? "") + (root.row.key === "lock.loginScreen" ? " · SDDM" : "")
    readonly property string note: root.missing ? Translation.tr("Not installed yet: run Shima's setup and choose Extras, Install ii-pixel-sddm.")
        : root.spec && !root.row.label ? String(root.spec.description ?? "")
        : root.widgetSpec?.picks ? Translation.tr(DesktopWidgetOptions.captionOf(root.widgetSpec, root.output)) : (root.row.note ?? "").length > 0 ? Translation.tr(root.row.note) : ""
    readonly property string placeholder: String(root.row.placeholder ?? root.widgetSpec?.placeholder ?? "")
    readonly property string button: root.row.raw === true ? root.row.button ?? "" : Translation.tr(root.widgetSpec?.button ?? root.row.button ?? "")

    // A fraction of the compositor's is shown as a percentage.
    readonly property real factor: root.widgetSpec ? Number(root.widgetSpec.scale ?? 1) : root.spec ? Number(root.spec.scale ?? (Number(root.spec.step ?? 1) < 1 ? 100 : 1)) : 1
    readonly property real from: root.widgetSpec?.min ?? root.spec?.min ?? root.row.from ?? 0
    readonly property real to: root.widgetSpec?.max ?? root.spec?.max ?? root.row.to ?? 1
    readonly property real step: Number(root.widgetSpec?.step ?? root.spec?.step ?? root.row.step ?? 1)
    readonly property var choices: {
        if (root.kind === "screens") return Quickshell.screens.map(screen => ({ value: screen.name, label: screen.name }))
        if (root.kind !== "choice" && root.kind !== "pieces") return []
        const said = list => Array.from(list ?? []).map(pick => ({ value: pick.value, label: Translation.tr(String(pick.label)) }))
        if (root.widgetSpec?.choicesFrom === "ansiModules") return [{ value: "", label: Translation.tr("Its own") }].concat(ModuleList.all.map(item => ({ value: item.id, label: ModuleList.title(item.id) })))
        if (root.widgetSpec) return said(root.widgetSpec.choicesFrom ? DesktopWidgetOptions.choicesFor(root.widgetSpec.choicesFrom) : root.widgetSpec.choices)
        if (root.spec) {
            CompositorConfig.revision
            if ((root.spec.choices ?? []).length > 0) return root.spec.choices.map(pick => ({ value: pick.value, label: String(pick.label) }))
            if (root.spec.comp === "display") return said(CompositorConfig.displayChoices(root.spec.key))
            if (root.spec.choicesFrom === "cursors") return CompositorConfig.cursorThemes.map(name => ({ value: name, label: name.replace(/[_-]/g, " ") }))
            return said(CompositorConfig.choicesFor(root.spec))
        }
        const same = { value: root.row.source === "languages" ? "auto" : "", label: Translation.tr("Same as the system") }
        switch (root.row.source) {
        case "fonts": return root.host.fonts.map(name => ({ value: name, label: name }))
        case "languages": return [same].concat(Translation.allAvailableLanguages.map(code => ({ value: code, label: Translation.languageDisplayName(code) })))
        case "iconThemes":
            IconThemeService.ensureInitialized()
            return [same].concat(IconThemeService.availableThemes.map(name => ({ value: String(name), label: String(name).replace(/[_-]/g, " ") })))
        case "screens": return [{ value: "", label: Translation.tr("Automatic") }].concat(Quickshell.screens.map(screen => ({ value: screen.name, label: screen.name })))
        case "soundEvents": return Audio.eventPackChoices(root.row.soundEvent)
        // A recording takes a system sound from an output's monitor.
        case "soundOutputs": return [{ value: "", label: Translation.tr("Default output") }].concat(Audio.outputDevices.map(node => ({ value: node.name + ".monitor", label: Audio.friendlyDeviceName(node) })))
        case "microphones": return [{ value: "", label: Translation.tr("Default microphone") }].concat(Audio.inputDevices.map(node => ({ value: String(node.name), label: Audio.friendlyDeviceName(node) })))
        case "videoCodecs":
            Qt.callLater(RecorderStatus.requestRecordingCapabilities)
            return [{ value: "auto", label: Translation.tr("Auto") }].concat(RecorderStatus.recordingVideoCodecs.map(codec => ({ value: codec, label: ({ h264: "H.264", hevc: "H.265 / HEVC", av1: "AV1" })[codec] ?? codec })))
        case "dates": return root.row.options.map(option => ({ value: option.value, label: DateTime.said(option.value) }))
        case "soundPacks": return Audio.packChoices.map(pack => ({ value: pack, label: Audio.packLabel(pack) }))
        // The compositor's own, where it has one, among ANSi's.
        case "switcher": return (CompositorService.niriNative ? [{ value: "niri", label: "Niri" }] : []).concat(said(root.row.options))
        case "families": return Plugins.families.map(id => ({ value: id, label: String(Plugins.manifests[id]?.name ?? id) }))
        }
        return said(root.row.options)
    }

    readonly property var value: {
        if (root.kind === "action") return undefined
        if (root.row.get) return root.row.get()
        if (root.widgetSpec) {
            Config.revision
            const spec = root.widgetSpec
            const read = spec.widget ? DesktopWidgetOptions.read(spec, root.output) : Config.getNestedValue(spec.path ?? "", spec.fallback)
            return spec.invert ? !Boolean(read) : root.host.plain(read)
        }
        if (root.spec) { CompositorConfig.revision; return CompositorConfig.value(root.spec) }
        if (root.row.source === "switcher" && CompositorService.niriNative && NiriKeybinds.altTabSource === "niri") return "niri"
        // A figure never written is an empty field, not a nought.
        if (root.row.numeric) { const figure = Number(Config.getNestedValue(root.row.key, 0)); return figure === 0 ? "" : figure }
        return root.base ? root.host.plain(Config.getNestedValue(root.row.key, root.row.fallback)) : root.host.read(root.row.key)
    }
    readonly property var factory: root.kind === "action" ? undefined : root.row.live ? root.row.fallback
        : root.widgetSpec ? (root.widgetSpec.invert ? !Boolean(root.widgetSpec.fallback) : root.widgetSpec.fallback)
        : root.spec ? (CompositorConfig.factory(root.spec) ?? root.spec.fallback) : root.base ? root.row.fallback : root.host.factory(root.row.key)
    // A screen's own mode and the family worn have nothing to go back to.
    readonly property bool changed: !["action", "screens"].includes(root.kind) && root.row.key !== "panelFamily" && root.spec?.comp !== "display"
        && root.factory !== undefined && JSON.stringify(root.value) !== JSON.stringify(root.factory)
    readonly property int at: root.choices.findIndex(pick => String(pick.value) === String(root.value))
    // A level at the value that means automatic, off or endless.
    readonly property bool fits: root.row.fit !== undefined && root.value === root.row.fit

    function write(next: var): void {
        if (root.missing || root.kind === "action") return
        if (root.row.put) { root.row.put(next); return }
        if (root.widgetSpec) {
            const value = root.widgetSpec.invert ? !Boolean(next) : next
            if (root.widgetSpec.widget) DesktopWidgetOptions.write(root.widgetSpec, value, root.output)
            else Config.setNestedValue(root.widgetSpec.path, value)
        } else if (root.spec) {
            if (String(next) !== String(root.value)) CompositorConfig.set(root.spec, next)
        } else if (root.row.key === "panelFamily") {
            // A family switch goes through the shell's transition, never a bare config write.
            Quickshell.execDetached([Host.shellPath("scripts/inir"), "panelFamily", "set", String(next)])
        } else if (root.row.soundEvent) Audio.chooseEventPack(root.row.soundEvent, String(next))
        else if (root.row.key === "sounds.pack") Audio.choosePack(String(next))
        else if (root.row.source === "switcher") {
            // Who answers the key is the compositor's to say; a key bound by hand stays as it is.
            if (NiriKeybinds.altTabSource !== "custom") NiriKeybinds.setAltTabSource(next === "niri" ? "niri" : "inir")
            if (next !== "niri") root.host.write(root.row.key, next)
        } else if (root.row.key === "screenRecord.qualityPreset") RecorderStatus.applyQualityPreset(String(next))
        else if (root.row.key === "screenRecord.audioMode") RecorderStatus.setConfiguredAudioMode(String(next))
        else if (root.row.key === "screenRecord.systemAudioSource") RecorderStatus.setConfiguredSystemAudioSource(next)
        else if (root.row.key === "screenRecord.microphoneSource") RecorderStatus.setConfiguredMicrophoneSource(next)
        else if (root.base) Config.setNestedValue(root.row.key, root.row.numeric ? Number(next) || 0 : next)
        else root.host.write(root.row.key, next)
    }
    function restore(): void { if (root.changed) root.write(root.factory) }
    function snapped(value: real): real {
        return Number(Math.max(root.from, Math.min(root.to, Math.round(value / root.step) * root.step)).toFixed(3))
    }
    // What a colour comes out as, once it is legible where it goes.
    readonly property color tone: {
        if (root.kind !== "tone") return "transparent"
        const at = String(root.row.key).split(".")
        if (at[0] === "dress") { const wear = Tui.dress(at[1]); return at[2] === "ground" ? wear.solid : wear[at[2]] ?? Tui.fg }
        const hue = Tui.hueNames.indexOf(at[2])
        if (hue >= 0) return Tui.hues[hue]
        return ({ ground: Tui.bg, ink: Tui.fg, line: Tui.line, focus: Tui.focusLine, title: Tui.titleTone, quiet: Tui.soft, figures: Tui.figureTone, gauge: Tui.gaugeTone, graph: Tui.graphTone,
            row: Tui.role("row", Tui.accent), calm: Tui.calm, warm: Tui.warm, hot: Tui.hot })[at[2]] ?? (at[2] === undefined ? Tui.tint(root.value, root.row.key === "look.ground" ? Tui.bg : root.row.key === "look.ink" ? Tui.fg : Tui.accent) : Tui.fg)
    }
    // One step of the arrows: the next choice, a little more, on or off.
    function nudge(by: int): void {
        if (root.kind === "switch") root.write(by > 0)
        else if (root.kind === "level") {
            const wide = Math.max(root.step, Math.round((root.to - root.from) / 40 / root.step) * root.step)
            root.write(root.snapped((root.fits && Number(root.value) < root.from ? root.from : Number(root.value)) + by * wide))
        } else if (root.kind === "choice" && root.choices.length > 0) {
            const next = root.choices[Math.max(0, Math.min(root.choices.length - 1, (root.at < 0 ? 0 : root.at) + by))]
            if (next && String(next.value) !== String(root.value)) root.write(next.value)
        }
    }
    // What was written, if the setting can take it.
    function put(text: string): bool {
        const next = text.trim()
        if (root.row.numeric && !Number.isFinite(Number(next))) return false
        const fine = root.spec?.accepts ?? null
        if (fine && next.length > 0 && !(typeof fine === "function" ? fine(next) : new RegExp(fine).test(next))) return false
        if (next !== String(root.value ?? "")) root.write(next)
        return true
    }
    // Marks or unmarks one of several.
    function mark(value: var): void {
        const held = Array.from(root.value ?? [])
        root.write(held.includes(value) ? held.filter(item => item !== value) : held.concat([value]))
    }
    function act(): void {
        if (root.row.run) root.row.run()
        else if (root.widgetSpec?.label === "Edit desktop widgets") root.host.act("editWidgets")
        else if (root.widgetSpec?.picks) DesktopWidgetOptions.pick(root.widgetSpec, root.output)
        else if (root.widgetSpec) root.widgetSpec.run?.()
        else root.host.act(root.row.act)
    }

    function figure(value: real): string {
        if (root.fits) return Translation.tr(root.row.fitLabel ?? "")
        if (root.widgetSpec) {
            if (root.widgetSpec.zeroLabel && value === 0) return Translation.tr(root.widgetSpec.zeroLabel)
            if (root.widgetSpec.lowLabel && value <= root.from) return Translation.tr(root.widgetSpec.lowLabel)
            return String(Number((value * root.factor).toFixed(2))) + String(root.widgetSpec.unit ?? "")
        }
        if (root.spec) return root.factor === 100 ? Math.round(value * 100) + "%" : String(Math.round(value * root.factor * 100) / 100) + String(root.spec.unit ?? "")
        switch (root.row.unit) {
        case "percent": return Math.round(value * 100) + "%"
        case "share": return Math.round(value) + "%"
        case "s": return Math.round(value / 1000) + " s"
        case "times": return "x" + value.toFixed(2)
        case "cells": return Math.round(value) + " ch"
        case "days": return Translation.tr("%1 days").arg(Math.round(value))
        case "px": case "ms": case "min": case "K": case "fps": return Math.round(value) + " " + root.row.unit
        }
        return String(Math.round(value * 100) / 100)
    }
    readonly property string said: {
        if (root.kind === "switch") return root.value === true ? Translation.tr("On") : Translation.tr("Off")
        if (root.kind === "level") return root.figure(Number(root.value))
        // Ryoku: a recycled row holds the last row's value for a moment, so it is taken as text.
        if (root.kind === "tone") return !root.value ? Translation.tr("Default") : String(root.value).startsWith("#") ? root.value : Translation.tr(String(root.value).charAt(0).toUpperCase() + String(root.value).slice(1))
        if (root.kind === "choice") return root.choices[root.at]?.label ?? String(root.value ?? "")
        return Array.isArray(root.value) ? root.value.join(", ") : String(root.value ?? "")
    }
}
