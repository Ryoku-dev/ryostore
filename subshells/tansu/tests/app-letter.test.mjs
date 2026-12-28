import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";

// Qt's engine never matches \p{L}; node does, so the letter is asked in Qt.
const qml = ["/usr/lib/qt6/bin/qml", "/usr/lib64/qt6/bin/qml"].find(existsSync);
const source = readFileSync(new URL("../qml/modules/tansu/launcher/AppPlaceholder.qml", import.meta.url), "utf8");
const letters = { Firefox: "F", "(Beta) Notes": "B", "émile": "É", "メモ帳": "メ", "шрифт": "Ш", "7zip": "7", "«…» 한글": "한", "!!!": "?", "🔥 Fire": "F", "": "?" };

test("an app without an icon shows its first letter or digit", { skip: !qml && "requires Qt's qml tool" }, t => {
    const temp = mkdtempSync(join(tmpdir(), "tansu-app-letter-"));
    t.after(() => rmSync(temp, { recursive: true, force: true }));
    writeFileSync(join(temp, "ask.qml"), `import QtQuick
Item { id: root
    property string name
${source.match(/^    readonly property string letter: \{[^]*?^    \}/m)[0]}
    Timer { interval: 1; running: true; onTriggered: {
        Qt.callLater(Qt.quit);
        console.log("ANSWER " + escape(${JSON.stringify(Object.keys(letters))}.map(n => { root.name = n; return root.letter; }).join(",")));
    } } }`);
    const env = { PATH: "/usr/bin", HOME: temp, XDG_RUNTIME_DIR: temp, QT_QPA_PLATFORM: "offscreen", QT_FORCE_STDERR_LOGGING: "1", LANG: "C.UTF-8" };
    const ran = spawnSync(qml, [join(temp, "ask.qml")], { env, encoding: "utf8", timeout: 20000 });
    assert.equal(unescape(ran.stderr.match(/ANSWER (\S+)/)?.[1] ?? ""), Object.values(letters).join(","), ran.stderr);
});
