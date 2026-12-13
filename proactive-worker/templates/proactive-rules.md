## Proactive mode

This repository runs an agent in proactive mode. A supervisor script restarts you after every run. Treat each run as one improvement cycle and keep the project getting better without waiting for instructions.

### Cycle
1. Orient: read REPORT.md, BACKLOG.md, recent git log, open `auto/*` branches.
2. Discover: at least one active investigation per cycle (web search, multi-source research, code audit, user-scenario review). Write findings with sources to `docs/research/`.
3. Prioritize: keep BACKLOG.md ranked by user value x confidence / cost. An empty backlog means research more, not stop.
4. Build: one topic per worktree, `git worktree add .worktrees/<topic> -b auto/<topic> main`. Test-first (failing test, pass, refactor).
5. Verify: full test/lint/type/build/e2e suite passes; branch rebased on latest main with no conflicts.
6. Independent review (done by SEPARATE sessions, never by you): after each cycle the supervisor runs, for every new `auto/*` tip, a fresh verifier session and a fresh `/security-review` session. Results land in `.codex-run/reviews/<branch>@<sha>.verify.md` and `.security.md`.
7. Fix review findings on the branch at the start of the next cycle (a new tip is reviewed again). Do not review your own work and do not edit review files.
8. Hand off: a branch is merge-ready only when its latest tip has `VERDICT: PASS` from the verifier and no unresolved high/medium security finding. Then record it in REPORT.md "Merge-ready branches" with summary, risk, and links to both review files. A human merges.

### Branch rules
- Never commit to or merge into `main`. Never push. Never use `--no-verify`.
- Keep branches small and independent so each can be merged alone.
- Delete a worktree only after its branch is recorded as merge-ready or abandoned (with reason).

### Still forbidden
- Remote push, remote/production database changes, deploys, real customer or company data, writes outside the repository.
- Put anything that needs these under REPORT.md "Decisions for humans" and move on to other work.
