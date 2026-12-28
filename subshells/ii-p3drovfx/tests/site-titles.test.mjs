import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";

// The site block runs in Qt's engine, which throws on \p{L}; node does not, so it is asked in Qt.
const qml = ["/usr/lib/qt6/bin/qml", "/usr/lib64/qt6/bin/qml"].find(existsSync);
const source = readFileSync(new URL("../qml/services/ScreenTimeLimits.qml", import.meta.url), "utf8");
const cases = [
    ["Funny cats, YouTube Kids", "youtube", true], ["(3) Instagram", "instagram", true], ["Home / X", "x", true],
    ["Weather today", "youtube", false], ["Youtuber news", "youtube", false], ["Éyoutube", "youtube", false],
    ["動画 YouTube", "youtube", true], ["YouTube🔥", "youtube", true], ["mail.example.com", "example.com", true],
    ["my notes", "/^my/", true], ["my notes", "/(/", false]
];

test("a site is found as a whole word anywhere in a title", { skip: !qml && "requires Qt's qml tool" }, t => {
    const temp = mkdtempSync(join(tmpdir(), "ii-site-titles-"));
    t.after(() => rmSync(temp, { recursive: true, force: true }));
    const letters = source.match(/^    readonly property string letters: .*$/m)?.[0] ?? "";
    const titleHas = source.match(/^    function titleHas\([^]*?^    \}/m)[0];
    writeFileSync(join(temp, "ask.qml"), `import QtQuick
Item { id: root
${letters}
${titleHas}
    Timer { interval: 1; running: true; onTriggered: {
        Qt.callLater(Qt.quit);
        console.log("ANSWER " + ${JSON.stringify(cases)}.map(c => root.titleHas(c[0], c[1])).join(","));
    } } }`);
    const env = { PATH: "/usr/bin", HOME: temp, XDG_RUNTIME_DIR: temp, QT_QPA_PLATFORM: "offscreen", QT_FORCE_STDERR_LOGGING: "1", LANG: "C.UTF-8" };
    const ran = spawnSync(qml, [join(temp, "ask.qml")], { env, encoding: "utf8", timeout: 20000 });
    assert.equal(ran.stderr.match(/ANSWER (\S+)/)?.[1], cases.map(c => c[2]).join(","), ran.stderr);
});
