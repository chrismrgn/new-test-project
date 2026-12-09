#!/bin/sh
# Runs on the host before a sandbox is created (lifecycle.initialize).
# Refuses to start on a Mac whose sbx settings would weaken the sandbox.
# Usage: preflight.sh OWNER/REPO
set -e
repo="$1"
fail() { echo "PREFLIGHT FAILED: $1" >&2; exit 1; }
sbx version | grep -qE 'v0\.(5[6-9]|[6-9][0-9])\.' || fail "sbx 0.56 or newer required (brew upgrade docker/tap/sbx)"
[ "$(sbx settings get ssh.agentForwardingEnabled)" = false ] || fail "turn off SSH agent forwarding: sbx settings set ssh.agentForwardingEnabled false && sbx daemon restart"
[ "$(sbx settings get telemetry.disabled)" = true ] || fail "turn off telemetry: sbx settings set telemetry.disabled true && sbx daemon restart"
sbx policy check network example.com 2>&1 | grep -q 'default deny' || fail "global network policy must be deny-all: sbx policy reset --force && sbx policy init deny-all"
sbx settings get kit.allowedSources | grep -q 'github.com/chrismrgn/agent-sandbox-kits' || fail "allow the shared kits repo: sbx settings set kit.allowedSources '[\"docker.io/\",\"dhi.io/\",\"github.com/chrismrgn/agent-sandbox-kits\"]'"
helper="$HOME/.config/agent-bot/bin/agent-bot-token"
[ -x "$helper" ] || fail "missing GitHub token helper at ~/.config/agent-bot/bin/agent-bot-token (see sandbox/README.md)"
"$helper" "$repo" >/dev/null 2>&1 || fail "the agent-bot GitHub App can't access $repo: add the repo to its installation on github.com"
echo "preflight ok"
