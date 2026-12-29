"""[support]: the author's own Ko-fi or Buy Me a Coffee page. Only a service and a page name are
kept, so no address from a contributor reaches the Store. `judge` runs on strangers' pull requests:
it reads GitHub data with a read-only token and never runs or follows anything in it."""

from __future__ import annotations

import base64
import json
import re

from .standards import REPO_PATTERN


FILE = "support.json"
HOSTS = {"kofi": "ko-fi.com", "buymeacoffee": "buymeacoffee.com"}
FUNDING_KEYS = {"kofi": "ko_fi", "buymeacoffee": "buy_me_a_coffee"}
PAGE = re.compile(r"[A-Za-z0-9][A-Za-z0-9_-]{1,49}")
# the services' own pages; the Store app carries the same list
RESERVED = frozenset("""
    about account admin api app apps blog bmc brand button buttons buymeacoffee careers cart category
    checkout commissions contact creator creators dashboard developers discover donate download embed
    explore faq features feed gallery goal gold guidelines help home img inbox index invite jobs join
    ko-fi kofi legal login logout manage membership memberships messages my-page news notifications page
    payout payouts post posts press pricing privacy profile register search security settings shop
    sign-in sign-up signin signup static store streamalerts subscribe summary support supporters team
    terms tips transactions upload user users widget widgets wishlist www
""".split())
OK, REFUSED, LOOK = "ok", "refused", "look"
ITEM = re.compile(r"subshells/([a-z][a-z0-9-]{1,30})/item\.toml")
# a change to any of these can turn an old proof into someone else's
PROVEN = ("support", "repo", "authors", "origin", "upstream", "porters")


def problem(metadata: dict) -> str:
    """Why this item.toml may not carry its [support], or nothing."""
    if "support" not in metadata:
        return ""
    value = metadata["support"]
    if not isinstance(value, dict) or set(value) != {"service", "page"} or not all(isinstance(text, str) for text in value.values()):
        return "needs service and page, and nothing else"
    if value["service"] not in HOSTS:
        return 'service is "kofi" or "buymeacoffee"'
    if not PAGE.fullmatch(value["page"]):
        return "page is the name at the end of your page's address: 2 to 50 letters, digits, - or _"
    if value["page"].lower() in RESERVED:
        return "page is one of the service's own pages"
    if metadata.get("origin") != "ryoku-original" or metadata.get("upstream") or metadata.get("porters"):
        return 'only for original work, with origin = "ryoku-original"; on a port the Store thanks the original project'
    shell = metadata.get("shell")
    if not isinstance(shell, dict) or shell.get("componentsOnly"):
        return "only for a complete subshell, not for a bar, dock or widget on its own"
    return ""


def names(text: str, service: str, page: str) -> bool:
    """`text` holds the address of exactly this page."""
    return re.search(
        r"(?<![\w./@-])(?:https?://)?(?:www\.)?" + re.escape(f"{HOSTS[service]}/{page}") + r"(?![\w%@-]|\.\w)",
        text, re.I | re.A,
    ) is not None


def prove(client, login: str, service: str, page: str) -> str:
    """Whether the GitHub profile of `login` names the page. A 404 says nothing; any other failure is no answer."""
    answered = True

    def read(path: str):
        nonlocal answered
        try:
            return client.request("GET", path)
        except Exception as error:  # whatever went wrong, it is not a proof
            answered = answered and getattr(error, "code", None) == 404
            return None

    def text(path: str) -> str:
        nonlocal answered
        value = read(path)
        if value is None:
            return ""
        try:
            # GitHub follows a renamed repository to its new owner
            if not value["html_url"].casefold().startswith(f"https://github.com/{login}/".casefold()):
                raise ValueError("another account's file")
            if value["type"] != "file" or value["encoding"] != "base64":
                raise ValueError("not a small file")
            return base64.b64decode("".join(value["content"].split()), validate=True).decode("utf-8")
        except (AttributeError, KeyError, TypeError, ValueError):
            answered = False
            return ""

    profile = read(f"/users/{login}")
    if isinstance(profile, dict) and str(profile.get("login", "")).casefold() == login.casefold():
        if any(names(str(profile.get(field) or ""), service, page) for field in ("blog", "bio")):
            return OK
    else:
        answered = False
    accounts = read(f"/users/{login}/social_accounts")
    if isinstance(accounts, list):
        if any(isinstance(row, dict) and names(str(row.get("url") or ""), service, page) for row in accounts):
            return OK
    elif accounts is not None:
        answered = False
    if names(text(f"/repos/{login}/{login}/readme"), service, page):
        return OK
    key = re.compile(rf"(?mia)^{FUNDING_KEYS[service]}:[ \t]*([\"']?){re.escape(page)}\1[ \t]*(?:#.*)?\r?$")
    for path in (f"{login}/contents/.github/FUNDING.yml", ".github/contents/.github/FUNDING.yml", ".github/contents/FUNDING.yml"):
        funding = text(f"/repos/{login}/{path}")
        if key.search(funding) or names(funding, service, page):
            return OK
    return REFUSED if answered else LOOK


def owner(metadata: dict) -> str:
    repo = metadata.get("repo")
    return repo.split("/")[3] if isinstance(repo, str) and REPO_PATTERN.fullmatch(repo) else ""


def item_verdict(client, new: dict, old: dict | None, author: str) -> tuple[str, str]:
    """`new` and `old` are the item.toml in the pull request and in the Store."""
    if "support" not in new:
        # Whoever owns `repo` may add a link later, so a new owner is a person's decision already now.
        if old is not None and owner(old).casefold() != owner(new).casefold():
            return LOOK, "repo names another account now, which changes who may add a support link"
        return OK, "no support link"
    if reason := problem(new):
        return REFUSED, reason
    if old is not None and all(new.get(field) == old.get(field) for field in PROVEN):
        return OK, "support link unchanged"
    # The Store's own copy says whose item it is. `authors` holds display names, which anyone could register.
    owners = [owner(metadata) for metadata in (old, new) if metadata is not None]
    if not all(owners):
        return LOOK, "the item in the Store has no repo, so nothing says which account is its author"
    if any(name.casefold() != author.casefold() for name in owners):
        return REFUSED, "only the item's author, the owner of its repo, may add or change the support link"
    verdict = prove(client, author, new["support"]["service"], new["support"]["page"])
    return verdict, {
        OK: "the author's GitHub profile names this page; open it before you approve",
        REFUSED: "the author's GitHub profile does not name this page; add it to the website, bio, profile README or FUNDING.yml",
        LOOK: "GitHub did not answer everything, so a person must look",
    }[verdict]


def generated_problem(head: object, base: object, items: dict[str, dict]) -> str:
    """The pull request's support.json may only differ from the Store's for the items it changes."""
    if not isinstance(head, dict) or set(head) != {"schema", "subshells"} or not isinstance(head["subshells"], dict):
        return "is not the generated file"
    before = base.get("subshells", {}) if isinstance(base, dict) else {}
    for item_id, value in head["subshells"].items():
        if before.get(item_id) != value and items.get(item_id, {}).get("support") != value:
            return "holds a link that is not in this pull request's item.toml; update your branch and run python3 tools/build.py"
    return ""


def judge(client, repository: str, number: int) -> tuple[str, str, list[str]]:
    """The verdict on a pull request, the commit it is about, and the reasons."""
    from .submission_github import Gate

    gate = Gate(client, repository, "")
    pr = client.request("GET", f"/repos/{repository}/pulls/{number}")
    head, base = pr["head"]["sha"], pr["base"]["sha"]
    head_repo, author = pr["head"]["repo"]["full_name"], pr["user"]["login"]
    files = gate.pages(f"/repos/{repository}/pulls/{number}/files")
    if len(files) != pr["changed_files"] or len(files) >= 3000:
        raise ValueError("Cannot judge an incomplete file list")
    changed, items, found = {file["filename"] for file in files if file["status"] != "removed"}, {}, []
    for path in sorted(changed):
        if match := ITEM.fullmatch(path):
            new = gate.metadata(head_repo, path, head)
            if new is None:
                raise ValueError("GitHub lists a file it does not have")
            items[match[1]] = new
            verdict, reason = item_verdict(client, new, gate.metadata(repository, path, base), author)
            found.append((verdict, f"{match[1]}: {reason}"))
    if any(FILE in (file["filename"], file.get("previous_filename")) for file in files):
        def generated(where: str, ref: str):
            value = gate.content(where, FILE, ref)
            return None if value is None else json.loads(base64.b64decode(value["content"]))
        if reason := generated_problem(generated(head_repo, head), generated(repository, base), items):
            found.append((REFUSED, f"{FILE}: {reason}"))
    verdicts = {verdict for verdict, _ in found}
    return next((verdict for verdict in (REFUSED, LOOK) if verdict in verdicts), OK), head, [reason for _, reason in found]
