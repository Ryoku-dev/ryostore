# What RyoStore accepts

RyoStore serves a community. A submission must solve a useful, repeatable need
for people other than its author. Personal account integrations, hard-coded
machine paths and one person's private workflow are not a Store product.

These rules apply to additions and updates in `subshells/`, and will apply to
the categories under `customization/` when their support is implemented. Those
six folders are currently reserved, not working install targets. A new category
needs its schema, packaging, safe lifecycle, documentation and tests reviewed
before it can accept products. Standalone desktop widgets belong to that future
category; widgets bundled with a subshell remain inside the subshell.

## The acceptance checklist

- **Community value:** explain who benefits, the real problem and how others can
  configure it. No personal-only convenience features or unexplained dependencies.
- **A distinct contribution:** search existing items and Ryoku's defaults first.
  Name the closest comparison and explain the meaningful difference. Duplicate
  products, cosmetic copies without a distinct design, and repetitive features
  should improve an existing item instead.
- **Equal or better replacements:** replacing a default requires at least its
  feature coverage, usability, keyboard access, reliability and safe lifecycle.
  Show a comparison and resource evidence; a prettier screenshot alone is not
  parity. Preserve the Ryoku-owned shortcuts and selected component routes.
- **Finished behavior and design:** useful controls must work, layouts must be
  intentional, and ordinary states must be readable and complete. Placeholder
  visuals, generic filler, invented functionality, broken controls and low-effort
  ports are declined. Review the actual result rather than guessing which tools
  the contributor used.
- **Four or more real screenshots in the PR:** embed at least four distinct
  images of the submitted version. Show the complete scene and useful
  interactions, settings and independent parts. Follow [showcases.md](showcases.md).
  Duplicate images, mockups and empty wallpaper do not count. Closeups can be
  small when they show a complete, readable component.
- **Tested and independently reviewed on a machine before submission:** run the
  exact submitted commit on Ryoku v2 Hyperion, then have another person review
  it running. Name both accounts, the machine/session, exact commands, results
  and accessible logs. Include independent loading, interactions, mixed
  selection, unload, restore and removal. Report unsupported hardware honestly.
  Unit tests, a video, screenshots or a checked box alone do not prove this.
- **Settings belong to users:** disclose every external setting, file, dependency,
  network access and migration before the user enables it. Store private
  preferences in the item's own namespace. Never silently change system settings,
  shortcuts, another app's configuration or the user's selected components.
- **Every override is optional and reversible:** an override must have an
  off-by-default toggle or setting. The product must offer cleanup, restore of
  prior values and clean uninstall. Preserve unrelated data and edits users make
  afterward; never restore a whole stale backup over newer user configuration.
  Test enable, disable, restore, cleanup and uninstall. A disclaimer does not
  excuse a forced override or missing recovery controls.
- **Credits and maintenance:** preserve licences, notices, upstream authors and
  contributor credit. State source revisions, wallpaper licences, dependencies,
  who maintains the item and how future updates will be ported.

New items may remain unlisted, and updates may keep downloads paused while
maintainers certify resources and release readiness. That does **not** exempt
their PRs from screenshots, machine evidence or the other rules. Automated
upstream PRs follow the same acceptance standard and stay blocked until the
required evidence and review are complete. Historical measurements must never
be relabelled as current.

## Content rules

**No 18+ content.** This covers the submitted assets, wallpapers, screenshots and
linked showcase material. A declaration of `Adult content: yes` automatically
closes the PR. A maintainer who confirms prohibited content applies
`declined: adult-content`; automation closes it, including if it is reopened.
The bot's decline remains recorded after edits or an unauthorized label removal.
Only a maintainer may clear the decline label after reviewing a correction.
Do not repost prohibited material in an appeal; contact a maintainer with the
PR number and a plain explanation.

Specific extreme hate-content concerns are held for human review with
`needs-content-review`. Examples include targeted dehumanisation, advocacy of
genocide or calls for violence. Context matters: political, religious, artistic
and other expression is not rejected by a keyword, viewpoint or symbol filter.
A contributor flags a concern with `Extreme hate content: review` and explains
it; reviewers decide the case. This is separate from the no-18+ rule.

Automation does not classify images or infer authorship. Undeclared prohibited
images, visual quality, usefulness, originality and truthful machine evidence
must be checked by the maintainer. A false declaration is grounds for rejection.

## Official and Community

Every PR carries exactly one classification label:

| Tag | Meaning | Who grants it |
|---|---|---|
| `community` | A contribution from the community, meeting the same acceptance standard | Default; select `community` in the PR template |
| `official` | A Ryoku-maintained contribution for which the team takes responsibility | A maintainer with write/maintain/admin access, or a current approving review from one |

The metadata workflow applies the label. Contributors do not need repository
label permissions. A read-only collaborator or triager cannot grant Official
status. A new `official = true` claim in `item.toml` requires an authorized
Official PR. A community PR may fix an existing Official item without changing
its existing status or claiming to be an Official contribution.

The existing item field defaults to `false`, meaning Community; it is not a
topic to insert into the free-form `tags` array. Custom stores cannot grant the
Ryoku Official badge. The classification says who maintains a contribution,
not that it can skip quality, content, safety or testing requirements.

## What CI proves, and what a reviewer must check

The trusted metadata workflow checks classification and official promotions,
the completed requirements, at least four distinct image references, the exact
tested commit, independent reviewer identity, evidence links and settings
disclosures. For images committed to a repo it checks their existence at the
PR head and compares blob hashes, so renaming the same file does not create a
second screenshot. GitHub image uploads are distinct references whose actual
content a human must inspect. Links and statements can lie; CI is not approval.

Every content PR needs a maintainer's CODEOWNER approval as well as passing
`screen`, `check` and `Ryostore submission standards` checks. New commits dismiss old
approvals. On every metadata run, the workflow checks GitHub's last-edit timestamp
and dismisses approvals submitted at or before that edit. This also covers queued
or previously failed edit events. Approvals
submitted after the edit remain valid. An approval means the reviewer has checked the full checklist above,
including the pre-submission machine review, settings recovery and content.
Do not approve merely because the checks are green.

Docs/tooling-only changes need classification, the content declaration, normal
tests and CODEOWNER review. They do not need product screenshots or a desktop
machine session. A PR touching an item, even its README or tests, is a product
change; calling it documentation does not bypass the requirements.
Measurement-only changes also require the product evidence: those records feed
the item information users see in Store.

Keep only one open PR per head commit. GitHub stores this required status on the
commit, so the workflow fails if another open PR shares it. Close duplicates and
re-run the remaining PR's metadata check.

The canonical repository permits `pull_request_target` only for
`pr-security-screen.yml`. Run **Submission standards** manually against the
default branch with the PR number after each relevant change. Confirm the
result applies to the current head before approving.

The write-enabled `submissions.yml` workflow runs only the base branch's tools.
It reads the head's metadata and images through GitHub's API as data; it never
checks out, imports or runs PR code. Catalogue/item tests remain in the separate
read-only `check.yml` workflow. No extra credential is needed.

The proposed protection template requires all three checks and a CODEOWNER review
with stale approvals dismissed. Administrators retain the owner's requested
direct-to-main maintenance control; bypassing the PR path is an explicit owner
responsibility, never an exemption granted to contributors by a tag.
Leave review-dismissal restrictions disabled so the workflow can dismiss stale
approvals. A refused dismissal fails the check and is retried on the next run.

The workflow posts a pending status before checkout, Python setup or label
maintenance. A runner or GitHub outage before that first API request can still
leave an earlier status visible; metadata changes cannot invalidate a commit
status instantly. Maintainers must verify the latest event's workflow completed
successfully before merging. The `needs-content-review` label is informational;
the required CODEOWNER approval is the human acceptance gate.

The reviewable repository configuration is
`.github/branch-protection.json`; only an administrator can install or change
it through GitHub's branch-protection API. `.github/labels.json` defines the
labels. Changing a JSON file alone does not change repository settings.

If a maintainer authorizes an Official promotion by approving the current head,
re-run **Submission standards** from Actions with the PR number, or add its
`official` label to trigger a fresh metadata check. A stale, dismissed or
changes-requested review cannot authorize a promotion.

The workflow's security boundary follows GitHub's guidance on
[untrusted contributions](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions)
and [protected branches](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches).
