Proactive mode, cycle {{CYCLE}}. Nobody will give you the next task. You find it.

1. Read AGENTS.md (especially the "Proactive mode" section), REPORT.md, BACKLOG.md and `git log --oneline -20`. Check open `auto/*` branches and `.worktrees/`.
   Read new files in `.codex-run/reviews/` (independent verifier and /security-review results from separate sessions). Fixing FAIL verdicts and high/medium security findings comes before any new work.
2. Discover: if AGENTS.md has a "Reference repos" section, reference-repo merge preparation is a standing source of backlog items (read-only, no real data). Do at least one active investigation this cycle — web search / multi-query research on the product domain, current library and API changes, UX and accessibility practice, or a code audit (test gaps, performance budget, security, error handling, real-user scenarios). Save findings to `docs/research/<YYYY-MM-DD>-<topic>.md` with sources.
3. Update BACKLOG.md: add new items with a score (user value x confidence / cost) and re-rank. Never conclude "nothing to do"; if the backlog is empty, research until it is not.
4. Pick the top item. Create a worktree: `git worktree add .worktrees/<topic> -b auto/<topic> main` (or continue an unfinished `auto/*` branch first).
5. Work test-first inside the worktree: write a failing test, make it pass, refactor. Commit in small steps. Never commit to main, never merge to main, never use `--no-verify`.
6. Verify the full suite (tests, lint, types, build, e2e) in the worktree and rebase onto the latest main.
7. Do not verify or security-review your own branch as the final word; separate sessions do that after this run. Only when the latest tip has verifier PASS and no unresolved high/medium security finding, add a row to REPORT.md "Merge-ready branches" (branch, summary, risk, verification) and commit REPORT.md/BACKLOG.md changes on the branch. Note anything a human must decide under "Decisions for humans".
8. If time remains, take the next backlog item. When this cycle's item is merge-ready you may end the run; a supervisor will start the next cycle.

Hard limits: no remote push, no production/remote database changes, no deploys, no real customer data, no writes outside this repository.
