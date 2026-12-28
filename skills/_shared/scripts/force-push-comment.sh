#!/bin/sh
set -eu

usage() {
  printf 'Usage: %s <rebase|address-pr-feedback|revise> <pr-repo> <pr-number> <head-repo> <before> <after> [target-branch]\n' "$0" >&2
  exit 2
}

[ "$#" -eq 6 ] || [ "$#" -eq 7 ] || usage
pr_repo=$2
pr=$3
head_repo=$4
before=$5
after=$6
[ -n "$before" ] && [ -n "$after" ] || usage
compare="https://github.com/$head_repo/compare/$before..$after"

case "$1" in
  rebase)
    [ "$#" -eq 7 ] && [ -n "$7" ] || usage
    body="Rebased onto the latest $7 and force-pushed ([view diff]($compare))."
    ;;
  address-pr-feedback)
    [ "$#" -eq 6 ] || usage
    body="Force-pushed to address feedback. ([view diff]($compare))"
    ;;
  revise)
    [ "$#" -eq 6 ] || usage
    body="Revised the commit history and force-pushed ([view diff]($compare))."
    ;;
  *) usage ;;
esac

actual=$(gh pr view "$pr" --repo "$pr_repo" --json headRefOid --jq .headRefOid)
if [ "$actual" != "$after" ]; then
  printf 'PR head is %s; expected %s. No comment posted.\n' "$actual" "$after" >&2
  exit 1
fi

gh pr comment "$pr" --repo "$pr_repo" --body "$body"
