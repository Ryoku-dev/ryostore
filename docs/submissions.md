# How reviews work

For the people who review and merge. Contributors only need [CONTRIBUTING.md](../CONTRIBUTING.md).

## What the checks prove

| Check | Proves |
|---|---|
| `screen` | the security screen found nothing |
| `check` | it builds, its tests pass, its QML parses, and its README, description, previews and `[access]` meet CONTRIBUTING.md |
| `Ryostore submission standards` | the pull request form is complete, it has its own repo with the right name, and `subshells/<id>/` holds exactly the files of that repo at the commit it names |

For a rice, `check` also proves that nothing in it runs, that it names no place, account or folder, that every file in it is used, and that its pictures are real and different. The last check proves it comes from the person it says.

They cannot tell whether the pictures are honest, the idea is good, or the author really used it. That is the review.

`submissions.yml` runs the base branch's tools only and reads a pull request through GitHub's API. It never checks out or runs a contributor's code. For a merged PR, run Submission standards manually on `unstable-dev` with the PR number to refresh only its classification labels. This uses the current development bot and leaves reviews and checks intact. Item tests run in `check.yml`, which has no write access.

## What to look at

- **Run it.** `ryostore test <folder>` on a checkout of the author's repo puts it on your machine.
- **Is it finished?** Every control works. It reads well in all four styles, light and dark.
- **Does it belong?** Useful to more people than its author, and not the same as something already here. Work that replaces one of Ryoku's own parts does at least as much as the original.
- **Is `[access]` true?** The check finds the usual calls by pattern. Read the code for the unusual ones. A false or missing line is a reason to say no.
- **Does it leave people's settings alone?** A change to anything outside its own settings is off until someone turns it on, and can be undone.
- **AI is allowed, slop is not.** Judge what you see, not how it was made.
- **Credits.** Upstream authors are named and their licences kept.
- **Fonts.** A font must name an open licence in the file itself, or have its licence text beside it, named after it (`LICENSE-<font>.txt`) or in its `[[fonts]]` row. `check` fails otherwise. A licence file there is a claim: read it and see that it is that font's.

A pull request changes one addition. Items that were here before additions had their own repo have no `repo` in `item.toml`; their pull requests name the tested commit under `Tested` instead.

Resource measurements are the Store's job, never the contributor's: a missing or older record is only a `measurement pending` line in the check, never a failure, and a pull request should leave `measurements/` alone (the submission gate refuses it from anyone without write access). A maintainer measures the new version in the Store's lab before it is pinned to stable; see [items.md](items.md#resource-measurements). `listed = false` hides an item, and `downloadPaused = true` with a `downloadPauseReason` shows it without offering the download.

## Closed for breaking the rules

`Ryostore submission standards` closes a contributor's pull request that does not follow CONTRIBUTING.md and comments with the list of what to fix. It does this only when the pull request is handed in: opened, reopened, or taken out of draft. An update is pushed before its form is edited, so closing on every push would close good updates; a failure after the start gets the week below.

These stay open: drafts, pull requests from maintainers and bots, one to `main` (GitHub cannot change the base of a closed one), and what only a maintainer can settle, which is official status and promotions to stable. To keep one open anyway, reopen it yourself.

It judges the form, the title, the repo and its copy, and the number of pictures. The README, `[access]`, and picture sizes are in `check`, which runs a contributor's code and so may not write to GitHub; those get the week.

## One week to fix a failing check

`deadlines.yml` runs daily. It labels a contributor's failing pull request `checks failing` and says when it closes, takes the label off when the checks pass, and closes it a week after the label went on. Maintainers and bots have no deadline. Remove the label to give someone another week.

## Official and community

Use `community` for community maintenance. A Ryoku organization member can submit a new `official` item. GitHub identifies the pull request author as a member even if they lack write access. Promoting an existing community item or granting official status to an outside submission still requires a maintainer to open the pull request or approve its newest commit. Rerun **Submission standards** from Actions after approval. All evidence checks still apply.

The bot also labels added or updated subshells `original` for work created for Ryoku and `upstream` for ports. When a branch adds new items and updates older ones, the origin labels describe the additions. These labels are independent of maintenance.

## Support links

An original subshell may name its author's own Ko-fi or Buy Me a Coffee page ([items.md](items.md#support-link)). When a pull request adds or changes one, the `support` job of `submissions.yml` checks that it comes from the owner of the item's `repo` and that this person's GitHub profile names the same page. The job reads files as data and has a read-only token. Its log says what it found.

- **Proven:** still open the page before you approve. The check compares names, it does not see whose face is on the page.
- **Refused:** fix it. No approval gets past this, and a maintainer cannot add a link to someone else's item.
- **A person must look:** GitHub did not answer, the item in the Store has no `repo`, or the pull request changes `repo` to another account. Rerun **Submission standards** first. If it stays, open the page yourself, ask the author through the account you know, approve the newest commit and rerun it.

The links are checked when they change, not afterwards. If a page, or the author's GitHub account, is given up and taken over by someone else later, remove the link: everybody's Store drops it at the next refresh. Anyone may remove one.

A changed `repo` changes who may take money for the item, with or without a link in the same pull request. Approve it only when the old author agrees.

A direct push skips this check, so never add a link that way. A hand edit of `support.json` that the items do not say fails `check`.

## Content

**Nothing 18+**, in the work, its pictures or what they link to. `Adult content: yes` closes the pull request. Adding `declined: adult-content` does the same, and only a maintainer can undo it by removing the label.

Targeted dehumanisation, calls for violence and the like go to a person, never a word filter. The author writes `Extreme hate content: review`, or you add `needs-content-review`. Ordinary political, religious and artistic work is fine.

## From unstable to everyone

Every pull request goes to `unstable-dev`; the last check refuses any pull request to `main`. Ryoku on the unstable channel reads `unstable-dev`, so a merge there is already out for testing.

`main` is generated. `stable.json` on `unstable-dev` pins each stable item to a commit and version, one item per line, ids sorted:

```json
    "caelestia": {"commit": "<full commit on unstable-dev>", "version": "2.5.0"},
```

On every push to `unstable-dev`, `stable-view.yml` builds `main` from the pins: each item folder exactly as it was at its commit, `subshells/registry.json` from the pinned rows with only the fields older Store apps accept, and `tracks.json` with both tracks for newer apps. Everything else, tools and workflows included, comes from `unstable-dev`. It moves `main` forward and never forces. Merge nothing into `main` by hand, including pull requests the old tools on `main` still pass: the view would drop that change, so it stops with an error instead. To keep such a change, merge `main` into `unstable-dev` and pin it.

- **Promote an item.** Use it on unstable for a few days, then set its line to the commit and version you tried, in a pull request that changes nothing else. Contributors cannot promote themselves: the check fails until a maintainer approves the newest commit, then rerun **Submission standards**. A maintainer's own promotion passes the check, and only the **unstable-dev reviews** ruleset makes the code owner review it. Until that ruleset is applied, a maintainer can promote alone. `python3 tools/stable.py check` refuses a commit that is not on `unstable-dev` yet, a version that does not match, or files that no longer match their manifest.
- **Roll back.** Point the line at an older commit. Older apps offer the older version as an update.
- **Stop installs now.** Add `"paused": "why"` to the line. The item stays listed and removable, but nobody can install it.
- **Take it off stable.** Delete the line.
- **Same version, other files?** The check warns: raise `version`, or copies people already have never update.
- **Not ready on unstable either?** Revert it on `unstable-dev`, or set `listed = false` on it.

## Merging

Use squash for a contributor's pull request. Every change to an item needs a CODEOWNER's approval and the three checks. Never use the administrators' bypass to merge a pull request without them, and let no agent do it: the bypass is there for a maintainer's own direct push. A new commit dismisses old approvals, and so does editing the pull request's text. Two open pull requests cannot share a commit, because GitHub keeps the status on the commit.

Docs and tooling changes need the first and last section of the form, passing tests and the same approval.

The rulesets for `main` and `unstable-dev` are in `.github/branch-protection.json`: reviews and checks on `unstable-dev`, which the owner, administrators, GitHub Actions and the release bot skip, and on `main` only the owner and the release bot may push. A bypass skips every rule in its ruleset, so forward only and no deletion live in a third ruleset that nobody bypasses: **Protect maintained branches**, which is already applied and must stay. Fill in the release bot's app id before applying it; the labels are in `.github/labels.json`. An administrator has to apply them through GitHub; changing the file changes nothing by itself.

A runner that dies before its first API call can leave an old status showing. Check that the newest run finished before you merge.
