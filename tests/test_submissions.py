from __future__ import annotations

from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))

from ryostore_tools.submissions import evaluate


HEAD = "a" * 40
COMMIT = "d" * 40
REPO = "https://github.com/contributor/ryoku-widget-clock"
TITLE = "[ryoku-widget] Clock 1.0.0"
BODY = f"""## Classification
community

## Repo
{REPO}
Commit: {COMMIT}

## What it does
A clock that puts several time zones side by side and finds a city as you type.

## Previews
![desktop](https://github.com/user-attachments/assets/one)
![settings](https://github.com/user-attachments/assets/two)
![search](https://github.com/user-attachments/assets/three)
![light](https://github.com/user-attachments/assets/four)
![dark](https://github.com/user-attachments/assets/five)

## What it touches
Nothing outside its own folder.

## Tested
Ryoku: v2.0.0
Machine: niri, two displays
Result: Used for a day. No problems in the shell's log.

## Promises
- [x] I used this on my own machine before opening the pull request.
- [x] I will fix failing checks within a week.
- [x] I will update it when a new Ryoku version needs it.

## Content declaration
Adult content: no
Extreme hate content: none
"""


class SubmissionTests(unittest.TestCase):
    def check(self, body=BODY, **kwargs):
        options = {"title": TITLE, "repos": {"subshells/clock": REPO}} | kwargs
        return evaluate(body, HEAD, "contributor", ["subshells/clock/qml/Main.qml"], **options)

    def test_complete_community_submission_passes_structural_checks(self):
        decision = self.check()
        self.assertEqual(decision.problems, ())
        self.assertEqual(decision.origin, "community")
        self.assertEqual(decision.products, ("subshells/clock",))

    def test_four_previews_are_not_enough(self):
        result = self.check(BODY.replace("![dark](https://github.com/user-attachments/assets/five)", ""))
        self.assertTrue(any("at least 5" in problem for problem in result.problems))

    def test_duplicate_images_and_hidden_examples_do_not_pad_the_count(self):
        for body, identities in (
            (BODY.replace("assets/five", "assets/three"), None),
            (BODY.replace("![dark]", "<!-- ![dark]").replace("assets/five)", "assets/five) -->"), None),
            (BODY.replace("![dark](https://github.com/user-attachments/assets/five)", "```\n![dark](https://github.com/user-attachments/assets/five)\n```"), None),
            (BODY, {f"https://github.com/user-attachments/assets/{name}": "same-bytes" for name in ("one", "two", "three", "four", "five")}),
        ):
            with self.subTest(body=body, identities=identities):
                self.assertTrue(any("at least 5" in p for p in self.check(body, screenshot_ids=identities).problems))

    def test_every_addition_comes_from_its_own_repo(self):
        for change, expected in (
            ({"repos": {"subshells/clock": ""}}, "own repo"),
            ({"title": "Add my clock"}, "[ryoku-widget]"),
            ({"title": "[ryoku-subshell] Clock 1.0.0"}, "[ryoku-widget]"),
            ({"body": BODY.replace(REPO, REPO.replace("contributor", "someone"))}, "same link"),
            ({"body": BODY.replace(COMMIT, "main")}, "full commit"),
        ):
            with self.subTest(expected=expected, change=change):
                self.assertTrue(any(expected in p for p in self.check(**change).problems))

    def test_one_pull_request_adds_one_thing(self):
        repos = {"subshells/clock": REPO, "subshells/dock": REPO}
        result = evaluate(BODY, HEAD, "contributor", ["subshells/clock/item.toml", "subshells/dock/item.toml"], title=TITLE, repos=repos)
        self.assertTrue(any("one addition" in p for p in result.problems))

    def test_items_from_before_own_repos_name_the_tested_commit_instead(self):
        older = {"title": "[catalogue] Fix the clock", "repos": {"subshells/clock": None}}
        self.assertTrue(any("newest commit" in p for p in self.check(**older).problems))
        body = BODY.replace("Ryoku: v2.0.0", f"Commit: {HEAD}\nRyoku: v2.0.0")
        self.assertEqual(self.check(body, **older).problems, ())

    def test_what_it_touches_and_every_promise_are_needed(self):
        for old, new, expected in (
            ("Nothing outside its own folder.", "TODO", "What it touches"),
            ("- [x] I will fix", "- [ ] I will fix", "promises"),
            ("- [x] I will update it when a new Ryoku version needs it.\n", "", "promises"),
            ("Machine: niri, two displays", "Machine: TODO", "Machine"),
        ):
            with self.subTest(expected=expected, new=new):
                self.assertTrue(any(expected in p for p in self.check(BODY.replace(old, new)).problems))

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

    def test_products_live_in_one_folder_under_subshells(self):
        for path in ("customization/desktop-widgets/clock/Main.qml", "widgets/clock/item.toml"):
            with self.subTest(path=path):
                result = evaluate(BODY, HEAD, "contributor", [path])
                self.assertEqual(result.products, ())
                self.assertTrue(any("one folder" in p for p in result.problems))

    def test_measurement_only_changes_require_product_evidence(self):
        body = "## Classification\ncommunity\n## Content declaration\nAdult content: no\nExtreme hate content: none\n"
        result = evaluate(body, HEAD, "contributor", ["measurements/clock.json"])
        self.assertEqual(result.products, ("subshells/clock",))
        self.assertTrue(result.problems)


if __name__ == "__main__":
    unittest.main()
