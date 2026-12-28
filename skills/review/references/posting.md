# Posting a review

Post a single review. Every selected finding is an inline comment on the code; the review body carries none.

Compose review.json:
- commit_id: the full pinned PR head ID actually reviewed.
- event: "REQUEST_CHANGES" (NACK) if any blocking finding remains, even if omitted from the posted findings; otherwise "APPROVE" (ACK).
- body: one line with the reviewed commit's unambiguous short ID and the verdict, e.g. `Reviewed 0aedfa8 — ACK`. No scorecard, summary, or findings.
- comments: one object per selected finding:
  ```json
  {"path": "src/foo.go", "side": "RIGHT", "start_line": 40, "line": 42, "body": "<one finding>"}
  ```
  - line/start_line must lie inside that file's diff hunks: anchor to the nearest changed line, side RIGHT for new code, LEFT for removed code. Omit start_line for a single line.
  - A finding the diff doesn't touch still gets a comment: anchor it to the nearest changed line and name the line it concerns in the comment body. Findings never go in the review body.
  - One finding per comment, same brief style as the report.

Re-read `headRefOid` immediately before submitting and compare it to `commit_id`. If it changed, refresh the review and approval before posting. Submit, then report the review URL back:
```sh
gh api repos/<pr-repo>/pulls/<n>/reviews --input review.json
```
