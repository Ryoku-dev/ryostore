import QtQuick
import QtTest
import "../qml/drawers/settings.js" as Settings

// How stored settings, unsaved edits and defaults combine, and
// what gets written back: the layout, stored whole under "layout", and each
// drawer's own settings, one object under the drawer's id.
TestCase {
    name: "Settings"

    readonly property var defaults: ({
        layout: { right: { anchor: "end", items: ["todo"], separators: [24, 24] } },
        drawers: { todo: { width: 360, strip: false, dateFormat: "relative" }, system: { width: 320 } }
    })

    function test_resolve_data() {
        return [
            { tag: "nothing stored gives defaults", stored: {}, pending: {}, part: "todo", key: "width", want: 360 },
            { tag: "a stored 0 stays 0", stored: { todo: { width: 0 } }, pending: {}, part: "todo", key: "width", want: 0 },
            { tag: "a hand-edited number string is a number", stored: { todo: { width: "400" } }, pending: {}, part: "todo", key: "width", want: 400 },
            { tag: "a broken number falls back", stored: { todo: { width: "wide" } }, pending: {}, part: "todo", key: "width", want: 360 },
            { tag: "an empty number falls back", stored: { todo: { width: "" } }, pending: {}, part: "todo", key: "width", want: 360 },
            { tag: "null falls back", stored: { todo: { strip: null } }, pending: {}, part: "todo", key: "strip", want: false },
            { tag: "a word is not a switch", stored: { todo: { strip: "no" } }, pending: {}, part: "todo", key: "strip", want: false },
            { tag: "a number is not a text", stored: { todo: { dateFormat: 5 } }, pending: {}, part: "todo", key: "dateFormat", want: "relative" },
            { tag: "a list is not a number", stored: { todo: { width: [400] } }, pending: {}, part: "todo", key: "width", want: 360 },
            { tag: "a partial drawer object keeps its other defaults", stored: { todo: { strip: true } }, pending: {}, part: "todo", key: "width", want: 360 },
            { tag: "one drawer's setting stays out of another", stored: { todo: { width: 500 } }, pending: {}, part: "system", key: "width", want: 320 },
            { tag: "a flat key never reaches a drawer", stored: { width: 999 }, pending: {}, part: "todo", key: "width", want: 360 },
            { tag: "an unsaved edit wins over stored", stored: { todo: { width: 400 } }, pending: { "todo/width": 440 }, part: "todo", key: "width", want: 440 },
        ];
    }
    function test_resolve(data) {
        const cfg = Settings.resolve(defaults, data.stored, data.pending);
        compare(cfg[data.part][data.key], data.want);
    }

    readonly property var leftLayout: ({ left: { anchor: "start", items: ["todo"], separators: [8, 8] } })
    function test_resolve_layout_data() {
        return [
            { tag: "nothing stored gives the default", stored: {}, pending: {}, want: "right" },
            { tag: "stored wins over the default", stored: { layout: leftLayout }, pending: {}, want: "left" },
            { tag: "an unsaved edit wins over stored", stored: { layout: defaults.layout }, pending: { layout: leftLayout }, want: "left" },
            { tag: "a hand-broken layout falls back", stored: { layout: "left" }, pending: {}, want: "right" },
        ];
    }
    function test_resolve_layout(data) {
        compare(Object.keys(Settings.resolve(defaults, data.stored, data.pending).layout), [data.want]);
    }

    function test_resolve_drops_keys_no_version_knows() {
        const cfg = Settings.resolve(defaults, { oldKey: 1, todo: { oldKey: 2 } }, { "todo/gone": 3 });
        verify(!("oldKey" in cfg));
        verify(!("oldKey" in cfg.todo) && !("gone" in cfg.todo));
    }

    // the writer replaces a drawer's whole object, so one edit must carry the
    // drawer's other stored settings with it
    function test_one_edit_keeps_the_drawers_other_settings() {
        const out = Settings.changes({ todo: { width: 400, strip: true } }, { "todo/width": 440 });
        compare(JSON.stringify(out), JSON.stringify({ todo: { width: 440, strip: true } }));
    }

    function test_edits_of_both_kinds_go_to_their_own_places() {
        const out = Settings.changes({ layout: defaults.layout, system: { width: 320 } },
                                     { layout: leftLayout, "todo/strip": true });
        compare(JSON.stringify(out), JSON.stringify({ layout: leftLayout, todo: { strip: true } }));
    }

    // other programs watch the file, so nothing is written when
    // the edits say what is already stored
    function test_nothing_to_write_data() {
        return [
            { tag: "no edits", stored: { todo: { width: 400 } }, pending: {} },
            { tag: "edit equal to stored", stored: { todo: { width: 400 } }, pending: { "todo/width": 400 } },
            { tag: "number and its string", stored: { todo: { width: "24" } }, pending: { "todo/width": 24 } },
            { tag: "a layout equal to stored", stored: { layout: { right: { anchor: "end", items: [], separators: [24] } } },
              pending: { layout: { right: { anchor: "end", items: [], separators: [24] } } } },
        ];
    }
    function test_nothing_to_write(data) {
        compare(JSON.stringify(Settings.changes(data.stored, data.pending)), "{}");
    }

    // after a save the file is read again; edits it now carries are dropped,
    // edits made since are kept
    function test_settle_keeps_only_edits_not_yet_stored() {
        const left = Settings.settle({ layout: defaults.layout, todo: { width: 440 } },
                                     { layout: leftLayout, "todo/width": 440, "todo/strip": true });
        compare(JSON.stringify(left), JSON.stringify({ layout: leftLayout, "todo/strip": true }));
        compare(JSON.stringify(Settings.settle({ layout: leftLayout }, { layout: leftLayout })), "{}");
    }

    // ── shared settings: flat keys, in force for every drawer ──
    readonly property var withShared: Object.assign({}, defaults, { shared: { stripThickness: 6, stripText: "a", stripLabel: true } })
    function test_shared_data() {
        return [
            { tag: "nothing stored gives the default", stored: {}, key: "stripText", want: "a" },
            { tag: "an edit reaches the drawer", stored: { stripText: "b" }, key: "stripText", want: "b" },
            { tag: "a stored 0 stays 0", stored: { stripThickness: 0 }, key: "stripThickness", want: 0 },
            { tag: "a drawer's old copy of it plays no part", stored: { todo: { stripText: "c" }, stripText: "b" }, key: "stripText", want: "b" },
        ];
    }
    function test_shared(data) {
        const cfg = Settings.resolve(withShared, data.stored, {});
        for (const id of ["todo", "system"]) compare(cfg[id][data.key], data.want, id);
        compare(cfg.todo.width, 360);
    }
    function test_unsaved_shared_edit_wins_and_is_written_flat() {
        const stored = { stripLabel: true }, pending = { stripLabel: false };
        compare(Settings.resolve(withShared, stored, pending).shared.stripLabel, false);
        compare(JSON.stringify(Settings.changes(stored, pending)), JSON.stringify({ stripLabel: false }));
    }
}
