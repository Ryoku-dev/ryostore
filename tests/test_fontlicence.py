"""A font names a licence that lets the Store pass it on, or has its licence file beside it."""
from pathlib import Path
import struct
import sys
import tempfile
import unittest
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools import fontlicence


def table(records: dict[int, str]) -> bytes:
    body, strings = b"", b""
    for name, text in records.items():
        raw = text.encode("utf-16-be")
        body += struct.pack(">6H", 3, 1, 0x409, name, len(raw), len(strings))
        strings += raw
    return struct.pack(">3H", 0, len(records), 6 + len(body)) + body + strings


def sfnt(records: dict[int, str]) -> bytes:
    name = table(records)
    return struct.pack(">IHHHH", 0x00010000, 1, 0, 0, 0) + struct.pack(">4sIII", b"name", 0, 28, len(name)) + name


def woff(records: dict[int, str]) -> bytes:
    name = table(records)
    packed = zlib.compress(name)
    head = b"wOFF" + struct.pack(">IIHH", 0x00010000, 0, 1, 0) + bytes(28)
    return head + struct.pack(">4sIIII", b"name", 64, len(packed), len(name), 0) + packed


class FontLicence(unittest.TestCase):
    def test_open_licence_passes_even_with_all_rights_reserved(self):
        for make in (sfnt, woff):
            self.assertIsNone(fontlicence.problem(make({0: "(c) A. All Rights Reserved.", 13: "SIL Open Font License 1.1"})))

    def test_no_licence_and_limited_ones_fail(self):
        for records, said in (({}, "no copyright or licence field"), ({0: "Milc.ro"}, "names no licence"),
                              ({0: "(c) N. All rights reserved."}, "all rights reserved"),
                              ({13: "Free for personal use only"}, "limits the use"),
                              ({14: "https://creativecommons.org/licenses/by-nc/4.0/"}, "limits the use")):
            self.assertIn(said, fontlicence.problem(sfnt(records)) or "", records)
        self.assertIn("cannot be read", fontlicence.problem(b"wOF2" + bytes(60)))
        self.assertIn("cannot be read", fontlicence.problem(b"not a font"))

    def test_a_licence_file_named_after_the_font_answers_for_it(self):
        with tempfile.TemporaryDirectory() as folder:
            font = Path(folder, "PixelMplus10-Bold.ttf")
            font.write_bytes(sfnt({0: "(c) M+"}))
            Path(folder, "LICENSE_E").write_text("x")
            self.assertEqual([path for path, _ in fontlicence.unlicensed([font])], [font])
            Path(folder, "LICENSE-PixelMplus.txt").write_text("x")
            self.assertEqual(fontlicence.unlicensed([font]), [])


if __name__ == "__main__":
    unittest.main()
