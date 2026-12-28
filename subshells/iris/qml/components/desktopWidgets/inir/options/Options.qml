pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../components"
import Ryoku.Ui.Singletons
import inir.services
import inir.modules.common
import inir.modules.shared.background.widgets

// Every widget's options page, made from upstream's own rows (its widget.json and the family's), so a new option
// shows here without a change. Size, backing, scale, place and lock are Ryoku's generic rows.
Column {
    id: opts

    property string widget: ""
    property string faceId: ""
    property var config: null

    width: parent ? parent.width : 0
    spacing: Theme.s1

    readonly property var entry: DesktopWidgetRegistry.byKey[opts.faceId] ?? null
    readonly property var rows: opts.entry
        ? DesktopWidgetOptions._familyOptionsFor(opts.faceId, opts.faceId).concat(opts.entry.options ?? []) : []

    // Through a screen: a key the schema does not declare (a face's own) is stored per screen, the same on each.
    function stored(key: string, fallback): var {
        Config.revision
        return DesktopWidgetLayout.value(Quickshell.screens[0]?.name ?? "", opts.faceId, key, fallback)
    }
    function value(option): var {
        return opts.stored(option.key, option.default)
    }
    function put(option, next): void {
        DesktopWidgetOptions.write(DesktopWidgetOptions._row(opts.faceId, option), next, "")
    }
    // Upstream's `when`, read without its "is it on the family's desktop" test.
    function holds(when): bool {
        if (when === undefined) return true
        if (Array.isArray(when)) return when.every(part => opts.holds(part))
        const worn = DesktopWidgetOptions.resolved(opts.faceId, "")
        if (when === "face") return worn.face
        if (when === "material" || when === "plain") return !worn.face
        if (typeof when === "string") return opts.holds(opts.entry.conditions?.[when])
        if (when.any) return when.any.some(part => opts.holds(part))
        if (when.not !== undefined) return !opts.holds(when.not)
        if (when.wears !== undefined) return worn.face && [].concat(when.wears).includes(worn.wear)
        if (when.widget !== undefined) return [].concat(when.widget).includes(opts.faceId)
        return Object.keys(when).every(key => {
            const wanted = when[key]
            const seen = opts.stored(key, wanted?.otherwise !== undefined ? wanted.otherwise : DesktopWidgetOptions._default(opts.faceId, key, ""))
            return DesktopWidgetOptions._matches(seen, wanted?.is !== undefined ? wanted.is : wanted)
        })
    }
    function choices(option): var {
        return option.choices ?? (option.type === "colour" ? DesktopWidgetOptions.inks
            : DesktopWidgetOptions.choicesFor(option.choicesFrom ?? "").map(one => [one.value, one.label]))
    }
    function label(option, value): string {
        const found = opts.choices(option).find(one => String(one[0]) === String(value))
        return found ? Translation.tr(found[1]) : String(value ?? "")
    }

    MenuSection { label: Translation.tr(opts.entry?.name ?? "") }

    Repeater {
        // By index: a row handed over as modelData loses its arrays, and every `when` with a list then fails.
        model: opts.rows.length
        delegate: Loader {
            id: line
            required property int index
            readonly property var modelData: opts.rows[line.index]
            width: opts.width
            active: opts.holds(modelData.when)
            visible: active
            sourceComponent: modelData.type === "range" ? range : modelData.type === "text" ? text
                : modelData.type === "pieces" ? pieces : press

            Component {
                id: press
                MenuRow {
                    readonly property var option: line.modelData
                    readonly property var now: opts.value(option)
                    label: Translation.tr(option.label)
                    on: option.type === "switch" && Boolean(now)
                    value: option.type === "switch" ? (now ? Translation.tr("On") : Translation.tr("Off"))
                        : option.type === "file" || option.type === "folder" ? String(now ?? "").split("/").pop()
                        : opts.label(option, now)
                    closeOnTrigger: false
                    onTriggered: {
                        if (option.type === "switch") opts.put(option, !now)
                        else if (option.type === "file" || option.type === "folder")
                            DesktopWidgetOptions.pick(DesktopWidgetOptions._row(opts.faceId, option), "")
                        else {
                            const all = opts.choices(option)
                            const at = all.findIndex(one => String(one[0]) === String(now))
                            if (all.length > 0) opts.put(option, all[(at + 1) % all.length][0])
                        }
                    }
                }
            }
            Component {
                id: range
                MenuSlider {
                    id: slider
                    readonly property var option: line.modelData
                    label: Translation.tr(option.label)
                    from: option.min
                    to: option.max
                    step: option.step ?? 1
                    value: Number(opts.value(option))
                    valueText: Math.round(slider.value * (option.scale ?? 1)) + (option.unit ?? "")
                    onReleased: next => opts.put(option, next)
                }
            }
            Component {
                id: text
                MenuTextField {
                    label: Translation.tr(line.modelData.label)
                    text: String(opts.value(line.modelData) ?? "")
                    onCommitted: next => opts.put(line.modelData, next)
                }
            }
            // A list picked one by one, in the order switched on (the world clock's cities).
            Component {
                id: pieces
                Column {
                    id: list
                    readonly property var chosen: Array.from(opts.value(line.modelData) ?? [])
                    MenuSection { label: Translation.tr(line.modelData.label) }
                    Repeater {
                        model: opts.choices(line.modelData)
                        delegate: MenuRow {
                            required property var modelData
                            width: opts.width
                            label: Translation.tr(modelData[1])
                            on: list.chosen.includes(modelData[0])
                            closeOnTrigger: false
                            onTriggered: opts.put(line.modelData, on ? list.chosen.filter(one => one !== modelData[0])
                                : list.chosen.concat(modelData[0]))
                        }
                    }
                }
            }
        }
    }
}
