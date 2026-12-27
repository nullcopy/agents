# Implementation brief

Give each new implementation subagent a standalone brief:

- **Objective and context:** Original problem, issue URL if present, and the observable acceptance criteria.
- **Checkout:** Absolute worktree path and base commit. Use this checkout for all reads, edits, and commands; keep existing changes as the starting point.
- **Round target:** One unmet criterion or blocking finding. Include only relevant evidence, the last failure, and any attempted approach worth avoiding.
- **Verification:** Reproduction steps, targeted commands, and baseline results.
- **Constraints:** Relevant user instructions, scope boundaries, and repository conventions. The parent owns the run record and any publishing.

Ask the agent to inspect the existing implementation first, make a focused change, and run the relevant checks. For a bug, add regression coverage when existing checks would miss the failure and a suitable test is feasible. Preserve the intended behavior of existing checks. Report changed paths, commands and outcomes, and anything still failing or blocked. The report is an input to verification.
