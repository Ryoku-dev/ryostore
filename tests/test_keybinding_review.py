import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.keybindings import RESERVED, binding_inventory
from ryostore_tools.keybinding_review import contribution_problems, render_ledger
from ryostore_tools.upstream.repository import git


class ContributionTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        git(self.root, "init", "-b", "main")
        git(self.root, "config", "user.name", "Contributor")
        git(self.root, "config", "user.email", "contributor@example.test")
        (self.root / "README.md").write_text("Catalogue")
        self.commit()
        self.base = git(self.root, "rev-parse", "HEAD").stdout.strip()
        self.item = self.root / "subshells/new-shell"
        (self.item / "data").mkdir(parents=True)
        (self.item / "item.toml").write_text('id = "new-shell"\n')

    def tearDown(self):
        self.temp.cleanup()

    def commit(self):
        git(self.root, "add", "--all")
        git(self.root, "commit", "-m", "Contribution")

    def ledger(self):
        return {"schema": 1, "sources": [], "bindings": [dict(id=v["id"], chord=k, command=v["command"], status="platform", reason="Ryoku owns this action") for k, v in RESERVED.items()]}

    def write(self, ledger, announce=True):
        (self.item / "data/keybindings.json").write_text(json.dumps(ledger))
        if announce:
            (self.item / "data/KEYBINDINGS.md").write_text(render_ledger(ledger))
        self.commit()

    def test_new_subshell_cannot_omit_porting_contract(self):
        self.commit()
        self.assertIn("add data/keybindings.json", " ".join(contribution_problems(self.root, self.base)))

    def test_new_shell_with_platform_routes_and_announcement_passes(self):
        self.write(self.ledger())
        self.assertEqual(contribution_problems(self.root, self.base), [])

    def test_missing_announcement_is_rejected(self):
        self.write(self.ledger(), announce=False)
        self.assertIn("announce shortcuts", " ".join(contribution_problems(self.root, self.base)))

    def test_new_global_shortcut_requires_complete_inventory(self):
        (self.item / "qml").mkdir()
        (self.item / "qml/Main.qml").write_text('GlobalShortcut { name: "private" }\n')
        self.write(self.ledger())
        self.assertIn("inventory and port", " ".join(contribution_problems(self.root, self.base)))

    def test_ledger_cannot_hide_a_reserved_literal_in_qml(self):
        import hashlib
        (self.item / "qml").mkdir()
        content = b'Shortcut { sequence: "Meta+W"; onActivated: launchPrivatePicker() }\n'
        (self.item / "qml/Main.qml").write_bytes(content)
        ledger = self.ledger()
        inventory = binding_inventory("qml/Main.qml", content)
        ledger["sources"] = [{"path": "qml/Main.qml", "sha256": hashlib.sha256(content).hexdigest(), "inventory": inventory}]
        for row in inventory:
            ledger["bindings"].append({"id": "private-" + row["id"], "sourceId": row["id"], "chord": "", "command": ["private-picker"], "status": "ported", "reason": "Private action"})
        self.write(ledger)
        self.assertIn("reserved", " ".join(contribution_problems(self.root, self.base)).lower())


if __name__ == "__main__":
    unittest.main()
