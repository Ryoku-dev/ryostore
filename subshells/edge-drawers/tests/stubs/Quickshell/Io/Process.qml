import QtQuick
QtObject {
    id: proc
    property var command: []
    property bool running: false
    property var stdout
    property var stderr
    signal exited(int code, int status)
    function startDetached() { Fake.commands.push(proc.command); }
    function _changed() {
        if (proc.running) { Fake.commands.push(proc.command); Fake.running.push(proc); }
        else {
            if (proc.stdout) { proc.stdout.text = Fake.output[proc.command[0]] || ""; proc.stdout.streamFinished(); }
            proc.exited(Fake.codes[proc.command[0]] || 0, 0);
        }
    }
    onRunningChanged: proc._changed()
}
