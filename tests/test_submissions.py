from __future__ import annotations

from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))

from ryostore_tools.submissions import evaluate


HEAD = "a" * 40
BODY = f"""## Classification
community

## Community benefit
A configurable clock for people using multiple time zones, with no personal account required.

## Distinctiveness
The existing clocks lack a searchable time-zone comparison; this adds that workflow.

## Default replacement
None. This is an optional independent widget.

## Screenshots
![desktop](https://github.com/user-attachments/assets/one)
![settings](https://github.com/user-attachments/assets/two)
![search](https://github.com/user-attachments/assets/three)
![light](https://github.com/user-attachments/assets/four)

## Machine testing
Commit: {HEAD}
Machine: Ryoku v2 Hyperion, niri, two displays, Qt 6.12.
Commands: Native load/show/hide/unload, mixed selection, restore and removal.
Results: Passed with no residual windows, processes or settings changes.
Evidence: https://github.com/user-attachments/files/123/native-log.txt
Tester: @contributor
Reviewer: @independent

## Settings impact
Mode: none
Disclosure: Only private preferences are written; no system or other app settings change.
Uninstall: Remove through Store; only this item's owned files are removed.

## Content declaration
Adult content: no
Extreme hate content: none
"""


class SubmissionTests(unittest.TestCase):
    def check(self, body=BODY, **kwargs):
        return evaluate(body, HEAD, "contributor", ["subshells/clock/qml/Main.qml"], **kwargs)

    def test_complete_community_submission_passes_structural_checks(self):
        decision = self.check()
        self.assertEqual(decision.problems, ())
        self.assertEqual(decision.origin, "community")
        self.assertEqual(decision.products, ("subshells/clock",))

    def test_three_screenshots_are_insufficient(self):
        result = self.check(BODY.replace("![light](https://github.com/user-attachments/assets/four)", ""))
        self.assertTrue(any("four" in problem for problem in result.problems))

    def test_duplicate_images_and_hidden_examples_do_not_pad_the_count(self):
        for body, identities in (
            (BODY.replace("assets/four", "assets/three"), None),
            (BODY.replace("![light]", "<!-- ![light]").replace("assets/four)", "assets/four) -->"), None),
            (BODY.replace("![light](https://github.com/user-attachments/assets/four)", "```\n![light](https://github.com/user-attachments/assets/four)\n```"), None),
            (BODY, {f"https://github.com/user-attachments/assets/{name}": "same-bytes" for name in ("one", "two", "three", "four")}),
        ):
            with self.subTest(body=body, identities=identities):
                self.assertTrue(any("four" in p for p in self.check(body, screenshot_ids=identities).problems))

    def test_current_commit_and_independent_machine_review_are_required(self):
        for old, new, expected in (
            (HEAD, "b" * 40, "current commit"),
            ("Reviewer: @independent", "Reviewer: @contributor", "independent"),
            ("Evidence: https://github.com/user-attachments/files/123/native-log.txt", "Evidence: TODO", "Evidence"),
        ):
            with self.subTest(expected=expected):
                self.assertTrue(any(expected in p for p in self.check(BODY.replace(old, new)).problems))

    def test_forced_or_undisclosed_settings_overrides_fail(self):
        self.assertTrue(any("opt-in" in p for p in self.check(BODY.replace("Mode: none", "Mode: forced")).problems))
        incomplete = BODY.replace("Mode: none", "Mode: opt-in")
        result = self.check(incomplete)
        for field in ("Paths", "Toggle", "Restore", "Cleanup"):
            self.assertTrue(any(field in p for p in result.problems), field)
        complete = incomplete.replace("Mode: opt-in", "Mode: opt-in\nPaths: shell.json clock.enabled\nToggle: Settings > Clock > Enable, off by default.\nRestore: Restore previous settings in Clock options.\nCleanup: Remove private data with Clean up in Clock options.")
        self.assertEqual(self.check(complete).problems, ())

    def test_official_origin_and_metadata_promotion_require_authorization(self):
        body = BODY.replace("\ncommunity\n", "\nofficial\n")
        self.assertTrue(any("Official" in p for p in self.check(body).problems))
        allowed = self.check(body, official_allowed=True)
        self.assertEqual(allowed.origin, "official")
        self.assertEqual(allowed.problems, ())
        self.assertTrue(any("official" in p for p in self.check(official_promotions=("subshells/clock",)).problems))

    def test_adult_declaration_rejects_but_hate_concerns_require_review(self):
        adult = self.check(BODY.replace("Adult content: no", "Adult content: yes"))
        self.assertTrue(adult.adult)
        self.assertTrue(adult.problems)
        sensitive = self.check(BODY.replace("Extreme hate content: none", "Extreme hate content: review"))
        self.assertTrue(sensitive.sensitive)
        self.assertFalse(sensitive.adult)
        self.assertEqual(sensitive.problems, ())

    def test_any_visible_affirmative_adult_declaration_is_rejected(self):
        for value in ("Yes", "`yes`", "yes (restricted pack)", "no\nAdult content: yes\nAdult content: no"):
            with self.subTest(value=value):
                self.assertTrue(self.check(BODY.replace("Adult content: no", "Adult content: " + value)).adult)
        self.assertTrue(self.check(BODY.replace("Adult content: no", "Adult content : yes")).adult)
        self.assertTrue(self.check(BODY.replace("Adult content: no", "Adult content: yes") + "\n## Content declaration\nAdult content: no\nExtreme hate content: none\n").adult)

    def test_missing_or_ambiguous_declarations_fail_closed(self):
        for body in (
            BODY.replace("Adult content: no", ""),
            BODY + "\n## Content declaration\nAdult content: yes\n",
            BODY.replace("Adult content: no", "Adult content: no\nAdult content: yes"),
        ):
            self.assertTrue(self.check(body).problems)

    def test_docs_only_changes_need_classification_and_content_declaration(self):
        body = "## Classification\ncommunity\n## Content declaration\nAdult content: no\nExtreme hate content: none\n"
        result = evaluate(body, HEAD, "contributor", ["docs/items.md", "tools/build.py"])
        self.assertEqual(result.problems, ())
        self.assertEqual(result.products, ())
        mixed = evaluate(body, HEAD, "contributor", ["docs/items.md", "subshells/clock/README.md"])
        self.assertTrue(mixed.products)
        self.assertTrue(mixed.problems)

    def test_reserved_customization_content_is_not_silently_installable(self):
        result = evaluate(BODY, HEAD, "contributor", ["customization/desktop-widgets/clock/Main.qml"])
        self.assertEqual(result.products, ("customization/desktop-widgets/clock",))
        self.assertTrue(any("category support" in p for p in result.problems))
        reserved = evaluate("## Classification\ncommunity\n## Content declaration\nAdult content: no\nExtreme hate content: none\n", HEAD, "contributor", ["customization/desktop-widgets/.gitkeep"])
        self.assertEqual(reserved.products, ())

    def test_measurement_only_changes_require_product_evidence(self):
        body = "## Classification\ncommunity\n## Content declaration\nAdult content: no\nExtreme hate content: none\n"
        result = evaluate(body, HEAD, "contributor", ["measurements/clock.json"])
        self.assertEqual(result.products, ("subshells/clock",))
        self.assertTrue(result.problems)


if __name__ == "__main__":
    unittest.main()
