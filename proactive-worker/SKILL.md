---
name: proactive-worker
description: Switch a coding-agent worker (Codex CLI) in a git repository into "proactive mode" — it keeps finding improvements (web search, research, code audits), builds them test-first on auto/* branches in worktrees, and leaves them merge-ready without touching main, restarted by a supervisor loop after every run. Use when the user says "능동 모드로 바꿔", "쉬지 않게 해", "계속 알아서 개선하게", "proactive worker", or wants an agent to keep working without new instructions.
---

# Proactive worker

Goal: the worker never idles. Each run is one improvement cycle; a supervisor script starts the next one. Memory lives in repo files (REPORT.md, BACKLOG.md, docs/research/), not in the session. `main` stays safe: the worker only prepares merge-ready `auto/*` branches.

## Steps

1. **Check the worker.**
   - `codex --version`; `codex debug models` → pick a model whose `supported_reasoning_levels` include `persistent` (else use `xhigh`).
   - Web search in `codex exec`: `-c 'web_search="live"'`.
   - **Ask the user to choose a permission tier** (env `PERMISSION`):
     - `sandbox` (default): `-s workspace-write`. Writes only inside the repo; any approval request is rejected. Safest, but some steps can fail (on macOS the sandbox may block `.git` writes, so commits fail, and it may block real browsers). The worker must record those failures in REPORT.md.
     - `auto`: `--approve-for-me`. Approval requests go to Codex's automatic reviewer, so commits, browsers etc. usually work. Choose only if the user accepts unattended automatic approvals.
2. **Prepare the repo** (one commit on main, done by you):
   - Append `templates/proactive-rules.md` to the repo's `AGENTS.md` (replace the section if it exists). Keep project-specific hard limits from the existing AGENTS.md.
   - Ask whether there are existing/legacy repos whose features should be mergeable later. If yes, also append `templates/reference-repo-rules.md` with `{{REFERENCE_REPOS}}` replaced by a bullet list of their absolute paths (read-only, no real data copied, merge seams prepared, merging needs human approval).
   - Add `.worktrees/` and `.codex-run/` to `.gitignore`. Create `BACKLOG.md` if missing. Make sure REPORT.md has "Merge-ready branches" and "Decisions for humans" sections.
3. **Check for a running worker** (`pgrep -fl "codex exec"`). Do not kill it; pass its pid as `WAIT_PID` so the loop starts after it ends.
4. **Dry run**: `CODEX_BIN=echo PAUSE=1 MIN_OK_SECONDS=0 scripts/proactive-loop.sh <repo>` in a scratch copy, then `touch .codex-run/STOP` — it must stop and release the lock.
5. **Launch** (detached, survives the Claude session, keeps a Mac awake):
   ```
   PERMISSION=<sandbox|auto> WAIT_PID=<pid or empty> nohup caffeinate -i ~/.claude/skills/proactive-worker/scripts/proactive-loop.sh <repo> [model] [effort] >/dev/null 2>&1 &
   ```
   On Linux drop `caffeinate -i`.
6. **Report in three lines** — command, how to watch (`.codex-run/loop.log`, `cycle-N.log`, REPORT.md), how to stop (`touch <repo>/.codex-run/STOP`). Then stay out of the way.

## Independent review (separate sessions)
After every cycle the loop checks each `auto/*` branch whose tip is new and ahead of `main`:
- **Verifier**: a fresh `codex exec --ephemeral` session with `templates/verify-prompt.md` — runs the suite itself, probes behavior, must not edit. Output `VERDICT: PASS|FAIL`.
- **Security**: a fresh headless Claude Code session, `claude -p "/security-review"` in that branch's worktree, read-only tools only.
- Files: `.codex-run/reviews/<branch>@<sha>.verify.md` / `.security.md`; reviewed tips in `reviews/done.txt`. The worker fixes findings next cycle; a new tip is reviewed again.
- `VERIFY=0` / `SECURITY=0` disable a stage. The security stage uses Claude usage once per new branch tip.

## Notes
- Endless cycles consume model quota. Failed or very short runs back off from 5 min to 1 h instead of hammering the API.
- The worker never pushes, merges, deploys or changes remote data; the human merges `auto/*` branches listed in REPORT.md.
