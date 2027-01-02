import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import "../qml/drawers"
import "../qml/drawers/tray.js" as Tray

// The tray as it is used: apps come and go, keys and clicks go in, and what was
// asked of the apps comes out.
Item {
    id: stage
    width: 360; height: 600
    FakeCtl { id: ctl; own: ({ stripShows: "icons", maxRows: 8 }) }
    Component { id: anItem; FakeTrayItem {} }
    Component { id: anEntry; FakeMenuEntry {} }
    Component { id: stores; TrayItems { dir: "/s" } }
    TrayBody {
        id: body
        anchors.fill: parent
        ctl: ctl
        tray: null
        Keys.onEscapePressed: ctl.close()   // as Drawer.qml does
    }

    TestCase {
        name: "Tray"
        when: windowShown
        property var tray
        property var chat
        property var music
        property var sync
        property var pressed: []

        function item(props) { return createTemporaryObject(anItem, stage, props); }
        function entry(props) {
            const e = createTemporaryObject(anEntry, stage, props);
            e.triggered.connect(() => pressed.push(e.text));
            return e;
        }
        function put(items) { SystemTray.items = { values: items }; wait(0); }
        function start(file) {
            Fake.reset();
            if (file !== undefined) Fake.files["/s/tray.json"] = file;
            tray = createTemporaryObject(stores, stage);
            Fake.finishAll(); body.tray = tray;
        }
        function init() {
            pressed = [];
            const more = entry({ text: "More", entries: [entry({ text: "About" }), entry({ text: "Help" })] });
            const menu = entry({ entries: [entry({ text: "Paused", enabled: false }), entry({ isSeparator: true }),
                entry({ text: "Mute", buttonType: QsMenuButtonType.CheckBox, checkState: Qt.Checked }), more, entry({ text: "Quit" })] });
            chat = item({ id: "chat", title: "Chat", tooltipDescription: "<b>2</b> new &amp; unread", menu: menu });
            music = item({ id: "music", title: "Music player" });
            sync = item({ id: "sync", title: "Sync", onlyMenu: true, menu: entry({ entries: [entry({ text: "Resume" })] }) });
            put([sync, music, chat]);
            start(); ctl.reset(); body.live = false; body.live = true; body.focusInput(); wait(20);
        }
        function cleanup() { body.tray = null; put([]); }
        function names() { return body.view.rows.map(r => r.separator ? "-" : r.name); }
        function at() { return body.view.current ? body.view.current.name : ""; }
        function part(name) { const p = findChild(body, name); verify(p, name); return p; }

        // ── the apps ──
        function test_apps_are_sorted_by_name() { compare(names(), ["Chat", "Music player", "Sync"]); }
        function test_one_that_quits_goes_and_the_selection_stays() {
            keyClick("s"); compare(at(), "Sync");
            put([sync, chat]); compare(names(), ["Chat", "Sync"]); compare(at(), "Sync");
        }
        function test_a_name_is_found_for_every_app_data() {
            return [
                { tag: "title", item: { id: "x", title: "T", tooltipTitle: "U" }, name: "T", note: "U" },
                { tag: "tooltip", item: { id: "x", tooltipTitle: "<i>U</i>" }, name: "U", note: "" },
                { tag: "id", item: { id: "x" }, name: "x", note: "" },
            ];
        }
        function test_a_name_is_found_for_every_app(row) {
            put([item(row.item)]);
            compare(body.view.rows[0].name, row.name); compare(body.view.rows[0].note, row.note);
        }
        function test_notes_are_plain_text() { compare(body.view.rows[0].note, "2 new & unread"); }
        function test_one_that_needs_attention_says_so() {
            music.status = Status.NeedsAttention; wait(0);
            compare(body.view.rows[1].attention, true); compare(body.view.rows[1].note, "Needs attention");
            compare(names(), ["Chat", "Music player", "Sync"]);
        }

        // ── using them ──
        function test_enter_opens_the_app_and_closes_the_drawer() {
            keyClick(Qt.Key_Down); keyClick(Qt.Key_Return);
            compare(chat.calls, ["activate"]); compare(ctl.calls, ["close"]);
        }
        function test_a_pinned_drawer_stays() {
            ctl.mode = "pinned"; keyClick(Qt.Key_Down); keyClick(Qt.Key_Return);
            compare(chat.calls, ["activate"]); compare(ctl.calls, []);
        }
        function test_the_mouse_does_the_same() {
            mouseClick(part("row-1")); compare(music.calls, ["activate"]);
            mouseClick(part("row-1"), undefined, undefined, Qt.MiddleButton); compare(music.calls, ["activate", "second"]);
            mouseClick(part("row-0"), undefined, undefined, Qt.RightButton); compare(names()[0], "Chat"); verify(body.view.inMenu);
        }
        function test_other_keys() {
            keyClick("m"); keyClick(Qt.Key_PageUp); keyClick(Qt.Key_PageDown); keyClick(Qt.Key_Return, Qt.ShiftModifier);
            compare(music.calls, ["scroll 120", "scroll -120", "second"]);
        }
        function test_letters_find_an_app() {
            put([chat, music, sync, item({ id: "m2", title: "Mail" }), item({ id: "m3", title: "Messages" })]);
            keyClick("m"); compare(at(), "Mail"); keyClick("m"); compare(at(), "Messages"); keyClick("m"); compare(at(), "Music player");
            wait(1100); keyClick("m"); keyClick("e"); compare(at(), "Messages");
            wait(1100); keyClick("z"); compare(at(), "Messages");
        }
        function test_nothing_selected_does_nothing() {
            keyClick(Qt.Key_Return); keyClick(Qt.Key_Right); for (const k of [Qt.Key_D, Qt.Key_D, Qt.Key_H, Qt.Key_L]) keyClick(k, Qt.ControlModifier); keyClick(Qt.Key_PageUp);
            compare([].concat(chat.calls, music.calls, sync.calls), []); compare(ctl.calls, []);
        }

        // ── menus ──
        function test_the_other_keys_of_the_list_and_the_menu() {
            const ctrl = k => { keyClick(k, Qt.ControlModifier); wait(20); };
            ctrl(Qt.Key_J); compare(at(), "Chat"); ctrl(Qt.Key_J); compare(at(), "Music player"); ctrl(Qt.Key_K); compare(at(), "Chat");
            ctrl(Qt.Key_M); compare(names()[0], "Chat"); ctrl(Qt.Key_M); compare(names(), ["Chat", "Music player", "Sync"]);
            for (const leave of [Qt.Key_Backspace, Qt.Key_Escape]) { ctrl(Qt.Key_L); compare(names()[0], "Chat"); keyClick(leave); wait(20); compare(names().length, 3); }
        }
        function menu() { keyClick("c"); keyClick(Qt.Key_Right); wait(20); }
        function test_a_menu_takes_the_lists_place() {
            menu(); compare(names(), ["Chat", "Paused", "-", "Mute", "More", "Quit"]);
            compare(at(), "Mute");                      // past the disabled one and the line
            compare(body.view.current.mark, "check_box");
            keyClick(Qt.Key_Up); compare(at(), "Chat"); keyClick(Qt.Key_Up); compare(at(), "Chat");
            keyClick("q"); compare(at(), "Quit"); keyClick(Qt.Key_Return);
            compare(pressed, ["Quit"]); compare(ctl.calls, ["close"]); compare(chat.calls, []);
        }
        function test_ctrl_m_is_the_menu() {
            const m = () => { keyClick(Qt.Key_M, Qt.ControlModifier); wait(20); };
            m(); verify(!body.view.inMenu);                       // nothing is selected
            keyClick("c"); m(); verify(body.view.inMenu); m(); verify(!body.view.inMenu); compare(at(), "Chat");
        }
        function test_ctrl_l_and_h_are_right_and_left() {
            keyClick("c"); keyClick(Qt.Key_L, Qt.ControlModifier); wait(20); verify(body.view.inMenu);
            keyClick(Qt.Key_H, Qt.ControlModifier); wait(20); verify(!body.view.inMenu); compare(tray.shown.length, 3);
        }
        function test_into_a_submenu_and_back() {
            menu(); keyClick(Qt.Key_Down); keyClick(Qt.Key_Right);
            compare(names(), ["More", "About", "Help"]); compare(at(), "About");
            keyClick(Qt.Key_Left); compare(names()[0], "Chat");
            keyClick(Qt.Key_Escape); compare(names(), ["Chat", "Music player", "Sync"]); compare(at(), "Chat"); compare(ctl.calls, []);
            keyClick(Qt.Key_Escape); compare(ctl.calls, ["close"]);
        }
        function test_the_back_row_goes_back() { menu(); mouseClick(part("row-0")); verify(!body.view.inMenu); }
        function test_a_disabled_entry_can_not_be_clicked() { menu(); mouseClick(part("row-1")); compare(pressed, []); verify(body.view.inMenu); }
        function test_a_menu_only_app_opens_its_menu() {
            keyClick("s"); keyClick(Qt.Key_Return); wait(20);
            compare(names(), ["Sync", "Resume"]); compare(sync.calls, []); compare(ctl.calls, []);
        }
        function test_the_app_quits_with_its_menu_open() {
            menu(); put([music, sync]); compare(names(), ["Music player", "Sync"]);
        }
        function test_a_submenu_is_taken_away() {
            menu(); keyClick(Qt.Key_Down); keyClick(Qt.Key_Right); compare(names()[0], "More");
            const more = chat.menu.entries[3]; chat.menu.entries = chat.menu.entries.filter(e => e !== more); more.destroy(); wait(50);
            compare(names(), ["Chat", "Paused", "-", "Mute", "Quit"]);
        }
        function test_closing_the_drawer_closes_the_menu() { menu(); body.live = false; body.live = true; compare(names()[0], "Chat"); verify(!body.view.inMenu); compare(at(), ""); }
        function test_a_long_menu_moves_no_other_drawer() {
            const rest = body.restHeight, tall = body.implicitHeight; menu();
            compare(body.restHeight, rest); verify(body.implicitHeight > tall); verify(body.implicitHeight <= body.maxHeight);
        }

        // ── hiding ──
        function test_hidden_apps_can_come_back() {
            keyClick("m"); keyClick(Qt.Key_D, Qt.ControlModifier); compare(tray.shown.length, 3); keyClick(Qt.Key_D, Qt.ControlModifier);
            compare(names(), ["Chat", "Sync"]); compare(at(), "Sync"); compare(part("hidden").text, "Hidden (1)");
            compare(JSON.parse(Fake.files["/s/tray.json"]), ["music"]);
            keyClick(Qt.Key_I, Qt.ControlModifier); compare(names(), ["Chat", "Music player", "Sync"]);
            keyClick("m"); keyClick(Qt.Key_D, Qt.ControlModifier); compare(tray.shown.length, 3); compare(part("hidden").visible, false);
        }
        function test_hidden_survives_a_restart() { start('["chat"]'); compare(names(), ["Music player", "Sync"]); }
        function test_all_hidden() { start('["chat","music","sync"]'); compare(names(), []); compare(part("empty").text, "All hidden"); }
        function test_no_apps() { put([]); compare(part("empty").text, "No apps in the tray"); }
        function test_a_damaged_list_is_backed_up_first() {
            start("{oops"); compare(tray.setHidden("chat", true), false);
            tryVerify(() => Fake.ran("cp").length === 1, 2000);
        }
        // their ids are numbered as they start
        function test_an_electron_app_stays_hidden_under_another_number() {
            put([item({ id: "chrome_status_icon_1", tooltipTitle: "Notes app" }), item({ id: "chrome_status_icon_2", tooltipTitle: "Other" })]);
            tray.setHidden(tray.entries[0].key, true);
            put([item({ id: "chrome_status_icon_1", tooltipTitle: "Other" }), item({ id: "chrome_status_icon_2", tooltipTitle: "Notes app" })]);
            compare(names(), ["Other"]);
        }
        function test_two_of_one_app_are_two_rows() {
            put([item({ id: "a", title: "A" }), item({ id: "a", title: "A" })]);
            keyClick(Qt.Key_Down); keyClick(Qt.Key_Down); compare(body.view.index, 1);
        }

        // ── icons ──
        function test_icons_data() {
            return [
                { tag: "none", url: "", want: [] },
                { tag: "pixels", url: "image://service.x/1", want: ["image://service.x/1"] },
                { tag: "from the theme", url: "image://icon/mail", want: ["file:///t/mail.svg"] },
                { tag: "not in the theme", url: "image://icon/what", want: [] },
                { tag: "its own folder first", url: "image://icon/mail?path=/opt/a b", want: ["file:///opt/a b/mail.svg", "file:///opt/a b/mail.png", "file:///t/mail.svg"] },
                { tag: "a file", url: "image://icon//opt/x.png", want: ["file:///opt/x.png"] },
                // nothing in a name or a folder is escaped, so all of it is meant as it stands
                { tag: "a percent code in a name", url: "image://icon/a%20b?path=/opt", want: ["file:///opt/a%2520b.svg", "file:///opt/a%2520b.png"] },
                { tag: "a percent code in a folder", url: "image://icon/x?path=/opt/a%20b", want: ["file:///opt/a%2520b/x.svg", "file:///opt/a%2520b/x.png"] },
                { tag: "a bare percent sign", url: "image://icon//opt/100%.png", want: ["file:///opt/100%25.png"] },
                { tag: "a question mark in a file", url: "image://icon//opt/a?b#c&d.png", want: ["file:///opt/a%3Fb%23c&d.png"] },
                { tag: "marks in a name", url: "image://icon/a?b&path=c?path=/opt", want: ["file:///opt/a%3Fb&path=c.svg", "file:///opt/a%3Fb&path=c.png"] },
                { tag: "marks in a folder", url: "image://icon/x?path=/opt/a?b&c", want: ["file:///opt/a%3Fb&c/x.svg", "file:///opt/a%3Fb&c/x.png"] },
                // Image shows nothing at all for an address like "file://my icons/x.svg", not even an error
                { tag: "a folder that is not a full path", url: "image://icon/mail?path=my icons", want: ["file:///t/mail.svg"] },
                { tag: "a name every object has", url: "image://icon/toString", want: [] },
                { tag: "the name of what every object comes from", url: "image://icon/__proto__", want: [] },
            ];
        }
        function test_icons(row) { compare(Tray.sources(row.url, { mail: "/t/mail.svg" }), row.want); }
        // Quickshell then gives an address whose image is a square
        function test_an_app_with_no_icon_for_attention_keeps_its_own() {
            tray.found = { mail: "/t/mail.svg", alert: "/t/alert.svg" };
            const m = item({ id: "m", icon: "image://icon/mail" }); put([m]); compare(tray.entries[0].icon, ["file:///t/mail.svg"]);
            m.status = Status.NeedsAttention; m.icon = "image://service.x/0"; wait(0); compare(tray.entries[0].icon, ["file:///t/mail.svg"]);
            m.icon = "image://icon/alert"; wait(0); compare(tray.entries[0].icon, ["file:///t/alert.svg"]);
        }
        function test_names_are_looked_up_once() {
            Fake.output["ryoku-shell"] = "/t/mail.svg\n\n";
            put([item({ id: "a", icon: "image://icon/mail" }), item({ id: "b", icon: "image://icon/what" })]);
            for (let i = 0; i < 3; i++) { Fake.finishAll(); wait(5); }
            compare(Fake.ran("ryoku-shell"), [["ryoku-shell", "icons", "mail", "what"]]);
            compare(body.view.rows.map(r => r.icon), [["file:///t/mail.svg"], []]);
        }
        // any program chooses its own icon name, and Quickshell passes it on as it is
        function test_a_percent_sign_in_a_name_costs_no_app_its_place() {
            Fake.output["ryoku-shell"] = "\n/t/mail.svg\n";
            put([item({ id: "a", title: "Bad", icon: "image://icon/100%" }), item({ id: "b", title: "Good", icon: "image://icon/mail" })]);
            Fake.finishAll(); wait(5);
            compare(names(), ["Bad", "Good"]); compare(tray.entries.map(e => e.icon), [[], ["file:///t/mail.svg"]]);
        }
        // nor does what an app calls itself, which is its own choice too
        function test_an_odd_id_costs_no_app_its_place() {
            const ids = ["__proto__", "constructor", "good", "toString"];
            put(ids.map(id => item({ id: id, title: id })));
            compare(tray.entries.map(e => e.key).sort(), ids.slice().sort());
            verify(tray.setHidden("__proto__", true)); compare(tray.shown.length, 3);
        }
        // `ryoku-shell icons` as it answers: a line for each name, blank for one it does not know
        function answer(theme) {
            Object.defineProperty(Fake.output, "ryoku-shell", { configurable: true, get: () =>
                Fake.ran("ryoku-shell").pop().slice(2).map(n => (Object.keys(theme).indexOf(n) < 0 ? "" : theme[n]) + "\n").join("") });
        }
        // lets every lookup end, and what it leads to; gives up on one that never stops
        function settle() {
            for (let i = 0; i < 20; i++) { Fake.finishAll(); wait(1); if (Fake.running.length === 0) return true; }
            return false;
        }
        function asked() { return [].concat(...Fake.ran("ryoku-shell").map(c => c.slice(2))); }

        function test_a_line_break_in_a_name_ends_the_lookups() {
            answer({ mail: "/t/mail.svg" });
            put([item({ id: "a", title: "Bad", icon: "image://icon/two\nlines" }), item({ id: "b", title: "Good", icon: "image://icon/mail" })]);
            verify(settle(), "still looking after " + Fake.ran("ryoku-shell").length + " lookups");
            compare(asked(), ["mail"]);
            compare(tray.entries.map(e => e.icon), [[], ["file:///t/mail.svg"]]);
        }
        // each could be taken for an option, or for more than one name, or is longer than a file's name can be
        function test_a_name_no_file_can_have_is_not_asked_about() {
            answer({ mail: "/t/mail.svg" });
            put(["-h", "--help", "", "a\nb", "x".repeat(300000), "mail"].map((n, i) => item({ id: "a" + i, icon: "image://icon/" + n })));
            verify(settle()); compare(asked(), ["mail"]); compare(tray.entries.length, 6);
        }
        function test_very_many_names_are_asked_about_a_part_at_a_time() {
            const theme = {}, items = [];
            for (let i = 0; i < 1000; i++) { theme["n" + i] = "/t/" + i + ".svg"; items.push(item({ id: "a" + i, icon: "image://icon/n" + i })); }
            answer(theme); put(items); verify(settle());
            verify(Fake.ran("ryoku-shell").every(c => c.join(" ").length < 100000 && c.length <= 102));
            compare(asked().sort(), Object.keys(theme).sort());
            verify(tray.entries.every(e => e.icon[0] === "file:///t/" + e.identity.slice(1) + ".svg"));
            tray.refresh(); verify(settle()); compare(asked().length, 2000);
        }
        function test_a_refresh_asks_once_more() {
            answer({ mail: "/t/mail.svg" }); put([item({ id: "a", icon: "image://icon/mail" }), item({ id: "b", icon: "image://icon/what" })]); verify(settle());
            answer({ mail: "/u/mail.svg", what: "/u/what.svg" }); tray.refresh(); verify(settle());
            compare(asked(), ["mail", "what", "mail", "what"]);
            compare(tray.entries.map(e => e.icon), [["file:///u/mail.svg"], ["file:///u/what.svg"]]);
        }
        function test_a_menu_with_a_bad_icon_name_still_opens() {
            put([item({ id: "c", title: "Chat", menu: entry({ entries: [entry({ text: "Bad", icon: "image://icon/100%" }), entry({ text: "Quit" })] }) })]);
            menu(); compare(names(), ["Chat", "Bad", "Quit"]);
        }

        // whatever the other apps call their icons
        function test_bad_names_cost_no_other_app_anything() {
            failOnWarning(/Error: /);
            const seed = 20261, theme = { mail: "/t/mail.svg", "chat-new": "/t/chat.png", "org.x.Music": "/t/50% off.svg" };
            const good = [
                { icon: "mail", want: ["file:///t/mail.svg"] },
                { icon: "chat-new", want: ["file:///t/chat.png"] },
                { icon: "org.x.Music", want: ["file:///t/50%25 off.svg"] },
                { icon: "mail?path=/opt/a", want: ["file:///opt/a/mail.svg", "file:///opt/a/mail.png", "file:///t/mail.svg"] },
                { icon: "/opt/x.png", want: ["file:///opt/x.png"] },
            ];
            const bits = ["%", "%20", "%zz", "%E0", "100%", "\n", "\r\n", "-", "--", "?", "&", "=", "#", "/", "..", " ", "?path=", "?fallback=", "&path=/x", "__proto__",
                "toString", "constructor", "hasOwnProperty", "length", "mail", "😀", "\ud83d", "\ude00", "\u0001", "\\", "\"", "é", "x".repeat(5000), "%".repeat(300)];
            let state = seed;
            const below = n => { state = (state * 1103515245 + 12345) % 2147483648; return Math.floor(state / 65536) % n; };
            const awful = () => { let t = ""; for (let i = below(5); i > 0; i--) t += bits[below(bits.length)]; return t; };
            answer(theme);
            for (let round = 0; round < 60; round++) {
                const items = good.map((g, i) => item({ id: "good" + i, title: "Good " + i, icon: "image://icon/" + g.icon })), used = [];
                for (let i = 0; i < 6; i++) {
                    const name = awful(), folder = below(2) ? (below(2) ? "/" : "") + awful() : "";
                    used.push([name, folder].map(t => t.length > 60 ? t.slice(0, 60) + "..." : t));
                    items.splice(below(items.length + 1), 0, item({ id: "bad" + i, title: "Bad " + i, icon: "image://icon/" + name + (folder ? "?path=" + folder : ""),
                        status: below(4) ? Status.Active : Status.NeedsAttention }));
                }
                const about = "seed " + seed + ", round " + round + ", names and folders " + JSON.stringify(used) + ": ";
                put(items);
                verify(settle(), about + "the lookups never stop");
                compare((tray.entries || []).map(e => e.name), ["Bad 0", "Bad 1", "Bad 2", "Bad 3", "Bad 4", "Bad 5", "Good 0", "Good 1", "Good 2", "Good 3", "Good 4"], about + "apps listed");
                compare(tray.entries.slice(6).map(e => e.icon), good.map(g => g.want), about + "icons of the good ones");
                verify(tray.entries.slice(0, 6).every(e => e.icon.every(f => f.indexOf("file:///") === 0)), about + "an address Image can not try");
                compare(asked().length, new Set(asked()).size, about + "a name was asked about twice");
            }
        }
    }
}
