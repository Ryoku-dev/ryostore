pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Upstream links libqalculate; this runs its command line tool, which prints the same
// "expression = result" line. QML cannot name a method `eval`, and upstream's files do not use it.
Singleton {
    id: root

    property string result
    property string rawResult
    readonly property bool busy: process.running

    function evalAsync(expr: string): void {
        process.running = false;
        if (!expr.trim()) {
            result = rawResult = "";
            return;
        }
        process.command = ["qalc", "-m", "100", "-s", "unicode 0", "--", expr];
        process.running = true;
    }

    function read(text: string): void {
        const lines = text.trim().split("\n").map(l => l.trim()).filter(Boolean);
        const messages = lines.filter(l => /^(error|warning): /.test(l));
        if (messages.length) {
            rawResult = messages.map(l => l.replace(/^\w+: /, "")).join("; ");
            result = `${messages.some(l => l.startsWith("error")) ? "error" : "warning"}: ${rawResult}`;
            return;
        }
        const line = lines.join(" ");
        const at = Math.max(line.lastIndexOf(" = "), line.lastIndexOf(" ~ "));
        result = line.replace("= approx. ", "= ");
        rawResult = (at < 0 ? line : line.slice(at + 3)).replace(/^approx\. /, "");
    }

    Process {
        id: process

        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim())
                    root.read(text);
            }
        }
    }
}
