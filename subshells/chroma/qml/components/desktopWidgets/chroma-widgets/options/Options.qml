pragma ComponentBehavior: Bound
import QtQuick
import Ryoku.Ui.Singletons as Ui
import "../../../../chroma/desktop/WidgetSettings.js" as WidgetSettings

// Options of every CHROMA desktop widget, in Ryoku's widget inspector: the
// "Selected widget" card of upstream's Widgets settings page
// (settings/pages/WidgetsPage.qml). Font, text scale, surface, width and
// height for every widget, Show date / Show seconds for the clock, Album
// artwork / Playback controls for music, plus the two settings upstream's
// widgets read but its page never offered (music progress bar, system
// temperatures). Upstream's position steppers and presets, lock, duplicate and
// remove are the inspector's Look tab and the widget menu (Ryoku's host owns
// placement). Values live in the widget's <prefix>Opts, under upstream's own
// key names, and are written as one whole-object replace.
Column {
    id: opts

    property string widget: ""
    property var config: null
    property string faceId: ""

    width: parent ? parent.width : 0
    spacing: 4

    readonly property string type: opts.faceId.length > 0
        ? WidgetSettings.normaliseType(opts.faceId) : WidgetSettings.typeOfPrefix(opts.widget)
    readonly property var stored: WidgetSettings.parse(
        opts.config && opts.widget.length > 0 ? opts.config.get(opts.widget + "Opts", opts.config.writeMonitor) : "")
    readonly property var record: WidgetSettings.record(opts.type, opts.stored)
    readonly property var settings: opts.record.settings

    function put(values) {
        if (!opts.config || opts.widget.length === 0)
            return;
        const next = WidgetSettings.parse(opts.config.get(opts.widget + "Opts", opts.config.writeMonitor));
        let dirty = false;
        for (const key in values) {
            if (next[key] !== values[key]) {
                next[key] = values[key];
                dirty = true;
            }
        }
        if (dirty)
            opts.config.set(opts.widget + "Opts", JSON.stringify(next));
    }
    function cycle(list, current) {
        const index = list.indexOf(current);
        return list[(index + 1) % list.length];
    }
    function onOff(value) {
        return value ? Ui.I18n.tr("On") : Ui.I18n.tr("Off");
    }

    OptSection { label: "Text"; gloss: "文字" }
    OptRow {
        label: "Font"
        value: opts.settings.fontFamily.length > 0 ? opts.settings.fontFamily : Ui.I18n.tr("Desktop font")
        onTriggered: opts.put({ fontFamily: opts.cycle(WidgetSettings.fontOptions, opts.settings.fontFamily) })
    }
    OptSlider {
        label: "Text scale"
        from: 70
        to: 180
        step: 5
        suffix: "%"
        value: Math.round(opts.settings.fontScale * 100)
        onReleased: (next) => opts.put({ fontScale: next / 100 })
    }

    OptSection { label: "Frame"; gloss: "枠" }
    OptRow {
        label: "Surface"
        value: Ui.I18n.tr(opts.settings.surface.charAt(0) + opts.settings.surface.slice(1).toLowerCase())
        onTriggered: opts.put({ surface: opts.cycle(WidgetSettings.surfaceOptions, opts.settings.surface) })
    }
    OptSlider {
        label: "Width"
        from: 220
        to: 900
        step: 16
        suffix: "px"
        value: opts.record.width
        onReleased: (next) => opts.put({ width: Math.round(next) })
    }
    OptSlider {
        label: "Height"
        from: 120
        to: 600
        step: 16
        suffix: "px"
        value: opts.record.height
        onReleased: (next) => opts.put({ height: Math.round(next) })
    }

    OptSection { visible: opts.type === "clock"; label: "Clock"; gloss: "時計" }
    OptRow {
        visible: opts.type === "clock"
        label: "Show date"
        on: opts.settings.date !== false
        value: opts.onOff(on)
        onTriggered: opts.put({ date: !on })
    }
    OptRow {
        visible: opts.type === "clock"
        label: "Show seconds"
        on: opts.settings.seconds === true
        value: opts.onOff(on)
        onTriggered: opts.put({ seconds: !on })
    }

    OptSection { visible: opts.type === "music"; label: "Music"; gloss: "音楽" }
    OptRow {
        visible: opts.type === "music"
        label: "Album artwork"
        on: opts.settings.artwork !== false
        value: opts.onOff(on)
        onTriggered: opts.put({ artwork: !on })
    }
    OptRow {
        visible: opts.type === "music"
        label: "Progress bar"
        on: opts.settings.progress !== false
        value: opts.onOff(on)
        onTriggered: opts.put({ progress: !on })
    }
    OptRow {
        visible: opts.type === "music"
        label: "Playback controls"
        on: opts.settings.controls !== false
        value: opts.onOff(on)
        onTriggered: opts.put({ controls: !on })
    }

    OptSection { visible: opts.type === "system"; label: "System"; gloss: "計器" }
    OptRow {
        visible: opts.type === "system"
        label: "Temperatures"
        on: opts.settings.temperature !== false
        value: opts.onOff(on)
        onTriggered: opts.put({ temperature: !on })
    }
}
