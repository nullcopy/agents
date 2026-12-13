# Signed release tags

Read only when creating release tags or backfilling missing tags.
Obtain explicit authorization for tag creation/push; release preparation alone does not authorize it.

## Review and target

- For a new release, verify approving human review of the final PR head before creating any tag,
  as required by `SKILL.md`. Keep that head fixed through tagging and publication.
- For a backfill, identify the already-published source commit from `.cargo_vcs_info.json`.
  Verify the release PR's final approved head contains that commit with matching package inputs.
  If approval/provenance cannot be established, stop and obtain approving human review of a backfill
  PR identifying the exact source and tag message.
  Never guess from dates, merge commits, version-bump subjects, or a branch tip.
  Report an unreachable commit before pushing a tag that would expose it.
- For bottom-up releases, tag each crate's own release commit only if later commits do not change
  its package contents, inherited dependencies, or other build/package inputs.
  Compare those inputs against the approved branch tip.
  If they differ, determine the correct common tip and confirm it with the maintainer before tagging.
  Publish only from the clean approved branch, with package contents matching the tag.
- Follow repository tag naming; use `<crate>-<version>` when there is no established convention.
  Check whether the tag already exists locally/upstream and verify its target rather than overwriting it.

## Message and signature

Use subject `<crate> release version <version>`, then the full audited version section.
Render the version's `##` heading as a setext `=` heading and its `###` category headings as `-`
headings, preserving `[YANKED]` suffixes and bullet content. Include only that crate/version.
Use the reviewed release changelog for a new release; for a backfill, use the current reviewed,
corrected record for the release line rather than silently copying an inaccurate old section.

Run the helper (Python 3.10+) from this skill's directory:

```sh
python3 scripts/changelog-to-tag-message.py \
  <crate> <version> <changelog-path> > <scratch>/tag-message.txt
```

The helper accepts single-version `## [<version>]` headings with an optional ` - <date>` and/or
` [YANKED]` suffix. Missing/duplicate version sections fail. Combined-version headings need manual
review/rendering; do not promise automatic support for them.
Review the output before signing:

```sh
git tag -s -F <scratch>/tag-message.txt <tag-name> <release-commit>
git tag -v <tag-name>
git rev-parse '<tag-name>^{commit}'
git push <canonical-remote> refs/tags/<tag-name>:refs/tags/<tag-name>
```

Inspect full verification output and compare the resolved commit with the recorded intended target.
Stop if signing/verification fails; hand signing to the human rather than creating an unsigned tag.
Do not weaken signing configuration, replace pushed tags, or rewrite the tagged branch without
explicit permission. Push tag names explicitly, never `--tags`. Do not publish or merge as part of
a missing-tag backfill.

## Helper tests

Run from the repository root:

```sh
python3 -B -m unittest discover -s skills/crate-release/scripts -p 'test_*.py'
```
