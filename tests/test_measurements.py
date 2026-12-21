from __future__ import annotations

from datetime import datetime, timezone
import importlib.util
import json
from pathlib import Path
import shutil
import sys
import tempfile
import unittest
from unittest import mock


REPO_ROOT = Path(__file__).resolve().parent.parent
TOOLS = REPO_ROOT / "tools"
sys.path.insert(0, str(TOOLS))

from ryostore_tools import measurements
from ryostore_tools.catalogue import CatalogueError, build, generate_category
from ryostore_tools.measurements import MeasurementError, tier_for
from measurement_fixture import BASELINE, MACHINE, sample, write_measurement
from scaffold_fixture import scaffold


def load_measure():
    spec = importlib.util.spec_from_file_location("ryostore_measure", TOOLS / "measure.py")
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    sys.modules["ryostore_measure"] = module
    spec.loader.exec_module(module)
    return module


measure = load_measure()


def delta(pss: float = 0, cpu: float = 0, launches: float = 0) -> dict[str, float]:
    return {"pssMB": pss, "gpuMB": 0.0, "cpuPct": cpu, "wakeupsPerSec": 0.0, "launchesPerMin": launches}


class TierRuleTests(unittest.TestCase):
    def test_light_needs_every_limit(self) -> None:
        self.assertEqual(tier_for(delta()), "light")
        self.assertEqual(tier_for(delta(pss=30, cpu=0.1, launches=0)), "light")
        self.assertEqual(tier_for(delta(pss=-12, cpu=-0.05)), "light")
        self.assertEqual(tier_for(delta(pss=30.1)), "standard")
        self.assertEqual(tier_for(delta(cpu=0.11)), "standard")
        self.assertEqual(tier_for(delta(launches=0.1)), "standard")

    def test_standard_limits(self) -> None:
        self.assertEqual(tier_for(delta(pss=80, cpu=0.5, launches=10)), "standard")
        self.assertEqual(tier_for(delta(pss=80.1)), "heavy")
        self.assertEqual(tier_for(delta(cpu=0.51)), "heavy")
        self.assertEqual(tier_for(delta(launches=10.1)), "heavy")

    def test_gpu_and_wakeups_do_not_move_the_tier(self) -> None:
        heavy_gpu = delta() | {"gpuMB": 500.0, "wakeupsPerSec": 40.0}
        self.assertEqual(tier_for(heavy_gpu), "light")


class RecordTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)

    def tearDown(self) -> None:
        self.temp.cleanup()

    def test_nonfinite_deltas_are_invalid(self):
        path = write_measurement(self.root, "thin-bar", "1.2.0")
        value = json.loads(path.read_text())
        for number in (float("inf"), float("nan")):
            value["delta"]["pssMB"] = number
            with self.assertRaises(MeasurementError):
                measurements.validate(value, "fixture")

    def test_record_from_fixture_samples(self) -> None:
        path = write_measurement(self.root, "thin-bar", "1.2.0", pssMB=45.25, gpuMB=12.0, cpuPct=0.2, wakeupsPerSec=3.04, launchesPerMin=2)
        self.assertEqual(path, self.root / "measurements/thin-bar.json")
        value = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(value["id"], "thin-bar")
        self.assertEqual(value["version"], "1.2.0")
        self.assertEqual(value["baseline"], "orpheus")
        self.assertEqual(value["delta"], {"pssMB": 45.2, "gpuMB": 12.0, "cpuPct": 0.2, "wakeupsPerSec": 3.0, "launchesPerMin": 2.0})
        self.assertEqual(value["tier"], "standard")
        self.assertEqual(value["machine"], MACHINE)
        self.assertEqual(value["absolute"]["baseline"], BASELINE)
        self.assertEqual(value["leftoverProcesses"], [])
        self.assertTrue(path.read_text(encoding="utf-8").endswith("}\n"))
        self.assertEqual(measurements.load(self.root, "thin-bar"), value)

    def test_negative_zero_is_written_as_zero(self) -> None:
        value = measurements.record(
            item_id="same", version="1.0.0", measured_at=datetime(2026, 1, 1, tzinfo=timezone.utc), ryoku="x",
            machine=MACHINE, item=dict(BASELINE), baseline=dict(BASELINE), leftovers=[], window={},
        )
        self.assertEqual(json.dumps(value["delta"]["cpuPct"]), "0.0")

    def test_hand_edited_tier_is_rejected(self) -> None:
        path = write_measurement(self.root, "edited", "1.0.0", pssMB=200)
        value = json.loads(path.read_text(encoding="utf-8"))
        value["tier"] = "light"
        path.write_text(json.dumps(value), encoding="utf-8")
        with self.assertRaisesRegex(MeasurementError, "tier: the delta makes it 'heavy'"):
            measurements.load(self.root, "edited")

    def test_record_shape_is_validated(self) -> None:
        path = write_measurement(self.root, "shape", "1.0.0")
        value = json.loads(path.read_text(encoding="utf-8"))
        for broken, pattern in (
            ({**value, "extra": 1}, "extra: unknown field"),
            ({**value, "delta": {"pssMB": 1}}, "delta: expected exactly"),
            ({**value, "baseline": "kairos"}, "baseline: expected 'orpheus'"),
            ({**value, "version": "one"}, "version: expected"),
            ({**value, "id": "other"}, "id: must equal the file name"),
        ):
            path.write_text(json.dumps(broken), encoding="utf-8")
            with self.assertRaisesRegex(MeasurementError, pattern):
                measurements.load(self.root, "shape")

    def test_problems_for_missing_stale_newer_and_leftovers(self) -> None:
        self.assertEqual(measurements.problems("subshells/x", "1.0.0", None, required=False), [])
        # contributors cannot measure, so a missing or older record is pending, never a problem
        pending: list[str] = []
        self.assertEqual(measurements.problems("subshells/x", "1.0.0", None, required=True, warnings=pending), [])
        self.assertRegex(pending[0], "measurement pending for subshells/x 1.0.0; the Store measures it.*nothing to do here")
        record = json.loads(write_measurement(self.root, "x", "1.0.0").read_text())
        self.assertEqual(measurements.problems("subshells/x", "1.0.0", record, required=True), [])
        pending = []
        self.assertEqual(measurements.problems("subshells/x", "1.0.1", record, required=True, warnings=pending), [])
        self.assertRegex(pending[0], r"measurement pending for subshells/x 1.0.1.*\(last measured 1.0.0\)")
        self.assertNotRegex(pending[0], "measure.py")
        self.assertRegex(measurements.problems("subshells/x", "0.9.0", record, required=True)[0], "newer than its version 0.9.0")
        self.assertRegex(measurements.problems("subshells/x", "1.0.0-rc.1", record, required=True)[0], "newer than")
        leaked = json.loads(write_measurement(self.root, "x", "1.0.0", leftovers=["bluetoothctl show"]).read_text())
        self.assertRegex(measurements.problems("subshells/x", "1.0.0", leaked, required=True)[0], "left processes running.*bluetoothctl show")

    def test_only_full_lab_runs_are_accepted_as_records(self) -> None:
        path = write_measurement(self.root, "lab", "1.0.0", pssMB=20)
        value = json.loads(path.read_text(encoding="utf-8"))
        # A busy desktop and short windows gave Valentines a baseline of thousands of wakeups,
        # so every delta came out negative and it was published as light.
        short = {"settleSeconds": 20.0, "sampleSeconds": 20.0, "lingerSeconds": 5.0}
        hand_edit = {**value, "delta": {**value["delta"], "pssMB": 2.0}}
        for broken, pattern in (
            ({**value, "window": short}, "window: not a lab run"),
            ({key: value[key] for key in value if key != "window"}, "window: not a lab run"),
            ({key: value[key] for key in value if key != "absolute"}, "absolute: expected"),
            (hand_edit, "delta: does not follow from absolute"),
        ):
            path.write_text(json.dumps(broken), encoding="utf-8")
            with self.assertRaisesRegex(MeasurementError, pattern):
                measurements.load(self.root, "lab")
        path.write_text(json.dumps(value), encoding="utf-8")
        self.assertEqual(measurements.load(self.root, "lab"), value)

    def test_committed_records_are_all_lab_runs(self) -> None:
        for path in sorted((REPO_ROOT / measurements.DIRECTORY).glob("*.json")):
            with self.subTest(path.name):
                measurements.load(REPO_ROOT, path.stem)


class MeasureSampleTests(unittest.TestCase):
    def test_summarize_counts_processes_alive_for_the_whole_window(self) -> None:
        shell, helper, transient = (100, 5), (200, 9), (300, 50)
        start = measure.Snapshot(
            ticks={shell: 1000, helper: 10}, switches={shell: 5000, helper: 100},
            pss_kb={shell: 300000, helper: 2048}, gpu_kb={"7": 200000},
        )
        end = measure.Snapshot(
            ticks={shell: 1006, helper: 10, transient: 3}, switches={shell: 5600, helper: 160, transient: 9},
            pss_kb={shell: 301000, helper: 2048, transient: 4096}, gpu_kb={"7": 204800, "8": 1024},
        )
        metrics = measure.summarize(start, end, elapsed=60.0, launches=3, unseen=1)
        self.assertEqual(metrics["pssMB"], round((301000 + 2048) / 1024, 1))
        self.assertEqual(metrics["gpuMB"], round((204800 + 1024) / 1024, 1))
        self.assertAlmostEqual(metrics["cpuPct"], round(6 / measure.HZ / 60 * 100, 3))
        self.assertEqual(metrics["wakeupsPerSec"], 11.0)
        self.assertEqual(metrics["launchesPerMin"], 3.0)
        self.assertEqual(metrics["processes"], 2)
        self.assertEqual(metrics["unseenPidsPerMin"], 1.0)

    def test_record_written_from_summarized_samples(self) -> None:
        def shot(pss_kb: int, ticks: int, switches: int) -> measure.Snapshot:
            return measure.Snapshot(ticks={(1, 1): ticks}, switches={(1, 1): switches}, pss_kb={(1, 1): pss_kb}, gpu_kb={"1": 240 * 1024})

        baseline = measure.summarize(shot(292 * 1024, 0, 0), shot(292 * 1024, 6, 498), 60.0, 0, 0)
        item = measure.summarize(shot(350 * 1024, 0, 0), shot(350 * 1024, 24, 900), 60.0, 12, 0)
        with tempfile.TemporaryDirectory() as temp:
            value = measurements.record(
                item_id="poll-bar", version="2.0.0", measured_at=datetime(2026, 11, 7, tzinfo=timezone.utc), ryoku="v2.0.0",
                machine=MACHINE, item=item, baseline=baseline, leftovers=["sh -c sleep 600"], window={"sampleSeconds": 60},
            )
            path = measurements.write_record(Path(temp), value)
            written = json.loads(path.read_text())
        self.assertEqual(written["delta"]["pssMB"], 58.0)
        self.assertEqual(written["delta"]["launchesPerMin"], 12.0)
        self.assertEqual(written["tier"], "heavy")
        self.assertEqual(written["leftoverProcesses"], ["sh -c sleep 600"])

    def test_leftovers_need_the_same_start_time(self) -> None:
        alive = {10: measure.Stat(10, 1, 0, 500), 11: measure.Stat(11, 1, 0, 999)}
        owned = {(10, 500), (11, 600), (12, 700)}
        self.assertEqual(measure.leftovers(owned, alive, lambda pid: f"cmd {pid}"), ["cmd 10"])

    def test_launch_counter_walks_new_pids_across_wrap(self) -> None:
        counter = measure.LaunchCounter.__new__(measure.LaunchCounter)
        counter.pid_max = 100
        counter.last = 97
        self.assertEqual(counter._new_pids(99), [98, 99])
        self.assertEqual(counter._new_pids(2), [98, 99, 100, 1, 2])

    def test_shell_and_daemon_command_lines(self) -> None:
        self.assertTrue(measure.is_shell(["qs", "-c", "shell"]))
        self.assertTrue(measure.is_shell(["/usr/bin/qs", "-c", "shell", "-n"]))
        self.assertFalse(measure.is_shell(["qs", "-c", "hub"]))
        self.assertTrue(measure.is_daemon(["/usr/bin/ryoku-shell", "daemon"]))
        self.assertFalse(measure.is_daemon(["ryoku-shell", "barstyle", "x"]))

    def test_measure_widget_on_orpheus_and_restore_after_failure(self) -> None:
        widget = {"id": "clock", "componentsOnly": True, "inUse": True, "prepared": True,
                  "provides": {"desktopWidgets": [{"roster": [{"prefix": "retroClock"}]}]}}
        index = {"active": "orpheus", "items": [widget]}
        self.assertTrue(measure.active_and_in_use(index, "clock"))
        self.assertFalse(measure.active_and_in_use(index | {"active": "other"}, "clock"))
        self.assertFalse(measure.active_and_in_use(index | {"items": [widget | {"prepared": False}]}, "clock"))
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "widgets.json"
            saved = '{"contributed":{"otherEnabled":true}}'
            path.write_text(saved)
            with mock.patch.object(measure, "in_container", return_value=True), mock.patch.object(measure, "run") as run:
                run.return_value.returncode = 0
                with self.assertRaisesRegex(RuntimeError, "sample failed"), measure.enable_component(widget, path.parent):
                    self.assertEqual(json.loads(path.read_text())["contributed"], {"otherEnabled": True, "retroClockEnabled": True})
                    raise RuntimeError("sample failed")
                self.assertEqual(path.read_text(), saved)
                self.assertEqual(run.call_count, 2)
            with (mock.patch.object(measure, "in_container", return_value=False),
                  self.assertRaises(RuntimeError), measure.enable_component(widget, path.parent)):
                self.fail("must never write the host widget config")
            self.assertEqual(path.read_text(), saved)

    def test_measure_standalone_dock_on_orpheus_and_restore_settings(self) -> None:
        dock = {"id": "dock-store-id", "componentsOnly": True, "inUse": True, "prepared": True,
                "provides": {"dock": [{"id": "pill-dock"}]}}
        index = {"active": "orpheus", "items": [dock]}
        self.assertTrue(measure.active_and_in_use(index, "dock-store-id"))
        self.assertFalse(measure.active_and_in_use(index | {"active": "other"}, "dock-store-id"))
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "shell.json"
            saved = '{"dock":{"enabled":false,"design":"ryoku","edgeGap":0}}'
            path.write_text(saved)
            with mock.patch.object(measure, "in_container", return_value=True), mock.patch.object(measure, "run") as run:
                run.return_value.returncode = 0
                with self.assertRaisesRegex(RuntimeError, "sample failed"), measure.enable_component(dock, path.parent):
                    self.assertEqual(json.loads(path.read_text())["dock"], {"enabled": True, "design": "pill-dock", "edgeGap": 0})
                    raise RuntimeError("sample failed")
                self.assertEqual(path.read_text(), saved)
                self.assertEqual(run.call_count, 2)

    def test_active_and_in_use(self) -> None:
        index = {"active": "sumi", "items": [{"id": "sumi", "inUse": True}, {"id": "obi", "inUse": False}]}
        self.assertTrue(measure.active_and_in_use(index, "sumi"))
        self.assertFalse(measure.active_and_in_use(index, "obi"))
        self.assertFalse(measure.active_and_in_use({"active": "sumi", "items": []}, "sumi"))


class RegistryTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        shutil.copytree(REPO_ROOT / "schema", self.root / "schema")
        for category in ("subshells",):
            (self.root / category).mkdir()
        self.item = scaffold(self.root, "thin-bar")
        toml = self.item / "item.toml"
        # Not an independent bar, so its registry metadata carries only the measurement.
        toml.write_text(toml.read_text().replace('listed = false\n', '').replace('standaloneBar = true\n', ''))
        preset = self.item / "data/presets/thin-bar-default.json"
        value = json.loads(preset.read_text())
        del value["components"]["bar"]
        preset.write_text(json.dumps(value))

    def tearDown(self) -> None:
        self.temp.cleanup()

    def row(self) -> dict:
        notes: list[str] = []
        registry = generate_category(self.root, "subshells", notes)[self.root / "subshells/registry.json"]
        self.notes = notes
        return json.loads(registry)["subshells"][0]

    def test_current_measurement_becomes_registry_metadata(self) -> None:
        write_measurement(self.root, "thin-bar", "0.1.0", pssMB=12, cpuPct=0.05)
        row = self.row()
        self.assertEqual(row["metadata"], {
            "resourceTier": "light",
            "resourceDelta": {"pssMB": 12.0, "gpuMB": 0.0, "cpuPct": 0.05, "wakeupsPerSec": 0.0, "launchesPerMin": 0.0},
        })
        self.assertEqual(self.notes, [])
        build(self.root, [], check=False)
        self.assertEqual(build(self.root, [], check=True), [])

    def test_missing_or_stale_measurement_is_pending_and_passes_check(self) -> None:
        # A contributor on any distro gets through: the item is listed without a tier until the lab measures it.
        self.assertNotIn("metadata", self.row())
        self.assertEqual(self.notes, [])
        notes: list[str] = []
        build(self.root, [], check=False, notes=notes)
        self.assertEqual(len(notes), 1)
        self.assertRegex(notes[0], "measurement pending for subshells/thin-bar 0.1.0")
        notes = []
        self.assertEqual(build(self.root, [], check=True, notes=notes), [])
        self.assertRegex(notes[0], "measurement pending for subshells/thin-bar 0.1.0")
        write_measurement(self.root, "thin-bar", "0.0.9")
        self.assertNotIn("metadata", self.row())
        build(self.root, [], check=False)
        notes = []
        self.assertEqual(build(self.root, [], check=True, notes=notes), [])
        self.assertRegex(notes[0], r"pending for subshells/thin-bar 0.1.0.*\(last measured 0.0.9\)")

    def test_item_with_its_own_repo_is_pending_too(self) -> None:
        # A community item from `ryostore submit` goes stable only once measured, so the lab's list names it.
        toml = self.item / "item.toml"
        toml.write_text(toml.read_text().replace("\npreview =", '\nrepo = "https://github.com/someone/ryoku-subshell-thin-bar"\nryoku = "2.0"\npreview =', 1))
        write_measurement(self.root, "thin-bar", "0.0.9")
        build(self.root, [], check=False)
        notes: list[str] = []
        self.assertEqual(build(self.root, [], check=True, notes=notes), [])
        self.assertEqual(len(notes), 1)
        self.assertRegex(notes[0], r"measurement pending for subshells/thin-bar 0.1.0.*\(last measured 0.0.9\)")

    def test_unlisted_and_paused_items_need_no_measurement(self) -> None:
        toml = self.item / "item.toml"
        original = toml.read_text()
        toml.write_text(original.replace("\npreview =", "\nlisted = false\npreview =", 1))
        build(self.root, [], check=False)
        self.assertEqual(build(self.root, [], check=True), [])
        toml.write_text(original.replace("\npreview =", '\ndownloadPaused = true\ndownloadPauseReason = "Later."\npreview =', 1))
        build(self.root, [], check=False)
        self.assertEqual(build(self.root, [], check=True), [])

    def test_paused_candidate_keeps_historical_measurement_without_resource_metadata(self) -> None:
        toml = self.item / "item.toml"
        toml.write_text(toml.read_text().replace("\npreview =", '\ndownloadPaused = true\ndownloadPauseReason = "Awaiting measurements."\npreview =', 1))
        path = write_measurement(self.root, "thin-bar", "0.0.9")
        original = path.read_bytes()
        build(self.root, [], check=False)
        notes: list[str] = []
        self.assertEqual(build(self.root, [], check=True, notes=notes), [])
        row = json.loads((self.root / "subshells/registry.json").read_text())["subshells"][0]
        self.assertTrue(row["downloadPaused"])
        self.assertNotIn("resourceTier", row.get("metadata", {}))
        self.assertNotIn("resourceDelta", row.get("metadata", {}))
        self.assertEqual(len(notes), 1)
        self.assertRegex(notes[0], "older than its version 0.1.0.*historical")
        self.assertEqual(path.read_bytes(), original)

    def test_unlisted_candidate_keeps_historical_measurement(self) -> None:
        toml = self.item / "item.toml"
        toml.write_text(toml.read_text().replace("\npreview =", "\nlisted = false\npreview =", 1))
        path = write_measurement(self.root, "thin-bar", "0.0.9")
        original = path.read_bytes()
        build(self.root, [], check=False)
        notes: list[str] = []
        self.assertEqual(build(self.root, [], check=True, notes=notes), [])
        self.assertEqual(json.loads((self.root / "subshells/registry.json").read_text())["subshells"], [])
        self.assertEqual(len(notes), 1)
        self.assertRegex(notes[0], "older than its version 0.1.0.*historical")
        self.assertEqual(path.read_bytes(), original)

    def test_unpausing_without_a_current_measurement_lists_it_without_a_tier(self) -> None:
        toml = self.item / "item.toml"
        original = toml.read_text()
        toml.write_text(original.replace("\npreview =", '\ndownloadPaused = true\ndownloadPauseReason = "Awaiting measurements."\npreview =', 1))
        write_measurement(self.root, "thin-bar", "0.0.9")
        build(self.root, [], check=False)
        toml.write_text(original)
        build(self.root, [], check=False)
        notes: list[str] = []
        self.assertEqual(build(self.root, [], check=True, notes=notes), [])
        self.assertRegex(notes[0], "measurement pending")
        self.assertNotIn("metadata", self.row())
        write_measurement(self.root, "thin-bar", "0.1.0")
        build(self.root, [], check=False)
        notes = []
        self.assertEqual(build(self.root, [], check=True, notes=notes), [])
        self.assertEqual(notes, [])
        self.assertEqual(self.row()["metadata"]["resourceTier"], "light")

    def test_optional_measurements_still_reject_future_versions_and_leftovers(self) -> None:
        toml = self.item / "item.toml"
        original = toml.read_text()
        for state in ('listed = false', 'downloadPaused = true\ndownloadPauseReason = "Later."'):
            toml.write_text(original.replace("\npreview =", f"\n{state}\npreview =", 1))
            for version, leftovers, pattern in (
                ("0.2.0", [], "newer than its version 0.1.0"),
                ("0.0.9", ["sleep 60"], "left processes running.*sleep 60"),
            ):
                with self.subTest(state=state, version=version):
                    write_measurement(self.root, "thin-bar", version, leftovers=leftovers)
                    build(self.root, [], check=False)
                    with self.assertRaisesRegex(CatalogueError, pattern):
                        build(self.root, [], check=True)

    def test_paused_candidate_still_rejects_stale_generated_files(self) -> None:
        toml = self.item / "item.toml"
        toml.write_text(toml.read_text().replace("\npreview =", '\ndownloadPaused = true\ndownloadPauseReason = "Later."\npreview =', 1))
        write_measurement(self.root, "thin-bar", "0.0.9")
        build(self.root, [], check=False)
        (self.item / "manifest.json").write_text("{}\n")
        with self.assertRaisesRegex(CatalogueError, "manifest.json: generated file is stale"):
            build(self.root, [], check=True)

    def test_orphan_and_leaking_records_fail(self) -> None:
        write_measurement(self.root, "thin-bar", "0.1.0")
        write_measurement(self.root, "gone-bar", "1.0.0")
        with self.assertRaisesRegex(CatalogueError, "measurements/gone-bar.json: no subshell 'gone-bar'"):
            build(self.root, [], check=False)
        (self.root / "measurements/gone-bar.json").unlink()
        write_measurement(self.root, "thin-bar", "0.1.0", leftovers=["bluetoothctl show"])
        build(self.root, [], check=False)
        with self.assertRaisesRegex(CatalogueError, "left processes running after it was switched away from: bluetoothctl show"):
            build(self.root, [], check=True)


if __name__ == "__main__":
    unittest.main()
