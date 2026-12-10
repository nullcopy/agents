---
name: crate-release
description: Prepare Rust crate releases and signed release tags, including Zcash/librustzcash release rounds and missing-tag backfills, when asked to release or tag crates.
---

# Crate release

## Scope and baseline

1. Confirm the canonical repository, base branch, crates, target versions, and authorization for pushes.
   Distinguish `main` from maintenance series and stacked release branches; ask if ambiguous.
   Read `AGENTS.md`, `CONTRIBUTING.md`, release CI, and any repository-local release skill.
   Prefer the maintained local skill for repository mechanics, without relaxing the approval gates below.
   For librustzcash, read [references/librustzcash.md](references/librustzcash.md) before starting.
2. Fetch the confirmed base and create an isolated release branch/worktree; preserve existing work.
   Derive bottom-up order from the actual dependency graph (`cargo metadata --no-deps --format-version 1`).
   Release only the necessary crates; check external prerequisites are available.
3. Find each crate's last **actually published version on that release line**.
   Do not substitute the newest tag, newest overall crates.io version, or tag timestamps.
   Download that version's published archive and inspect `.cargo_vcs_info.json`:
   ```sh
   curl --fail --location --user-agent 'release-check (<contact>)' \
     https://crates.io/api/v1/crates/<crate>/<version>/download -o <scratch>/<crate>.crate
   tar xzOf <scratch>/<crate>.crate '<crate>-<version>/.cargo_vcs_info.json'
   ```
   Use its `git.sha1` as the authoritative source baseline and check ancestry on the confirmed line.
   Stop and escalate `dirty: true`, missing provenance, or an unexplained ancestry mismatch.
   For a first release, establish that no published baseline exists.
4. Apply Rust-flavored SemVer: treat MSRV bumps as breaking; for `0.x`, breaking changes advance the minor.
   For stable `1.x+`, advance major for breaking changes, minor for compatible additions, patch for fixes.
   Check trait/feature changes against Rust compatibility rules rather than assuming additions are harmless.
   Pin workspace prerelease dependencies exactly (`version = "=<version>-pre.N"` or `"=<version>-rc.N"`).

## Audit and prepare

5. Read [references/changelog-audit.md](references/changelog-audit.md) and audit the net public API
   and observable behavior against each published baseline, including public dependency migrations.
   Run semver checks, but always sweep the source diff too.
6. Follow the repository's changelog source workflow. Keep `## [Unreleased]`; preserve published history
   except corrections of inaccuracies. Never hand-edit generated changelogs or change merged fragments.
   For hand-maintained changelogs, promote audited entries into a dated version section below `Unreleased`.
7. Make one release commit per crate, bottom-up, before starting the next.
   Keep its version, workspace/dependent requirements, dependent migration entries, lockfile, and
   supply-chain metadata together. Add migration entries for prereleases and incompatible public
   dependencies, not routine compatible stable patch bumps.
   Run repository checks and supply-chain tools, inspect exit statuses directly, and stage only intended files.
   Identify functional changes explicitly for review; version-bump approval does not implicitly approve new behavior.
8. Push only within the user's authorization, with an explicit topic refspec, never a bare push to the base:
   `git push <canonical-remote> HEAD:refs/heads/<release-branch>`.
   Open the release PR against the confirmed base, listing versions, motivation, order, and verification.
   Mark it ready for review before requesting approval; missing-tag CI is not permission to tag early.

## Approve, tag, publish, merge

9. **Stop before creating or pushing any release tag until the final PR revision has an approving human review.**
   ```sh
   gh pr view <pr> --repo <owner>/<repo> --json headRefOid,reviewDecision,reviews
   ```
   Require `reviewDecision: APPROVED` and a qualifying `APPROVED` human review whose `commit.oid`
   matches `headRefOid`; stop for stale/dismissed approval or unresolved required reviews.
   Follow repository reviewer rules and explicit maintainer agreements; do not invent a second-reviewer rule.
   Green CI, approval of a dependency PR, and a vague “go ahead” do not satisfy this gate.
   Any subsequent commit requires renewed approval of the final revision.
10. Read [references/release-tags.md](references/release-tags.md), select verified targets, render each
    full changelog message, create signed tags, verify signatures/targets, then push explicit tag names.
    Stop if signing fails; never fall back to unsigned tags, rewrite a tagged branch, or replace a pushed
    tag without explicit permission. Never use `git push --tags`.
11. Rerun missing-tag CI on the unchanged approved revision and require all required checks green.
    Complete downstream checks agreed for this release; distinguish exact-source testing from registry-only testing.
12. **Do not run `cargo publish` in this workflow.** Hand publication to an authorized crates.io publisher
    only after separate explicit human authorization, final approval, and required verification.
    Require a clean checkout of the approved release branch, bottom-up publication, and confirmation that each
    prerequisite is available before the next publish. GitHub write access does not grant crates.io permission.
    Publishing is immutable; do not use dirty/unreviewed content.
13. After successful publication, merge preserving the release commits (no squash/rebase for librustzcash).
    Report PR/head, approvals, tag targets/signatures, checks actually run, and publication/merge state separately.
    Do not claim completion for steps performed only by a human or not yet verified.

For missing-tag backfills, identify each published commit from its archive, audit that version's section
against its predecessor, and follow the tag reference without preparing another release or republishing.
