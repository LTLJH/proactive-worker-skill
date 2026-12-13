#!/usr/bin/env bash
# proactive-loop.sh — restart a coding agent (Codex CLI) in improvement cycles until STOP.
#
# Usage: proactive-loop.sh <repo> [model] [effort]
#   PERMISSION=sandbox (default)  workspace-write sandbox, approval requests are rejected
#   PERMISSION=auto               --approve-for-me: approval requests go to automatic review
#   Env: CODEX_BIN (codex)  WAIT_PID  PAUSE (60)  MIN_OK_SECONDS (120)
#        BACKOFF_START (300)  BACKOFF_MAX (3600)  PROMPT_FILE  EXTRA_ARGS
# Stop:  touch <repo>/.codex-run/STOP
set -u

[ $# -ge 1 ] || { echo "usage: $0 <repo> [model] [effort]" >&2; exit 2; }
REPO=$(cd "$1" && pwd) || exit 2
MODEL=${2:-gpt-6.3-astra}
EFFORT=${3:-persistent}
PERMISSION=${PERMISSION:-sandbox}
CODEX_BIN=${CODEX_BIN:-codex}
PAUSE=${PAUSE:-60}
MIN_OK_SECONDS=${MIN_OK_SECONDS:-120}
BACKOFF_START=${BACKOFF_START:-300}
BACKOFF_MAX=${BACKOFF_MAX:-3600}
HERE=$(cd "$(dirname "$0")" && pwd)
PROMPT_FILE=${PROMPT_FILE:-$HERE/../templates/cycle-prompt.md}
RUN=$REPO/.codex-run
LOCK=$RUN/loop.lock
mkdir -p "$RUN"

case "$PERMISSION" in
  sandbox) PERM_ARGS=(-s workspace-write) ;;
  auto)    PERM_ARGS=(--approve-for-me) ;;
  *) echo "PERMISSION must be sandbox or auto" >&2; exit 2 ;;
esac

log() { echo "$(date '+%F %T') $*" >> "$RUN/loop.log"; }

if ! mkdir "$LOCK" 2>/dev/null; then
  old=$(cat "$LOCK/pid" 2>/dev/null || true)
  if [ -n "$old" ] && kill -0 "$old" 2>/dev/null; then
    echo "loop already running (pid $old)" >&2; exit 1
  fi
  rm -rf "$LOCK"; mkdir "$LOCK"
fi
echo $$ > "$LOCK/pid"
trap 'rm -rf "$LOCK"; log "loop exit"' EXIT

nap() { local left=$1; while [ "$left" -gt 0 ] && [ ! -f "$RUN/STOP" ]; do sleep 5; left=$((left-5)); done; }

if [ -n "${WAIT_PID:-}" ]; then
  log "waiting for pid $WAIT_PID to exit"
  while kill -0 "$WAIT_PID" 2>/dev/null && [ ! -f "$RUN/STOP" ]; do sleep 30; done
fi

log "loop start repo=$REPO model=$MODEL effort=$EFFORT permission=$PERMISSION"
backoff=$BACKOFF_START
n=$(cat "$RUN/cycle.count" 2>/dev/null || echo 0)

while [ ! -f "$RUN/STOP" ]; do
  n=$((n+1)); echo "$n" > "$RUN/cycle.count"
  prompt=$(sed "s/{{CYCLE}}/$n/g" "$PROMPT_FILE")
  start=$(date +%s)
  log "cycle $n start"
  # shellcheck disable=SC2086
  "$CODEX_BIN" exec -C "$REPO" -m "$MODEL" \
    -c model_reasoning_effort="$EFFORT" \
    "${PERM_ARGS[@]}" \
    -c sandbox_workspace_write.network_access=true \
    -c 'web_search="live"' \
    -o "$RUN/cycle-$n.last.md" ${EXTRA_ARGS:-} \
    "$prompt" < /dev/null > "$RUN/cycle-$n.log" 2>&1
  rc=$?
  dur=$(( $(date +%s) - start ))
  log "cycle $n end rc=$rc dur=${dur}s"
  if [ "$rc" -ne 0 ] || [ "$dur" -lt "$MIN_OK_SECONDS" ]; then
    log "cycle $n treated as failure; backoff ${backoff}s"
    nap "$backoff"
    backoff=$(( backoff * 2 )); [ "$backoff" -gt "$BACKOFF_MAX" ] && backoff=$BACKOFF_MAX
  else
    backoff=$BACKOFF_START
    nap "$PAUSE"
  fi
done
log "STOP file found"
