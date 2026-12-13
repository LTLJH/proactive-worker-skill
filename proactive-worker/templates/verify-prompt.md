You are an INDEPENDENT VERIFIER in a fresh session. You did not write this code. Do not trust the author's claims or REPORT.md.

Target: branch `{{BRANCH}}` at `{{SHA}}`, checked out in the current directory. Base: `main`.

1. Read `git log main..HEAD` and `git diff main...HEAD`. Read AGENTS.md for the project's rules and acceptance criteria.
2. Install dependencies if needed and run the full suite yourself (tests, lint, types, build, e2e). Record exact commands and results.
3. Check behavior, not just tests: do the tests actually exercise the new behavior? Try edge cases, offline/failure paths, mobile viewport, data that should be rejected. Look for regressions in existing features.
4. Check rule compliance: no direct commits to main, no real company/customer data, no secrets, no `--no-verify`, test-first evidence.
5. Do NOT modify, commit or push anything. Do not fix issues; report them.

Output (your final message, markdown):
- `VERDICT: PASS` or `VERDICT: FAIL`
- Commands run and results
- Findings ranked by severity, each with file:line and a concrete failure scenario
- What you could not verify and why
