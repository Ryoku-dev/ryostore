import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { runInNewContext } from "node:vm";

const file = new URL("../qml/quickactions/actions/CalculatorEngine.js", import.meta.url);
const engine = {};
runInNewContext(readFileSync(file, "utf8").replace(/^\.pragma library/, ""), engine);

test("launcher math uses radians, remainder and natural logarithms", () => {
    for (const [input, expected] of [["sin(pi/2)", "1"], ["log(e)", "1"], ["pow(2,3)", "8"],
        ["pow(2,pow(2,2))", "16"], ["7%4", "3"], ["2^3^2", "512"], ["2+3×4", "14"]])
        assert.equal(engine.launcherResult(input), expected, input);
    assert.equal(engine.evaluate("200+10%", "deg"), 220);
    assert.equal(engine.evaluate("log(100)", "deg"), 2);
});

test("search terms and unsupported expressions give no calculator result", () => {
    for (const input of ["1", "foo", "2 + unknown()", "pow(1,2,3)", "1/0", "1%0", "2 + [4]", "2+3;5"])
        assert.equal(engine.launcherResult(input), null, input);
});
