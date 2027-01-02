pragma Singleton
import QtQuick
// The outside world, for tests: commands that were run, and what files hold.
QtObject {
    id: fake
    property var running: []
    property var files: ({})
    // what each program prints, by name
    property var output: ({})
    // what each program exits with, by name; 0 unless told
    property var codes: ({})
    property var views: []
    // the commands started so far whose program is `name`
    property var commands: []
    function ran(name) { return fake.commands.filter(c => c[0] === name); }
    function finishAll() { const r = fake.running; fake.running = []; for (const p of r) p.running = false; }
    function write(path, text) {
        fake.files[path] = text;
        for (const v of fake.views) if (v.path === path) v.fileChanged();
    }
    function reset() { fake.commands = []; fake.running = []; fake.files = {}; fake.output = {}; fake.codes = {}; fake.views = []; }
}
