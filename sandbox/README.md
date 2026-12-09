# Sandbox for this repo

Runs a coding agent in a Docker Sandboxes microVM, on a private clone of this repo, with only the access this project needs. The agent can push `agent/*` branches and open pull requests; it can't push anywhere else, merge, or change CI.

## One-time setup per Mac

1. Install and harden `sbx`:

   ```sh
   brew trust docker/tap && brew install docker/tap/sbx
   sbx settings set ssh.agentForwardingEnabled false
   sbx settings set telemetry.disabled true
   sbx daemon restart
   sbx policy reset --force && sbx policy init deny-all    # everything blocked unless a sandbox allows it
   ```

2. Install the GitHub token helper at `~/.config/agent-bot/bin/agent-bot-token`, with the agent-bot App's `app.json` and `private-key.pem` in `~/.config/agent-bot/` (mode 0600). Ask the repo owner for these. The helper mints one-hour tokens for this repo only; the sandbox never sees them.

3. Tell the sandbox who you are, so the agent's commits show as you. Create `~/.sbxenv.yaml`:

   ```yaml
   schemaVersion: "1"
   env:
       GIT_AUTHOR_NAME: Your Name
       GIT_AUTHOR_EMAIL: you@example.com
       GIT_COMMITTER_NAME: Your Name
       GIT_COMMITTER_EMAIL: you@example.com
   ```

## Start

From the repo root, one agent per sandbox (each has its own clone, so they can work in parallel):

```sh
pnpm agent:claude                       # interactive session
pnpm agent:codex
pnpm agent:pi

pnpm agent:claude "Add GET /version with a test. Commit on agent/version, push and open a PR against develop."
pnpm agent:codex  "Review src/ for missing error handling and open a PR from agent/codex-errors."

pnpm agent:claude create | shell | log | fetch | stop | rm
```

These call `sandbox/agent.sh`, which runs `sbx env` from `sandbox/<agent>/` with no path argument, so `~/.sbxenv.yaml` is merged in. The first run of each agent asks you to approve the host-side setup check; after that, headless runs need no prompt. If your Mac's `sbx` settings would weaken the sandbox, it stops with `PREFLIGHT FAILED` and the command to fix it.

Log in once per agent:

| Agent | How |
|---|---|
| Claude | `/login` inside the agent. Stored on your Mac; the sandbox gets a placeholder |
| Codex | Sign in with ChatGPT inside Codex, or `sbx secret set openai` |
| Pi | `sbx secret set openrouter --sandbox new-test-project-pi` (an OpenRouter key, typed at the prompt) |

## Layout

| Path | What |
|---|---|
| `claude/`, `codex/`, `pi/` | One `sbxenv.yaml` per agent: which kits, the repo, resources, ports, secrets |
| `kits/baseline/` | Blocks the agent vendor's connector proxy |
| `kits/github/` | Git and API access to this one repo, over HTTPS |
| `kits/node/` | Node from `.node-version` (mise) and pnpm from `package.json` `packageManager` (Corepack). No versions in the kit |
| `kits/docker-hub/` | Docker Hub image pulls |
| `kits/pi/` | Pi from npm, with an OpenRouter key injected by the proxy |
| `skills/` | Agent skills, mounted read-only |
| `preflight.sh` | Host-side setup check, run before every create |
| `agent.sh` | The wrapper behind the `pnpm agent:*` scripts |

## Get the agent's work back

The agent pushes `agent/*` branches and opens pull requests. Or fetch without GitHub:

```sh
pnpm agent:claude fetch
git log -p develop..sandbox-new-test-project-claude/<branch>
```

## What the sandbox gets

| | |
|---|---|
| Code | A private clone of this repo. Your working copy and its `.git` are read-only to the agent |
| Tools | Node and pnpm at the repo's versions, Docker (its own engine), and the agent itself |
| Skills | The files in `skills/`, mounted read-only. Nothing from your Mac's own skill store |
| GitHub | This repo only, as the agent-bot App: push `agent/*`, open and update PRs. No merge, no CI changes (GitHub rulesets) |
| Network | The agent's API hosts, `registry.npmjs.org`, Docker Hub, and this repo on GitHub. Everything else is blocked, including the agent vendor's connector proxy |
| Resources | 4 CPUs, 8 GB memory |
| Ports | Sandbox port 3000 → `http://127.0.0.1:3000` on your Mac |

To allow another host for this sandbox only: `sbx policy allow network --sandbox new-test-project-<agent> <host>`. To see what was blocked: `pnpm agent:<agent> log`.

## Remove

```sh
pnpm agent:claude rm
```

Changes to this folder change what every developer's sandbox can do, so they need a code owner's review (see `.github/CODEOWNERS`).
