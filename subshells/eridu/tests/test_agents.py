"""The agent tool: archives from the network, the roster, the poses and the cloth."""
import array
import contextlib
from collections import Counter
import hashlib
import importlib.machinery
import importlib.util
import json
import math
import os
from pathlib import Path
import re
import socket
import struct
import subprocess
import sys
import tempfile
import threading
import unittest
import zipfile
import zlib

ITEM = Path(__file__).resolve().parent.parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(ITEM / "bin"))
from eridu import build, capture, flesh, motion, moves, pmx, smooth  # noqa: E402

loader = importlib.machinery.SourceFileLoader("eridu_agent", str(ITEM / "bin/eridu-agent"))
tool = importlib.util.module_from_spec(importlib.util.spec_from_loader("eridu_agent", loader))
loader.exec_module(tool)
AGENTS = json.loads((ITEM / "data/agents.json").read_text(encoding="utf-8"))["agents"]


class Archives(unittest.TestCase):
    def setUp(self):
        self.dir = Path(self.enterContext(tempfile.TemporaryDirectory()))

    def pack(self, name, flag=None):
        path = self.dir / "a.zip"
        with zipfile.ZipFile(path, "w") as z:
            info = zipfile.ZipInfo(name)
            z.writestr(info, b"x")
        return path

    def test_a_name_outside_the_folder_is_refused(self):
        for name in ("../evil.pmx", "a/../../evil.pmx", "/etc/evil", "..\\evil.pmx"):
            with self.subTest(name), self.assertRaises(ValueError):
                tool.unpack(self.pack(name), self.dir / "out")
        self.assertFalse((self.dir / "evil.pmx").exists())

    def test_gbk_names_are_read(self):
        # zipfile writes cp437 for these letters; the real archives hold the GBK bytes of the same name
        path = self.pack("x" * 10)
        raw = path.read_bytes().replace(b"x" * 10, "艾莲.pmx".encode("gbk") + b"xx")
        path.write_bytes(raw)
        tool.unpack(path, self.dir / "out")
        self.assertEqual([p.name for p in (self.dir / "out").iterdir()], ["艾莲.pmxxx"])

    def test_unicode_names_stay(self):
        tool.unpack(self.pack("tex/颜.png"), self.dir / "out")
        self.assertTrue((self.dir / "out/tex/颜.png").is_file())

    def test_too_many_files_are_refused(self):
        path = self.dir / "b.zip"
        with zipfile.ZipFile(path, "w") as z:
            for i in range(tool.MAX_FILES + 1):
                z.writestr(str(i), b"")
        with self.assertRaises(ValueError):
            tool.unpack(path, self.dir / "out")


class Roster(unittest.TestCase):
    def test_every_agent_is_complete_and_credited(self):
        self.assertEqual(len({a["id"] for a in AGENTS}), len(AGENTS))
        for a in AGENTS:
            with self.subTest(a["id"]):
                self.assertTrue(a["url"].split("/")[2].endswith(".hdslb.com"))
                self.assertRegex(a["sha256"], r"^[0-9a-f]{64}$")
                self.assertTrue(a["by"] and a["line"] and a["full"] and a["faction"])
                self.assertIn(a["element"], ("fire", "electric", "ice", "physical", "ether"))
                self.assertIn(a.get("stance", "ease"), moves.STANCES)
                self.assertTrue((ITEM / f"qml/select/faces/{a['id']}.webp").is_file())

    def test_no_model_ships(self):
        self.assertEqual([p for p in ITEM.rglob("*") if p.suffix.lower() in (".pmx", ".mesh", ".zip", ".tga", ".vmd")], [])


class Moves(unittest.TestCase):
    def test_a_face_shape_fills_its_square_texture(self):
        # Qt slices the shapes by side * side; unfilled ones turned every face but the first into shards
        for corners in (1, 4, 5, 10, 47211):
            layer = pmx.square(array.array("f", [0.5] * corners * 4))
            side = math.ceil(math.sqrt(corners))
            self.assertEqual(len(layer), side * side * 4)
            self.assertEqual(layer[corners * 4 - 1], 0.5)

    def test_the_terminal_greeting_gives_the_own_file_back(self):
        with tempfile.TemporaryDirectory() as d:
            env = dict(os.environ, HOME=d, XDG_CONFIG_HOME=d + "/c", XDG_DATA_HOME=d + "/s")
            mine = Path(d, "c/fastfetch/config.jsonc")
            mine.parent.mkdir(parents=True)
            mine.write_text("mine")
            for step in ("on", "light", "on", "off"):
                subprocess.run([sys.executable, ITEM / "bin/eridu-agent", "terminal", step], env=env, check=True)
                self.assertEqual(mine.read_text() == "mine", step == "off")
                if step != "off":
                    json.loads(mine.read_text().split("\n", 1)[1])
            mine.write_text("edited since")
            subprocess.run([sys.executable, ITEM / "bin/eridu-agent", "terminal", "off"], env=env, check=True)
            self.assertEqual(mine.read_text(), "edited since")

    def test_moves_start_and_end_in_the_stance(self):
        for name, stand in moves.STANCES.items():
            for clip in (moves.spin(stand, 1), moves.spin(stand, -1)):
                a, b = clip(0.0), clip(1.9)
                turn = b.pop("yaw") - a.pop("yaw", 0.0)
                self.assertAlmostEqual(abs(turn), 360, msg=name)
                self.assertEqual(a, b, name)

    def test_the_idle_loop_closes(self):
        clip = moves.clips({"stance": "hip"})[0]
        a, b = clip["pose"](0.0), clip["pose"](clip["length"])
        for key in a:
            x, y = (v if isinstance(v, tuple) else (v,) for v in (a[key], b[key]))
            for p, q in zip(x, y):
                self.assertAlmostEqual(p, q, places=6)


def bone(name, pos, parent):
    return {"name": name, "pos": pos, "parent": parent}


def rig(chain, body):
    bones = [bone("上半身", (0, 12, 0), -1), bone("頭", (0, 17, 0), 0)]
    bodies = [{"bone": 0, "name": "", "size": body, "pos": (0, 12, 0), "rot": (0, 0, 0), "mode": 0, "shape": 0, "mass": 1}]
    for i, pos in enumerate(chain):
        bones.append(bone(f"c{i}", pos, len(bones) - 1 if i else 0))
        bodies.append({"bone": len(bones) - 1, "name": "", "size": (0.1, 0.1, 0.1), "pos": pos, "rot": (0, 0, 0), "mode": 1, "shape": 0, "mass": 1})
    return motion.Rig({"bones": bones, "bodies": bodies, "pos": [(0, 20, 0)]}, 10)


def settle(r, seconds, dt=1 / 60):
    cloth = motion.Cloth(r)
    world = [motion.QI] * len(r.bones)
    place = list(r.rest)
    seen = []
    for f in range(int(seconds / dt)):
        cloth.step(world, place, dt, calm=0.86)
        seen.append([cloth.now[i] for i in r.springs])
    return seen


class Cloth(unittest.TestCase):
    def test_a_hem_that_touches_the_body_comes_to_rest(self):
        # it used to keep the speed of every push and swing about four times a second for ever
        r = rig([(0, 13 - i, 1.0 - 0.25 * i) for i in range(5)], (2.0, 2.0, 2.0))
        seen = settle(r, 6)
        last = seen[-60:]
        for k in range(len(last[0])):
            for axis in range(3):
                line = [f[k][axis] for f in last]
                self.assertLess(max(line) - min(line), 0.05)

    def test_a_straight_tail_hangs_and_other_chains_keep_their_shape(self):
        tail = rig([(0, 11, -1 - 0.6 * i) for i in range(14)], (1, 1, 1))
        self.assertEqual(len(tail.curl), 14)
        end = settle(tail, 4)[-1]
        self.assertLess(end[-1][1], 110 - 25)
        hair = rig([(0, 16 - 0.6 * i, -1) for i in range(14)], (1, 1, 1))
        self.assertEqual(hair.curl, {})

    def test_long_hair_goes_round_the_body_in_a_turn(self):
        # a ponytail used to swing straight through the chest when the agent turned their back
        r = rig([(0, 16 - 0.6 * i, -1.5 - 0.1 * i) for i in range(16)], (1, 1, 1))
        cloth, place = motion.Cloth(r), list(r.rest)
        self.assertEqual(len(cloth.behind), 16)
        worst = 9.0
        for f in range(150):
            q = motion.qaxis((0, 1, 0), math.pi * min(1.0, max(0, f - 60) / 40))
            world = [q] * len(r.bones)
            cloth.step(world, place, 1 / 60)
            if f > 20:
                worst = min(worst, *(motion.dot(motion.sub(cloth.now[i], place[0]), motion.qrot(q, (0, 0, -1))) for i in r.springs))
        self.assertGreater(worst, 0)

    def test_everything_stays_finite(self):
        r = rig([(0, 13 - i, 0.0) for i in range(6)], (3, 3, 3))
        self.assertTrue(all(math.isfinite(c) for f in settle(r, 2) for p in f for c in p))


class Captured(unittest.TestCase):
    def write(self, turns, at, clips, **more):
        """turns: per row the world turn of each bone; the file keeps steps"""
        raw = array.array("f", [v for row in at for v in row])
        steps = array.array("h")
        for bone in range(len(turns[0])):
            for c in range(4):
                line = [round(row[bone][c] * 32767) for row in turns]
                steps.extend(((b - a + 32768) & 65535) - 32768 for a, b in zip([0] + line, line))
        raw.extend(v for spot in more.pop("spots", []) for v in spot)
        head = {"v": 2, "eye": [0, 20, 170], "bones": ["上半身", "頭"], "waist": "上半身", "rows": len(turns), "clips": clips,
                "shots": [{"blink": 0.02, "face": {"smile": 0.5}, "frame": [0, 0, 1]}], **more}
        self.file.write_bytes(json.dumps(head).encode() + b"\n" + zlib.compress(raw.tobytes() + steps.tobytes()))

    def setUp(self):
        self.rig = rig([(0, 13 - i, 1.0) for i in range(3)], (1, 1, 1))
        self.file = Path(self.enterContext(tempfile.TemporaryDirectory())) / "a.bin"
        self.turns = [[motion.qaxis((0, 1, 0), 2.0 * k), motion.QI] for k in range(4)]    # wide steps go past what a short holds
        clip = {"name": "go0", "start": 0, "count": 4, "length": 0.05, "loop": False, "fps": 60}
        self.write(self.turns, [(1, 120, 0, 1)] * 4, [clip])

    def test_the_turns_come_back_and_hanging_bones_follow(self):
        table, clips, rows = capture.table(self.rig, capture.load(self.file), list(range(len(self.rig.bones))))
        self.assertEqual((rows, clips[0]["count"], len(table)), (4, 4, 4 * 8 * len(self.rig.bones)))
        for r, row in enumerate(self.turns):
            for bone, want in ((0, row[0]), (1, row[1]), (2, row[0]), (4, row[0])):
                k = (r * len(self.rig.bones) + bone) * 8
                self.assertGreater(abs(sum(a * b for a, b in zip(table[k:k + 4], want))), 0.99999)
        # the waist stands where the file says
        self.assertAlmostEqual(table[4], 1, places=3)

    def test_a_thing_that_floats_is_where_the_file_says(self):
        self.rig = rig([(0, 13, 1.0)], (1, 1, 1))
        self.rig.bones[2]["name"] = "prop0"
        self.rig.id["prop0"] = 2
        clip = {"name": "go0", "start": 0, "count": 4, "length": 0.05, "loop": False, "fps": 60}
        self.write(self.turns, [(1, 120, 0, 1)] * 4, [clip], free=["prop0"], spots=[(10 * r, 90, -5) for r in range(4)])
        table, _, _ = capture.table(self.rig, capture.load(self.file), [2])
        rest = self.rig.rest[2]
        for r in range(4):
            q, p = tuple(table[r * 8:r * 8 + 4]), table[r * 8 + 4:r * 8 + 7]
            for got, want in zip(motion.add(motion.qrot(q, rest), p), (10 * r, 90, -5)):
                self.assertAlmostEqual(got, want, places=2)

    def test_a_cut_off_or_swollen_file_is_refused(self):
        whole = self.file.read_bytes()
        self.file.write_bytes(whole[:-6])
        with self.assertRaises(ValueError):
            capture.load(self.file)
        head, _, _ = whole.partition(b"\n")
        self.file.write_bytes(head + b"\n" + zlib.compress(b"\0" * 10_000_000))
        with self.assertRaises(ValueError):
            capture.load(self.file)

    def test_what_they_hold_is_put_away_far_from_the_stage(self):
        # hidden inside the body, the blade used to stick out of their clothes
        self.rig = rig([(0, 13, 1.0)], (1, 1, 1))
        self.rig.bones[2]["name"] = "prop0"
        self.rig.id["prop0"] = 2
        self.write(self.turns, [(0, 120, 0, 1), (0, 120, 0, 0)] * 2, [{"name": "go0", "start": 0, "count": 4, "length": 0.05, "loop": False, "fps": 60}])
        table, _, _ = capture.table(self.rig, capture.load(self.file), [2])
        self.assertGreater(table[5], -2000)
        self.assertLess(table[8 + 5], -4000)


class Flesh(unittest.TestCase):
    """The soft body: shapes on a lattice, read at the points of a body."""

    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.addCleanup(self.dir.cleanup)
        self.file = Path(self.dir.name) / "who.bin"
        # one shape on a lattice of 3 x 3 x 3: the further along x, the further it goes up
        places, rows = list(range(27)), 3
        values = [v for k in places for v in (0, 127 * (k // 9) // 2, 0)]
        amounts = [0, 16384, -32767]
        raw = array.array("i", [b - a for a, b in zip([0] + places, places)]).tobytes() + array.array("b", values).tobytes() + array.array("h", [((b - a + 32768) & 65535) - 32768 for a, b in zip([0] + amounts, amounts)]).tobytes()
        self.head = dict(shapes=1, rows=rows, nodes=27, origin=[-10, -10, -10], step=10, dims=[3, 3, 3], peak=[2.0], bones=["b"], hz=[3.0], yaw=[[0.1]])
        self.write(raw)

    def write(self, raw):
        self.raw = raw
        self.file.write_bytes(json.dumps(self.head).encode() + b"\n" + zlib.compress(raw))

    def test_the_amounts_come_back(self):
        got = flesh.load(self.file)["amounts"][0]
        self.assertEqual([round(v, 3) for v in got], [0, 0.5, -1])

    def test_a_point_goes_with_the_lattice_round_it_as_far_as_it_belongs_to_the_body(self):
        d = flesh.load(self.file)
        slots, tex, wide, high = flesh.lay(d, [(0, 0, 0), (5, 3, -2), (0, 0, 0), (900, 0, 0)], [(0, 1, 0)] * 4, [1, 0.5, 0, 1])
        self.assertEqual(slots, [1, 2, 0, 0])
        self.assertEqual(len(tex), wide * high * 8)
        t = struct.unpack("<16e", tex[:32])
        self.assertAlmostEqual(t[1], 2 * 63 / 127, places=2)          # the middle one
        self.assertLess(t[4], 0)                                       # it slopes up along x, so its normal tips back
        self.assertAlmostEqual(t[9], 0.5 * 2 * 94.5 / 127, places=2)   # halfway to the edge, half of it body

    def test_what_lies_loose_on_the_body_goes_along(self):
        # Astra's pendant stayed put while the skin under it moved, and sank into her
        bones = [dict(parent=p, pos=at) for p, at in ((-1, (0, 0, 0)), (0, (.5, .3, -.2)), (1, (1.5, 0, 0)), (0, (0, 9, 0)), (3, (0, 0, 0)))]      # chest, pendant, its tip further off; head, a lock of hair
        m = dict(bones=bones, bodies=[dict(bone=b, mode=1) for b in (1, 2, 4)] + [dict(bone=0, mode=0)], joints=[(b, 0) for b in range(5)], weights=[(1, 0)] * 5)
        self.assertEqual([round(x, 3) for x in flesh.shares(flesh.load(self.file), m, 10, {0}, {3})], [1, 1, 0.5, 0, 0])

    def test_the_shader_reads_a_points_own_numbers_only_in_main(self):
        # Qt Quick 3D knows COLOR and the like in MAIN alone; elsewhere the shader does not build and nobody is on the stage
        for f in ("agent.vert", "agent.frag"):
            text = re.sub(r"//.*", "", (ITEM / "qml/stage" / f).read_text())
            before = text[:text.index("void MAIN()")]
            self.assertEqual(re.findall(r"\b(?:COLOR|VERTEX|NORMAL|UV0|JOINTS|WEIGHTS|MORPH_\w+)\b", before), [], f)

    def test_a_cut_off_file_is_refused(self):
        self.write(self.raw[:-2])
        with self.assertRaises(ValueError):
            flesh.load(self.file)

    def test_what_ships_fits_the_moves_and_is_quiet_where_a_loop_closes(self):
        for f in (ITEM / "data/flesh").glob("*.bin"):
            d, m = flesh.load(f), capture.load(ITEM / "data/moves" / f.name)
            self.assertEqual(d["rows"], m["rows"], f.name)
            self.assertLessEqual(set(d["bones"]) & {"\u982d", "\u5de6\u624b\u9996", "\u53f3\u624b\u9996"}, set(), f.name)     # not the head, not the hands
            self.assertEqual({len(y) for y in d["yaw"]}, {d["shapes"]})
            for c in m["clips"]:
                a, b = c["start"], c["start"] + c["count"] - 1
                for v, far in zip(d["amounts"], d["peak"]):
                    if c["loop"]:
                        self.assertLess(abs(v[a] - v[b]), 0.02, f"{f.name} {c['name']}")
                    self.assertLess(max(abs(v[r + 1] - v[r]) for r in range(a, b)) * far * c["fps"], 60, f"{f.name} {c['name']}: a jerk")      # cm a second


class Shipped(unittest.TestCase):
    def test_every_open_agent_has_moves_whose_loops_close(self):
        for a in (a for a in AGENTS if a.get("open")):
            d = capture.load(ITEM / "data/moves" / f"{a['id']}.bin")
            clips = {c["name"]: c for c in d["clips"]}
            self.assertEqual(len(d["turns"]), len(d["shots"]))
            for k in range(len(d["shots"])):
                go, idle = clips[f"go{k}"], clips[f"idle{k}"]
                self.assertLess(d["turns"][k], go["length"])
                last, first = idle["start"] + idle["count"] - 1, idle["start"]
                for b, turn in enumerate(d["turns_"]):
                    self.assertGreater(abs(sum(c[first] * c[last] for c in turn)) / 32767 ** 2, 0.999, (a["id"], k, d["bones"][b]))
                    self.assertTrue(all(abs(sum(c[r] ** 2 for c in turn) / 32767 ** 2 - 1) < 0.001 for r in range(first, last, 7)))

    def test_every_open_agent_says_how_far_they_reach(self):
        # the stage is cut at this distance: without it a tail ends in a straight line on a tall screen
        for agent in AGENTS:
            if agent.get("open"):
                self.assertTrue(0.5 < agent.get("reach", 0) < 2.2, agent["id"])

    def test_the_lock_never_changes_their_size(self):
        # sized to fit beside the windows they zoomed at each change of workspace, then stood there tiny; now the windows cover them
        lens = (ITEM / "qml/stage/Agent.qml").read_text().split("id: lens")[1].split("}")[0]
        self.assertNotRegex(lens, "inside|behind|shrink|strip")
        self.assertRegex((ITEM / "qml/stage/Stage.qml").read_text(), r"behind: Prefs\.inside && busySpace\n")

    def test_anchors_only_name_a_parent_or_a_sibling(self):
        # Qt drops any other anchor with a mere warning: the swirl of a turn was gone once the agent stood in a box of its own
        lost = []
        for f in (ITEM / "qml").rglob("*.qml"):
            open_, ids, uses, n = [0], {}, [], 0
            for m in re.finditer(r'"(?:[^"\\\n]|\\.)*"|//[^\n]*|(\{)|(\})|\bid: (\w+)|\banchors\.(?:fill|centerIn|left|right|top|bottom|\w+Center|baseline): (\w+)', f.read_text()):
                if m[1]:
                    n += 1; open_.append(n)
                elif m[2]:
                    open_.pop()
                elif m[3]:
                    ids[m[3]] = tuple(open_)
                elif m[4]:
                    uses.append((m[4], tuple(open_)))
            lost += [f"{f.relative_to(ITEM)}: {who}" for who, at in uses if who in ids and ids[who] not in (at[:-1], at[:-1] + ids[who][-1:])]
        self.assertEqual(lost, [])

    def test_every_wheel_goes_through_roll(self):
        # on Wayland Qt calls a mouse wheel a touchpad, and a bare WheelHandler takes only a mouse: Super+Tab did not scroll
        bare = [str(f.relative_to(ITEM)) for f in (ITEM / "qml").rglob("*.qml") if f.name != "Roll.qml" and "WheelHandler" in f.read_text()]
        self.assertEqual(bare, [])
        self.assertIn("acceptedDevices: PointerDevice.AllDevices", (ITEM / "qml/kit/Roll.qml").read_text())

    def test_a_tail_is_calm_in_a_pose_and_never_flips_in_a_turn(self):
        for a in (a for a in AGENTS if a.get("open")):
            d = capture.load(ITEM / "data/moves" / f"{a['id']}.bin")
            for name, turn in zip(d["bones"], d["turns_"]):
                if not name.startswith("尾"):
                    continue
                for c in d["clips"]:
                    rows = range(c["start"], c["start"] + c["count"] - 1)
                    # a tip that whips round reaches 48 over some eight frames; a flip is 90 and more in one
                    step = max(2 * math.acos(min(1, abs(sum(q[r] * q[r + 1] for q in turn)) / 32767 ** 2)) for r in rows)
                    self.assertLess(math.degrees(step), 5 if c["loop"] else 60, (a["id"], c["name"], name))

    def test_an_arm_never_snaps_in_a_turn(self):
        # an elbow whose side was guessed anew in each frame, and helper bones past half a turn, twitched the whole sleeve
        for a in (a for a in AGENTS if a.get("open")):
            d = capture.load(ITEM / "data/moves" / f"{a['id']}.bin")
            most = 80 if a["id"] == "harumasa" else 45     # his left forearm still does: 77 in one frame
            for name, turn in zip(d["bones"], d["turns_"]):
                if any(x in name for x in ("腕", "ひじ", "手", "指")):
                    for c in (c for c in d["clips"] if not c["loop"]):
                        step = min(abs(sum(q[r] * q[r + 1] for q in turn)) for r in range(c["start"], c["start"] + c["count"] - 1))
                        self.assertLess(math.degrees(2 * math.acos(min(1, step / 32767 ** 2))), most, (a["id"], c["name"], name))

    def test_a_finger_bends_like_a_hinge(self):
        # a tracked fingertip once bent 41 degrees sideways: a stump with a ball on it
        def bend(a, b, r):
            ax, ay, az, aw = (-a[0][r], -a[1][r], -a[2][r], a[3][r])
            bx, by, bz, bw = (c[r] for c in b)
            v = [aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx, aw * bz + ax * by - ay * bx + az * bw]
            w = aw * bw - ax * bx - ay * by - az * bz
            n = math.hypot(*v)
            return math.degrees(2 * math.atan2(n, abs(w))), [math.copysign(c / max(n, 1), c * w) for c in v]
        for a in (a for a in AGENTS if a.get("open")):
            d = capture.load(ITEM / "data/moves" / f"{a['id']}.bin")
            turn = dict(zip(d["bones"], d["turns_"]))
            for finger in (s + f for s in "左右" for f in ("人指", "中指", "薬指", "小指")):
                one = turn.get(finger + "１") or turn[finger[0] + "手首"]     # a joint that stays with its parent is not stored
                two = turn.get(finger + "２") or one
                three = turn.get(finger + "３") or two
                for c in (c for c in d["clips"] if c["loop"]):
                    for r in range(c["start"], c["start"] + c["count"], 30):
                        (m, u), (n, v) = bend(one, two, r), bend(two, three, r)
                        if min(m, n) > 12:
                            off = math.degrees(math.acos(max(-1, min(1, sum(x * y for x, y in zip(u, v))))))
                            self.assertLess(off, 35, (a["id"], c["name"], finger, r))

    def test_nothing_goes_into_the_body(self):
        # hair, straps and weapons of four agents ran through them: the depth check had been left out. A model cannot be here, so the
        # moves carry what was measured (cm2 of skin deeper than 6 mm, a held pose each) and the sum of the motion it was measured on
        for who in (a["id"] for a in AGENTS if a.get("open") and a["id"] not in ("jane", "jufufu")):      # those two were cleared by hand, before the tool
            line, _, body = (ITEM / "data/moves" / f"{who}.bin").read_bytes().partition(b"\n")
            told = json.loads(line).get("clear", {})
            self.assertEqual(told.get("of"), hashlib.sha256(body).hexdigest()[:16], f"{who}: new moves, measure them again")
            self.assertEqual(len(told["cm2"]), len(json.loads(line)["shots"]))
            # the most is what stays unseen under a coat; the four that were reported had up to 1570
            self.assertLess(max(told["cm2"]), 1050, who)

    def test_nothing_trembles_in_a_held_pose(self):
        for who in (a["id"] for a in AGENTS if a.get("open") and a["id"] not in ("jane", "jufufu")):
            d = capture.load(ITEM / "data/moves" / f"{who}.bin")
            for name, turn in zip(d["bones"], d["turns_"]):
                for c in (c for c in d["clips"] if c["loop"]):
                    q = [[v[r] / 32767 for v in turn] for r in range(c["start"], c["start"] + c["count"])]
                    # how far a frame is from the middle of its neighbours, in degrees
                    off = max(math.hypot(*(b - (a + e) / 2 for a, b, e in zip(q[k - 1], q[k], q[k + 1]))) for k in range(1, len(q) - 1))
                    self.assertLess(math.degrees(4 * off), 6, (who, c["name"], name))

    def test_what_they_carry_swings_after_a_turn(self):
        # tank and backpack sat as if nailed on: less than one degree once the body stood
        for who, thing, on in (("burnice", "Ctr_Weapon", "上半身2"), ("burnice", "Ctr_Can_01", "上半身1"), ("anby", "背包", "上半身2"), ("harumasa", "Skn_Walkman", "下半身"), ("rina", "左领结", "首")):
            d = capture.load(ITEM / "data/moves" / f"{who}.bin")
            turn = dict(zip(d["bones"], d["turns_"]))

            def lean(r):
                a, b = ([c[r] / 32767 for c in turn[x]] for x in (on, thing))
                return motion.qmul((-a[0], -a[1], -a[2], a[3]), b)
            for c in d["clips"]:
                end = c["start"] + c["count"]
                q = [lean(r) for r in (range(c["start"], end, 3) if c["loop"] else range(end - 72, end - 15, 2))]
                most = max(math.degrees(2 * math.acos(min(1, abs(sum(x * y for x, y in zip(a, b)))))) for a in q for b in q)
                self.assertGreater(most, 2.5 if c["loop"] else 5, (who, thing, c["name"]))

    def test_a_hand_keeps_its_grip(self):
        # Anby's open hand lay beside her sword and the stock ran through the wrist; Harumasa's bow lay across his forearm
        def seen(turn, thing, r):
            a, b = ([c[r] / 32767 for c in t] for t in (thing, turn))
            return motion.qmul((-a[0], -a[1], -a[2], a[3]), b)
        for who, hand, thing, first in (("anby", "右手首", "prop0", (-0.377, 0.156, 0.532, 0.742)), ("harumasa", "左手首", "prop0", (0.369, -0.869, 0.323, -0.065))):      # the hold read off the film
            d = capture.load(ITEM / "data/moves" / f"{who}.bin")
            turn = dict(zip(d["bones"], d["turns_"]))
            for r in range(0, d["rows"], 5):
                same = abs(sum(x * y for x, y in zip(first, seen(turn[hand], turn[thing], r))))
                self.assertLess(math.degrees(2 * math.acos(min(1, same))), 25, (who, r))

    def test_a_long_skirt_hides_the_legs(self):
        # one of Rina's legs came out of the side of the skirt: both have to lie along it
        d = capture.load(ITEM / "data/moves/rina.bin")
        turn = dict(zip(d["bones"], d["turns_"]))
        skirt = [b for b in turn if re.fullmatch(r"Q_\d+_\d+", b)]
        self.assertGreater(len(skirt), 100)
        down = lambda b, r: motion.qrot(tuple(c[r] / 32767 for c in turn[b]), (0, -1, 0))
        for r in range(0, d["rows"], 10):
            hang = [sum(x) for x in zip(*(down(b, r) for b in skirt))]
            for leg in ("左足", "右足"):
                off = math.degrees(math.acos(sum(x * y for x, y in zip(hang, down(leg, r))) / math.hypot(*hang)))
                self.assertLess(off, 20, (leg, r))

    def test_new_moves_make_a_prepared_agent_stale(self):
        # an update once left everyone with the moves they had first installed
        with tempfile.TemporaryDirectory() as d:
            home = Path(d) / "ryoku/eridu/agents"
            now = lambda who: hashlib.sha256((ITEM / f"data/moves/{who}.bin").read_bytes()).hexdigest()
            for who, made, form in (("jane", now("jane"), tool.FORMAT), ("jufufu", "older", tool.FORMAT), ("anby", now("anby"), tool.SHOWS), ("rina", now("rina"), 3)):
                (home / who).mkdir(parents=True)
                (home / who / "ready.json").write_text(json.dumps({"format": form, "moves": made}))
            r = subprocess.run([sys.executable, ITEM / "bin/eridu-agent", "list"], env=dict(os.environ, XDG_DATA_HOME=d), capture_output=True, text=True, check=True)
            told = json.loads(r.stdout)
            self.assertEqual((sorted(told["ready"]), told["stale"]), (["anby", "jane", "jufufu"], ["anby", "jufufu"]))   # one made by an older version stays on the stage meanwhile

    def test_a_body_made_again_has_a_new_name(self):
        # Qt keeps a mesh by its file name: after an update the stage showed the old body with the new moves
        self.assertRegex((ITEM / "bin/eridu/build.py").read_text(), r'body = f"body-\{zlib\.crc32\(vb\)')
        self.assertIn("root.info.mesh", (ITEM / "qml/stage/Agent.qml").read_text())

    def test_a_locked_agent_is_not_fetched(self):
        locked = next(a["id"] for a in AGENTS if not a.get("open"))
        with tempfile.TemporaryDirectory() as d:
            r = subprocess.run([sys.executable, ITEM / "bin/eridu-agent", "install", locked], env=dict(os.environ, HOME=d, XDG_DATA_HOME=d), capture_output=True, text=True)
            self.assertEqual(r.returncode, 1)
            self.assertIn("failed", r.stdout)
            self.assertEqual(list(Path(d).rglob("*.zip")), [])


class Round(unittest.TestCase):
    def mesh(self, pos, nor, idx, counts=None):
        n = len(pos)
        return {"pos": list(pos), "nor": list(nor), "uv": [(0, 0)] * n, "joints": [[0, 0, 0, 0]] * n, "weights": [[1, 0, 0, 0]] * n, "edges": [1] * n,
                "idx": array.array("I", idx), "materials": [{"count": c} for c in counts or [len(idx)]]}

    def tube(self, r, sides=8, tall=4.0, at=0):
        ring = [(math.cos(k * math.tau / sides), math.sin(k * math.tau / sides)) for k in range(sides)]
        pos = [(r * x, y, r * z) for y in (0.0, tall / 2, tall) for x, z in ring]
        idx = [at + v for h in (0, sides) for k in range(sides) for v in (h + k, h + sides + k, h + (k + 1) % sides, h + (k + 1) % sides, h + sides + k, h + sides + (k + 1) % sides)]
        return pos, [(x, 0.0, z) for _ in range(3) for x, z in ring], idx

    def test_a_coarse_sleeve_comes_out_round_and_whole(self):
        pos, nor, idx = self.tube(2.0)
        m = self.mesh(pos, nor, idx, [30, len(idx) - 30])
        flat = 2.0 * math.cos(math.pi / 8)          # how near the middle of a side is before
        pairs = smooth.smooth(m)
        near = [math.hypot(*((m["pos"][t[e]][c] + m["pos"][t[(e + 1) % 3]][c]) / 2 for c in (0, 2))) for t in zip(*[iter(m["idx"])] * 3) for e in range(3)]
        self.assertGreater(min(near), flat + 0.7 * (2.0 - flat))
        self.assertLess(max(near), 2.03)
        self.assertEqual((sum(x["count"] for x in m["materials"]), len(pairs)), (len(m["idx"]), len(m["pos"]) - len(pos)))
        spot = {}
        at = [spot.setdefault(tuple(round(c, 4) for c in p), len(spot)) for p in m["pos"]]
        sides = Counter(tuple(sorted((at[t[e]], at[t[(e + 1) % 3]]))) for t in zip(*[iter(m["idx"])] * 3) for e in range(3))
        self.assertEqual({y for (a, b), c in sides.items() if c == 1 for y in (round(m["pos"][at.index(a)][1], 3),)}, {0.0, 4.0})      # open at its two ends only

    def test_a_plate_with_cut_corners_stays_flat(self):
        # a name tag once came out as a barrel
        rim = [(-1, -1.9), (-0.9, -2), (0.9, -2), (1, -1.9), (1, 1.9), (0.9, 2), (-0.9, 2), (-1, 1.9)]
        out = [(x / math.hypot(x, y), y / math.hypot(x, y)) for x, y in rim]
        pos = [(x, y, z) for z in (0.15, -0.15) for x, y in rim]
        nor = [(x * 0.3, y * 0.3, z) for z in (0.95, -0.95) for x, y in out]
        idx = [v for k in range(1, 7) for v in (0, k, k + 1, 8, 9 + k, 8 + k)] + [v for k in range(8) for v in (k, 8 + k, (k + 1) % 8, (k + 1) % 8, 8 + k, 8 + (k + 1) % 8)]
        m = self.mesh(pos, nor, idx)
        smooth.smooth(m)
        for c, most in enumerate((1, 2, 0.15)):
            self.assertLess(max(abs(p[c]) for p in m["pos"]), most + 0.05)

    def test_a_sheet_of_paper_keeps_its_corners(self):
        # the paper streamers on Miyabi's sword came out as beads
        rim = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        pos = [(x, y, z) for z in (0.02, -0.02) for x, y in rim] * 2
        nor = [(0, 0, z) for z in (1, -1) for _ in rim] + [(x * 0.7071, y * 0.7071, 0) for _ in (1, -1) for x, y in rim]
        idx = [0, 1, 2, 0, 2, 3, 4, 6, 5, 4, 7, 6] + [8 + v for k in range(4) for v in (k, 4 + k, (k + 1) % 4, (k + 1) % 4, 4 + k, 4 + (k + 1) % 4)]
        m = self.mesh(pos, nor, idx)
        smooth.smooth(m)
        self.assertLess(max(abs(c) for p in m["pos"] for c in p[:2]), 1.001)

    def test_what_lies_under_something_stays_under_it(self):
        # a bullet once swelled through its loop
        pos, nor, idx = self.tube(2.0)
        out, aside = (math.cos(math.pi / 8), math.sin(math.pi / 8)), (-math.sin(math.pi / 8), math.cos(math.pi / 8))
        strap = [(1.9 * out[0] + w * aside[0], y, 1.9 * out[1] + w * aside[1]) for w, y in ((-0.4, 1), (0.4, 1), (0.4, 3), (-0.4, 3))]
        m = self.mesh(pos + strap, nor + [(out[0], 0.0, out[1])] * 4, idx + [24, 25, 26, 24, 26, 27])
        made = smooth.once(m)
        under = [p[0] * out[0] + p[2] * out[1] for p in m["pos"][28:] if 1 < p[1] < 3 and abs(p[0] * aside[0] + p[2] * aside[1]) < 0.3 and p[0] * out[0] + p[2] * out[1] > 0]
        self.assertTrue(made and under)
        self.assertLess(max(under), 1.9)

    def test_a_lining_lies_inside_its_coat(self):
        # both lay on the same spot, and the emblem on the back of the coat showed through the lining
        pos, nor, idx = self.tube(2.0)
        inner = [v for t in zip(*[iter(idx)] * 3) for v in (t[0], t[2], t[1])]
        for coat, lining in ((idx, inner), (inner, idx)):       # files wind their triangles either way
            m = self.mesh(pos, nor, coat + lining, [len(idx)] * 2)
            m["materials"][0]["twoSided"], m["materials"][1]["twoSided"] = True, False
            smooth.line(m)
            far = [math.hypot(m["pos"][v][0], m["pos"][v][2]) for v in m["idx"]]
            self.assertAlmostEqual(min(far[:len(idx)]), 2.0, 5)
            self.assertTrue(all(1.98 < r < 1.99 for r in far[len(idx):]))
            self.assertEqual({len(m[k]) for k in ("pos", "nor", "uv", "joints", "weights", "edges")}, {len(pos) + len(set(idx))})


class Held(unittest.TestCase):
    def test_a_thing_is_laid_into_the_hand(self):
        m = {"bones": [bone("hand", (5, 10, 0), -1)], "pos": [(0, 0, 0)], "nor": [(0, 1, 0)], "uv": [(0, 0)], "joints": [[0, 0, 0, 0]], "weights": [[1, 0, 0, 0]],
             "edges": [1], "textures": ["a.png"], "idx": array.array("H", []), "materials": []}
        mat = {"name": "blade", "tex": 0, "sphere": -1, "toon": -1, "count": 6}
        k = {"bones": [bone("l", (0, 0, 0), -1), bone("r", (0, 0, 0), -1)], "pos": [(0, 0, 1)] * 3 + [(0, 0, 9)] * 3, "nor": [(0, 0, 1)] * 6, "uv": [(0, 0)] * 6,
             "joints": [[0, 0, 0, 0]] * 3 + [[1, 0, 0, 0]] * 3, "weights": [[1, 0, 0, 0]] * 6, "edges": [1] * 6, "textures": ["b.png"], "idx": array.array("H", range(6)), "materials": [mat]}
        pmx.join(m, k, {"hand": "hand", "bones": [0], "ring": [0, 0, 0], "at": [0, 1, 0], "turn": motion.qaxis((0, 1, 0), math.pi / 2)}, "x/")
        self.assertEqual(len(m["pos"]), 4)      # the pair's other half stays away
        for a, b in zip(m["pos"][1], (6, 11, 0)):
            self.assertAlmostEqual(a, b)
        self.assertEqual((m["bones"][1]["name"], m["bones"][1]["parent"], list(m["idx"])), ("prop0", 0, [1, 2, 3]))
        self.assertEqual((m["materials"][0]["count"], m["textures"][m["materials"][0]["tex"]]), (3, "x/b.png"))
        # one for the other hand too, half the size: its bones go on counting
        pmx.join(m, k, {"hand": "hand", "bones": [1], "ring": [0, 0, 0], "at": [0, 0, 0], "turn": motion.QI, "size": 0.5}, "x/")
        self.assertEqual((m["bones"][2]["name"], m["bones"][2]["parent"], len(m["pos"])), ("prop1", 0, 7))
        for a, b in zip(m["pos"][4], (5, 10, 4.5)):
            self.assertAlmostEqual(a, b)


class Looking(unittest.TestCase):
    """The pointer, as a compositor tells it, and what turns with the head."""
    def told(self, kinds, say=()):
        with tempfile.TemporaryDirectory() as d, socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
            s.bind(f"{d}/wl")
            s.listen()
            word = lambda t: struct.pack("=I", len(t) + 1) + t.encode() + b"\0" * (4 - len(t) % 4)

            def compositor():
                c = s.accept()[0]
                send = lambda who, what, body: c.sendall(struct.pack("=II", who, (len(body) + 8) << 16 | what) + body)
                rest, screen, named = b"", 0, {}
                with c, contextlib.suppress(ConnectionResetError):      # it leaves with words unread
                    while got := c.recv(4096):
                        rest += got
                        while len(rest) >= 8 and len(rest) >= (size := struct.unpack_from("=I", rest, 4)[0] >> 16):
                            who, what, body, rest = *(lambda a, b: (a, b & 0xFFFF))(*struct.unpack_from("=II", rest)), rest[8:size], rest[size:]
                            if (who, what) == (1, 1):
                                for i, (kind, version) in enumerate(kinds):
                                    send(2, 0, struct.pack("=I", i) + word(kind) + struct.pack("=I", version))
                            elif (who, what) == (1, 0):
                                send(3, 0, struct.pack("=I", 0))
                            elif (who, what) == (2, 0):
                                kind, new = kinds[struct.unpack_from("=I", body)[0]][0], struct.unpack_from("=I", body, len(body) - 4)[0]
                                named[new] = kind
                                if kind == "wl_output":
                                    send(new, 0, struct.pack("=iiiii", 0, 0, 600, 340, 0) + word("a maker") + word("m") + struct.pack("=i", 1))      # stands on its side
                                    send(new, 1, struct.pack("=Iiii", 1, 2560, 1440, 60000))
                                    send(new, 4, word("DP-2"))
                            elif named.get(who) == "ext_image_copy_capture_manager_v1" and what == 1:
                                session = struct.unpack_from("=I", body)[0]
                                c.sendall(b"".join(struct.pack(f"=II{len(n)}i", session, 8 + 4 * len(n) << 16 | event, *n) for event, n in say))      # in one burst
                                c.shutdown(socket.SHUT_WR)

            threading.Thread(target=compositor, daemon=True).start()
            return subprocess.run([sys.executable, ITEM / "bin/eridu/pointer.py"], env=dict(os.environ, XDG_RUNTIME_DIR=d, WAYLAND_DISPLAY="wl"), capture_output=True, text=True, timeout=20)

    ALL = [("wl_seat", 9), ("wl_output", 4), ("ext_output_image_capture_source_manager_v1", 1), ("ext_image_copy_capture_manager_v1", 1)]

    def test_the_pointer_is_told_in_the_screens_own_pixels(self):
        r = self.told(self.ALL, [(0, ()), (2, (10, 20)), (2, (700, 1300))])
        self.assertEqual((r.returncode, r.stdout), (0, "DP-2 700 1300 1440 2560\n"), r.stderr)      # of one burst, the last

    def test_a_pointer_that_left_is_told_once(self):
        self.assertEqual(self.told(self.ALL, [(2, (10, 20)), (1, ())]).stdout, "DP-2\n")

    def test_a_compositor_that_does_not_tell_ends_it(self):
        self.assertEqual(self.told(self.ALL[:2]).returncode, 3)

    def test_the_ends_of_long_hair_stay_when_the_head_turns(self):
        self.assertEqual([build.along(x) for x in (-20, 0, 35, 90)], [1, 1, 0, 0])
        self.assertGreater(build.along(10), build.along(20))


if __name__ == "__main__":
    unittest.main()
