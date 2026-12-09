#!/bin/bash
# Opens panopticon's two lanes in herdr, in the workspace of the canals checkout: a tab per lane,
# its Claude Code session on the left and its feed on the right. A lane whose tab is already
# open is left alone, so running this again opens only what is missing.
set -euo pipefail

home_repo="${PANOPTICON_HOME_REPO:-$HOME/canals}"

json() { python3 -c "import json, sys; d = json.load(sys.stdin); print($1)"; }

if ! devspaces ws list >/dev/null 2>&1; then
  echo "devspaces is not logged in, so neither lane could read a workspace." >&2
  echo "Sign in at https://devspaces.int.canals.ai/api/v1/auth/google/start, copy the token, then run:" >&2
  echo "  pbpaste | devspaces login --google --token-stdin" >&2
  exit 2
fi

workspace=$(herdr workspace list | json "next((w['workspace_id'] for w in d['result']['workspaces'] if (w.get('worktree') or {}).get('checkout_path') == '$home_repo'), '')")
if [ -z "$workspace" ]; then
  workspace=$(herdr workspace create --cwd "$home_repo" --label "$(basename "$home_repo")" --no-focus | json "d['result']['workspace']['workspace_id']")
fi

labels=$(herdr tab list --workspace "$workspace" | json "'\n'.join(t['label'] for t in d['result']['tabs'])")

open_lane() {
  local lane=$1 command=$2
  if grep -qx "panopticon $lane" <<<"$labels"; then
    echo "$lane: already open"
    return
  fi
  local session feed
  session=$(herdr tab create --workspace "$workspace" --cwd "$home_repo" --label "panopticon $lane" --no-focus | json "d['result']['root_pane']['pane_id']")
  # herdr often reports a startup timeout or agent_not_ready while the session is in fact starting.
  herdr agent start "panopticon-$lane" --kind claude --pane "$session" -- "$command" >/dev/null 2>&1 || true
  feed=$(herdr pane split --pane "$session" --direction right --cwd "$home_repo" --no-focus | json "d['result']['pane']['pane_id']")
  herdr pane run "$feed" "panopticon feed --lane $lane" >/dev/null
  echo "$lane: opened, session $session, feed $feed"
}

open_lane work "/panopticon"
open_lane reviews "/panopticon reviews"
