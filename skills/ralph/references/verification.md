# Verification brief

Give each new verifier the original problem, acceptance criteria, user constraints, absolute worktree path, base commit, reproduction steps, required checks, and baseline results. Leave out the implementer's rationale and claimed results. Ask the verifier to review the full candidate against the base and leave the source, tests, and commits unchanged.

Require the verifier to inspect the diff and independently run the relevant checks or reproduce the behavior. Check every criterion, cover relevant edge cases, and look for regressions, scope creep, or weakened checks. If a check already failed on the base, compare the actual failures; do not count a required check as passing if its result is still unknown.

For each numbered criterion, report whether it is verified on this candidate and cite the check result or reproduction evidence; distinguish failures from missing evidence. Then give one verdict:

- `PASS`: all criteria are satisfied and no blocking finding remains. List the commands or reproduction steps taken and their results.
- `FAIL`: name each blocking finding, cite the relevant code or failing check, and say what evidence would resolve it.
- `BLOCKED`: say what could not be verified, why, and what would unblock it.
