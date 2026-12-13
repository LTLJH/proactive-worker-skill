# proactive-worker

A Claude Code skill that switches a coding-agent worker (OpenAI Codex CLI) into **proactive mode**: it never idles. Each run is one improvement cycle — research (web search, code audit) → rank a backlog → build test-first on an `auto/*` branch in a git worktree → verify → record as merge-ready. A supervisor loop starts the next cycle. `main` is never touched; a human merges.

Claude Code 스킬: Codex 워커를 **능동 모드**로 바꿉니다. 지시가 없어도 개선점을 찾고(웹 검색·리서치·코드 감사) → `auto/*` 브랜치 워크트리에서 TDD로 구현 → 검증 → 머지 가능한 상태로 기록하는 사이클을 계속 반복합니다. main은 건드리지 않습니다.

## Install / 설치
```bash
git clone https://github.com/LTLJH/proactive-worker-skill
cp -R proactive-worker-skill/proactive-worker ~/.claude/skills/
```
Then tell Claude Code: "switch the Codex worker in this repo to proactive mode" / "이 저장소 Codex를 능동 모드로 바꿔".

## Permission tiers / 권한 등급
| `PERMISSION` | Codex flags | Trade-off |
|---|---|---|
| `sandbox` (default) | `-s workspace-write` | Safest. Approval requests are rejected; on macOS `.git` writes and real browsers may fail. |
| `auto` | `--approve-for-me` | Approval requests go to Codex's automatic reviewer. Commits and browser tests usually work. Unattended auto-approval. |

## Independent review / 독립 검증
Every new `auto/*` branch tip is reviewed by two **separate** sessions after each cycle: a fresh Codex verifier (`templates/verify-prompt.md`, runs the suite itself, never edits, outputs `VERDICT: PASS|FAIL`) and a fresh headless Claude Code `/security-review`. Results go to `<repo>/.codex-run/reviews/`. A branch is merge-ready only with verifier PASS and no unresolved high/medium security finding. Disable with `VERIFY=0` / `SECURITY=0`.

새 `auto/*` 브랜치 커밋마다 **별도 세션** 두 개가 검증합니다: 새 Codex 검증 세션과 새 Claude Code `/security-review` 세션. 둘 다 통과해야 머지 대기로 올립니다.

## Reference repos / 기존 저장소 병합 준비
Optionally name existing repos whose features should be mergeable later. The skill appends `templates/reference-repo-rules.md` to AGENTS.md: read-only access, never copy real data, keep `docs/<repo>-integration.md` current, build merge seams (interfaces, adapters, feature flags) test-first, human approves actual merging.

기존 저장소를 지정하면 읽기 전용으로 기능만 파악하고(실데이터 복사 금지), 병합 문서와 병합 지점을 미리 만들어 둡니다. 실제 병합은 사람이 승인합니다.

## Run directly / 직접 실행
```bash
PERMISSION=sandbox nohup caffeinate -i ~/.claude/skills/proactive-worker/scripts/proactive-loop.sh <repo> [model] [effort] >/dev/null 2>&1 &
touch <repo>/.codex-run/STOP   # stop
tail -f <repo>/.codex-run/loop.log
```
Env: `WAIT_PID`, `PAUSE`, `MIN_OK_SECONDS`, `BACKOFF_START`, `BACKOFF_MAX`, `PROMPT_FILE`, `EXTRA_ARGS`, `CODEX_BIN` (use `echo` for a dry run).

## Notes
- Endless cycles consume model quota. Failed/short runs back off 5 min → 1 h.
- The worker never pushes, merges, deploys or changes remote data.
- Defaults assume a model that supports `model_reasoning_effort=persistent`; pass another model/effort if yours does not.
