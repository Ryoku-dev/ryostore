from __future__ import annotations

import base64
import json
import os
from pathlib import Path
import re
import sys
import tempfile
import tomllib
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))

import contribute
import new as new_item
import submissions as command
from ryostore_tools import bundles, rices, support
from ryostore_tools.catalogue import CatalogueError, build
from ryostore_tools.submissions import SUPPORT_LOOK, SUPPORT_REFUSED, evaluate
from ryostore_tools.support import LOOK, OK, REFUSED, judge, names, problem, prove
from ryostore_tools.upstream.github import GitHubError
from test_build import TreeTest, edit_toml
import test_submission_github as gate_tests
from test_submissions import HEAD

ROOT = Path(__file__).resolve().parent.parent
BASE, STORE, FORK = "b" * 40, "example/store", "ana/store"
LINK = {"service": "kofi", "page": "ana_draws"}
ITEM = {"id": "clock", "origin": "ryoku-original", "authors": ["Ana"], "repo": "https://github.com/ana/ryoku-subshell-clock", "shell": {}}


class RuleTests(unittest.TestCase):
    def refused(self, link, **item):
        return bool(problem(ITEM | {"support": link} | item))

    def test_both_services_and_no_link_at_all(self):
        self.assertEqual(problem(ITEM), "")
        self.assertFalse(self.refused(LINK))
        self.assertFalse(self.refused({"service": "buymeacoffee", "page": "Ana-Draws2"}))

    def test_only_a_service_we_know_and_a_page(self):
        for link in ("ana", None, {}, {"service": "kofi"}, LINK | {"url": "https://ko-fi.com/ana"}, LINK | {"service": "patreon"},
                     LINK | {"service": "Kofi"}, LINK | {"page": ["ana"]}, LINK | {"page": 12}):
            with self.subTest(link=link):
                self.assertTrue(self.refused(link))

    def test_a_page_is_a_plain_ascii_name(self):
        for page in ("", "a", "a" * 51, "ana/shop", "ana.b", "ana%2f", "ana?x=1", "ana#x", "ana:80", "ana b", "ana\n", "\nana", "-ana", "_ana",
                     "../ana", "https://ko-fi.com/ana", "ko-fi.com/ana", "@ana", "аna", "anä", "ana\u200b", "K\u212aofi", "a\u0661a"):
            with self.subTest(page=page):
                self.assertTrue(self.refused(LINK | {"page": page}))
        self.assertFalse(self.refused(LINK | {"page": "a" * 50}))

    def test_the_services_own_pages_are_refused_in_any_case(self):
        for page in ("shop", "Shop", "LOGIN", "home", "explore", "sign-up", "ko-fi", "www"):
            with self.subTest(page=page):
                self.assertTrue(self.refused(LINK | {"page": page}))
        self.assertEqual({name for name in support.RESERVED if name != name.lower() or not support.PAGE.fullmatch(name)}, set())

    def test_only_a_complete_original_subshell(self):
        self.assertTrue(self.refused(LINK, origin="upstream", upstream="https://github.com/x/y"))
        self.assertTrue(self.refused(LINK, upstream="https://github.com/x/y"))
        self.assertTrue(self.refused(LINK, porters=["Ana"]))
        self.assertTrue(self.refused(LINK, shell={"componentsOnly": True}))
        self.assertTrue(problem({key: value for key, value in ITEM.items() if key != "origin"} | {"support": LINK}))

    def test_the_schema_says_the_same(self):
        rule = json.loads((ROOT / "schema/item.schema.json").read_text())["properties"]["support"]
        self.assertEqual(rule["properties"]["service"]["enum"], list(support.HOSTS))
        self.assertEqual(rule["properties"]["page"]["pattern"], f"^{support.PAGE.pattern}$")
        self.assertIs(rule["additionalProperties"], False)


class BuildTests(TreeTest):
    def linked(self, item_id="paper", top='origin = "ryoku-original"'):
        item = self.tree.add("subshells", item_id)
        edit_toml(item, top, '[support]\nservice = "kofi"\npage = "ana_draws"\n')
        return item

    def links(self):
        build(self.root, [], check=False, notes=[])
        return json.loads((self.root / "support.json").read_text())

    def test_the_links_get_their_own_file_and_nothing_else_changes(self):
        self.linked()
        self.tree.add("subshells", "plain")
        self.assertEqual(self.links(), {"schema": 1, "subshells": {"paper": LINK}})
        for path in ("subshells/registry.json", "subshells/paper/manifest.json"):
            text = json.loads((self.root / path).read_text())
            text.pop("files", None)  # item.toml itself is listed there, by name and hash
            self.assertNotIn("support", json.dumps(text))
            self.assertNotIn("ana_draws", json.dumps(text))

    def test_the_file_is_there_without_links_and_leaves_out_unlisted_items(self):
        self.linked(top='origin = "ryoku-original"\nlisted = false')
        self.assertEqual(self.links(), {"schema": 1, "subshells": {}})

    def test_a_link_written_by_hand_is_stale(self):
        self.linked(top='origin = "ryoku-original"\nlisted = false')
        self.links()
        (self.root / "support.json").write_text(json.dumps({"schema": 1, "subshells": {"paper": LINK}}))
        with self.assertRaisesRegex(CatalogueError, "support.json: generated file is stale"):
            build(self.root, [], check=True)

    def test_a_port_fails_to_build(self):
        self.linked(top='upstream = "https://github.com/x/y"')
        self.assertFails("subshells", "item.toml:support: only for original work")

    def test_a_tracked_port_that_calls_itself_original_fails_to_build(self):
        item = self.linked()
        path = item / "data/upstream/integration.json"
        path.parent.mkdir(parents=True)
        path.write_text(json.dumps(new_item.integration("x/y", "main", "a" * 40)))
        self.assertFails("subshells", "item.toml:support: only for original work")

    def test_rices_and_bundles_refuse_the_field(self):
        self.assertNotIn("support", rices.FIELDS)
        self.assertNotIn("support", (*bundles.TEXT, "packageManagers", "choices"))


class SubmitTests(unittest.TestCase):
    def test_submit_sends_the_link_and_takes_a_removed_one_out(self):
        for link, before, after in ((LINK, {"bobs": LINK}, {"bobs": LINK, "clock": LINK}), (None, {"bobs": LINK, "clock": LINK}, {"bobs": LINK})):
            with self.subTest(link=link), tempfile.TemporaryDirectory() as directory:
                tree, real = Path(directory), contribute.run
                contribute.write_json(tree / "subshells/registry.json", {"schema": 1, "subshells": []})
                contribute.write_json(tree / "support.json", {"schema": 1, "subshells": before})
                real("git", "init", "-q", cwd=tree)
                (tree / "subshells/clock").mkdir()
                (tree / "subshells/clock/item.toml").write_text(toml(link))

                def run(*args, **options):
                    if args[0] == "gh":
                        return '{"id": 1}'
                    return "" if "push" in args else real(*args, **options)

                with patch.object(contribute, "run", run):
                    contribute.push(tree, "ana", "subshells", "clock", {"id": "clock"}, "clock", "[ryoku-subshell] Clock")
                sent = json.loads(real("git", "show", "HEAD:support.json", cwd=tree))
                self.assertEqual(sent, {"schema": 1, "subshells": after})


class TemplateTests(unittest.TestCase):
    def test_the_example_is_a_comment_and_only_where_a_link_is_allowed(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "templates").symlink_to(ROOT / "templates")
            whole = (new_item.scaffold(root, "subshell", "paper") / "item.toml").read_text()
            self.assertNotIn("support", tomllib.loads(whole))
            example = "\n".join(line[2:] for line in whole.splitlines() if re.match(r"# (\[support\]|service|page)", line))
            self.assertEqual(problem(ITEM | tomllib.loads(example)), "")
            dock = (new_item.scaffold(root, "subshell", "ink", only="dock") / "item.toml").read_text()
            port = (new_item.scaffold(root, "subshell", "copy", upstream="x/y", revision="a" * 40) / "item.toml").read_text()
            for text in (dock, port, (ROOT / "templates/widget/item.toml").read_text()):
                self.assertNotIn("Ko-fi", text)
                self.assertNotIn("[support]", text)
                tomllib.loads(text)


class NamesTests(unittest.TestCase):
    def test_the_address_of_exactly_this_page(self):
        for text in ("ko-fi.com/ana", "https://ko-fi.com/ana", "http://www.Ko-Fi.com/ANA/", "tips: https://ko-fi.com/ana.", "[x](https://ko-fi.com/ana)",
                     "https://ko-fi.com/ana?ref=x", '<a href="https://ko-fi.com/ana">'):
            with self.subTest(text=text):
                self.assertTrue(names(text, "kofi", "ana"))

    def test_nothing_that_only_looks_like_it(self):
        for text in ("", "ana", "ko-fi.com/", "ko-fi.com/anabel", "ko-fi.com/ana-b", "ko-fi.com/ana_b", "ko-fi.com/ana%62", "ko-fi.com/ana.evil",
                     "evilko-fi.com/ana", "x.ko-fi.com/ana", "ko-fi.com.evil.org/ana", "https://evil.org/ko-fi.com/ana", "https://a@ko-fi.com/ana",
                     "ko-fiXcom/ana", "buymeacoffee.com/ana", "\u212ao-fi.com/ana"):
            with self.subTest(text=text):
                self.assertFalse(names(text, "kofi", "ana"))


class Profiles:
    """GitHub's answers by path; everything else is a 404."""

    def __init__(self, **answers):
        self.calls = []
        self.answers = {"/users/ana": {"login": "ana", "blog": "", "bio": None}, "/users/ana/social_accounts": []}
        self.answers |= {path.replace("__", "/"): value for path, value in answers.items()}

    def file(self, path, text, account="ana"):
        self.answers[path] = {"type": "file", "encoding": "base64", "size": len(text), "html_url": f"https://github.com/{account}/x",
                              "content": base64.b64encode(text.encode()).decode()}
        return self

    def request(self, method, path, value=None):
        self.calls.append((method, path))
        answer = self.answers.get(path.split("?ref=")[0], GitHubError(method, path, 404, "Not Found"))
        if isinstance(answer, Exception):
            raise answer
        return answer


class ProofTests(unittest.TestCase):
    PLACES = ("/repos/ana/ana/readme", "/repos/ana/ana/contents/.github/FUNDING.yml", "/repos/ana/.github/contents/.github/FUNDING.yml", "/repos/ana/.github/contents/FUNDING.yml")

    def proof(self, api):
        return prove(api, "ana", **LINK)

    def test_every_place_of_the_profile_can_name_the_page(self):
        address = "https://ko-fi.com/ana_draws"
        for answers in ({"/users/ana": {"login": "Ana", "blog": address}}, {"/users/ana": {"login": "ana", "bio": f"I draw. {address}"}},
                        {"/users/ana/social_accounts": [{"provider": "generic", "url": address}]}):
            api = Profiles()
            api.answers |= answers
            self.assertEqual(self.proof(api), OK)
        for path in self.PLACES:
            with self.subTest(path=path):
                self.assertEqual(self.proof(Profiles().file(path, address)), OK)

    def test_funding_file_keys(self):
        for text, verdict in (("ko_fi: ana_draws\n", OK), ("github: x\nko_fi: 'Ana_Draws' # me\r\n", OK), ("custom: ['https://ko-fi.com/ana_draws']\n", OK),
                              ("ko_fi: ana_draws2\n", REFUSED), ("buy_me_a_coffee: ana_draws\n", REFUSED), ("# ko_fi: ana_draws\n", REFUSED), ("patreon: ana_draws\n", REFUSED)):
            with self.subTest(text=text):
                self.assertEqual(self.proof(Profiles().file(self.PLACES[1], text)), verdict)

    def test_a_profile_that_names_no_page_or_another_one_is_refused(self):
        self.assertEqual(self.proof(Profiles()), REFUSED)
        self.assertEqual(self.proof(Profiles().file(self.PLACES[0], "https://ko-fi.com/ana")), REFUSED)

    def test_no_answer_is_never_a_yes_or_a_no(self):
        broken = (GitHubError("GET", "/x", 403, "rate limit"), GitHubError("GET", "/x", 500, "down"), TimeoutError(), OSError("no network"), ValueError("not JSON"))
        for path in ("/users/ana", "/users/ana/social_accounts", *self.PLACES):
            for error in broken:
                with self.subTest(path=path, error=error):
                    api = Profiles()
                    api.answers[path] = error
                    self.assertEqual(self.proof(api), LOOK)

    def test_an_odd_answer_is_no_answer(self):
        for path, answer in (("/users/ana", {}), ("/users/ana", GitHubError("GET", "/x", 404, "gone")), ("/users/ana/social_accounts", {"message": "?"}),
                             (self.PLACES[0], []), (self.PLACES[0], {"type": "file", "encoding": "none", "content": "", "html_url": "https://github.com/ana/ana"})):
            with self.subTest(path=path, answer=answer):
                api = Profiles()
                api.answers[path] = answer
                self.assertEqual(self.proof(api), LOOK)

    def test_a_renamed_repo_of_someone_else_proves_nothing(self):
        self.assertEqual(self.proof(Profiles().file(self.PLACES[0], "https://ko-fi.com/ana_draws", account="eve")), LOOK)

    def test_only_the_accounts_own_places_are_read(self):
        api = Profiles()
        self.proof(api)
        self.assertEqual({method for method, _ in api.calls}, {"GET"})
        self.assertTrue(all(path.startswith(("/users/ana", "/repos/ana/")) for _, path in api.calls))


def toml(link=LINK, repo=ITEM["repo"], extra=""):
    text = 'id = "clock"\norigin = "ryoku-original"\nauthors = ["Ana"]\n' + (f'repo = "{repo}"\n' if repo else "") + extra + "[shell]\n"
    return text + (f'[support]\nservice = "{link["service"]}"\npage = "{link["page"]}"\n' if link else "")


class JudgeTests(unittest.TestCase):
    PATH = "subshells/clock/item.toml"

    def judge(self, head, base, author="ana", proven=True, links=None, before=None, files=None):
        api = Profiles()
        if proven:
            api.answers[f"/users/{author}"] = {"login": author, "blog": "https://ko-fi.com/ana_draws"}
        rows = files or [{"filename": self.PATH, "status": "modified"}]
        if links is not None:
            rows = [*rows, {"filename": "support.json", "status": "modified"}]
            api.file(f"/repos/{FORK}/contents/support.json", json.dumps(links))
        if before is not None:
            api.file(f"/repos/{STORE}/contents/support.json", json.dumps(before))
        api.answers[f"/repos/{STORE}/pulls/12"] = {"head": {"sha": HEAD, "repo": {"full_name": FORK}}, "base": {"sha": BASE}, "user": {"login": author}, "changed_files": len(rows)}
        api.answers[f"/repos/{STORE}/pulls/12/files?per_page=100&page=1"] = rows
        for repository, text in ((FORK, head), (STORE, base)):
            if text is not None:
                api.file(f"/repos/{repository}/contents/{self.PATH}", text)
        self.api = api
        verdict, about, self.reasons = judge(api, STORE, 12)
        self.assertEqual(about, HEAD)
        return verdict

    def test_the_author_may_add_and_change_a_proven_link(self):
        self.assertEqual(self.judge(toml(), None), OK)
        self.assertEqual(self.judge(toml(), toml(None)), OK)
        self.assertEqual(self.judge(toml(), toml({"service": "kofi", "page": "old-page"}), author="Ana"), OK)
        self.assertEqual(self.judge(toml(), toml(None), proven=False), REFUSED)

    def test_nobody_else_may(self):
        for base in (None, toml(None), toml({"service": "kofi", "page": "old-page"})):
            self.assertEqual(self.judge(toml(), base, author="eve"), REFUSED)

    def test_the_author_and_the_link_cannot_change_together(self):
        self.assertEqual(self.judge(toml(repo="https://github.com/eve/ryoku-subshell-clock"), toml(None), author="eve"), REFUSED)

    def test_an_old_item_without_a_repo_needs_a_person(self):
        # `authors` says Ana, but that is a display name
        self.assertEqual(self.judge(toml(), toml(None, repo="")), LOOK)
        self.assertEqual(self.judge(toml(repo=""), toml(None, repo="")), LOOK)

    def test_an_unchanged_link_needs_no_proof_until_the_item_changes_hands(self):
        self.assertEqual(self.judge(toml(), toml(), author="eve", proven=False), OK)
        self.assertEqual(self.judge(toml(repo="https://github.com/eve/ryoku-subshell-clock"), toml(), author="eve"), REFUSED)

    def test_a_new_owner_needs_a_person_even_without_a_link(self):
        # else a stranger takes the item over first and adds a proven link of their own afterwards
        theirs = toml(None, repo="https://github.com/eve/ryoku-subshell-clock")
        for base in (toml(), toml(None), toml(None, repo=""), toml(None).replace("ryoku-original", "upstream")):
            self.assertEqual(self.judge(theirs, base, author="eve"), LOOK)
        self.assertEqual(self.judge(toml(None, repo=""), toml(None), author="eve"), LOOK)
        self.assertEqual(self.judge(theirs, None, author="eve"), OK)
        self.assertEqual(self.judge(toml(None, repo="https://github.com/Ana/ryoku-subshell-clock"), toml(None), author="eve"), OK)
        self.assertEqual(self.judge(toml(None, repo=""), toml(None, repo=""), author="eve"), OK)

    def test_removing_a_link_is_free(self):
        self.assertEqual(self.judge(toml(None), toml(), author="eve", proven=False), OK)

    def test_the_rules_hold_even_for_a_proven_page(self):
        self.assertEqual(self.judge(toml(extra='porters = ["Ana"]\n'), None), REFUSED)
        self.assertEqual(self.judge(toml({"service": "kofi", "page": "shop"}), None), REFUSED)

    def test_the_generated_file_holds_only_this_pull_requests_links(self):
        def links(**rows):
            return {"schema": 1, "subshells": rows}
        other = {"service": "kofi", "page": "bob"}
        self.assertEqual(self.judge(toml(), None, links=links(clock=LINK, bobs=other), before=links(bobs=other)), OK)
        self.assertEqual(self.judge(toml(), None, links=links(clock=LINK, bobs=LINK), before=links(bobs=other)), REFUSED)
        self.assertEqual(self.judge(toml(), None, links=links(clock=other), before=links()), REFUSED)
        self.assertEqual(self.judge(toml(None), toml(None), links=links(clock=LINK), before=links()), REFUSED)
        self.assertEqual(self.judge(toml(None), toml(None), links=["x"], before=links()), REFUSED)

    def test_reasons_never_repeat_what_a_stranger_wrote(self):
        self.judge(toml({"service": "kofi", "page": "::set-output name=verdict::ok"}), None)
        self.assertNotIn("::", "\n".join(self.reasons))

    def test_an_incomplete_answer_is_no_verdict(self):
        with self.assertRaises(ValueError):
            self.judge(None, None)

    def test_it_only_reads(self):
        self.judge(toml(), None)
        self.assertEqual({method for method, _ in self.api.calls}, {"GET"})

    def test_the_command_hands_on_a_word_and_a_commit(self):
        for result, code, expected in (((LOOK, HEAD, ["x"]), 0, f"verdict=look\nhead={HEAD}\n"), (OSError("no network"), 1, "")):
            with tempfile.TemporaryDirectory() as directory:
                event, output = Path(directory) / "event", Path(directory) / "output"
                event.write_text('{"inputs": {"number": "12"}}')
                output.touch()
                env = {"GITHUB_REPOSITORY": STORE, "GH_TOKEN": "x", "GITHUB_EVENT_PATH": str(event), "GITHUB_OUTPUT": str(output), "GITHUB_RUN_ID": "1"}
                with patch.dict(os.environ, env), patch.object(support, "judge", side_effect=[result]), patch("builtins.print"):
                    self.assertEqual(command.main(["support"]), code)
                self.assertEqual(output.read_text(), expected)


class VerdictTests(unittest.TestCase):
    """The status a pull request gets for each verdict."""

    run_gate, statuses = gate_tests.GateTests.run_gate, gate_tests.GateTests.statuses

    def test_a_refused_link_fails_and_no_approval_helps(self):
        api = gate_tests.API()
        api.reviews = [{"id": 1, "user": {"login": "maintainer"}, "state": "APPROVED", "commit_id": HEAD, "submitted_at": "2026-12-20T00:00:00Z"}]
        self.assertEqual(self.run_gate(api, support=("refused", HEAD)).problems, (SUPPORT_REFUSED,))
        self.assertEqual(self.statuses(api)[-1]["state"], "failure")

    def test_anything_but_a_yes_about_this_commit_needs_a_person(self):
        for verdict in (("look", HEAD), ("", ""), ("ok", ""), ("ok", "c" * 40), ("refused", "c" * 40), ("OK", HEAD)):
            with self.subTest(verdict=verdict):
                api = gate_tests.API()
                self.assertEqual(self.run_gate(api, support=verdict).problems, (SUPPORT_LOOK,))
                self.assertEqual(self.statuses(api)[-1]["state"], "failure")
                # it is not the contributor's fault, so it stays open
                self.assertEqual(api.pr["state"], "open")

    def test_a_maintainers_approval_of_this_commit_is_that_person(self):
        api = gate_tests.API()
        api.reviews = [{"id": 1, "user": {"login": "maintainer"}, "state": "APPROVED", "commit_id": HEAD, "submitted_at": "2026-12-20T00:00:00Z"}]
        self.assertEqual(self.run_gate(api, support=("look", HEAD)).problems, ())
        api.reviews[0]["commit_id"] = "c" * 40
        self.assertEqual(self.run_gate(api, support=("look", HEAD)).problems, (SUPPORT_LOOK,))

    def test_the_generated_file_may_be_in_a_pull_request(self):
        self.assertFalse([text for text in evaluate("", HEAD, "ana", ["support.json"]).problems if "support.json" in text])


class WorkflowTests(unittest.TestCase):
    def test_the_job_that_reads_strangers_files_cannot_write(self):
        text = (ROOT / ".github/workflows/submissions.yml").read_text()
        jobs = dict(re.findall(r"(?ms)^  (\w+):\n(.*?)(?=^  \w+:\n|\Z)", text.split("\njobs:\n", 1)[1]))
        self.assertEqual(set(jobs), {"pending", "support", "metadata"})
        self.assertNotIn("write", jobs["support"].split("steps:")[0])
        self.assertIn("permissions:\n      contents: read\n      pull-requests: read\n    outputs:", jobs["support"])
        self.assertNotIn("secrets.", text)
        self.assertNotIn("pull_request.head", jobs["support"])
        self.assertIn("persist-credentials: false", jobs["support"])
        self.assertIn("needs: [pending, support]\n", jobs["metadata"])
        self.assertIn("if: always()", jobs["metadata"])


if __name__ == "__main__":
    unittest.main()
