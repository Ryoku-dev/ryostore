import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { test } from "node:test";

const { calculate } = createRequire(import.meta.url)("../qml/services/Arithmetic.js");

test("launcher arithmetic handles precedence, signs and decimals", () => {
    for (const [input, answer] of [["1 + 2 * 3", "7"], ["(-2 + 5) * 3", "9"],
             [".5 / .25", "2"], ["3 - 4 - 5", "-6"], ["5 % 3", "2"],
             ["-8 / -2", "4"], ["2 ** 3 ** 2", "512"], ["2 ** -3", "0.125"]])
        assert.equal(calculate(input), answer, input);
});

test("other input and nonfinite results fall through to the calculator", () => {
    for (const input of ["", "2", "1+", "2+()", "1 + 2)", "(1 + 1", "1.1.1+2", "2 3+1",
             "2/0", "0/0", "1%0", "2**1024", "5 km to mi", "foo()+1", "1/*2*/+1",
             "1; +2", "(".repeat(40) + "2+2" + ")".repeat(40), "2+".repeat(260) + "2"])
        assert.equal(calculate(input), null, input);
});
