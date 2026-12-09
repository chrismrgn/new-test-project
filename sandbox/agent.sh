#!/bin/sh
# Run a coding agent in this repo's sandbox.
#
#   sandbox/agent.sh <agent>                 interactive session (creates the sandbox if needed)
#   sandbox/agent.sh <agent> "<task>"        headless: run one task and exit
#   sandbox/agent.sh <agent> create|rm|stop|shell|log|fetch
#
# <agent> is a folder under sandbox/ with an sbxenv.yaml (claude, codex, pi).
set -e
agent="${1:-}"
[ -n "$agent" ] && shift
root="$(cd "$(dirname "$0")" && pwd)"
dir="$root/$agent"
if [ -z "$agent" ] || [ ! -f "$dir/sbxenv.yaml" ]; then
  echo "usage: sandbox/agent.sh <agent> [task | create | rm | stop | shell | log | fetch]" >&2
  echo "agents: $(cd "$root" && ls -d */ | tr -d / | while read d; do [ -f "$d/sbxenv.yaml" ] && printf '%s ' "$d"; done)" >&2
  exit 2
fi
name="$(awk '/^name:/ {print $2; exit}' "$dir/sbxenv.yaml")"
# Run from the agent's folder with no path argument, so ~/.sbxenv.yaml is merged in.
cd "$dir"
case "${1:-}" in
  "")     exec sbx env run ;;
  create) exec sbx env create ;;
  rm)     exec sbx env rm ;;
  stop)   exec sbx stop "$name" ;;
  shell)  exec sbx exec -it "$name" bash ;;
  log)    exec sbx policy log "$name" ;;
  fetch)  # Starting the sandbox (re)registers its git remote on the host,
          # which another agent's sandbox may have replaced.
          sbx exec "$name" true >/dev/null
          cd "$root/.." && exec git fetch "sandbox-$name" ;;
  *)      # Headless task: each agent's one-shot mode.
          case "$agent" in
            codex) exec sbx env run -- exec "$*" ;;
            *)     exec sbx env run -- -p "$*" ;;   # claude, pi
          esac ;;
esac
