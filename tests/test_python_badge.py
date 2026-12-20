from pathlib import Path
import subprocess
import unittest


class BadgeClockTests(unittest.TestCase):
    def test_portuguese_dates_keep_every_letter_in_the_matrix_font(self):
        face = Path(__file__).resolve().parents[1] / "subshells/python/qml/bar/faces/timedate/BadgeFace.qml"
        font = face.read_text().split("readonly property var chars: ", 1)[1].split("\n    }", 1)[0]
        script = """
const chars = %s
const assert = require("node:assert/strict");
for (const [date, plain] of [["TERÇA-FEIRA", "TERCA-FEIRA"], ["SÁBADO", "SABADO"],
                             ["março", "MARCO"], ["MÊS", "MES"]]) {
    assert.deepEqual([...date].map(getPattern), [...plain].map(c => chars[c]));
}
assert.deepEqual(getPattern("?"), chars[" "]);
""" % font
        subprocess.run(["node", "-e", script], check=True)
