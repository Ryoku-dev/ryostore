import QtQuick
import Quickshell.Io

// Runs programs, any number at once. done(whether it worked, what it printed)
Item {
    id: run
    function start(command, done) { process.createObject(run, { command: command, done: done || null, running: true }); }
    Component {
        id: process
        Process {
            id: p
            property var done: null
            stdout: StdioCollector { id: out }
            onExited: code => { if (p.done) p.done(code === 0, out.text); p.destroy(); }
        }
    }
}
